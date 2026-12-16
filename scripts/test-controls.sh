#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
import_game
export XDG_DATA_HOME="$BUILD/test-controls"
for mode in configure fly; do
    log="$BUILD/logs/controls-$mode.log"
    run_checked "$log" timeout 12s "$GODOT" --headless --path "$ROOT/game" --script res://tests/controls.gd -- "--$mode"
    grep '^CONTROLS ' "$log" || fail "Missing controls result in $log"
done
