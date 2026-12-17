$ErrorActionPreference = 'Stop'
& "$PSScriptRoot\setup-godot.ps1"
& "$PSScriptRoot\run-tests.ps1" -Suites negative,scene,movement,network,offline,controls,gamepad,signal,webrtc,team-network
& "$PSScriptRoot\release.ps1" both
if ($LASTEXITCODE) { throw 'Release failed.' }
& "$PSScriptRoot\check-packages.ps1"
& "$PSScriptRoot\run-tests.ps1" -Suites server,packets
Write-Host 'Desktop pair verified on Windows. Check native gameplay separately.'
