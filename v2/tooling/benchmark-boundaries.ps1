# Alternate two instrumented release directories from benchmark-windows.ps1.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Baseline,
    [Parameter(Mandatory)][string]$Candidate,
    [Parameter(Mandatory)][string]$OutputDirectory,
    [ValidateRange(1,50)][int]$Pairs = 6,
    [switch]$Resume,
    [ValidateRange(60,5000)][int]$Frames = 180,
    [ValidateRange(0,120)][int]$RestSeconds = 0,
    [ValidateSet('fixed','live','cpu')][string]$Mode = 'fixed',
    [ValidatePattern('^[a-z-]+$')][string[]]$Maps = @(
        'overcharge','vertigo','freefall','velocity','rift','reactor',
        'undertow','avalanche','orbit','neon-district','free-world')
)
$ErrorActionPreference = 'Stop'
$folders = @{
    baseline = (Resolve-Path -LiteralPath $Baseline).Path
    candidate = (Resolve-Path -LiteralPath $Candidate).Path
}
if ($folders.baseline -eq $folders.candidate) { throw 'Supply two separate benchmark builds.' }
$first = 1
if ($Resume) {
    $out = (Resolve-Path -LiteralPath $OutputDirectory).Path
    $completed = @(& "$PSScriptRoot\compare-boundaries.ps1" -Directory $out -Mode $Mode)
    $first += $completed[0].Pairs
    $previousMaps = @($completed | Where-Object Map -ne 'districts')
    if ($first -gt $Pairs -or ($previousMaps.Map -join ',') -ne ($Maps -join ',') -or
        $previousMaps[0].Frames -ne $Frames*($first-1)) { throw 'Check pair target, maps and frame count before resuming.' }
} else {
    $out = (New-Item -ItemType Directory -Path $OutputDirectory).FullName
}
$previous = $env:APPDATA
try {
    for ($i=$first; $i -le $Pairs; $i++) {
        $order = if ($i % 2) { 'baseline','candidate' } else { 'candidate','baseline' }
        foreach ($side in $order) {
            $work = $folders[$side]
            $env:APPDATA = "$work\profile"
            $log = "$out\$side-$i.txt"
            $flags = '--audio-driver Dummy --resolution 1280x720 --log-file "' + $log + '"'
            if ($Mode -ne 'live') { $flags += ' --fixed-fps 60' }
            if ($Mode -eq 'cpu') { $flags += ' --headless' }
            $flags += " --quit-after $(1000+($Frames+70)*$Maps.Count) -- --move --frames=$Frames " + ($Maps -join ' ')
            if ($RestSeconds) { Start-Sleep -Seconds $RestSeconds }
            $job = Start-Process -WindowStyle Hidden -FilePath "$work\timing.exe" -ArgumentList $flags -WorkingDirectory $work -PassThru -Wait
            $lines = Get-Content -LiteralPath $log
            $rows = @($lines | Where-Object { $_ -like 'SAMPLE *' } | ForEach-Object { $_.Substring(7) | ConvertFrom-Json })
            if ($job.ExitCode -or ($lines -match 'ERROR:|^FAIL ') -or $rows.Count -ne $Maps.Count -or
                $lines -notcontains "PERFORMANCE COMPLETE $($Maps.Count)") { throw "Failed run in $log" }
            for ($j=0; $j -lt $rows.Count; $j++) {
                $row = $rows[$j]
                if ($row.map -ne $Maps[$j] -or $row.intervals_us.Count -ne $Frames -or
                    ($Mode -ne 'live' -and $row.ticks -ne $Frames) -or
                    ($Mode -ne 'cpu' -and $row.calls -le 0)) { throw "Invalid sample $j in $log" }
            }
            $ms = ($rows | Measure-Object -Property p95_us -Average).Average/1000
            '{0} {1} {2} mean of map p95s {3:F3} ms' -f $Mode,$i,$side,$ms
        }
    }
} finally {
    $env:APPDATA = $previous
}
