# Loaded by build.ps1 -Release. Use the same project snapshot as the export.
function Get-ReleaseVersion {
    $settings = Get-Content -LiteralPath "$game\project.godot" -Raw -Encoding UTF8
    if ($settings -notmatch '(?m)^config/version="([0-9]+\.[0-9]+\.[0-9]+)"\r?$') {
        throw 'Set config/version in game/project.godot to a version such as "1.0.0".'
    }
    return $Matches[1]
}

# Windows PowerShell's ZipArchive keeps the Unix mode bits but rewrites
# "version made by" as DOS. Restore the Unix host byte for app entries.
function Restore-MacZipModes([string]$Path) {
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
            if ($entry -like '*.app/*') {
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

function New-ReleaseArchive {
    param([string]$Folder, [string[]]$Files, [string]$Version, [switch]$StockWindows)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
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
        Invoke-GodotCheck "licenses-$Folder" @('--script',"$root\tooling\shared\licenses.gd",'--',"$payload\Godot-Licenses.txt")
        $play = [IO.File]::ReadAllText("$root\PLAY.md").Replace('.scratch/private-playtest/trial.md','trial.md')
        $trial = [IO.File]::ReadAllText("$root\.scratch\private-playtest\trial.md") -replace '\[(\d+)\]\(issues/[^)]+\)','ticket $1'
        [IO.File]::WriteAllText("$payload\PLAY.md", $play)
        [IO.File]::WriteAllText("$payload\trial.md", $trial.Replace('../../SETUP.md#host-on-a-linux-vps','PLAY.md#two-pilots'))
        $revision = 'unknown'
        if (Get-Command git -ErrorAction SilentlyContinue) {
            $description = git -C $root describe --always --dirty
            if ($LASTEXITCODE -eq 0) { $revision = $description }
        }
        $engine = [IO.File]::ReadAllText("$logs\version.log").Trim()
        $lines = @("Kinetic Overcharge v$Version", "$Folder $($arch.Replace('_','-'))", "Godot $engine", "Revision $revision")
        [IO.File]::WriteAllText("$payload\BUILD.txt", ($lines -join "`n") + "`n")

        if ($Folder -eq 'macos') {
            # Append notices outside the signed bundle, preserving Unix file modes.
            Copy-Item -LiteralPath $Files[0] -Destination $archive
            $zip = [IO.Compression.ZipFile]::Open($archive, 'Update')
            try {
                foreach ($file in Get-ChildItem -LiteralPath $payload -File) {
                    [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $file.Name)
                }
            } finally { $zip.Dispose() }
            Restore-MacZipModes $archive
        } else {
            [IO.Compression.ZipFile]::CreateFromDirectory($payload, $archive)
        }
        $check = Join-Path $stage 'check'
        [IO.Compression.ZipFile]::ExtractToDirectory($archive, $check)
        foreach ($file in Get-ChildItem -LiteralPath $payload -File) {
            $copy = Join-Path $check $file.Name
            if (!$file.Length -or (Get-FileHash -LiteralPath $copy).Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) {
                throw "ZIP verification failed for $($file.Name)"
            }
        }
        $hash = (Get-FileHash -LiteralPath $archive).Hash.ToLowerInvariant()
        [IO.File]::WriteAllText("$archive.sha256", "$hash  $name`n")
        Move-Item -LiteralPath $archive,"$archive.sha256" -Destination $destination -Force
        Write-Host "Verified $destination\$name and wrote SHA-256 checksum"
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
