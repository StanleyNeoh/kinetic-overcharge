param(
    [ValidateSet('Windows','Linux','Both')]
    [string]$Platform = 'Windows'
)

$ErrorActionPreference = 'Stop'
& "$PSScriptRoot\build.ps1" -Platform $Platform -Release
