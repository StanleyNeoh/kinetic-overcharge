# Shared by the Windows entry points. Paths are relative to the checkout.
param([switch]$Installing)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..\..')).Path
$game = Join-Path $root 'v2\game'
$logs = Join-Path $root 'build\ink-game\setup\windows'
$tools = Join-Path $root '.tools\windows\godot\4.8'
$editor = Join-Path $tools 'Godot_v4.8-stable_win64.exe'
$console = Join-Path $tools 'Godot_v4.8-stable_win64_console.exe'
if (!$Installing) {
    foreach ($file in $editor, $console) {
        if (!(Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing $file. Run .\v2\scripts\powershell\setup-godot.ps1 first." }
    }
}

function Start-GodotCheck {
    param([string]$Name, [string[]]$Arguments, [switch]$Rendered)
    [void][IO.Directory]::CreateDirectory($logs)
    # Run the editor directly so timeouts terminate the engine, not a console wrapper.
    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo.FileName = $editor
    $proc.StartInfo.WorkingDirectory = $game
    $proc.StartInfo.UseShellExecute = $false
    $proc.StartInfo.CreateNoWindow = $true
    $proc.StartInfo.RedirectStandardOutput = $true
    $proc.StartInfo.RedirectStandardError = $true
    $quoted = foreach ($arg in $Arguments) { '"' + $arg + '"' }
    $proc.StartInfo.Arguments = $quoted -join ' '
    if (!$Rendered) { $proc.StartInfo.Arguments = '--headless ' + $proc.StartInfo.Arguments }
    [void]$proc.Start()
    [pscustomobject]@{
        Process = $proc
        Output = $proc.StandardOutput.ReadToEndAsync()
        Errors = $proc.StandardError.ReadToEndAsync()
        Log = Join-Path $logs "$Name.log"
    }
}

function Wait-GodotCheck {
    param($Check, [string]$Marker, [int]$Seconds = 180)
    $proc = $Check.Process
    if (!$proc.WaitForExit($Seconds * 1000)) {
        $proc.Kill()
        throw "Godot timed out after $Seconds seconds ($($Check.Log))"
    }
    $text = $Check.Output.Result + [Environment]::NewLine + $Check.Errors.Result
    [IO.File]::WriteAllText($Check.Log, $text)
    if ($text -match '(?m)(?:^|\s)((?:SCRIPT )?ERROR:[^\r\n]*)') {
        throw "Godot reported $($Matches[1]) See $($Check.Log)"
    }
    if ($proc.ExitCode -ne 0) {
        throw "Godot failed (exit $($proc.ExitCode)). See $($Check.Log)"
    }
    if ($Marker) {
        if ($text -cnotmatch "(?m)^($Marker)\r?$") { throw "Missing pass marker in $($Check.Log)" }
        Write-Host $Matches[1]
    }
}

function Invoke-GodotCheck {
    param([string]$Name, [string[]]$Arguments, [string]$Marker)
    $check = Start-GodotCheck $Name $Arguments
    try { Wait-GodotCheck $check $Marker }
    finally { $check.Process.Dispose() }
}

function Initialize-GodotProject {
    Invoke-GodotCheck 'version' @('--version') '4\.8\.stable\.official\..+'
    # Godot 4.8 on Windows can crash on exit when an existing project first
    # discovers WebRTC during import. Load it at startup on that upgrade only.
    $extension = 'addons/webrtc_native/webrtc_native.gdextension'
    $list = Join-Path $game '.godot/extension_list.cfg'
    if ((Test-Path "$game/.godot/editor" -PathType Container) -and
        (Test-Path "$game/$extension" -PathType Leaf) -and !(Test-Path $list)) {
        New-Item -ItemType File -Path $list -Value "res://$extension`n" | Out-Null
    }
    Invoke-GodotCheck 'import' @('--import')
    Write-Host 'Project imported.'
}
