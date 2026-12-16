# Kinetic Overcharge | Windows playtest handoff

**Start here on one Windows x64 PC.** Verify the packaged game launches, fly the course, and report what happened. If you have a controller, test it next. You can send back those results before arranging a second player. Leave anything you could not run marked **Pending**.

This is a private, unarmed movement prototype. Keep the build and results within the test group. No Godot installation or source checkout is needed to play.

## 1. Verify and launch · Ticket 43

You need this file and `KineticOvercharge-windows.zip`. Extract the outer ZIP first if supplied. Agree on one pair with the organiser before verifying.

- **local** - `Windows-playtest-4a007db-local.zip`, rebuilt on 2026-12-16.
- **original** - `Windows-playtest-4a007db.zip`, archived checksums only here.

The inner filenames and revision are identical across pairs, but the bytes differ. Never mix pairs or switch sets to bypass a mismatch. Keep the inner Windows ZIP intact until you verify it. If you only cloned the repository, request the Windows ZIP separately. Git excludes generated builds.

**Expected build** · Godot 4.8 Standard · Windows x86-64 · revision `4a007db`. Later tracker documentation at `5ee2697` refers to this same build.

For the original pair only, change `local` to `original` on the pair assignment line in each verification block. Open PowerShell in the folder containing the inner ZIP. This checks the archive, extracts it into a fresh folder, and checks the game data. If a check fails, stop and request a fresh copy. Keep the executable and PCK together.

```powershell
& {
$ErrorActionPreference = "Stop"
$pair = "local"
$zip = ".\KineticOvercharge-windows.zip"
if ($pair -ceq "local") {
    $zipHash = "c5da0ff047c7a1b9b001ce4ea070288088b3dcebcd1e9034b4395418a8222565"
    $packHash = "1d2f19d95db6d9c8da8c851f31b01de098fe5f739efb29772c443b48c8e93806"
} elseif ($pair -ceq "original") {
    $zipHash = "6372841ab7a3f1fddb60eeee2a7b9876a5897cbcf51d882f2715c9c18bd0bd0c"
    $packHash = "e136b7a4aa2357a88d3f6102bea849bc1f10f6b5d4a27405c8958b8fee7c6cd1"
} else { throw "Unknown pair" }
if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $zipHash) { throw "ZIP mismatch" }
$folder = Join-Path $PWD ("KO-4a007db-" + [guid]::NewGuid().ToString("N").Substring(0,8))
Expand-Archive -LiteralPath $zip -DestinationPath $folder -ErrorAction Stop
Set-Location -LiteralPath $folder
Get-Content .\BUILD.txt
if (-not (Select-String -LiteralPath .\BUILD.txt -Pattern '^Revision 4a007db$' -Quiet)) { throw "Revision mismatch" }
if ((Get-FileHash .\KineticOvercharge.pck -Algorithm SHA256).Hash -ne $packHash) { throw "PCK mismatch" }
Write-Output "Verified 4a007db $pair in $folder"
}
```

After you see **Verified 4a007db**, open `KineticOvercharge.exe` in the extracted folder. If Windows blocks launch, record the exact message and stop. Keep security settings unchanged.

- [ ] Record Windows edition and build (`winver`), CPU, GPU, display resolution and scaling. Task Manager → Performance lists the CPU and GPU.
- [ ] Confirm you see the runway, first lime gate, crosshair, speed, health and boost information. Check for missing graphics or clipped text.
- [ ] Move with **WASD**, look with the mouse, jump with **Space**, then press **Esc → Resume**. Verify movement and mouse capture return.
- [ ] Quit through **Esc → Quit** and relaunch. Record any crash, hang, unexpected input or error message with the last successful step.

**Pass for 43** requires a recorded native Windows launch, movement, menu and clean exit on the verified package. Record native and physical hardware results separately for each pair.

## 2. Fly the course

1. Start with the default **Baseline** preset and impacts on. Run forward, jump, look slightly up and press **V** to boost. Tap **Shift** to open the wings. Hold **Alt** while turning to steer. Release it to look around freely.
2. Follow the highlighted gates in order through all eight. The timer starts when you move more than one metre from spawn. Record the finish time, missed gates and any place you got trapped. Use **R** for a fresh attempt.
3. Hold **Ctrl** to brake in flight or slide on landing. Try **Q** for a rear blast toward the crosshair and **E** for a forward blast away from it. Watch the flight-path marker while looking backwards.
4. Optional recovery check for solo practice. Press **T**, clear a gate, then stay beyond the boundary for three seconds. Expect a warning and a return to the last cleared gate. Assisted finishes should leave the clean best unchanged. Press **T** again and **R** for a clean attempt.

The included `PLAY.md` has the full layout. The automated lap time is a regression check. There is no minimum human speed.

## 3. Physical controller · Ticket 07

Use a real controller. Record its model, USB or wireless connection, turn sensitivity and dead zone. These are the default Xbox-style button names.

| Action | Input |
| --- | --- |
| Open menu, navigate, confirm, back | Start, D-pad, A, B |
| Move and look | Left and right sticks |
| Jump, toggle wings, hold wing lock | A, RB, LB |
| Rear blast, forward blast, slide or brake | RT, LT, B |
| Restart | Y |

- [ ] Navigate to **Controls → Gamepad** and back. Confirming Resume should not also jump. Confirm on the address or code field to try the on-screen keyboard. Cancel with B.
- [ ] Complete all eight gates using the controller. Record the time and whether you needed the keyboard.
- [ ] While gliding with wing lock released, flick the view backwards and return it to the route. Note whether the camera returns predictably or the flight path unexpectedly reverses.
- [ ] In solo play, disconnect while moving and turning. Centre both sticks, reconnect, then move and turn again. Check that input stops on disconnect and resumes without drift or stuck actions. Momentum may continue after input stops.
- [ ] Record comfort, reach and sensitivity separately from movement or collision problems. Note any changes you made to the defaults.

**If you only have one PC, skip to the report now.** Keep the multiplayer checks pending.

## 4. Two Windows PCs on separate networks · Ticket 10

Use two players on different internet connections and an already authorised, reachable Linux x86-64 server. Both players use the same verified Windows ZIP. A LAN session is useful practice but cannot satisfy this check. No client should need port forwarding.

**Server operator.** Obtain `KineticOvercharge-linux.zip` separately. Use the same pair as both players. From the Linux ZIP directory in Bash with `unzip` installed, run this block. Stop on any error and request a fresh copy. Only proceed from the folder printed after **Verified**.

```bash
(
set -eu
pair=local
case "$pair" in
    local)
        zipHash=f1a339c51b85dc69c2e2e0e099777b5e66b783370b1c8a5f02b7c54b5e271a50
        packHash=1d2f19d95db6d9c8da8c851f31b01de098fe5f739efb29772c443b48c8e93806 ;;
    original)
        zipHash=4472f7dba0737fcb69a60d8c2d1fef50995ef2c41211f5c771c3f4dfae6ca59c
        packHash=e136b7a4aa2357a88d3f6102bea849bc1f10f6b5d4a27405c8958b8fee7c6cd1 ;;
    *) echo "Unknown pair" >&2; exit 1 ;;
esac
echo "$zipHash  KineticOvercharge-linux.zip" | sha256sum -c -
folder=$(mktemp -d ./KO-4a007db-XXXXXXXX)
unzip -q KineticOvercharge-linux.zip -d "$folder"
cd "$folder"
grep -Fxq "Revision 4a007db" BUILD.txt
echo "$packHash  KineticOvercharge.pck" | sha256sum -c -
echo "Verified 4a007db $pair in $PWD"
)
```

Allow UDP 39125 only from the two players where possible. Use a private, temporary room code of 1–32 characters. It is visible in process arguments and provides no encryption. Share the address and code privately.

From the extracted Linux folder in Bash, start the server with impacts enabled.

```bash
chmod +x KineticOvercharge.x86_64
read -rs -p "Temporary room code: " KO_ROOM
echo
./KineticOvercharge.x86_64 --headless -- --server "--room=$KO_ROOM"
```

Wait for `Hosting on UDP 39125`. For the damage-off comparison, stop with **Ctrl+C**, then repeat the launch command with `--no-impact` appended. Keep tuning and the route unchanged. When finished, stop the process, run `unset KO_ROOM`, remove temporary network access and release any rented resources you created. Record the endpoint alias, provider, billing rate, runtime, cost and teardown outcome. Do not rent anything without owner approval.

**Players.** Launch from the extracted Windows folder using the optional logging command below for each attempt. Keep PowerShell open until the game exits. Review the filtered output before sharing. Raw logs may contain private information.

```powershell
$log = Join-Path $env:TEMP ("ko-" + [guid]::NewGuid() + ".log")
Start-Process .\KineticOvercharge.exe -ArgumentList "--log-file `"$log`"" -Wait
if (Test-Path -LiteralPath $log) {
    Get-Content -LiteralPath $log | Where-Object {
        $_ -cmatch '^(Connected|Host disconnected|LINK tick=[0-9]+ rtt_ms=[0-9]+ corrections=[0-9]+|CHASE [0-9]+\.[0-9]{2}s P[12] (catch|swap|tag|free|death|reset))$'
    }
} else {
    Write-Warning "No log found. Record missing evidence."
}
```

1. Pilot A joins first, then B. Press **Esc**, enter the server hostname or IP without a URL scheme or port, enter the same room code and select **Join room**. Expect **Connected** and two server join messages.
2. Take turns moving. Have the other pilot describe the movement. A presses **X** once. Verify CHASE and EVADE exchange on both displays. A controls **G** to toggle tag. Online menus leave the game running.
3. B exits. Wait for the server to report `Pilot left`. Time B’s relaunch and rejoin. Repeat the movement and swap checks. Record any stale input, missing player, rejected join or disagreement.
4. Compare `CHASE` timestamps on both clients and the host. `LINK` reports estimated round-trip milliseconds and cumulative corrections over 1 cm since joining. Missing logs mean missing evidence. Record any visible snap or freeze with its time and route.

## 5. Pursuit trial · Ticket 14

Start after ticket 10 passes. Restart the server for a fresh clock and record join order again. Use the same movement settings on both sides.

- Have each pilot complete the course. Use both ground and air routes. Dedicated sessions start in tag, so A presses **G** to start free pursuit, then **G** again to move into tag.
- Record at least 15 minutes of pursuit. Compare impacts on and off in separate runs. Preserve failed and interrupted attempts. A clear pass within 2 m should give one catch until separation.
- Count a **reversal** only when the pursued pilot gains positional advantage and starts pursuing the former pursuer. Describe the position change. A catch, assigned swap, escape, reset, death or defensive engagement alone does not count. The logs cannot decide this for you.
- Before discussing the run, ask each player privately **“Would you choose another 15 minutes?”** Record each answer independently.
- A passing trial needs at least two genuine reversals by each pilot, two independent yes answers, and resolution of reproducible traps and persistent disagreement. If it falls short, keep the evidence, change one variable and rerun. Class and team work stays gated until a passing trial is recorded.

## Report to return

Copy this section per attempt or use the included `trial.md` for longer sessions. Mark each check **Pass**, **Fail** or **Pending**. Return the report and reviewed evidence privately. Remove names, account IDs, IP addresses, room codes, private paths and launch commands. Crop screenshots before sharing.

```text
UTC date and time / duration / pilot alias:
Pair (local or original) / revision / Windows and Linux ZIP hashes / PCK hash:
Windows version / CPU / GPU / resolution and scaling:
43 — launch, movement, menu, exit and relaunch:
Course — preset, time, gates missed, assisted or clean:
07 — controller, connection, sensitivity, dead zone:
Lap / return flick / disconnect and reconnect / stuck inputs:
Comfort feedback:
10 — distinct networks, no forwarding, join order, movement, swap, rejoin time:
Server alias / cost and teardown / latency and correction counts:
14 — duration, routes, free pursuit then tag, impact settings:
Events — elapsed time, route, pursuer before and after, both observations:
Pilot A — genuine reversals / would continue / feedback:
Pilot B — genuine reversals / would continue / feedback:
Failures — steps, expected result, actual result, frequency, evidence:
Pending checks / next single change:
```

**For a local maintainer with the repository.** Append results under `## Comments` in the matching files in `.scratch/private-playtest/issues/` for 07, 10, 14 and 43. Update the backlog index when a ticket passes. Leave untested criteria unchecked. Keep the original build for reproduction and record any changed build separately.
