param([switch]$MovementOnly, [switch]$WebRTCOnly)

. "$PSScriptRoot\common.ps1"
Initialize-GodotProject
function Invoke-LoopbackCheck {
    param([switch]$Dedicated, [switch]$WebRTC)
    $room = '--room=' + [guid]::NewGuid().ToString('N')
    $name = if ($Dedicated) { 'dedicated' } else { 'host' }
    $pattern = '^Hosting on UDP 39125'
    if ($WebRTC) {
        $name = 'rtc-host'
        $room = '--room=' + $room.Substring(7,12).ToUpperInvariant()
        $pattern = '^WebRTC room ready'
    }
    $ready = Join-Path $logs "$name-ready.log"
    [IO.File]::WriteAllText($ready, '')
    $network = @('--script','res://tests/network.gd','--',$room)
    if ($WebRTC) { $network += '--rtc' }
    $hostArgs = if ($Dedicated) { '--server' } else { '--host','--no-impact','--tuning=quick' }
    $checks = @()
    $marker = 'NETWORK frames=[1-9][0-9]* motion=true catches=1'
    try {
        $checks += Start-GodotCheck $name (@('--log-file',$ready) + $network + $hostArgs)
        $server = $checks[0].Process
        $timer = [Diagnostics.Stopwatch]::StartNew()
        while (!(Select-String -LiteralPath $ready -Pattern $pattern -Quiet)) {
            if ($server.HasExited -or $timer.Elapsed.TotalSeconds -gt 8) {
                throw "Host failed to start. Check $ready"
            }
            Start-Sleep -Milliseconds 50
        }
        $join = $network + '--join=127.0.0.1'
        if ($Dedicated) {
            foreach ($n in 1,2) {
                $checks += Start-GodotCheck "pilot$n" ($join + '--dedicated-test' + '--no-impact')
            }
            Wait-GodotCheck $checks[0] 'SERVER catches=1' 25
        } else {
            $guest = if ($WebRTC) { 'rtc-guest' } else { 'guest' }
            $checks += Start-GodotCheck $guest ($join + '--expect-quick')
            Wait-GodotCheck $checks[0] $marker 25
        }
        foreach ($client in $checks[1..($checks.Count-1)]) { Wait-GodotCheck $client $marker 25 }
    } finally {
        foreach ($check in $checks) {
            if (!$check.Process.HasExited) { $check.Process.Kill() }
            $check.Process.Dispose()
        }
    }
}

if ($WebRTCOnly) {
    $previousIce = $env:KO_ICE_SERVERS
    $previousProfile = $env:APPDATA
    try {
        $env:APPDATA = Join-Path $root ("build\room-checks\" + [guid]::NewGuid().ToString("N"))
        [void][IO.Directory]::CreateDirectory($env:APPDATA)
        $env:KO_ICE_SERVERS = $null
        Invoke-LoopbackCheck -WebRTC
        Invoke-GodotCheck 'public-room' @('--script','res://tests/public_room.gd') 'PASS public RTC room'
        Invoke-GodotCheck 'room-recovery' @('--script','res://tests/room_recovery.gd') 'ROOM RECOVERY OK'
        Invoke-GodotCheck 'room-session' @('--script','res://tests/room_session.gd','--','--interrupt-signaling') 'RTC SESSION PASS live=false elapsed_ms=[1-9][0-9]*'
        Invoke-GodotCheck 'room-chat' @('--script','res://tests/communications.gd','--','--webrtc-test') 'COMMUNICATIONS OK'
    } finally {
        $env:KO_ICE_SERVERS = $previousIce
        $env:APPDATA = $previousProfile
    }
    return
}

Invoke-GodotCheck 'movement' @('--script','res://tests/run.gd') 'COMPLETE [1-9][0-9]* checks, 0 failures'
foreach ($test in 'course','boost','hop','loss') {
    Invoke-GodotCheck $test @('--script',"res://tests/$test.gd") "$($test.ToUpperInvariant()) failures=0"
}
$previousBuild = $env:KO_BUILD
try {
    $env:KO_BUILD = 'unknown'
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $revision = git -C $root describe --always --dirty
        if ($LASTEXITCODE -eq 0) { $env:KO_BUILD = $revision }
    }
    foreach ($preset in 'baseline','quick') {
        Invoke-GodotCheck "route-$preset" @('--script','res://tests/route.gd','--',"--tuning=$preset") "ROUTE $preset .*pass=true"
    }
} finally { $env:KO_BUILD = $previousBuild }
Invoke-GodotCheck 'arena' @('--script','res://tests/arena_routes.gd') 'ARENA pass=true'
if ($MovementOnly) { return }

Invoke-LoopbackCheck
Invoke-LoopbackCheck -Dedicated
foreach ($mode in 'direct','dedicated') {
    Invoke-GodotCheck "recovery-$mode" @('--script','res://tests/recovery.gd','--',"--$mode-test") 'RECOVERY passed'
    if (Select-String -LiteralPath "$logs\recovery-$mode.log" -SimpleMatch 'test-code' -Quiet) {
        throw 'Recovery log contains the test room code.'
    }
}
