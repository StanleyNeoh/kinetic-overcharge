# Playtest diagnostics

Run from the repository root. [Windows](../../../docs/agents/godot-windows.md) and [Linux](../../../docs/agents/godot-linux.md) setup guides cover the normal suites. These additional tools run outside the exported game.

## Packaged game

Extract a verified [private build](../../docs/v1.0/research/private-playtest/release.md#build-identity). Use the matching Godot editor with a temporary profile. Close other game instances and leave UDP 39125 free. For example, in a fresh PowerShell process with the Windows archive extracted to `build/check`:

```powershell
$env:APPDATA = Join-Path $PWD ("build/check-profile-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $env:APPDATA | Out-Null
$editor = '.\.tools\windows\godot\4.8\Godot_v4.8-stable_win64_console.exe'
& $editor --main-pack .\build\check\KineticOvercharge.pck --resolution 960x540 --script .\v1\tooling\tests\package_spawn.gd -- --arena=0
```

- Repeat `package_spawn.gd` for arena IDs 0 through 9. For `package_results.gd`, use 1280×720 and replace the arena argument with `--viewer=host`, `--viewer=guest` or `--viewer=observer`.
- Run `package_errors.gd` at 960×540, 1280×720 and 1920×810. Run `package_mute.gd` and `package_motion.gd` headless. Check the exit status and script completion marker.
- `package_recovery.gd` and `package_roster.gd` need a separate local server using the matching fixture settings. Keep scripts together for relative imports. Use temporary copies for private network settings and redact logs.

## Source diagnostics

See the [mirrored battle guide](campaign.md) for the paired Linux simulations. Use `python3 v1/tooling/tests/run_probes.py cadence` with the local Godot installation for the offline firing test. Other batches are `balance`, `matchups` and `all`. The runner checks the matchup matrix against [108 reference rows](probes/matchups.csv). Use a fresh run name after moving or changing harness files because the source digest includes paths.
