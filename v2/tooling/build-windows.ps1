# Preserve the original loose Windows build and optional unversioned ZIP.
[CmdletBinding()]
param([switch]$Zip)

$ErrorActionPreference = 'Stop'
& "$PSScriptRoot\..\scripts\powershell\build.ps1" -Platform Windows -Zip:$Zip
$output = "$PSScriptRoot\..\..\build\ink"
Get-ChildItem -LiteralPath "$output\windows" -File | Copy-Item -Destination $output -Force
