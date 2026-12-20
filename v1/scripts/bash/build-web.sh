#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
hosted=false
local_file=false
for arg in "$@"; do
    case $arg in
        --hosted) hosted=true ;;
        --local-file) local_file=true ;;
        *) fail "Usage: $0 [--local-file] [--hosted]" ;;
    esac
done
if ! $hosted; then local_file=true; fi
require_commands tar python3
bash "$ROOT/v1/scripts/bash/setup-godot.sh" --web --install-only
mkdir -p "$BUILD/releases"
project=$(mktemp -d "$BUILD/web-project.XXXXXXXX")
trap 'rm -rf -- "$project"' EXIT
# Browser WebRTC is built in. Keep the native extension out of the import.
tar -C "$GAME" --exclude=.godot --exclude=addons/webrtc_native -cf - . | tar -C "$project" -xf -
version=$(tr -d '\r' < "$project/project.godot" | sed -nE 's/^config\/version="([0-9]+\.[0-9]+\.[0-9]+)"$/\1/p')
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Invalid config/version in project.godot"
import_game "$project"
stage="$project/.web"
mkdir "$stage"
run_checked "$BUILD/logs/export-web.log" "$GODOT" --headless --path "$project" --export-release Web "$stage/index.html"
cp "$ROOT/v1/tooling/shared/"{startup.css,room-code.js,pointer.js} "$stage/"
run_checked "$BUILD/logs/licenses-web.log" "$GODOT" --headless --path "$project" --script "$ROOT/v1/tooling/shared/licenses.gd" -- "$stage/Godot-Licenses.txt"
for name in index.html index.js index.wasm index.pck Godot-Licenses.txt; do
    [[ -s $stage/$name ]] || fail "Missing or empty web export file $name"
done
prefix="$BUILD/releases/KineticOvercharge-v$version"
if $local_file; then
    bash "$ROOT/v1/scripts/bash/package-local-web.sh" "$stage" "$prefix-local-web.zip"
    unzip -oq "$prefix-local-web.zip" -d "$BUILD/local-web"
    echo "Open $BUILD/local-web/index.html in Chrome to play."
fi
if $hosted; then
    mkdir -p "$BUILD/web"
    cp "$stage/"* "$BUILD/web/"
    (cd "$stage" && python3 -m zipfile -c "$prefix-web.zip" ./*)
    echo "Hosted web build in $BUILD/web and $prefix-web.zip"
fi
