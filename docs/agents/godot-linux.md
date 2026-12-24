# Godot on Linux

Use the local Godot 4.8 Standard editor on Linux x86-64 with glibc. Install the [system prerequisites](../../v2/game/README.md#local-editor-setup) first. Run commands in Bash from the repository root.

## V2

On a fresh checkout, install the editor and run the [V2 integration check](../../v2/game/tests/integration.gd) with an isolated profile.

```bash
(
    set -eu
    bash v2/scripts/bash/setup-godot.sh --editor-only
    profile=$(mktemp -d "$PWD/build/v2-check.XXXXXXXX")
    export XDG_DATA_HOME="$profile/data" XDG_CACHE_HOME="$profile/cache" XDG_CONFIG_HOME="$profile/config"
    .tools/linux/godot/4.8/godot --headless --path v2/game --script res://tests/integration.gd
)
```

Use `bash v2/scripts/bash/godot.sh --editor` to open the project or omit `--editor` to play. Setup logs are in `build/v2-game/setup/linux/`.

Check for exit code 0, no script errors and an `V2 COMPLETE` summary with a positive pass count and zero failures. Choose [additional tests](../../v2/game/README.md#verify) for the change. For desktop templates and packaging, follow [V2 builds and releases](../../v2/game/README.md#desktop-builds-and-releases).

For the original game use [V1’s own setup and verification guide](../../v1/docs/v1.0/SETUP.md).
