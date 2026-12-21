#!/usr/bin/env bash
source "$(dirname -- "$0")/../../../v1/scripts/bash/common.sh"
if [[ $# == 0 || $1 == --release ]]; then set -- "$HOST_PLATFORM" "$@"; fi
selection=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
shift
[[ $# == 0 || ( $# == 1 && $1 == --release ) ]] || fail "Usage: $0 [windows|linux|macos|both|all] [--release]"
release=false
if [[ $# == 1 ]]; then release=true; fi
case "$selection" in
    both) targets=(windows linux) ;;
    all) targets=(windows linux macos) ;;
    windows|linux|macos) targets=("$selection") ;;
    *) fail "Unknown platform: $selection" ;;
esac

select_target() {
    case "$1" in
        windows) preset="Windows Desktop"; ext=exe; lib=dll; template=windows_release_x86_64.exe ;;
        linux) preset=Linux; ext=x86_64; lib=so; template=linux_release.x86_64 ;;
        macos) preset=macOS; ext=zip; template=macos.zip ;;
    esac
}

check_pack() (
    # Keep the host debug library, source artwork and player data out of the game.
    cd "$stage/smoke"
    unset KO_INK_ART
    export HOME="$work/profile"
    export XDG_DATA_HOME="$HOME/data" XDG_CONFIG_HOME="$HOME/config" XDG_CACHE_HOME="$HOME/cache"
    mkdir -p "$HOME"
    flags=(--headless --audio-driver Dummy --main-pack "$pack")
    for test in ink pilot_hits sound_bank; do
        case "$test" in
            ink) marker='INK COMPLETE [1-9][0-9]* passed, 0 failed' ;;
            pilot_hits) marker='PILOT HITS [1-9][0-9]* passed, 0 failed' ;;
            sound_bank) marker='SOUND BANK COMPLETE [1-9][0-9]* cues and [1-9][0-9]* loops' ;;
        esac
        log="$logs/$platform-$test.log"
        run_checked "$log" ./godot "${flags[@]}" --script "$GAME/tests/$test.gd" --quit-after 2500
        grep -Ex "$marker" "$log" || fail "Missing pass marker in $log"
    done
    if [[ $platform == linux && $HOST_PLATFORM == linux ]]; then
        run_checked "$logs/$platform-smoke.log" "$work/$exe" --headless --audio-driver Dummy --quit-after 120
    else
        run_checked "$logs/$platform-smoke.log" ./godot "${flags[@]}" --quit-after 120
    fi
)

export_game() {
    local platform=$1 work="$stage/$1" arch=x86_64
    local output="$BUILD/ink/$1" destination="$BUILD" archive runtime
    select_target "$platform"
    local exe="$name.$ext" pack="$work/$name.pck"
    mkdir "$work"
    echo "Exporting $preset..."
    run_checked "$logs/$platform-export.log" "$GODOT" --headless --path "$GAME" --export-release "$preset" "$work/$exe"
    if [[ $platform == macos ]]; then
        arch=universal
        run_checked "$logs/$platform-bundle.log" "$GODOT" --headless --path "$GAME" \
            --script "$ROOT/v1/tooling/shared/check_macos.gd" -- "$work/$exe" "$pack"
    else
        runtime="libwebrtc_native.$platform.template_release.x86_64.$lib"
        [[ -s $work/$exe && -s $pack && -s $work/$runtime ]] || fail "Incomplete $platform export"
        if [[ $platform == linux ]]; then chmod 755 "$work/$exe"; fi
    fi
    check_pack

    archive="$name-${preset%% *}.zip"
    if $release; then
        destination="$BUILD/releases"
        archive="$name-v$version-$platform-$arch.zip"
    fi
    mkdir -p "$output" "$destination"
    (
        cd "$work"
        cp "$GAME/addons/webrtc_native"/LICENSE.* "$stage/Godot-Licenses.txt" "$ROOT/v2/scripts/PLAY.md" .
        printf 'Kinetic Overcharge Ink v%s\n%s %s\nGodot %s\nRevision %s\n' \
            "$version" "$platform" "${arch/_/-}" "$engine" "$revision" > BUILD.txt
        files=(LICENSE.* Godot-Licenses.txt PLAY.md BUILD.txt)
        if [[ $platform == macos ]]; then
            # Add notices alongside the signed app, never inside it.
            cp "$exe" "$archive"
        else
            files+=("$exe" "$name.pck" "$runtime")
        fi
        zip -q "$archive" "${files[@]}"
        unzip -tq "$archive"
        "$checksum" "$archive" > "$archive.sha256"
        if [[ $platform == macos ]]; then files+=("$exe"); fi
        mv -f "${files[@]}" "$output/"
        mv -f "$archive" "$archive.sha256" "$destination/"
    )
    echo "Built $output and verified $destination/$archive"
}

if ! command -v zip >/dev/null && [[ -x $ROOT/.tools/linux/zip/usr/bin/zip ]]; then
    PATH="$ROOT/.tools/linux/zip/usr/bin:$PATH"
fi
require_commands "$TIMEOUT_CMD" zip unzip "$checksum" tar
check_editor
for platform in "${targets[@]}"; do
    select_target "$platform"
    [[ -s $TEMPLATES/$template ]] || fail "Missing $TEMPLATES/$template. Run bash v1/scripts/bash/setup-godot.sh first."
done

name=KineticOverchargeInk
logs="$BUILD/ink-game/export/$HOST_PLATFORM"
mkdir -p "$logs"
stage=$(mktemp -d "$BUILD/.ink-XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
GAME="$stage/game"
mkdir "$GAME" "$stage/smoke"
tar -C "$ROOT/v2/game" --exclude=.godot --exclude='~*' -cf - . | tar -C "$GAME" -xf -
export KO_INK_ART="$ROOT/v2/concepts/round-2"
version=$(tr -d '\r' < "$GAME/project.godot" | sed -nE 's/^config\/version="([0-9]+\.[0-9]+\.[0-9]+)"$/\1/p')
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'Set config/version in v2/game/project.godot to a version such as "2.2.0".'
revision=$(git -C "$ROOT" describe --always --dirty --match 'v2.*' 2>/dev/null || echo unknown)
engine=$("$GODOT" --headless --version)
run_checked "$logs/import.log" "$GODOT" --headless --path "$GAME" --import
run_checked "$logs/licenses.log" "$GODOT" --headless --path "$GAME" \
    --script "$ROOT/v1/tooling/shared/licenses.gd" -- "$stage/Godot-Licenses.txt"
[[ -s $stage/Godot-Licenses.txt ]] || fail "Missing Godot licence notices"
cp "$GODOT" "$stage/smoke/godot"
if [[ $HOST_PLATFORM == macos ]]; then
    ln -s smoke "$stage/Frameworks"
    cp -R "$GAME/addons/webrtc_native/lib/libwebrtc_native.macos.template_debug.universal.framework" "$stage/smoke/"
else
    cp "$GAME/addons/webrtc_native/lib/libwebrtc_native.linux.template_debug.x86_64.so" "$stage/smoke/"
fi
for platform in "${targets[@]}"; do export_game "$platform"; done
