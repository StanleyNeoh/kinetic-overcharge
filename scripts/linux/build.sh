#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
if [[ $# == 0 || $1 == --release ]]; then set -- linux "$@"; fi
platform=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
shift
stock=false
if [[ ${1:-} == --stock-windows ]]; then
    case "$platform" in
        windows|both|all) stock=true ;;
        *) fail "--stock-windows requires windows, both or all." ;;
    esac
    shift
fi
[[ $# == 0 || ( $# == 1 && $1 == --release ) ]] || fail "Usage: $0 [windows|linux|macos|both|all] [--stock-windows] [--release]"
case "$platform" in
    both|all)
        build="$ROOT/scripts/linux/build.sh"
        if $stock; then
            bash "$build" windows --stock-windows "$@"
        else
            bash "$build" windows "$@"
        fi
        bash "$build" linux "$@"
        if [[ $platform == all ]]; then bash "$build" macos "$@"; fi
        exit 0
        ;;
    macos) preset=macOS; ext=zip; template=macos.zip ;;
    windows) preset="Windows Desktop"; ext=exe; lib=dll; template=windows_release_x86_64.exe ;;
    linux) preset=Linux; ext=x86_64; lib=so; template=linux_release.x86_64 ;;
    *) fail "Unknown platform: $platform" ;;
esac
source "$ROOT/scripts/linux/package.sh"
if [[ $OSTYPE == darwin* ]]; then
    GODOT=${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}
    TEMPLATES="$HOME/Library/Application Support/Godot/export_templates/$VERSION.stable"
    TIMEOUT_CMD=gtimeout
    [[ -x $GODOT ]] || fail "Install Godot $VERSION Standard in /Applications or set GODOT_BIN."
fi
prepare_package "${1:-}"
[[ -s $TEMPLATES/$template ]] || fail "Missing $TEMPLATES/$template. See SETUP.md for export templates."
mkdir -p "$BUILD"
stage=$(mktemp -d "$BUILD/.export-$platform.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
project="$ROOT/game"
if $stock; then
    project="$stage/project"
    mkdir "$project"
    tar -C "$ROOT/game" --exclude=.godot -cf - . | tar -C "$project" -xf -
    sed -e 's|^application/modify_resources=true|application/modify_resources=false|' \
        -e 's|^application/icon="res://kinetic\.svg"|application/icon=""|' \
        "$ROOT/game/export_presets.cfg" > "$project/export_presets.cfg"
fi
import_game "$project"
exe="KineticOvercharge.$ext"
pack=KineticOvercharge.pck
logs="$BUILD/logs/$platform"
mkdir -p "$logs"
run_checked "$logs/export.log" "$GODOT" --headless --path "$project" --export-release "$preset" "$stage/$exe"
if $stock; then
    cmp -s "$stage/$exe" "$TEMPLATES/$template" || fail "Stock Windows executable differs from the Godot release template."
fi
if [[ $platform == macos ]]; then
    run_checked "$logs/check.log" "$GODOT" --headless --path "$ROOT/game" --script "$ROOT/scripts/shared/check_macos.gd" -- "$stage/$exe" "$stage/$pack"
else
    [[ -s $stage/$exe && -s $stage/$pack ]] || fail "Missing executable or PCK"
    runtime="libwebrtc_native.$platform.template_release.x86_64.$lib"
    [[ -s $stage/$runtime ]] || fail "Missing $runtime"
fi
cp "$ROOT/game/addons/webrtc_native"/LICENSE.* "$stage/"
if [[ $platform == linux && $OSTYPE != darwin* ]]; then
    chmod +x "$stage/$exe"
    run_checked "$logs/smoke.log" "$stage/$exe" --headless --quit-after 120
else
    # The host editor needs its own debug extension beside the executable.
    # Keep both out of cross-platform archives.
    mkdir "$stage/smoke"
    cp "$GODOT" "$stage/smoke/godot"
    if [[ $OSTYPE == darwin* ]]; then
        # Godot also resolves macOS extensions relative to ../Frameworks.
        ln -s smoke "$stage/Frameworks"
        cp -R "$project/addons/webrtc_native/lib/libwebrtc_native.macos.template_debug.universal.framework" "$stage/smoke/"
    else
        cp "$project/addons/webrtc_native/lib/libwebrtc_native.linux.template_debug.x86_64.so" "$stage/smoke/"
    fi
    run_checked "$logs/smoke.log" "$stage/smoke/godot" --headless --main-pack "$stage/$pack" --quit-after 120
fi
package_build
