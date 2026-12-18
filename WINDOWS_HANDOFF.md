# Windows handoff for Kinetic Overcharge

Build [v1.4.0](changelog/1.4.0/README.md) from the matching tag for the new kits and Practice menu. All players and servers need protocol `ko-28`. The archived pair below uses the previous loadouts and cannot join these sessions.

Use the [verified Windows and Linux pair](.scratch/private-playtest/release.md#build-identity) in `build/releases/` for private trials. Both are **1.3.0, ko-27**. For the tagged build, both manifests must report `v1.3.0`. This pair adds sheltered ground returns when opponents cover the deck and lip. When opponents cover every ground lane as well, the usual deck selection still applies. Check the archive hashes because intermediate builds share the same version and revision label.

**Next goal** — complete [final playtest #45](.scratch/private-playtest/issues/45-final-playtest.md) with the verified builds. See the [Windows verification report](.scratch/private-playtest/README.md#local-evidence) before rebuilding. Keep the builds private. Leave publication, external services and invitations to the owner.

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
$zip = '.\build\releases\KineticOvercharge-v1.3.0-windows-x86_64.zip'
$expected = ((Get-Content -LiteralPath "$zip.sha256" -Raw).Trim() -split '\s+')[0]
if ((Get-FileHash -Algorithm SHA256 $zip).Hash -ne $expected) { throw 'Release checksum mismatch' }
$dest = Join-Path $env:TEMP ('ko-27-' + [guid]::NewGuid().ToString('N'))
Expand-Archive -LiteralPath $zip -DestinationPath $dest
Get-Content -LiteralPath "$dest\BUILD.txt"
& "$dest\KineticOvercharge.exe"
```

## Native acceptance order

1. **First launch and rematch.** Record GPU, display scaling, resolution, frame times and build ID. Start First Flight from Practice, complete a route, play a team match and rematch five times. Check Back, focus, results, class changes and return to Home. Watch for stale panels, missing prompts and duplicated input.
2. **Mouse and controller.** Compare the same physical mouse sweep in windowed and fullscreen modes before and after zoom. Check 960×540, 1280×720 and 1920×1080 where supported. When controller work resumes, use a physical controller to navigate menus, remap, fly eight gates, disconnect and reconnect. Reopen the game and confirm saved bindings. Check HUD warnings, flag returns and long prompts.
3. **Headset and recovery.** Check microphone permission, push-to-talk, mute, action cues and voice levels. In a team match have one listener mute a pilot and another leave them audible. Rejoin the same reserved slot from the original profile. Verify both choices persist independently and unmuting works. A new room or identity is a separate case.
4. **Cross-platform session.** Use a matched private Linux server and Windows clients on an authorized test network. Follow the [manual commands](game/README.md#manual-commands). Check wrong code, incompatible version with a retained older build if available, full room, three moving disconnects and rejoins, and host exit. Verify no stuck movement or stale roster. Use a separate team session for reserved-slot tests.
5. **Field trials.** Follow the [two-network procedure](SETUP.md#verify-a-session-across-networks) when independent networks and an authorized relay are available. Record direct and relay-only results separately. Require bidirectional relay gameplay for the [relay check in #45](.scratch/private-playtest/issues/45-final-playtest.md). For experienced 4v4, record split spawn attacks, melee warning timing, Stall recovery, smoke costs and flag standoffs. Avoid changing combat values solely from bot outcomes.

## Evidence and remaining work

See [playtest progress](.scratch/private-playtest/README.md#local-evidence) for current results and [test tools](scripts/tests/README.md) for focused reproductions.

Use [final playtest #45](.scratch/private-playtest/issues/45-final-playtest.md) and [field evidence sheet](.scratch/private-playtest/field-checks.md). Follow the [tracker rules](docs/agents/issue-tracker.md). Record build revision, ZIP hash, hardware, mode, steps, expected and observed results, and a redacted log excerpt in the session notes on #45. Remove room codes, addresses, tokens, TURN credentials and personal profile paths. Keep crash dumps private. Update the [private release record](.scratch/private-playtest/release.md) after verification. Leave untested criteria open. To roll back, extract the previous verified pair into fresh directories and switch all peers together.
