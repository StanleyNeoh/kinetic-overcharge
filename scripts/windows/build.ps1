param(
    [ValidateSet('Windows','Linux','Both')]
    [string]$Platform = 'Windows'
)

. "$PSScriptRoot\common.ps1"
$templates = Join-Path $env:APPDATA 'Godot\export_templates\4.8.stable'
$targets = @(
    if ($Platform -ne 'Linux') {
        @{ Folder = 'windows'; Preset = 'Windows Desktop'; Extension = 'exe'; Template = 'windows_release_x86_64.exe' }
    }
    if ($Platform -ne 'Windows') {
        @{ Folder = 'linux'; Preset = 'Linux'; Extension = 'x86_64'; Template = 'linux_release.x86_64' }
    }
)
foreach ($target in $targets) {
    $template = Join-Path $templates $target.Template
    if (!(Test-Path -LiteralPath $template -PathType Leaf)) {
        throw "Missing $template. Install Godot 4.8 templates via Editor > Manage Export Templates."
    }
}

Initialize-GodotProject
foreach ($target in $targets) {
    $folder = $target.Folder
    $output = Join-Path $root "build\$folder"
    # Validate all artifacts before replacing a previously working export.
    $stage = Join-Path $output ('.export-' + [guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($stage)
    $exe = Join-Path $stage "KineticOvercharge.$($target.Extension)"
    $pack = Join-Path $stage 'KineticOvercharge.pck'
    Invoke-GodotCheck "export-$folder" @('--export-release',$target.Preset,$exe)
    $suffix = if ($folder -eq 'windows') { 'dll' } else { 'so' }
    $runtime = Join-Path $stage "libwebrtc_native.$folder.template_release.x86_64.$suffix"
    foreach ($file in $exe,$pack,$runtime) {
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
    Copy-Item "$game\addons\webrtc_native\LICENSE.*" -Destination $output -Force
    Move-Item -LiteralPath $exe,$pack,$runtime -Destination $output -Force
    if (![IO.Directory]::GetFileSystemEntries($stage).Length) { [IO.Directory]::Delete($stage) }
    Write-Host "Exported $folder executable, PCK, WebRTC runtime and notices to $output"
}
