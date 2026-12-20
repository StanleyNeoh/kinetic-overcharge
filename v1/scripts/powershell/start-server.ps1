param([string]$Room = $env:KO_ROOM)
$ErrorActionPreference = 'Stop'
if (!$Room -or $Room.Length -gt 32 -or $Room.Contains('"')) { throw 'Supply a room code of 1-32 characters as an argument or KO_ROOM.' }
$folder = Join-Path $PSScriptRoot '..\..\..\build\windows'
$exe = Join-Path $folder 'KineticOvercharge.exe'
foreach ($file in $exe, "$folder\KineticOvercharge.pck") {
    if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw 'Run v1\scripts\powershell\build.ps1 first.' }
}
Write-Host 'Starting a two-player dedicated server. Press Ctrl+C to stop.'
$server = Start-Process -FilePath $exe -NoNewWindow -PassThru -ArgumentList @('--headless','--','--server',('"--room=' + $Room + '"'))
try {
    while (!$server.WaitForExit(250)) {}
    if ($server.ExitCode) { throw "Server stopped with exit code $($server.ExitCode)" }
} finally {
    if (!$server.HasExited) { $server.Kill() }
    $server.Dispose()
}
