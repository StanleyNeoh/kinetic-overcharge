# Start a dedicated server and exercise the public WebSocket protocol on loopback.
param([int]$Port = 39080)
. "$PSScriptRoot\..\windows\common.ps1"
[void][IO.Directory]::CreateDirectory($logs)
$log = Join-Path $logs 'signal.log'
$clients = [Collections.ArrayList]::new()

function Send-Frame($socket, $message) {
    $bytes = [Text.Encoding]::UTF8.GetBytes($message)
    $socket.SendAsync([ArraySegment[byte]]::new($bytes), 'Text', $true, $deadline.Token).GetAwaiter().GetResult() | Out-Null
}

function Open-Client($request) {
    $socket = [Net.WebSockets.ClientWebSocket]::new()
    [void]$clients.Add($socket)
    $socket.Options.Proxy = $null
    $socket.ConnectAsync("ws://127.0.0.1:$Port/", $deadline.Token).GetAwaiter().GetResult() | Out-Null
    Send-Frame $socket $request
    return $socket
}

function Expect-Frame($socket, $type) {
    $bytes = [byte[]]::new(4096)
    $result = $socket.ReceiveAsync([ArraySegment[byte]]::new($bytes), $deadline.Token).GetAwaiter().GetResult()
    $frame = [Text.Encoding]::UTF8.GetString($bytes, 0, $result.Count) | ConvertFrom-Json
    if (!$result.EndOfMessage -or $frame.type -cne $type) { throw "Expected $type" }
    return $frame
}

$deadline = [Threading.CancellationTokenSource]::new(15000)
$server = Start-Process -WindowStyle Hidden -PassThru -FilePath $editor -WorkingDirectory $root -ArgumentList @(
    '--headless', '--log-file', 'build/logs/windows/signal.log', '--script', 'scripts/rtc/signal.gd', '--', "--port=$Port"
)
try {
    do {
        Start-Sleep -Milliseconds 100
        if ($server.HasExited -or $deadline.IsCancellationRequested) { throw "Server startup failed. Check $log" }
    } until ((Test-Path $log) -and (Select-String -Quiet -Path $log -Pattern '^RTC_SIGNAL_READY'))
    $owner = Open-Client '{"type":"host","code":"ABC123"}'
    Expect-Frame $owner ready | Out-Null
    $guest = Open-Client '{"type":"join","code":"ABC123"}'
    Expect-Frame $guest paired | Out-Null
    Expect-Frame $owner paired | Out-Null
    Send-Frame $owner '{"type":"offer","sdp":"private-offer"}'
    if ((Expect-Frame $guest offer).sdp -cne 'private-offer') { throw 'Offer lost' }
    Send-Frame $guest '{"type":"answer","sdp":"private-answer"}'
    if ((Expect-Frame $owner answer).sdp -cne 'private-answer') { throw 'Answer lost' }
    Send-Frame $guest '{"type":"ice","media":"0","index":0,"candidate":"private-ice"}'
    if ((Expect-Frame $owner ice).candidate -cne 'private-ice') { throw 'Candidate lost' }
    foreach ($request in @(
        '{"type":"join","code":"ABSENT"}',
        '{"type":"host","code":"ABC123"}',
        '{"type":"join","code":"ABC123"}',
        '{"type":"host","code":"ABC12"}',
        '{"type":"host","code":"abc123"}',
        '{"type":"host","code":"ABC1234567890"}',
        '{"type":"host","code":123456}',
        'broken'
    )) {
        $invalid = Open-Client $request
        if (!(Expect-Frame $invalid error).message) { throw 'Missing error' }
    }
    Send-Frame $guest '{"type":"offer","sdp":"wrong-direction"}'
    Expect-Frame $guest error | Out-Null
    Expect-Frame $owner left | Out-Null
    $guest = Open-Client '{"type":"join","code":"ABC123"}'
    Expect-Frame $guest paired | Out-Null
    Expect-Frame $owner paired | Out-Null
    Send-Frame $guest '{"type":"ice","media":"0","index":1.5,"candidate":"invalid"}'
    Expect-Frame $guest error | Out-Null
    Expect-Frame $owner left | Out-Null
    $guest = Open-Client '{"type":"join","code":"ABC123"}'
    Expect-Frame $guest paired | Out-Null
    Expect-Frame $owner paired | Out-Null
    $guest.Dispose()
    Expect-Frame $owner left | Out-Null
    $guest = Open-Client '{"type":"join","code":"ABC123"}'
    Expect-Frame $guest paired | Out-Null
    Expect-Frame $owner paired | Out-Null
    $owner.Dispose()
    Expect-Frame $guest left | Out-Null
    $replacement = Open-Client '{"type":"host","code":"ABC123"}'
    Expect-Frame $replacement ready | Out-Null
    $second = Open-Client '{"type":"host","code":"SECOND","capacity":8}'
    Expect-Frame $second ready | Out-Null
    $ids = @{}
    for ($i = 0; $i -lt 8; $i++) {
        $member = Open-Client '{"type":"join","code":"SECOND"}'
        $id = (Expect-Frame $member paired).id
        if (!$id -or $ids.ContainsKey($id) -or (Expect-Frame $second paired).id -ne $id) { throw 'Invalid assignment' }
        $ids[$id] = $member
    }
    $extra = Open-Client '{"type":"join","code":"SECOND"}'
    Expect-Frame $extra error | Out-Null
    foreach ($id in $ids.Keys) {
        Send-Frame $second ('{"type":"offer","sdp":"private-' + $id + '","id":' + $id + '}')
        if ((Expect-Frame $ids[$id] offer).sdp -ne "private-$id") { throw 'Crossed offers' }
        Send-Frame $ids[$id] '{"type":"answer","id":1,"sdp":"private-answer"}'
        if ((Expect-Frame $second answer).id -ne $id) { throw 'Spoofed answer' }
    }
}
finally {
    foreach ($socket in $clients) { $socket.Dispose() }
    if (!$server.HasExited) { $server.Kill(); $server.WaitForExit() }
    $deadline.Dispose()
}
if (Select-String -Quiet -Path $log -Pattern 'ERROR:|ABC123|private-') { throw "Server error or sensitive log data" }
Write-Host 'RTC_SIGNAL_TEST_PASS'
