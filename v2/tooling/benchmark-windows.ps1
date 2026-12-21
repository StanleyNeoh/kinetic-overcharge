# Profile the Windows release template with the same instrumentation on either revision.
[CmdletBinding()]
param(
    [string]$Source,
    [ValidateRange(1,100)][int]$Runs = 3,
    [ValidateRange(1,10000)][int]$Frames = 180,
    [ValidatePattern('^[a-z-]+$')][string[]]$Maps = @(),
    [switch]$Move,
    [switch]$RealTime,
    [switch]$Capture,
    [switch]$Suite
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$tools = "$root\.tools\windows\godot\4.8"
$editor = "$tools\Godot_v4.8-stable_win64_console.exe"
if (!$Source) { $Source = "$root\v2\game" }
$sourcePath = (Resolve-Path -LiteralPath $Source).Path
$work = "$root\build\ink-perf\$(Get-Date -Format yyyyMMdd-HHmmss-fff)"
$game = "$work\game"
$oldData = $env:APPDATA
$oldArt = $env:KO_INK_ART
if (!(Test-Path -LiteralPath "$sourcePath\project.godot")) { throw 'Source must be a V2 game folder.' }
if ($Suite -and ($Maps -or $Move -or $RealTime -or $PSBoundParameters.ContainsKey('Frames'))) {
    throw 'Suite supplies the maps, movement, frame counts and time settings.'
}

function Invoke-InkExport([string]$Name,[string[]]$Flags) {
    $log = "$work\$Name.log"
    & $editor --headless --audio-driver Dummy --path $game --log-file $log @Flags > $null
    if ($LASTEXITCODE -or (Select-String -LiteralPath $log -Pattern 'ERROR:' -Quiet)) {
        throw "Godot $Name failed. See $log."
    }
}

function Measure-InkRun([string]$Name,[string[]]$Arenas,[int]$Count,[bool]$Moving,[bool]$Live) {
    $log = "$work\$Name.log"
    $flags = '--audio-driver Dummy --resolution 1280x720 --log-file "' + $log + '"'
    if (!$Live) { $flags += ' --fixed-fps 60' }
    $flags += " --quit-after $(1000 + ($Count+70)*[Math]::Max(10,$Arenas.Count)) -- --frames=$Count " + ($Arenas -join ' ')
    if ($Moving) { $flags += ' --move' }
    if ($Capture -and $run -eq 1) {
        New-Item -ItemType Directory -Path "$work\$Name" | Out-Null
        $flags += ' "--capture=' + "$work\$Name" + '"'
    }
    $job = Start-Process -WindowStyle Hidden -FilePath "$work\timing.exe" -ArgumentList $flags -WorkingDirectory $work -PassThru -Wait
    $lines = Get-Content -LiteralPath $log
    $rows = @($lines | Where-Object { $_ -like 'SAMPLE *' } | ForEach-Object { $_.Substring(7) | ConvertFrom-Json })
    $expected = if ($Arenas.Count) { $Arenas.Count } else { 10 }
    if ($job.ExitCode -or ($lines -match 'ERROR:|^FAIL ') -or $rows.Count -ne $expected -or
        $lines -notcontains "PERFORMANCE COMPLETE $expected") {
        throw "Benchmark $Name failed. See $log."
    }
    foreach ($row in $rows) {
        if ($row.intervals_us.Count -ne $Count -or (!$Live -and $row.ticks -ne $Count)) {
            throw "Incomplete sample in $log."
        }
        '{0} {1}  p50 {2:F2} ms  p95 {3:F2} ms  p99 {4:F2} ms  calls {5:F0}' -f $Name,$row.map,($row.p50_us/1000),($row.p95_us/1000),($row.p99_us/1000),$row.calls
    }
}

try {
    Write-Output "Benchmark files in $work"
    if (Test-Path "$tools\data\Godot\export_templates\4.8.stable\windows_release_x86_64.exe") {
        $env:APPDATA = "$tools\data"
    }
    $env:KO_INK_ART = "$root\v2\concepts\round-2"
    New-Item -ItemType Directory -Path $game,"$work\profile" | Out-Null
    robocopy.exe $sourcePath $game /E /XD .godot /XF '~*' /XJ /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw 'Could not stage the game.' }
    # Normal exports exclude tests. Instrument only this disposable copy.
    $utf8 = [Text.UTF8Encoding]::new($false)
    $harness = "$root\v2\game\tests\performance"
    Copy-Item -LiteralPath "$harness.gd" -Destination "$game\benchmark.gd"
    $scene = [IO.File]::ReadAllText("$harness.tscn").Replace('res://tests/performance.gd','res://benchmark.gd')
    [IO.File]::WriteAllText("$game\benchmark.tscn",$scene,$utf8)
    $project = [IO.File]::ReadAllText("$game\project.godot").Replace('res://main.tscn','res://benchmark.tscn')
    [IO.File]::WriteAllText("$game\project.godot",$project,$utf8)
    Invoke-InkExport 'import' @('--import')
    Invoke-InkExport 'export' @('--export-release','Windows Desktop',"$work\timing.exe")
    $env:APPDATA = "$work\profile"
    $env:KO_INK_ART = $null
    for ($run = 1; $run -le $Runs; $run++) {
        if ($Suite) {
            Measure-InkRun "maps-$run" @() 180 $false $false
            Measure-InkRun "move-$run" @('overcharge','vertigo','reactor','avalanche','free-world') 300 $true $false
            Measure-InkRun "live-$run" @('overcharge','vertigo','reactor') 360 $false $true
            Measure-InkRun "crowd-$run" @('free-world') 360 $false $true
        } else {
            Measure-InkRun "sample-$run" $Maps $Frames $Move.IsPresent $RealTime.IsPresent
        }
    }
} finally {
    $env:APPDATA = $oldData
    $env:KO_INK_ART = $oldArt
}
