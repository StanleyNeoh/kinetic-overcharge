# Read paired logs from benchmark-boundaries.ps1. Deliberate changes to
# geometry counts are allowed, unlike the identical-content suite.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Directory,
    [ValidateSet('fixed','live','cpu')][string]$Mode = 'fixed'
)
$ErrorActionPreference = 'Stop'
$viewport = if ($Mode -eq 'cpu') { '(64, 64)' } else { '(1280, 720)' }

function Read-InkSample([string]$File) {
    $lines = Get-Content -LiteralPath $File
    $ready = @($lines -like 'READY *')
    if ($ready.Count -ne 1 -or $ready[0] -notlike "*$viewport scale=0.85* preset=1") {
        throw "Unexpected viewport or preset in $File"
    }
    $rows = @($lines | Where-Object { $_ -like 'SAMPLE *' } | ForEach-Object { $_.Substring(7) | ConvertFrom-Json })
    if (!$rows.Count -or ($lines -match 'ERROR:|^FAIL ') -or $lines -notcontains "PERFORMANCE COMPLETE $($rows.Count)") {
        throw "Incomplete run in $File"
    }
    $rows
}

function Get-InkTimes([array]$Rows) {
    $times = [long[]]($Rows | ForEach-Object { $_.intervals_us })
    [array]::Sort($times)
    $n = $times.Length
    $over = 0
    foreach ($value in $times) { if (60*$value -gt 1000000) { $over++ } }
    [pscustomobject]@{
        Frames = $n
        P50 = $times[[Math]::Ceiling(.50*$n)-1]/1000
        P95 = $times[[Math]::Ceiling(.95*$n)-1]/1000
        P99 = $times[[Math]::Ceiling(.99*$n)-1]/1000
        Over = $over
        Calls = ($Rows | Measure-Object calls -Average).Average
        Primitives = ($Rows | Measure-Object primitives -Average).Average
        VideoMB = ($Rows | Measure-Object vram -Average).Average/1e6
        EntryMs = ($Rows | Measure-Object enter_us -Average).Average/1000
        TransitionMs = (($Rows | Measure-Object home_us -Sum).Sum+($Rows | Measure-Object first_us -Sum).Sum)/1000
    }
}

# One-sided paired t bound on the log ratio, using independent process
# pairs as replicates. A single interval is not an independent trial.
function Get-InkUpperBound([double[]]$Ratios) {
    $critical = @{ 3=2.920; 4=2.353; 5=2.132; 6=2.015; 8=1.895; 10=1.833; 12=1.796 }
    $n = $Ratios.Count
    if (!$critical.ContainsKey($n)) { return $null }
    $logs = @($Ratios | ForEach-Object { [Math]::Log($_) })
    $mean = ($logs | Measure-Object -Average).Average
    $ss = 0.
    foreach ($x in $logs) { $ss += ($x-$mean)*($x-$mean) }
    $upper = $mean + $critical[$n]*[Math]::Sqrt($ss/($n*($n-1)))
    [Math]::Round(100*([Math]::Exp($upper)-1),2)
}

$count = @(Get-ChildItem -LiteralPath $Directory -Filter 'baseline-*.txt').Count
if (!$count -or $count -ne @(Get-ChildItem -LiteralPath $Directory -Filter 'candidate-*.txt').Count) {
    throw 'Expected complete process pairs.'
}
$pairs = for ($i=1; $i -le $count; $i++) {
    $a = @(Read-InkSample "$Directory/baseline-$i.txt")
    $b = @(Read-InkSample "$Directory/candidate-$i.txt")
    if ($i -eq 1) { $maps = @($a.map); $frames = $a[0].intervals_us.Count }
    if ($a.Count -ne $maps.Count -or $b.Count -ne $maps.Count) { throw "Missing maps in pair $i" }
    for ($j=0; $j -lt $maps.Count; $j++) {
        foreach ($row in $a[$j],$b[$j]) {
            if ($row.map -ne $maps[$j] -or $row.intervals_us.Count -ne $frames -or
                $row.solids -lt $row.parts -or ($Mode -ne 'live' -and $row.ticks -ne $frames) -or
                ($Mode -ne 'cpu' -and $row.calls -le 0)) {
                throw "Invalid workload in pair $i, row $j"
            }
        }
        if ($a[$j].bots -ne $b[$j].bots) { throw "Population mismatch in pair $i, row $j" }
        if ($Mode -ne 'live') {
            $p = [double[]]($a[$j].position.Trim('()').Split(','))
            $q = [double[]]($b[$j].position.Trim('()').Split(','))
            $squared = 0.
            for ($axis=0; $axis -lt 3; $axis++) { $squared += [Math]::Pow($p[$axis]-$q[$axis],2) }
            if ([Math]::Sqrt($squared) -gt .05) { throw "Different paths in pair $i, row $j" }
        }
    }
    [pscustomobject]@{ Before=$a; After=$b }
}
foreach ($name in @('districts')+$maps) {
    $before = @()
    $after = @()
    $ratios = @{P50=@(); P95=@(); TransitionMs=@()}
    foreach ($pair in $pairs) {
        $pick = { if ($name -eq 'districts') { $_.map -ne 'free-world' } else { $_.map -eq $name } }
        $old = @($pair.Before | Where-Object $pick)
        $new = @($pair.After | Where-Object $pick)
        if (!$old.Count) { continue }
        $before += $old
        $after += $new
        $x = Get-InkTimes $old
        $y = Get-InkTimes $new
        foreach ($field in @($ratios.Keys)) { $ratios[$field] += $y.$field/$x.$field }
    }
    if (!$before.Count) { continue }
    $x = Get-InkTimes $before
    $y = Get-InkTimes $after
    $result = [ordered]@{Map=$name; Pairs=$count; Frames=$x.Frames}
    foreach ($field in 'P50','P95','P99','Over','Calls','Primitives','VideoMB','EntryMs','TransitionMs') {
        $scale = if ($field -eq 'TransitionMs') { $count } else { 1 }
        $result["Old$field"] = [Math]::Round($x.$field/$scale,3)
        $result["New$field"] = [Math]::Round($y.$field/$scale,3)
        if ($ratios.ContainsKey($field)) {
            $result["${field}Change"] = [Math]::Round(100*($y.$field/$x.$field-1),2)
            $result["${field}Upper95"] = Get-InkUpperBound $ratios[$field]
            $result["${field}Below5"] = @($ratios[$field] | Where-Object { $_ -lt 1.05 }).Count
        }
    }
    [pscustomobject]$result
}
