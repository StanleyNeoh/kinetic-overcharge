param([switch]$MovementOnly, [switch]$WebRTCOnly)
if ($MovementOnly -and $WebRTCOnly) { throw 'Choose either -MovementOnly or -WebRTCOnly.' }
$suites = @('movement','network')
if ($MovementOnly) { $suites = @('movement') }
if ($WebRTCOnly) { $suites = @('webrtc') }
& "$PSScriptRoot\run-tests.ps1" -Suites $suites
