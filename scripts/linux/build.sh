#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
[[ $# == 1 ]] || fail "Usage: $0 windows|linux"
platform=$1
case "$platform" in
    windows) preset="Windows Desktop"; ext=exe; lib=dll; template=windows_release_x86_64.exe ;;
    linux) preset=Linux; ext=x86_64; lib=so; template=linux_release.x86_64 ;;
    *) fail "Unknown platform: $platform" ;;
esac
require_commands zip unzip sha256sum sed
[[ -s $TEMPLATES/$template ]] || fail "Run scripts/linux/setup-godot.sh to install release templates."
import_game
stage=$(mktemp -d "$BUILD/.export-$platform.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
exe="KineticOvercharge.$ext"
pack=KineticOvercharge.pck
archive="KineticOvercharge-$platform.zip"
logs="$BUILD/logs/$platform"
mkdir -p "$logs"
run_checked "$logs/export.log" "$GODOT" --headless --path "$ROOT/game" --export-release "$preset" "$stage/$exe"
[[ -s $stage/$exe && -s $stage/$pack ]] || fail "Missing executable or PCK"
runtime="libwebrtc_native.$platform.template_release.x86_64.$lib"
[[ -s $stage/$runtime ]] || fail "Missing $runtime"
cp "$ROOT/game/addons/webrtc_native"/LICENSE.* "$stage/"
if [[ $platform == linux ]]; then
    chmod +x "$stage/$exe"
    run_checked "$logs/smoke.log" "$stage/$exe" --headless --quit-after 120
else
    # Validate the Windows data on Linux. Native Windows still needs a playtest.
    run_checked "$logs/smoke.log" "$GODOT" --headless --main-pack "$stage/$pack" --quit-after 120
fi
run_checked "$logs/licenses.log" "$GODOT" --headless --path "$ROOT/game" --script "$ROOT/scripts/linux/licenses.gd" -- "$stage/Godot-Licenses.txt"
[[ -s $stage/Godot-Licenses.txt ]] || fail "Missing licence notices"
# Keep the trial sheet usable outside the repository.
sed 's|.scratch/private-playtest/trial.md|trial.md|g;s|\[WebRTC setup\](SETUP.md#webrtc-rooms)|the WebRTC rooms section of SETUP.md in the source repository|g' \
    "$ROOT/PLAY.md" > "$stage/PLAY.md"
sed -E 's|\[([0-9]+)\]\(issues/[^)]+\)|ticket \1|g;s|../../SETUP.md#host-on-a-linux-vps|PLAY.md#two-pilots|g' \
    "$ROOT/.scratch/private-playtest/trial.md" > "$stage/trial.md"
revision=$(git -C "$ROOT" describe --always --dirty 2>/dev/null || echo unknown)
printf 'Kinetic Overcharge • %s x86-64\nGodot %s\nRevision %s\n' "$platform" "$VERSION" "$revision" > "$stage/BUILD.txt"
(
    cd "$stage"
    files=("$exe" "$pack" "$runtime" LICENSE.* PLAY.md trial.md Godot-Licenses.txt BUILD.txt)
    zip -q "$archive" "${files[@]}"
    unzip -tq "$archive"
    sha256sum "$archive" > "$archive.sha256"
    mkdir -p "$BUILD/$platform"
    for file in "${files[@]}"; do mv -f "$file" "$BUILD/$platform/"; done
    mv -f "$archive" "$archive.sha256" "$BUILD/"
)
echo "Built $BUILD/$archive"
