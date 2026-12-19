#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
import_game
stage=$(mktemp -d "$BUILD/.preview.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
run_rendered "$BUILD/logs/preview.log" --rendering-driver opengl3 \
    --write-movie "$stage/frame.png" --quit-after 5
[[ -s $stage/frame00000004.png ]] || fail "No frame produced. See build/logs/preview.log"
mv "$stage/frame00000004.png" "$BUILD/Preview.png"
echo "Captured $BUILD/Preview.png"
