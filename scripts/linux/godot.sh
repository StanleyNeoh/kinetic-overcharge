#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
check_editor
exec "$GODOT" --path "$ROOT/game" "$@"
