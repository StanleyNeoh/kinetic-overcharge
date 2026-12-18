# Windows handoff for Kinetic Overcharge

Use the [verified Windows and Linux pair](.scratch/private-playtest/release.md#build-identity) in `build/releases/` for private trials. Both are **1.2.3, ko-27**. Both manifests report `v1.2.3-5-gd64c505-dirty`. This pair adds sheltered ground returns when opponents cover the deck and lip. When opponents cover every ground lane as well, the usual deck selection still applies. Check the archive hashes because intermediate builds share the same version and revision label.

**Next goal** — complete [final playtest #45](.scratch/private-playtest/issues/45-final-playtest.md) with the verified builds. See the [Windows verification report](.scratch/overnight/windows-acceptance.md) before rebuilding. Keep the builds private. Leave publication, external services and invitations to the owner.

## Play the existing VPS build

If you already have `KineticOvercharge-windows.zip`, run the following in PowerShell from its download directory. No editor is needed. The hash applies only to the 18 December VPS archive. That build predates the commit and its BUILD.txt reports `v1.2.3-2-g3afbf84-dirty`. The archive and local tools are excluded from Git.

```powershell
$zip = '.\KineticOvercharge-windows.zip'
$expected = 'bd691f97c7fb7ac303652fd790c3e39321ea4390286a403db75127cf83fc5a73'
if ((Get-FileHash -Algorithm SHA256 $zip).Hash -ne $expected) { throw 'Unexpected Windows archive' }
$dest = Join-Path $PWD ('ko-27-' + [guid]::NewGuid().ToString('N'))
Expand-Archive -LiteralPath $zip -DestinationPath $dest
& "$dest\KineticOvercharge.exe"
```

Keep the PCK, DLL, licenses and guides together. See [PLAY.md](PLAY.md) for controls. If you only have the repository, build from source below.

## Verify a fresh Windows checkout

Read [AGENTS.md](AGENTS.md), the [Windows guide](docs/agents/godot-windows.md) and [setup instructions](SETUP.md). Use Windows x64, PowerShell 5.1 or newer, Git and curl.exe. Close Godot and any running game instances. Keep UDP 39125 and TCP 39080 free. Run these commands in order from the repository root. Stop on failure and preserve the relevant logs before retrying.

```powershell
git status --short
git rev-parse HEAD
.\scripts\windows\setup-godot.ps1
.\scripts\windows\godot.ps1 --headless --version
.\scripts\windows\run-tests.ps1 -Suites spawn-split,arena,acceptance
.\scripts\windows\verify-playtest.ps1
```

Setup installs local Godot 4.8 Standard, imports the project and installs export templates. Expect `4.8.stable.official.6b1d9928d`. The verifier repeats setup, runs the other suites serially, exports both platforms, verifies the packages and tests the server and packet handling. The deliberate negative test should be handled by the runner. Require successful suite summaries and the final desktop verification message. Check `build/logs/windows/` for failures.

The verifier replaces same-version archives under `build/releases/`. Preserve earlier candidates separately. Check the fresh archive against its own sidecar and launch from a new directory.

```powershell
$zip = '.\build\releases\KineticOvercharge-v1.2.3-windows-x86_64.zip'
$expected = ((Get-Content -LiteralPath "$zip.sha256" -Raw).Trim() -split '\s+')[0]
if ((Get-FileHash -Algorithm SHA256 $zip).Hash -ne $expected) { throw 'Release checksum mismatch' }
$dest = Join-Path $env:TEMP ('ko-27-' + [guid]::NewGuid().ToString('N'))
Expand-Archive -LiteralPath $zip -DestinationPath $dest
Get-Content -LiteralPath "$dest\BUILD.txt"
& "$dest\KineticOvercharge.exe"
```

## Native acceptance order

1. **First launch and rematch.** Record GPU, display scaling, resolution, frame times and build ID. Start First Flight, complete a route, play a team match and rematch five times. Check Back, focus, results, class changes and return to Home. Watch for stale panels, missing prompts and duplicated input.
2. **Mouse and controller.** Compare the same physical mouse sweep in windowed and fullscreen modes before and after zoom. Check 960×540, 1280×720 and 1920×1080 where supported. When controller work resumes, use a physical controller to navigate menus, remap, fly eight gates, disconnect and reconnect. Reopen the game and confirm saved bindings. Check HUD warnings, flag returns and long prompts.
3. **Headset and recovery.** Check microphone permission, push-to-talk, mute, action cues and voice levels. In a team match have one listener mute a pilot and another leave them audible. Rejoin the same reserved slot from the original profile. Verify both choices persist independently and unmuting works. A new room or identity is a separate case.
4. **Cross-platform session.** Use a matched private Linux server and Windows clients on an authorized test network. Follow the [manual commands](game/README.md#manual-commands). Check wrong code, incompatible version with a retained older build if available, full room, three moving disconnects and rejoins, and host exit. Verify no stuck movement or stale roster. Use a separate team session for reserved-slot tests.
5. **Field trials.** Follow the [two-network procedure](SETUP.md#verify-a-session-across-networks) when independent networks and an authorized relay are available. Record direct and relay-only results separately. Require bidirectional relay gameplay for the [relay check in #45](.scratch/private-playtest/issues/45-final-playtest.md). For experienced 4v4, record split spawn attacks, melee warning timing, Stall recovery, smoke costs and flag standoffs. Avoid changing combat values solely from bot outcomes.

## Evidence and remaining work

Linux passed four eight-player loopback configurations, 60 reconnects and 36 sector readings. The native Windows client joined the Linux server under WSL. Windows Godot loaded the extracted PCK for three moving rejoins. The six-pilot roster timeout and intermittent stale ammo count both traced to incomplete snapshots. The dedicated regression passed 30 reconnects and an eight-seat return. All eight loadout repeats passed on the corrected Windows PCK beginning `cbbda66e`. That pair and the current pair beginning `633ca49f` both support snapshot recovery during ordinary team play. Physical controls, listening quality and independent networks remain open. See the [Windows report](.scratch/overnight/windows-acceptance.md) and the [Linux report](.scratch/overnight/linux-extended.md). Paths under build/ in the Linux report are local to the VPS.

Use [final playtest #45](.scratch/private-playtest/issues/45-final-playtest.md) and [field evidence sheet](.scratch/overnight/field-checks.md). Follow the [tracker rules](docs/agents/issue-tracker.md). Record build revision, ZIP hash, hardware, mode, steps, expected and observed results, and a redacted log excerpt in the session notes on #45. Remove room codes, addresses, tokens, TURN credentials and personal profile paths. Keep crash dumps private. Update the [private release record](.scratch/private-playtest/release.md) after verification. Leave untested criteria open. To roll back, extract the previous verified pair into fresh directories and switch all peers together.
