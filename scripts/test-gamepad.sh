#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
import_game
export XDG_DATA_HOME=$(mktemp -d "$BUILD/test-gamepad.XXXXXX")
log="$BUILD/logs/gamepad.log"
run_checked "$log" timeout 12s "$GODOT" --headless --path "$ROOT/game" --script res://tests/gamepad.gd
grep '^GAMEPAD ' "$log" || fail "Missing gamepad result in $log"
