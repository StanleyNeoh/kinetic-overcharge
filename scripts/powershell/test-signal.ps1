param([ValidateRange(1,65535)][int]$Port = 39080)
$previousPort = $env:KO_SIGNAL_TEST_PORT
try {
    $env:KO_SIGNAL_TEST_PORT = $Port
    & "$PSScriptRoot\run-tests.ps1" -Suites 'signal'
} finally {
    $env:KO_SIGNAL_TEST_PORT = $previousPort
}
