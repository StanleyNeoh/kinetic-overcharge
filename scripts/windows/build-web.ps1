param([switch]$LocalFile)

& "$PSScriptRoot\setup-godot.ps1" -Web -InstallOnly
. "$PSScriptRoot\common.ps1"
. "$PSScriptRoot\package.ps1"

$originalAppData = $env:APPDATA
$source = $game
$game = Join-Path $root ("build\web-project-" + [guid]::NewGuid().ToString('N'))
$output = Join-Path $root 'build\web'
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
    Copy-Item "$root\scripts\shared\startup.css","$root\scripts\shared\room-code.js","$root\scripts\shared\pointer.js" -Destination $stage
    Invoke-GodotCheck 'licenses-web' @('--script',"$root\scripts\shared\licenses.gd",'--',"$stage\Godot-Licenses.txt")
    foreach ($name in 'index.html','index.js','index.wasm','index.pck','Godot-Licenses.txt') {
        if (!(Get-Item -LiteralPath "$stage\$name").Length) { throw "Empty web export file $name" }
    }
    [void][IO.Directory]::CreateDirectory($output)
    [void][IO.Directory]::CreateDirectory($releases)
    $archive = Join-Path $releases "KineticOvercharge-v$version-web.zip"
    Compress-Archive -Path "$stage\*" -DestinationPath $archive -Force
    Copy-Item "$stage\*" -Destination $output -Force
    Write-Host "Web build in $output and $archive"
    if ($LocalFile) {
        & "$PSScriptRoot\package-local-web.ps1" -SourceDirectory $stage -Destination "$releases\KineticOvercharge-v$version-local-web.zip"
    }
} finally {
    $env:APPDATA = $originalAppData
    Remove-Item -LiteralPath $game -Recurse -Force
}
exit 0
