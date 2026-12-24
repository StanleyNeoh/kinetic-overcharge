# Godot on Windows

Run these PowerShell commands from the repository root on Windows x64. They use the local Godot 4.8 Standard editor in `.tools/windows/godot/4.8/` without changing PATH.

## V2

On a fresh checkout, run `.\v2\scripts\powershell\setup-godot.ps1 -EditorOnly` to install the editor and import V2. Omit `-EditorOnly` for [desktop builds and releases](../../v2/game/README.md#desktop-builds-and-releases). Setup logs are in `build/v2-game/setup/windows/`.

Run `.\v2\scripts\powershell\godot.ps1 --editor` to open [v2/game/project.godot](../../v2/game/project.godot). Omit `--editor` to play. For headless checks, use the [V2 verification commands](../../v2/game/README.md#verify) with an isolated profile. Import `v2/game` first. Select the relevant [V2 tests](../../v2/game/tests/) and check each exit code, script errors and final summary. The integration test should report `V2 COMPLETE` with a positive pass count and zero failures.

For the original game use [V1’s own setup and verification guide](../../v1/docs/v1.0/SETUP.md).
