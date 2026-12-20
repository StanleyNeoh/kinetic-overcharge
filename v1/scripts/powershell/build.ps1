param(
    [ValidateSet('Windows','Linux','Both','macOS','All')]
    [string]$Platform = 'Windows',
    [switch]$Release,
    [switch]$StockWindows
)

. "$PSScriptRoot\common.ps1"
if ($StockWindows -and $Platform -in 'Linux','macOS') {
    throw '-StockWindows requires Windows, Both or All.'
}
$templates = Join-Path $env:APPDATA 'Godot\export_templates\4.8.stable'
$targets = @(
    if ($Platform -in 'Windows','Both','All') {
        @{ Folder = 'windows'; Preset = 'Windows Desktop'; Extension = 'exe'; Template = 'windows_release_x86_64.exe' }
    }
    if ($Platform -in 'Linux','Both','All') {
        @{ Folder = 'linux'; Preset = 'Linux'; Extension = 'x86_64'; Template = 'linux_release.x86_64' }
    }
    if ($Platform -in 'macOS','All') {
        @{ Folder = 'macos'; Preset = 'macOS'; Extension = 'zip'; Template = 'macos.zip' }
    }
)
$localData = Join-Path $tools 'data'
$localTemplates = Join-Path $localData 'Godot\export_templates\4.8.stable'
$useLocal = !( $targets | Where-Object { !(Test-Path -LiteralPath (Join-Path $localTemplates $_.Template) -PathType Leaf) } )
if ($useLocal) { $templates = $localTemplates }
foreach ($target in $targets) {
    $template = Join-Path $templates $target.Template
    if (!(Test-Path -LiteralPath $template -PathType Leaf)) {
        throw "Missing $template. Run .\v1\scripts\powershell\setup-godot.ps1 to install templates."
    }
}

function Export-DesktopBuild($target) {
    $folder = $target.Folder
    $output = Join-Path $root "build\$folder"
    $stock = $StockWindows -and $folder -eq 'windows'
    if ($stock) { $output += '-stock' }
    # Validate all artifacts before replacing a previously working export.
    $stage = Join-Path $output ('.export-' + [guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($stage)
    $exe = Join-Path $stage "KineticOvercharge.$($target.Extension)"
    $pack = Join-Path $stage 'KineticOvercharge.pck'
    Invoke-GodotCheck "export-$folder" @('--export-release',$target.Preset,$exe)
    if ($stock) {
        $template = Join-Path $templates $target.Template
        if ((Get-FileHash -LiteralPath $exe).Hash -ne (Get-FileHash -LiteralPath $template).Hash) {
            throw 'Stock Windows executable differs from the Godot release template.'
        }
    } elseif ($folder -eq 'windows') {
        Invoke-GodotCheck 'disable-wintab' @('--script',"$root\v1\tooling\shared\disable_wintab.gd",'--',(Join-Path $templates $target.Template),$exe)
    }
    if ($folder -eq 'macos') {
        Invoke-GodotCheck 'check-macos' @('--script',"$root\v1\tooling\shared\check_macos.gd",'--',$exe,$pack)
        $files = @($exe)
    } else {
        $suffix = if ($folder -eq 'windows') { 'dll' } else { 'so' }
        $runtime = Join-Path $stage "libwebrtc_native.$folder.template_release.x86_64.$suffix"
        $files = @($exe,$pack,$runtime)
    }
    foreach ($file in $files) {
        $artifact = Get-Item -LiteralPath $file
        if (!$artifact.Length) { throw "Empty export: $file" }
    }
    # The editor requires the Windows debug extension even for a release PCK.
    $smoke = Join-Path $root 'build\smoke-editor'
    [void][IO.Directory]::CreateDirectory($smoke)
    $originalEditor = $editor
    try {
        Copy-Item -LiteralPath $editor -Destination $smoke -Force
        Copy-Item -LiteralPath "$game\addons\webrtc_native\lib\libwebrtc_native.windows.template_debug.x86_64.dll" -Destination $smoke -Force
        $editor = Join-Path $smoke (Split-Path -Leaf $originalEditor)
        Invoke-GodotCheck "smoke-$folder" @('--main-pack',$pack,'--quit-after','120')
    } finally { $editor = $originalEditor }
    if ($Release) {
        New-ReleaseArchive -Folder $folder -Files $files -Version $version -StockWindows:$stock
    }
    Copy-Item "$game\addons\webrtc_native\LICENSE.*" -Destination $output -Force
    if ($folder -eq 'macos') { Remove-Item -LiteralPath $pack }
    Move-Item -LiteralPath $files -Destination $output -Force
    if (![IO.Directory]::GetFileSystemEntries($stage).Length) { [IO.Directory]::Delete($stage) }
    Write-Host "Exported $folder game and notices to $output"
}

# An open editor locks Godot's temporary WebRTC DLL. Import and export a
# snapshot of saved files so each build has its own DLLs and import cache.
$source = $game
$game = Join-Path $root ("build\export-project-" + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($game)
$originalAppData = $env:APPDATA
try {
    if ($useLocal) { $env:APPDATA = $localData }
    robocopy.exe $source $game /E /XD .godot /XF '~*.dll' '~*.dll~*.TMP' /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP
    if ($LASTEXITCODE -ge 8) { throw "Could not copy the project for export (robocopy exit $LASTEXITCODE)." }
    if ($StockWindows) {
        # Restore the original Windows resource settings only in the export snapshot.
        $preset = Join-Path $game 'export_presets.cfg'
        $settings = [IO.File]::ReadAllText($preset)
        $settings = $settings.Replace('application/modify_resources=true', 'application/modify_resources=false')
        $settings = $settings.Replace('application/icon="res://kinetic.svg"', 'application/icon=""')
        [IO.File]::WriteAllText($preset, $settings)
    }
    if ($Release) {
        . "$PSScriptRoot\package.ps1"
        $version = Get-ReleaseVersion
    }
    Initialize-GodotProject
    foreach ($target in $targets) {
        Export-DesktopBuild $target
    }
} finally {
    $env:APPDATA = $originalAppData
    Remove-Item -LiteralPath $game -Recurse -Force
}
exit 0
