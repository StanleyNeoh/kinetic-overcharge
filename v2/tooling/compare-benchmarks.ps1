# Compare complete suites saved by benchmark-windows.ps1 or the study's raw directories.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Baseline,
    [Parameter(Mandatory)][string]$Candidate
)
$ErrorActionPreference = 'Stop'

function Read-InkSeries([string]$Directory,[string]$Scenario) {
    $files = @(Get-ChildItem -LiteralPath $Directory -File | Where-Object { $_.Name -match "^$Scenario-\d+\.(txt|log)$" } | Sort-Object Name)
    if (!$files.Count) { throw "Missing $Scenario runs in $Directory." }
    foreach ($file in $files) {
        $lines = Get-Content -LiteralPath $file.FullName
        $rows = @($lines | Where-Object { $_ -like 'SAMPLE *' } | ForEach-Object { $_.Substring(7) | ConvertFrom-Json })
        if (!$rows.Count -or $lines -notcontains "PERFORMANCE COMPLETE $($rows.Count)" -or ($lines -match 'ERROR:|^FAIL ')) {
            throw "Invalid run $file."
        }
        foreach ($row in $rows) {
            if ($Scenario -in 'maps','move' -and $row.ticks -ne $row.intervals_us.Count) { throw "Tick mismatch in $file." }
            $row
        }
    }
}

function Get-InkMetric([array]$Rows) {
    $times = [long[]]($Rows | ForEach-Object { $_.intervals_us })
    [array]::Sort($times)
    $n = $times.Length
    $over = 0
    foreach ($dt in $times) { if (60*$dt -gt 1000000) { $over++ } }
    [pscustomobject]@{
        Frames = $n
        Median = $times[[Math]::Ceiling(.5*$n)-1]/1000
        P95 = $times[[Math]::Ceiling(.95*$n)-1]/1000
        P99 = $times[[Math]::Ceiling(.99*$n)-1]/1000
        Mean = ($times | Measure-Object -Average).Average/1000
        Over = $over
        Calls = ($Rows | Measure-Object -Property calls -Average).Average
        Primitives = ($Rows | Measure-Object -Property primitives -Average).Average
    }
}

function Compare-InkSeries([string]$Name,[array]$Before,[array]$After) {
    $a = Get-InkMetric $Before
    $b = Get-InkMetric $After
    if ($a.Frames -ne $b.Frames) { throw "Different sample sizes for $Name." }
    [pscustomobject]@{
        Scenario = $Name
        Frames = $a.Frames
        OldMedianMs = $a.Median
        NewMedianMs = $b.Median
        OldP95Ms = $a.P95
        NewP95Ms = $b.P95
        OldP99Ms = $a.P99
        NewP99Ms = $b.P99
        OldMeanMs = [math]::Round($a.Mean,3)
        NewMeanMs = [math]::Round($b.Mean,3)
        OldOver60Hz = $a.Over
        NewOver60Hz = $b.Over
        OldCalls = [math]::Round($a.Calls,1)
        NewCalls = [math]::Round($b.Calls,1)
        OldPrimitives = [math]::Round($a.Primitives)
        NewPrimitives = [math]::Round($b.Primitives)
    }
}

foreach ($case in 'maps','move','live','crowd') {
    $before = @(Read-InkSeries $Baseline $case)
    $after = @(Read-InkSeries $Candidate $case)
    if ($before.Count -ne $after.Count) { throw "Different row counts for $case." }
    for ($i = 0; $i -lt $before.Count; $i++) {
        $a = $before[$i]
        $b = $after[$i]
        if ($a.map -ne $b.map -or $a.parts -ne $b.parts -or $a.solids -ne $b.solids -or $a.boxes -ne $b.boxes -or
            $a.intervals_us.Count -ne $b.intervals_us.Count -or $a.bots -ne $b.bots -or
            ($case -eq 'move' -and $a.position -ne $b.position)) {
            throw "Workload mismatch in $case at row $i."
        }
    }
    Compare-InkSeries $case $before $after
    if ($case -in 'maps','move') {
        foreach ($map in ($before.map | Select-Object -Unique)) {
            Compare-InkSeries "$case/$map" ($before | Where-Object map -eq $map) ($after | Where-Object map -eq $map)
        }
    }
}
