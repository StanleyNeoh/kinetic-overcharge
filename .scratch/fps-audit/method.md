# Evidence and reproduction

[Report](spec.md) · [Raw measurements](measurements.txt) · [Bot CSV](matchups.csv)

Windows x64, Godot 4.8 Standard 6b1d9928d, project 1.2.2. New renders used OpenGL Compatibility on an RTX 2060, 1280×720, dummy audio. Earlier 960×540 and 1280×720 [interface captures](../design-feel/spec.md) are labeled as prior evidence. All local scripts here are diagnostic probes. They exercise game code and impose controlled states. They do not modify game source.

## What ran

- [Combat suite](../../game/tests/team_rules.gd) passed 415 checks. Modifier, utility, flight FX, hangar, communications and trial scripts produced completion markers. Feedback needs configuration and restore on the same isolated profile. My first restore-only invocation failed the precondition. Both phases passed on rerun.
- Windows team-network, WebRTC and network suites passed. This included eight pilots for both ENet and WebRTC with listen and dedicated hosts, local signaling interruption, room recovery, voice routing and direct and dedicated reconnect tests. The network suite does not simulate actual separate home networks.
- [Balance](probes/balance.gd) uses fixed positions and direct combat ticks, with no movement simulation in a tick. Spawn shots aim precisely 0.75 m above the opposing spawn center using the normal fire action. Cannon samples aim at body center at altitude 150 m. Stall is tracked for 600 ticks then aim rotates. Resource tests force a death after spending abilities, run the 300-tick break and sample the first live state. The mirrored flag case puts both players at the same base inside the scoring volume. It isolates rule order. The smoke test reads the ally's blind timer.
- [Matchups](probes/matchups.gd) runs the actual roster stepping routine with two practice bot controllers. It pins Volt to ID 1 and Ember to the first bot ID. One ordered pairing on each map per Normal cell, plus Easy and Hard on Overcharge. The first pass reported a sandbox certificate-store error. A clean second pass produced identical 108 CSV rows. The 16 lane checks sample fixed eye-height rays with slots 1–4 on Volt and 5–8 on Ember. The actual spawn kill tests use the first two occupied slots instead. No inference about every possible spawn follows from those rays.
- [Cadence](probes/cadence.gd) uses a simulated left mouse press on the local Hacker laser in a sandbox, tracking shot sequence for 600 physics ticks. The first attempt inherited Rogue on some runs. All published rows use the corrected explicit Hacker setup and separate profile. The fixed frame rate controls simulated rendering. This measures game scheduling, not hardware latency.
- [Session](probes/session.gd) uses UI signals, a deliberately uneven 1v3, forced zero HP, exhausted lives and a map-mode transition. [Repeat](probes/repeat.gd) instead uses a genuine scripted Rogue shot in each of five zero-respawn matches and closes the stale sheet manually after sampling. The early and later screenshots show why a single frame is insufficient.

## Reproduction on Windows

Use the [Windows setup guide](../../docs/agents/godot-windows.md) first. From repository root in a fresh PowerShell session, run one probe at a time. The profile below is disposable. Rendered probes open a window. Keep the game focused during input tests.

```powershell
$engine = "$PWD\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe"
$probes = "$PWD\.scratch\fps-audit\probes"
$env:APPDATA = "$PWD\build\audit-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $env:APPDATA | Out-Null
& $engine --headless --path game --script "$probes\balance.gd"
& $engine --headless --path game --script "$probes\matchups.gd"
foreach ($fps in 30,60,90,120,144,240) {
    & $engine --headless --fixed-fps $fps --path game --script "$probes\cadence.gd"
}
& $engine --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 --script "$probes\session.gd"
& $engine --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 --script "$probes\repeat.gd"
```

Look under the isolated profile's Godot/app_userdata/Kinetic Overcharge directory for frames. Inspect logs for script errors and completion markers. A successful process exit alone does not establish a passing test.

## Still open

Real players, physical mouse sweeps and controller hardware, wide and high-DPI displays, listening and fatigue, packet delay under real internet conditions, long-session memory and frame pacing, and other operating systems remain unverified. The earlier capture shutdown warnings remain a separate follow-up. Product references set a design bar. This is an audit of Kinetic Overcharge, with no side-by-side benchmark of commercial games.
