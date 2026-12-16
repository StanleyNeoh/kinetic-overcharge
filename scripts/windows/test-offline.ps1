# Run both offline suites in fresh profiles without modifying local saves.
. "$PSScriptRoot\common.ps1"

$originalAppData = $env:APPDATA
$profileRoot = Join-Path $root ("build\offline-checks\" + [guid]::NewGuid().ToString("N"))
try {
    $env:APPDATA = $profileRoot
    [void][IO.Directory]::CreateDirectory($env:APPDATA)
    Initialize-GodotProject
    $env:APPDATA = Join-Path $profileRoot "practice"
    [void][IO.Directory]::CreateDirectory($env:APPDATA)
    Invoke-GodotCheck 'practice' @('--script','res://tests/practice.gd') 'OFFLINE COMPLETE [1-9][0-9]* checks, 0 failures'
    $env:APPDATA = Join-Path $profileRoot "trials"
    [void][IO.Directory]::CreateDirectory($env:APPDATA)
    Invoke-GodotCheck 'trials' @('--script','res://tests/trials.gd') 'TRIALS failures=0'
} finally {
    $env:APPDATA = $originalAppData
}
