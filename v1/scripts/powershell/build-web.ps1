param(
    [switch]$LocalFile,
    [switch]$Hosted
)

& "$PSScriptRoot\setup-godot.ps1" -Web -InstallOnly
. "$PSScriptRoot\common.ps1"
. "$PSScriptRoot\package.ps1"

$originalAppData = $env:APPDATA
$source = $game
$game = Join-Path $root ("build\web-project-" + [guid]::NewGuid().ToString('N'))
$releases = Join-Path $root 'build\releases'
[void][IO.Directory]::CreateDirectory($game)
try {
    $env:APPDATA = Join-Path $tools 'data'
    # Browser WebRTC is built in. Skip the native extension even during import.
    robocopy.exe $source $game /E /XD .godot "$source\addons\webrtc_native" /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP
    if ($LASTEXITCODE -ge 8) { throw "Project copy failed ($LASTEXITCODE)." }
    $version = Get-ReleaseVersion
    Initialize-GodotProject
    $stage = Join-Path $game '.web'
    [void][IO.Directory]::CreateDirectory($stage)
    Invoke-GodotCheck 'export-web' @('--export-release','Web',"$stage\index.html")
    Copy-Item "$root\v1\tooling\shared\startup.css","$root\v1\tooling\shared\room-code.js","$root\v1\tooling\shared\pointer.js" -Destination $stage
    Invoke-GodotCheck 'licenses-web' @('--script',"$root\v1\tooling\shared\licenses.gd",'--',"$stage\Godot-Licenses.txt")
    foreach ($name in 'index.html','index.js','index.wasm','index.pck','Godot-Licenses.txt') {
        if (!(Get-Item -LiteralPath "$stage\$name").Length) { throw "Empty web export file $name" }
    }
    [void][IO.Directory]::CreateDirectory($releases)
    if (!$Hosted -or $LocalFile) {
        $archive = Join-Path $releases "KineticOvercharge-v$version-local-web.zip"
        & "$PSScriptRoot\package-local-web.ps1" -SourceDirectory $stage -Destination $archive
        $output = Join-Path $root 'build\local-web'
        [void][IO.Directory]::CreateDirectory($output)
        $zip = [IO.Compression.ZipFile]::OpenRead($archive)
        try {
            foreach ($name in 'index.html','Godot-Licenses.txt') {
                $entry = $zip.GetEntry($name)
                if (!$entry.Length) { throw "Missing or empty $name in $archive" }
                if ($entry.Length -gt 200000000) { Write-Warning "$name exceeds the default itch.io file size limit." }
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, "$output\$name", $true)
            }
        } finally { $zip.Dispose() }
        Write-Host "Open $output\index.html in Chrome to play."
    }
    if ($Hosted) {
        $output = Join-Path $root 'build\web'
        [void][IO.Directory]::CreateDirectory($output)
        $archive = Join-Path $releases "KineticOvercharge-v$version-web.zip"
        Compress-Archive -Path "$stage\*" -DestinationPath $archive -Force
        Copy-Item "$stage\*" -Destination $output -Force
        Write-Host "Hosted web build in $output and $archive"
    }
} finally {
    $env:APPDATA = $originalAppData
    Remove-Item -LiteralPath $game -Recurse -Force
}
exit 0
