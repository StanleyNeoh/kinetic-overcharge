# Eight independent multiplayer roots on localhost, with the bundled desktop editor.
. "$PSScriptRoot\common.ps1"
Initialize-GodotProject
foreach ($transport in 'enet','webrtc') {
    foreach ($mode in 'host','dedicated') {
        $name = "team-$transport-$mode"
        $options = @('--script','res://tests/team_network.gd','--')
        if ($transport -eq 'webrtc') { $options += '--webrtc-test' }
        if ($mode -eq 'dedicated') { $options += '--dedicated-test','--rounds' }
        $check = Start-GodotCheck $name $options
        try {
            $dedicated = ($mode -eq 'dedicated').ToString().ToLowerInvariant()
            $rtc = ($transport -eq 'webrtc').ToString().ToLowerInvariant()
            Wait-GodotCheck $check "TEAM_NETWORK eight pilots passed dedicated=$dedicated webrtc=$rtc" 45
            if (!(Select-String -Path $check.Log -Pattern '^TEAM_PLAY moving=8 loadouts=6$' -Quiet) -or
                !(Select-String -Path $check.Log -Pattern '^TEAM pilots=8 host_us_per_tick=[1-9][0-9]* snapshot_bytes_per_60_ticks=[1-9][0-9]*$' -Quiet) -or
                (Select-String -Path $check.Log -Pattern 'MTU|packet.*too (big|large)|fragmentation' -Quiet)) {
                throw "Missing team evidence or packet too large. See $($check.Log)"
            }
            Select-String -Path $check.Log -Pattern '^TEAM pilots=8 ' | Select-Object -Last 1 -ExpandProperty Line
        } finally {
            if (!$check.Process.HasExited) { $check.Process.Kill() }
            $check.Process.Dispose()
        }
    }
}
