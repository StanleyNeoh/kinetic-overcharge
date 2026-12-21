[CmdletBinding()]
param(
    [ValidateSet('Windows','Linux','Both','macOS','All')]
    [string]$Platform = 'Windows'
)

$ErrorActionPreference = 'Stop'
& "$PSScriptRoot\build.ps1" -Platform $Platform -Release
