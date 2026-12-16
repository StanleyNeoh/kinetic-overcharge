# Godot on Linux

Use the bundled Godot 4.8 Standard editor on Linux x86-64 with glibc. Install the [system prerequisites](../../SETUP.md#prepare-the-machine) first. Run the following in Bash from the repository root with the editor closed.

```bash
install -Dm755 vendored/Godot_v4.8-stable_linux.x86_64/Godot_v4.8-stable_linux.x86_64 .tools/godot/4.8/godot
./scripts/linux/setup-godot.sh --editor-only
./scripts/linux/godot.sh --headless --version
./scripts/linux/test.sh --movement-only
```

The first command copies the bundled binary to the location used by [the Linux scripts](../../scripts/linux/common.sh) and sets executable permissions. It replaces any existing editor at that path. Run it once per checkout and repeat when the bundled editor changes. The scripts keep Godot data and caches under `.tools/godot/4.8/`.

Expect version `4.8.stable.official.6b1d9928d`. Each command must exit with code 0. The [test script](../../scripts/linux/test.sh) checks for script errors and verifies the movement summary and the other suite results. Inspect `build/logs/` on failure. The movement log should contain `COMPLETE N checks, 0 failures` with a positive check count.

- Run `./scripts/linux/test.sh` to include loopback tests with UDP 39125 free.
- On a desktop, run `./scripts/linux/godot.sh --editor` to edit or `./scripts/linux/godot.sh` to play.
- For [desktop builds](../../SETUP.md#linux-automation), run `./scripts/linux/verify-playtest.sh`. Full setup reuses the installed editor and obtains missing export templates separately.

If the bundled file is absent, skip the copy. Setup can install the editor from the release ZIP using the [download or local archive workflow](../../SETUP.md#installation-and-build-outputs).
