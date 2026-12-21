# Run from the repository root after installing Godot 4.8 and the Windows export template.
[CmdletBinding()]
param([switch]$Zip)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$tools = "$root\.tools\windows\godot\4.8"
$editor = "$tools\Godot_v4.8-stable_win64_console.exe"
$work = "$root\build\ink-game\export"
$game = "$work\game"
$output = "$root\build\ink"
$name = 'KineticOverchargeInk'
$oldData = $env:APPDATA
$oldArt = $env:KO_INK_ART

function Invoke-InkCheck([string]$Label, [string[]]$Arguments) {
    $log = "$work\$Label.log"
    & $editor --headless --audio-driver Dummy --log-file $log @Arguments > $null
    if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $log -Pattern 'ERROR:|^FAIL ' -Quiet)) {
        Get-Content -LiteralPath $log -Tail 15
        throw "Godot $Label failed. See $log."
    }
}

try {
    if (Test-Path "$tools\data\Godot\export_templates\4.8.stable\windows_release_x86_64.exe") {
        $env:APPDATA = "$tools\data"
    }
    if (!(Test-Path -LiteralPath $editor) -or !(Test-Path "$env:APPDATA\Godot\export_templates\4.8.stable\windows_release_x86_64.exe")) {
        throw 'Install the repository Godot 4.8 toolchain and Windows template first.'
    }
    # Keep the live editor's WebRTC library and import cache independent.
    New-Item -ItemType Directory -Force -Path $game,$output,"$work\profile" | Out-Null
    robocopy.exe "$root\v2\game" $game /E /XD .godot /XF '~*' /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw 'Could not stage V2 for export.' }
    $env:KO_INK_ART = "$root\v2\concepts\round-2"
    Invoke-InkCheck 'import' @('--path',$game,'--import')
    Invoke-InkCheck 'export' @('--path',$game,'--export-release','Windows Desktop',"$work\$name.exe")
    Invoke-InkCheck 'licenses' @('--path',$game,'--script',"$root\v1\tooling\shared\licenses.gd",'--',"$work\Godot-Licenses.txt")

    # The test script lives outside the shipped pack. Resolve every model,
    # painting and district from the pack, with a disposable player profile.
    $env:KO_INK_ART = $null
    $env:APPDATA = "$work\profile"
    $editorName = 'Godot_v4.8-stable_win64.exe'
    Copy-Item -LiteralPath "$tools\$editorName" -Destination $work -Force
    Copy-Item -LiteralPath "$game\addons\webrtc_native\lib\libwebrtc_native.windows.template_debug.x86_64.dll" -Destination $work -Force
    $editor = "$work\$editorName"
    $tests = [ordered]@{
        ink = 'INK COMPLETE \d+ passed, 0 failed'
        pilot_hits = 'PILOT HITS \d+ passed, 0 failed'
        sound_bank = 'SOUND BANK COMPLETE'
    }
    foreach ($test in $tests.Keys) {
        $log = if ($test -eq 'ink') { "$work\check.log" } else { "$work\$test.log" }
        $testArgs = '--headless --audio-driver Dummy --main-pack "{0}\{1}.pck" --log-file "{2}" --script "{3}\tests\{4}.gd" --quit-after 2500' -f $work,$name,$log,$game,$test
        $check = Start-Process -WindowStyle Hidden -FilePath $editor -ArgumentList $testArgs -WorkingDirectory $work -Wait -PassThru
        $report = Get-Content -LiteralPath $log -Raw
        if ($check.ExitCode -ne 0 -or $report -match 'ERROR:' -or $report -notmatch $tests[$test]) {
            throw "Pack check failed. See $log."
        }
        Write-Output ($report.Trim().Split([char]10)[-1])
    }
    $release = @("$work\$name.exe","$work\$name.pck","$work\libwebrtc_native.windows.template_release.x86_64.dll","$work\Godot-Licenses.txt")
    $release += (Get-ChildItem "$game\addons\webrtc_native\LICENSE.*").FullName
    Copy-Item -LiteralPath $release -Destination $output -Force
    Write-Output "$output\$name.exe"
    if ($Zip) {
        $archive = "$root\build\$name-Windows.zip"
        Compress-Archive -LiteralPath $release -DestinationPath $archive -CompressionLevel Fastest -Force
        Write-Output $archive
    }
} finally {
    $env:APPDATA = $oldData
    $env:KO_INK_ART = $oldArt
}
