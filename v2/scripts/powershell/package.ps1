# Loaded by build.ps1. Use the same project snapshot as the export.
function Get-ReleaseVersion {
    $settings = Get-Content -LiteralPath "$game\project.godot" -Raw -Encoding UTF8
    if ($settings -notmatch '(?m)^config/version="([0-9]+\.[0-9]+\.[0-9]+)"\r?$') {
        throw "Set config/version in $game\project.godot to a version such as 2.2.0."
    }
    return $Matches[1]
}

# Windows PowerShell marks ZIP entries as DOS. Restore the Unix host byte
# for Godot's app bundle and set mode 100755 for a Windows-built Linux game.
function Set-UnixZipModes([string]$Path, [string]$LinuxExecutable) {
    $stream = [IO.File]::Open($Path, 'Open', 'ReadWrite')
    try {
        $reader = [IO.BinaryReader]::new($stream)
        # ZipArchive writes a standard end record without an archive comment.
        $stream.Position = $stream.Length - 22
        if ($reader.ReadUInt32() -ne 0x06054b50) { throw 'Unexpected ZIP end record' }
        $stream.Position += 6
        $count = $reader.ReadUInt16()
        $stream.Position += 4
        $stream.Position = $reader.ReadUInt32()
        for ($i = 0; $i -lt $count; $i++) {
            $start = $stream.Position
            if ($reader.ReadUInt32() -ne 0x02014b50) { throw 'Invalid ZIP directory' }
            $stream.Position = $start + 28
            $length = $reader.ReadUInt16()
            $extra = $reader.ReadUInt16()
            $comment = $reader.ReadUInt16()
            $stream.Position = $start + 40
            $mode = $reader.ReadUInt16()
            $stream.Position = $start + 46
            $entry = [Text.Encoding]::UTF8.GetString($reader.ReadBytes($length))
            if ($LinuxExecutable -and $entry -ceq $LinuxExecutable) {
                $stream.Position = $start + 40
                $stream.WriteByte(0xed)
                $stream.WriteByte(0x81)
                $stream.Position = $start + 5
                $stream.WriteByte(3)
            } elseif ($entry -like '*.app/*') {
                if (($entry -match '/MacOS/|\.dylib$') -and !($mode -band 0x40)) {
                    throw "Missing executable permission on $entry"
                }
                $stream.Position = $start + 5
                $stream.WriteByte(3)
            }
            $stream.Position = $start + 46 + $length + $extra + $comment
        }
    } finally { $stream.Dispose() }
}

function Get-ZipEntryHash($Entry) {
    $stream = $Entry.Open()
    try { return (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
    finally { $stream.Dispose() }
}

function New-VerifiedZip {
    param([string]$Archive, [string]$Payload, [string]$MacBundle, [string]$LinuxExecutable)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    if ($MacBundle) {
        # Append notices outside the signed bundle, preserving Unix file modes.
        Copy-Item -LiteralPath $MacBundle -Destination $Archive
        # A Windows scanner can briefly hold the new copy open. Retry only
        # sharing and lock violations, before making any changes to the ZIP.
        for ($attempt = 0; ; $attempt++) {
            try {
                $zip = [IO.Compression.ZipFile]::Open($Archive, 'Update')
                break
            } catch [IO.IOException] {
                $code = $_.Exception.GetBaseException().HResult -band 0xffff
                if ($code -notin 32, 33 -or $attempt -ge 20) { throw }
                Start-Sleep -Milliseconds 250
            }
        }
        try {
            foreach ($file in Get-ChildItem -LiteralPath $Payload -File) {
                [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $file.Name)
            }
        } finally { $zip.Dispose() }
    } else {
        [IO.Compression.ZipFile]::CreateFromDirectory($Payload, $Archive)
    }
    if ($MacBundle -or $LinuxExecutable) { Set-UnixZipModes $Archive $LinuxExecutable }
    # Compare the finished ZIP directly. Extracting the Mac framework can
    # exceed the Windows path limit in a deeply nested checkout.
    $check = [IO.Compression.ZipFile]::OpenRead($Archive)
    try {
        foreach ($file in Get-ChildItem -LiteralPath $Payload -File) {
            $copy = $check.GetEntry($file.Name)
            if (!$file.Length -or !$copy -or (Get-ZipEntryHash $copy) -ne (Get-FileHash -LiteralPath $file.FullName).Hash) {
                throw "ZIP verification failed for $($file.Name)"
            }
        }
        if ($MacBundle) {
            $original = [IO.Compression.ZipFile]::OpenRead($MacBundle)
            try {
                foreach ($entry in $original.Entries) {
                    $copy = $check.GetEntry($entry.FullName)
                    if (!$copy -or (Get-ZipEntryHash $copy) -ne (Get-ZipEntryHash $entry)) {
                        throw "Mac bundle changed during packaging: $($entry.FullName)"
                    }
                }
            } finally { $original.Dispose() }
        }
    } finally { $check.Dispose() }
    $hash = (Get-FileHash -LiteralPath $Archive).Hash.ToLowerInvariant()
    $name = Split-Path -Leaf $Archive
    [IO.File]::WriteAllText("$Archive.sha256", "$hash  $name`n")
}
