#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
if [[ $# == 0 || $1 == --release ]]; then set -- linux "$@"; fi
[[ $# == 1 || ( $# == 2 && $2 == --release ) ]] || fail "Usage: $0 [windows|linux|macos|both|all] [--release]"
platform=${1,,}
case "$platform" in
    all)
        shift
        bash "$ROOT/scripts/linux/build.sh" both "$@"
        exec bash "$ROOT/scripts/linux/build.sh" macos "$@"
        ;;
    macos) preset=macOS; ext=zip; template=macos.zip ;;
    both)
        shift
        bash "$ROOT/scripts/linux/build.sh" windows "$@"
        exec bash "$ROOT/scripts/linux/build.sh" linux "$@"
        ;;
    windows) preset="Windows Desktop"; ext=exe; lib=dll; template=windows_release_x86_64.exe ;;
    linux) preset=Linux; ext=x86_64; lib=so; template=linux_release.x86_64 ;;
    *) fail "Unknown platform: $platform" ;;
esac
source "$ROOT/scripts/linux/package.sh"
prepare_package "${2:-}"
[[ -s $TEMPLATES/$template ]] || fail "Run scripts/linux/setup-godot.sh to install release templates."
import_game
stage=$(mktemp -d "$BUILD/.export-$platform.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
exe="KineticOvercharge.$ext"
pack=KineticOvercharge.pck
logs="$BUILD/logs/$platform"
mkdir -p "$logs"
run_checked "$logs/export.log" "$GODOT" --headless --path "$ROOT/game" --export-release "$preset" "$stage/$exe"
if [[ $platform == macos ]]; then
    run_checked "$logs/check.log" "$GODOT" --headless --path "$ROOT/game" --script "$ROOT/scripts/shared/check_macos.gd" -- "$stage/$exe" "$stage/$pack"
else
    [[ -s $stage/$exe && -s $stage/$pack ]] || fail "Missing executable or PCK"
    runtime="libwebrtc_native.$platform.template_release.x86_64.$lib"
    [[ -s $stage/$runtime ]] || fail "Missing $runtime"
fi
cp "$ROOT/game/addons/webrtc_native"/LICENSE.* "$stage/"
if [[ $platform == linux ]]; then
    chmod +x "$stage/$exe"
    run_checked "$logs/smoke.log" "$stage/$exe" --headless --quit-after 120
else
    # The Linux editor needs its own debug extension beside the executable.
    # Keep both out of cross-platform archives.
    mkdir "$stage/smoke"
    cp "$GODOT" "$stage/smoke/godot"
    cp "$ROOT/game/addons/webrtc_native/lib/libwebrtc_native.linux.template_debug.x86_64.so" "$stage/smoke/"
    run_checked "$logs/smoke.log" "$stage/smoke/godot" --headless --main-pack "$stage/$pack" --quit-after 120
fi
package_build
