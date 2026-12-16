#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
cd "$ROOT"
scripts/linux/setup-godot.sh
logs="$BUILD/logs"

# A failing Godot assertion can still leave the engine with exit code zero.
probe="$logs/negative.log"
if (run_checked "$probe" "$GODOT" --headless --path game --script "$ROOT/scripts/linux/negative.gd") 2>"$logs/negative-runner.log"; then
    fail "Runner accepted a deliberately broken test."
fi
grep -Fq 'SCRIPT ERROR: Assertion failed: deliberate runner failure' "$probe" ||
    fail "Negative test did not reach the deliberate assertion. See $probe"
grep -Fq 'Godot reported errors' "$logs/negative-runner.log" ||
    fail "Runner failed for an unexpected reason."
echo 'Runner rejected deliberate assertion.'
run_checked "$logs/scene.log" "$GODOT" --headless --path game --scene res://main.tscn --quit-after 120
scripts/linux/test.sh
scripts/linux/test-controls.sh
scripts/linux/test-gamepad.sh
scripts/linux/build-linux.sh
scripts/linux/build-windows.sh
scripts/linux/check-packages.sh
scripts/linux/test-server.sh
echo 'Desktop pair verified on Linux. Native Windows launch pending.'
