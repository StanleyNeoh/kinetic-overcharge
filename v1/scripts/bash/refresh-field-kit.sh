#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
import_game
destination="$ROOT/v1/docs/v1.0/field-kit"
mkdir -p "$destination/audio" "$destination/captures" "$BUILD/field-kit-profile"
export XDG_DATA_HOME="$BUILD/field-kit-profile"
if [[ $HOST_PLATFORM == macos ]]; then export HOME="$XDG_DATA_HOME"; fi
log="$BUILD/logs/field-kit.log"
run_rendered "$log" --position -2000,-1500 \
    --quit-after 300 --script res://tests/field_kit.gd -- --field-kit "$destination"
grep -q 'FIELD KIT COMPLETE' "$log" || fail "Incomplete field kit. See $log"
echo "Open $destination/index.html"
