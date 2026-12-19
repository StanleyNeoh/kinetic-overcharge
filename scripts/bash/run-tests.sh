#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
cd "$ROOT"
import_game
profiles=$(mktemp -d "$BUILD/test-profiles.XXXXXXXX")
trap 'rm -rf -- "$profiles"' EXIT
if [[ $HOST_PLATFORM == macos ]]; then
    for suite in "$@"; do
        case $suite in
            server|packets)
                extract_mac_app "$profiles"
                mkdir -p "$profiles/MacOS" "$profiles/Frameworks"
                cp "$GODOT" "$profiles/MacOS/Godot"
                cp -R "$ROOT/game/addons/webrtc_native/lib/libwebrtc_native.macos.template_debug.universal.framework" "$profiles/Frameworks/"
                break ;;
        esac
    done
fi
export KO_BUILD=$(git -C "$ROOT" describe --always --dirty 2>/dev/null || echo unknown)
"$TIMEOUT_CMD" -k 5s 600s "$GODOT" --headless --script "$ROOT/tooling/shared/tests.gd" -- \
    "$ROOT" "$ROOT/game" "$BUILD/logs" "$profiles" "$@"
