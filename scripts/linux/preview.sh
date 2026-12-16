#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
import_game
display=()
if [[ -z ${DISPLAY:-} ]]; then
    require_commands xvfb-run xauth
    display=(xvfb-run -a -s "-screen 0 1280x720x24")
fi
stage=$(mktemp -d "$BUILD/.preview.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
run_checked "$BUILD/logs/preview.log" "${display[@]}" "$GODOT" --path "$ROOT/game" \
    --display-driver x11 --rendering-driver opengl3 --audio-driver Dummy \
    --write-movie "$stage/frame.png" --quit-after 5
[[ -s $stage/frame00000004.png ]] || fail "No frame produced. See build/logs/preview.log"
mv "$stage/frame00000004.png" "$BUILD/Preview.png"
echo "Captured $BUILD/Preview.png"
