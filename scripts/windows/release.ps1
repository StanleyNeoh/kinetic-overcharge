param(
    [ValidateSet('Windows','Linux','Both','macOS','All')]
    [string]$Platform = 'Windows',
    [switch]$StockWindows
)

$ErrorActionPreference = 'Stop'
& "$PSScriptRoot\build.ps1" -Platform $Platform -Release -StockWindows:$StockWindows
