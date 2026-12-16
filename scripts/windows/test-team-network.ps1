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
            Wait-GodotCheck $check 'TEAM_NETWORK eight pilots passed .*' 45
            Select-String -Path $check.Log -Pattern '^TEAM pilots=8 ' | Select-Object -Last 1 -ExpandProperty Line
        } finally {
            if (!$check.Process.HasExited) { $check.Process.Kill() }
            $check.Process.Dispose()
        }
    }
}
