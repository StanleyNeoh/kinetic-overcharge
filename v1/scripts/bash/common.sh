#!/usr/bin/env bash
# Shared by the Linux and macOS launchers.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd -P)
VERSION=4.8
HOST_PLATFORM=linux
if [[ $OSTYPE == darwin* ]]; then HOST_PLATFORM=macos; fi
TOOLS="$ROOT/.tools/$HOST_PLATFORM/godot/$VERSION"
GODOT="$TOOLS/godot"
export XDG_DATA_HOME="$TOOLS/data"
export XDG_CONFIG_HOME="$TOOLS/config"
export XDG_CACHE_HOME="$TOOLS/cache"
TEMPLATES="$XDG_DATA_HOME/godot/export_templates/$VERSION.stable"
GAME="$ROOT/v1/game"
BUILD="$ROOT/build"
TIMEOUT_CMD=timeout
checksum=sha256sum
archive_checksum=sha512sum
if [[ $HOST_PLATFORM == macos ]]; then
    GODOT=${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}
    TEMPLATES="$HOME/Library/Application Support/Godot/export_templates/$VERSION.stable"
    TIMEOUT_CMD=gtimeout
    checksum=gsha256sum
    archive_checksum=gsha512sum
fi

fail() { echo "$*" >&2; exit 1; }

require_commands() {
    local cmd
    for cmd in "$@"; do
        command -v "$cmd" >/dev/null || fail "Missing $cmd. See v1/docs/v1.0/SETUP.md for prerequisites."
    done
}

check_editor() {
    if [[ $HOST_PLATFORM == macos && ! -x $GODOT ]]; then
        fail "Install Godot $VERSION Standard in /Applications or set GODOT_BIN."
    fi
    [[ -x $GODOT ]] || fail "Run v1/scripts/bash/setup-godot.sh first."
    local actual
    actual=$("$GODOT" --headless --version)
    [[ $actual == "$VERSION.stable.official."* ]] || fail "Expected Godot $VERSION Standard. Got $actual."
}

# Godot can exit successfully despite script errors.
check_log() {
    local log=$1
    [[ -s $log ]] || fail "Missing or empty Godot log: $log"
    if grep -Eq 'SCRIPT ERROR:|(^|[[:space:]])ERROR:' "$log"; then
        cat "$log" >&2
        fail "Godot reported errors in $log"
    fi
}

run_checked() {
    local log=$1
    shift
    "$TIMEOUT_CMD" -k 5s 180s "$@" >"$log" 2>&1 || {
        cat "$log" >&2
        fail "Command failed or timed out. See $log"
    }
    check_log "$log"
}

run_rendered() {
    local log=$1
    shift
    set -- "$GODOT" --path "$GAME" --audio-driver Dummy "$@"
    if [[ $HOST_PLATFORM == linux && -z ${DISPLAY:-} ]]; then
        require_commands xvfb-run xauth
        set -- xvfb-run -a -s "-screen 0 1280x720x24" "$@"
    fi
    run_checked "$log" "$@"
}

import_game() {
    require_commands "$TIMEOUT_CMD"
    check_editor
    mkdir -p "$BUILD/logs"
    run_checked "$BUILD/logs/import.log" "$GODOT" --headless --path "${1:-$GAME}" --import
}

use_local_fonts() {
    if [[ -s $TOOLS/fonts/etc/fonts/fonts.conf ]]; then
        export FONTCONFIG_FILE="$TOOLS/fonts/etc/fonts/fonts.conf"
        export LD_LIBRARY_PATH="$TOOLS/fonts/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    fi
}
use_local_fonts

extract_mac_app() {
    local archive="$BUILD/macos/KineticOvercharge.zip"
    [[ -s $archive ]] || fail "Run v1/scripts/bash/build-macos.sh first."
    ditto -x -k "$archive" "$1"
}
