# Compare complete benchmark-windows.ps1 suites. Each interval gets one vote.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Before,
    [Parameter(Mandatory)][string]$After,
    [switch]$Interleaved
)

$ErrorActionPreference = 'Stop'
$cases = [ordered]@{
    maps = @(10,180)
    move = @(5,300)
    crowd = @(1,360)
}
if (!$Interleaved) { $cases.live = @(3,360) }

function Read-V2Samples([string]$Folder,[string]$Case) {
    $count,$frames = $cases[$Case]
    $prefix = if ($Interleaved) { "pair-$Case" } else { $Case }
    $files = @(Get-ChildItem -LiteralPath $Folder -Filter "$prefix-*.log" -File | Sort-Object Name)
    if (!$files.Count) { throw "No $prefix samples in $Folder" }
    foreach ($file in $files) {
        $lines = Get-Content -LiteralPath $file.FullName
        $ready = @($lines -match '^READY [0-9]+ us ')
        $rows = @($lines | Where-Object { $_ -like 'SAMPLE *' } | ForEach-Object { $_.Substring(7) | ConvertFrom-Json })
        if (($lines -match 'ERROR:|^FAIL ') -or $rows.Count -ne $count -or $ready.Count -ne 1 -or
            $lines -notcontains "PERFORMANCE COMPLETE $count") { throw "Incomplete run in $file" }
        $header = $lines[0..1] + ($ready[0] -replace '^READY [0-9]+ us ','')
        foreach ($row in $rows) {
            if ($row.intervals_us.Count -ne $frames -or ($frames -ne 360 -and $row.ticks -ne $frames)) {
                throw "Incomplete intervals in $file"
            }
            Add-Member -InputObject $row -NotePropertyName environment -NotePropertyValue ($header -join ' ')
            $row
        }
    }
}

function Measure-V2Samples($Rows, [string]$Field, [string]$Scenario, [string]$Build) {
    $values = @($Rows | ForEach-Object { $_.$Field } | Sort-Object)
    $n = $values.Count
    if (!$n) { throw "Missing $Scenario $Field" }
    $frames = $Field -eq 'intervals_us'
    [pscustomobject]@{
        Scenario = $Scenario
        Build = $Build
        N = $n
        MinMs = $values[0]/1000
        MeanMs = [math]::Round(($values | Measure-Object -Average).Average/1000,3)
        P50Ms = $values[[math]::Ceiling($n*.50)-1]/1000
        P95Ms = $values[[math]::Ceiling($n*.95)-1]/1000
        P99Ms = $values[[math]::Ceiling($n*.99)-1]/1000
        MaxMs = $values[-1]/1000
        OverBudget = $(if ($frames) { @($values | Where-Object { 60*$_ -gt 1000000 }).Count })
        Calls = $(if ($frames) { [math]::Round(($Rows | Measure-Object calls -Average).Average,2) })
    }
}

foreach ($case in $cases.Keys) {
    $a = @(Read-V2Samples $Before $case)
    $b = @(Read-V2Samples $After $case)
    if ($a.Count -ne $b.Count) { throw "Different number of $case runs" }
    for ($i=0; $i -lt $a.Count; $i++) {
        foreach ($field in 'environment','map','parts','solids','boxes','bots','position') {
            if ($a[$i].$field -cne $b[$i].$field) { throw "$case row $i differs in $field" }
        }
    }
    foreach ($build in 'before','after') {
        $rows = if ($build -eq 'before') { $a } else { $b }
        if ($case -eq 'maps') {
            # Overcharge is built during READY. Its first Explore reuses the scene.
            $changes = $rows | Where-Object map -ne overcharge
            Measure-V2Samples $changes enter_us entry $build
            Measure-V2Samples $changes first_us first $build
        }
        if ($case -eq 'move') {
            Measure-V2Samples ($rows | Where-Object map -eq free-world) intervals_us move-crowd $build
            $rows = $rows | Where-Object map -ne free-world
        }
        Measure-V2Samples $rows intervals_us $case $build
    }
}
