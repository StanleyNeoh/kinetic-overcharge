#!/usr/bin/env bash
# Shared by the Linux automation. Keep all Godot state local to this checkout.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
VERSION=4.8
TOOLS="$ROOT/.tools/linux/godot/$VERSION"
GODOT="$TOOLS/godot"
export XDG_DATA_HOME="$TOOLS/data"
export XDG_CONFIG_HOME="$TOOLS/config"
export XDG_CACHE_HOME="$TOOLS/cache"
TEMPLATES="$XDG_DATA_HOME/godot/export_templates/$VERSION.stable"
BUILD="$ROOT/build"

fail() { echo "$*" >&2; exit 1; }

require_commands() {
    local cmd
    for cmd in "$@"; do
        command -v "$cmd" >/dev/null || fail "Missing $cmd. See SETUP.md for prerequisites."
    done
}

check_editor() {
    [[ -x $GODOT ]] || fail "Run scripts/linux/setup-godot.sh first."
    local actual
    actual=$("$GODOT" --headless --version)
    [[ $actual == "$VERSION.stable.official."* ]] || fail "Expected Godot $VERSION Standard. Got $actual."
}

# Godot can exit successfully despite script errors.
check_log() {
    local log=$1
    if grep -Eq 'SCRIPT ERROR:|(^|[[:space:]])ERROR:' "$log"; then
        cat "$log" >&2
        fail "Godot reported errors in $log"
    fi
}

run_checked() {
    local log=$1
    shift
    timeout -k 5s 180s "$@" >"$log" 2>&1 || {
        cat "$log" >&2
        fail "Command failed or timed out. See $log"
    }
    check_log "$log"
}

import_game() {
    require_commands timeout
    check_editor
    mkdir -p "$BUILD/logs"
    run_checked "$BUILD/logs/import.log" "$GODOT" --headless --path "$ROOT/game" --import
}

use_local_fonts() {
    if [[ -s $TOOLS/fonts/etc/fonts/fonts.conf ]]; then
        export FONTCONFIG_FILE="$TOOLS/fonts/etc/fonts/fonts.conf"
        export LD_LIBRARY_PATH="$TOOLS/fonts/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    fi
}
use_local_fonts

# Both the editor and release host print this event after successfully binding.
wait_for_host() {
    local pid=$1 log=$2 i
    for ((i=0; i<100; i++)); do
        if grep -q '^Hosting on UDP' "$log"; then return 0; fi
        if grep -q 'Port unavailable' "$log" || ! kill -0 "$pid" 2>/dev/null; then break; fi
        sleep 0.05
    done
    cat "$log" >&2
    fail "Host did not start. Check UDP 39125 and $log."
}
