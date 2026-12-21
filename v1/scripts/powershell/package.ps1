# Loaded by build.ps1 -Release. Use the same project snapshot as the export.
function Get-ReleaseVersion {
    $settings = Get-Content -LiteralPath "$game\project.godot" -Raw -Encoding UTF8
    if ($settings -notmatch '(?m)^config/version="([0-9]+\.[0-9]+\.[0-9]+)"\r?$') {
        throw "Set config/version in $game\project.godot to a version such as 1.0.0."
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

# Both games assemble their own payload in a private staging directory.
function New-VerifiedZip {
    param([string]$Archive, [string]$Payload, [string]$MacBundle, [string]$LinuxExecutable)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    if ($MacBundle) {
        # Append notices outside the signed bundle, preserving Unix file modes.
        Copy-Item -LiteralPath $MacBundle -Destination $Archive
        $zip = [IO.Compression.ZipFile]::Open($Archive, 'Update')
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

function New-ReleaseArchive {
    param([string]$Folder, [string[]]$Files, [string]$Version, [switch]$StockWindows)
    $destination = Join-Path $root 'build\releases'
    [void][IO.Directory]::CreateDirectory($destination)
    $arch = if ($Folder -eq 'macos') { 'universal' } else { 'x86_64' }
    $suffix = if ($StockWindows) { '-stock' } else { '' }
    $name = "KineticOvercharge-v$Version-$Folder-$arch$suffix.zip"
    $stage = Join-Path $destination ('.package-' + [guid]::NewGuid().ToString('N'))
    $payload = Join-Path $stage 'payload'
    $archive = Join-Path $stage $name
    [void][IO.Directory]::CreateDirectory($payload)
    try {
        if ($Folder -ne 'macos') { Copy-Item -LiteralPath $Files -Destination $payload }
        Copy-Item "$game\addons\webrtc_native\LICENSE.*" -Destination $payload
        Invoke-GodotCheck "licenses-$Folder" @('--script',"$root\v1\tooling\shared\licenses.gd",'--',"$payload\Godot-Licenses.txt")
        $play = [IO.File]::ReadAllText("$root\v1\docs\v1.0\PLAY.md").Replace('research/private-playtest/trial.md','trial.md')
        $play = $play -replace '\[([^\]]+)\]\(field-kit/captures/[^)]+\)', '$1'
        [IO.File]::WriteAllText("$payload\PLAY.md", $play)
        Copy-Item -LiteralPath "$root\v1\docs\v1.0\research\private-playtest\trial.md" -Destination "$payload\trial.md"
        $revision = 'unknown'
        if (Get-Command git -ErrorAction SilentlyContinue) {
            $description = git -C $root describe --always --dirty
            if ($LASTEXITCODE -eq 0) { $revision = $description }
        }
        $engine = [IO.File]::ReadAllText("$logs\version.log").Trim()
        $lines = @("Kinetic Overcharge v$Version", "$Folder $($arch.Replace('_','-'))", "Godot $engine", "Revision $revision")
        [IO.File]::WriteAllText("$payload\BUILD.txt", ($lines -join "`n") + "`n")

        $bundle = if ($Folder -eq 'macos') { $Files[0] }
        New-VerifiedZip -Archive $archive -Payload $payload -MacBundle $bundle
        Move-Item -LiteralPath $archive,"$archive.sha256" -Destination $destination -Force
        Write-Host "Verified $destination\$name and wrote SHA-256 checksum"
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
