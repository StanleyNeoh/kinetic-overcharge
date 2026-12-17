param([switch]$InstallOnly)

. "$PSScriptRoot\common.ps1" -Installing
if ([Environment]::OSVersion.Platform -ne 'Win32NT' -or -not [Environment]::Is64BitOperatingSystem) {
    throw 'This editor requires 64-bit Windows.'
}
$name = Split-Path -Leaf $editor
$files = @{
    $name = '8C7728414C31641C0CE9411DC0E00F2F06915890D7FBF94E63B6592379EE491C'
    (Split-Path -Leaf $console) = 'ED6B4FF9746751385A42427BC2000307002A220D3672A9AED9C0FEA44669527E'
}

function Test-GodotFiles([string]$Directory) {
    foreach ($file in $files.Keys) {
        $path = Join-Path $Directory $file
        if (!(Test-Path -LiteralPath $path -PathType Leaf) -or
            (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $files[$file]) {
            return $false
        }
    }
    return $true
}

if (!(Test-GodotFiles $tools)) {
    $stage = Join-Path $tools ([IO.Path]::GetRandomFileName())
    [void][IO.Directory]::CreateDirectory($stage)
    try {
        if ($env:KO_ARCHIVES) {
            $archive = (Get-Item -LiteralPath (Join-Path $env:KO_ARCHIVES "$name.zip")).FullName
        } else {
            $archive = Join-Path $stage "$name.zip"
            $url = "https://github.com/godotengine/godot-builds/releases/download/4.8-stable/$name.zip"
            curl.exe --fail --location --retry 3 --proto '=https' --output $archive $url
            if ($LASTEXITCODE) { throw "Download failed for $name.zip" }
        }
        # Godot 4.8-stable SHA512-SUMS.txt
        $sha = '77434f7784af1cdec189904028a8ba1fe491c101d95eed480f9fe09d960eb33c06bd1115b03f5ad70a644315973b869296eb1cc9b8be45940b0acce4a0dd9b7a'
        if ((Get-FileHash -LiteralPath $archive -Algorithm SHA512).Hash -ne $sha) {
            throw "Checksum mismatch for $name.zip"
        }
        Expand-Archive -LiteralPath $archive -DestinationPath $stage
        if (!(Test-GodotFiles $stage)) { throw "Unexpected editor files in $name.zip" }
        foreach ($file in $files.Keys) {
            Move-Item -LiteralPath (Join-Path $stage $file) -Destination $tools -Force
        }
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
Write-Host "Godot ready at $tools"
if (!$InstallOnly) { Initialize-GodotProject }
