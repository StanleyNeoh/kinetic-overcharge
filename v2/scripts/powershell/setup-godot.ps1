param([switch]$InstallOnly, [switch]$EditorOnly, [switch]$Web)

. "$PSScriptRoot\common.ps1" -Installing
if ([Environment]::OSVersion.Platform -ne 'Win32NT' -or -not [Environment]::Is64BitOperatingSystem) {
    throw 'This editor requires 64-bit Windows.'
}
$name = Split-Path -Leaf $editor
$files = @{
    $name = '8C7728414C31641C0CE9411DC0E00F2F06915890D7FBF94E63B6592379EE491C'
    (Split-Path -Leaf $console) = 'ED6B4FF9746751385A42427BC2000307002A220D3672A9AED9C0FEA44669527E'
}

function Test-GodotFiles([string]$Directory, [hashtable]$files) {
    foreach ($file in $files.Keys) {
        $path = Join-Path $Directory $file
        if (!(Test-Path -LiteralPath $path -PathType Leaf) -or
            (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $files[$file]) {
            return $false
        }
    }
    return $true
}

function Install-GodotFiles($destination, $files, $archiveName, $sha, $prefix) {
    if (Test-GodotFiles $destination $files) { return }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $stage = Join-Path $tools ([IO.Path]::GetRandomFileName())
    [void][IO.Directory]::CreateDirectory($stage)
    try {
        if ($env:KO_ARCHIVES) {
            $archive = (Get-Item -LiteralPath (Join-Path $env:KO_ARCHIVES $archiveName)).FullName
        } else {
            $archive = Join-Path $stage $archiveName
            $url = "https://github.com/godotengine/godot-builds/releases/download/4.8-stable/$archiveName"
            curl.exe --fail --location --retry 3 --proto '=https' --output $archive $url
            if ($LASTEXITCODE) { throw "Download failed for $archiveName" }
        }
        if ((Get-FileHash -LiteralPath $archive -Algorithm SHA512).Hash -ne $sha) {
            throw "Checksum mismatch for $archiveName"
        }
        $zip = [IO.Compression.ZipFile]::OpenRead($archive)
        try {
            foreach ($file in $files.Keys) {
                $entry = $zip.GetEntry("$prefix$file")
                if (!$entry) { throw "Missing $file in $archiveName" }
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $stage $file))
            }
        } finally { $zip.Dispose() }
        if (!(Test-GodotFiles $stage $files)) { throw "Unexpected files in $archiveName" }
        [void][IO.Directory]::CreateDirectory($destination)
        foreach ($file in $files.Keys) {
            Move-Item -LiteralPath (Join-Path $stage $file) -Destination $destination -Force
        }
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
# Godot 4.8-stable SHA512-SUMS.txt
Install-GodotFiles $tools $files "$name.zip" '77434f7784af1cdec189904028a8ba1fe491c101d95eed480f9fe09d960eb33c06bd1115b03f5ad70a644315973b869296eb1cc9b8be45940b0acce4a0dd9b7a' ''
Write-Host "Godot ready at $tools"
if ($Web -or (!$EditorOnly -and !$InstallOnly)) {
    $templates = Join-Path $tools 'data\Godot\export_templates\4.8.stable'
    $manifest = if ($Web) { 'web.sha256' } else { 'templates.sha256' }
    $desktop = @{}
    foreach ($line in Get-Content -LiteralPath "$root\v2\tooling\shared\$manifest") {
        if ($line -notmatch '^([a-f0-9]{64})  ([a-z0-9_.]+)$') { throw 'Invalid template manifest' }
        $desktop[$Matches[2]] = $Matches[1]
    }
    if (!$desktop.Count) { throw 'Empty template manifest' }
    Install-GodotFiles $templates $desktop 'Godot_v4.8-stable_export_templates.tpz' '1a9f118018565249d83751c9278940b08c1c00bf5c02951a55741a122cefed497fe7178832ec3818b3887f7adab03b0e4f07b0526080325292d2a08679f7e307' 'templates/'
    Write-Host "Export templates ready at $templates"
}
if (!$InstallOnly) { Initialize-GodotProject }
