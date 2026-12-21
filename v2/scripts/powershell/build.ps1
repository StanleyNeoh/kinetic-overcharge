[CmdletBinding()]
param(
    [ValidateSet('Windows','Linux','Both','macOS','All')]
    [string]$Platform = 'Windows',
    [switch]$Release,
    [switch]$Zip
)

# Reuse the pinned editor, process checks and ZIP handling from V1.
. "$PSScriptRoot\..\..\..\v1\scripts\powershell\common.ps1"
. "$root\v1\scripts\powershell\package.ps1"
$name = 'KineticOverchargeInk'
$logs = "$root\build\ink-game\export"
$targets = @(
    if ($Platform -in 'Windows','Both','All') {
        @{ Folder = 'windows'; Preset = 'Windows Desktop'; Ext = 'exe'; Lib = 'dll'; Template = 'windows_release_x86_64.exe' }
    }
    if ($Platform -in 'Linux','Both','All') {
        @{ Folder = 'linux'; Preset = 'Linux'; Ext = 'x86_64'; Lib = 'so'; Template = 'linux_release.x86_64' }
    }
    if ($Platform -in 'macOS','All') {
        @{ Folder = 'macos'; Preset = 'macOS'; Ext = 'zip'; Template = 'macos.zip' }
    }
)

function Test-InkPack([string]$Folder, [string]$Pack, [string]$Executable) {
    $tests = [ordered]@{
        ink = 'INK COMPLETE [1-9]\d* passed, 0 failed'
        pilot_hits = 'PILOT HITS [1-9]\d* passed, 0 failed'
        sound_bank = 'SOUND BANK COMPLETE [1-9]\d* cues and [1-9]\d* loops'
    }
    # Run outside the project with no access to the source art or player settings.
    $scripts = "$game\tests"
    $game = "$stage\smoke"
    $editor = "$game\godot.exe"
    $env:APPDATA = "$stage\$Folder\profile"
    $env:KO_INK_ART = $null
    try {
        [void][IO.Directory]::CreateDirectory($env:APPDATA)
        $flags = @('--audio-driver','Dummy','--main-pack',$Pack)
        foreach ($test in $tests.Keys) {
            Invoke-GodotCheck "$Folder-$test" ($flags + @('--script',"$scripts\$test.gd",'--quit-after','2500')) $tests[$test]
        }
        if ($Folder -eq 'windows') {
            $editor = $Executable
            $game = Split-Path -Parent $Executable
            $flags = @('--audio-driver','Dummy')
        }
        Invoke-GodotCheck "$Folder-smoke" ($flags + @('--quit-after','120'))
    } finally {
        $env:APPDATA = $data
        $env:KO_INK_ART = $art
    }
}

function Export-InkGame($Target) {
    $folder = $Target.Folder
    $work = "$stage\$folder"
    $payload = "$work\payload"
    $exe = "$work\$name.$($Target.Ext)"
    $pack = "$work\$name.pck"
    [void][IO.Directory]::CreateDirectory($payload)
    Write-Host "Exporting $($Target.Preset)..."
    Invoke-GodotCheck "$folder-export" @('--export-release',$Target.Preset,$exe)
    $arch = 'x86_64'
    $zipOptions = @{}
    if ($folder -eq 'macos') {
        $arch = 'universal'
        Invoke-GodotCheck "$folder-bundle" @('--script',"$root\v1\tooling\shared\check_macos.gd",'--',$exe,$pack)
        $zipOptions.MacBundle = $exe
    } else {
        $runtime = "libwebrtc_native.$folder.template_release.x86_64.$($Target.Lib)"
        foreach ($file in $exe,$pack,"$work\$runtime") {
            if (!(Get-Item -LiteralPath $file).Length) { throw "Empty export $file" }
            Move-Item -LiteralPath $file -Destination $payload
        }
        $exe = "$payload\$name.$($Target.Ext)"
        $pack = "$payload\$name.pck"
        if ($folder -eq 'linux') { $zipOptions.LinuxExecutable = "$name.x86_64" }
    }
    Test-InkPack $folder $pack $exe
    Copy-Item "$game\addons\webrtc_native\LICENSE.*" -Destination $payload
    Copy-Item -LiteralPath "$stage\Godot-Licenses.txt","$root\v2\scripts\PLAY.md" -Destination $payload
    $lines = @("Kinetic Overcharge Ink v$version", "$folder $($arch.Replace('_','-'))", "Godot $engine", "Revision $revision")
    [IO.File]::WriteAllText("$payload\BUILD.txt", ($lines -join "`n") + "`n")

    if ($Release -or $Zip) {
        $destination = "$root\build"
        $archive = "$work\$name-$($Target.Preset.Split(' ')[0]).zip"
        if ($Release) {
            $destination += '\releases'
            $archive = "$work\$name-v$version-$folder-$arch.zip"
        }
        New-VerifiedZip -Archive $archive -Payload $payload @zipOptions
        [void][IO.Directory]::CreateDirectory($destination)
        Move-Item -LiteralPath $archive,"$archive.sha256" -Destination $destination -Force
        Write-Host "Verified $destination\$(Split-Path -Leaf $archive) and SHA-256 checksum"
    }
    # Keep the raw macOS ZIP intact alongside the loose notices.
    if ($folder -eq 'macos') { Move-Item -LiteralPath $exe -Destination $payload }
    $output = "$root\build\ink\$folder"
    [void][IO.Directory]::CreateDirectory($output)
    Get-ChildItem -LiteralPath $payload -File | Move-Item -Destination $output -Force
    Write-Host "Built $output"
}

$originalData = $env:APPDATA
$originalArt = $env:KO_INK_ART
$templates = 'Godot\export_templates\4.8.stable'
$data = "$tools\data"
if ($targets | Where-Object { !(Test-Path -LiteralPath "$data\$templates\$($_.Template)" -PathType Leaf) }) {
    $data = $originalData
}
foreach ($target in $targets) {
    if (!(Test-Path -LiteralPath "$data\$templates\$($target.Template)" -PathType Leaf)) {
        throw "Missing $($target.Template). Run .\v1\scripts\powershell\setup-godot.ps1 first."
    }
}

$art = "$root\v2\concepts\round-2"
$stage = "$root\build\.ink-$([IO.Path]::GetRandomFileName())"
$game = "$stage\game"
New-Item -ItemType Directory -Path $stage | Out-Null
try {
    # Isolate the WebRTC DLL and import cache from a running editor.
    $env:APPDATA = $data
    $env:KO_INK_ART = $art
    robocopy.exe "$root\v2\game" $game /E /XD .godot /XF '~*' /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw 'Could not stage Ink for export.' }
    $version = Get-ReleaseVersion
    $revision = 'unknown'
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $description = git -C $root describe --always --dirty --match 'v2.*'
        if ($LASTEXITCODE -eq 0) { $revision = $description }
    }
    Initialize-GodotProject
    $engine = [IO.File]::ReadAllText("$logs\version.log").Trim()
    Invoke-GodotCheck 'licenses' @('--script',"$root\v1\tooling\shared\licenses.gd",'--',"$stage\Godot-Licenses.txt")
    if (!(Get-Item -LiteralPath "$stage\Godot-Licenses.txt").Length) { throw 'Missing Godot licence notices.' }
    [void][IO.Directory]::CreateDirectory("$stage\smoke")
    Copy-Item -LiteralPath $editor -Destination "$stage\smoke\godot.exe"
    Copy-Item -LiteralPath "$game\addons\webrtc_native\lib\libwebrtc_native.windows.template_debug.x86_64.dll" -Destination "$stage\smoke"
    foreach ($target in $targets) { Export-InkGame $target }
} finally {
    $env:APPDATA = $originalData
    $env:KO_INK_ART = $originalArt
    Remove-Item -LiteralPath $stage -Recurse -Force
}
exit 0
