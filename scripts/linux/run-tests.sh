#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
cd "$ROOT"
import_game
profiles=$(mktemp -d "$BUILD/test-profiles.XXXXXXXX")
trap 'rm -rf -- "$profiles"' EXIT
export KO_BUILD=$(git -C "$ROOT" describe --always --dirty 2>/dev/null || echo unknown)
timeout -k 5s 600s "$GODOT" --headless --script "$ROOT/scripts/shared/tests.gd" -- \
    "$ROOT" "$ROOT/game" "$BUILD/logs" "$profiles" "$@"
