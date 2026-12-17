#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
[[ $# -le 1 ]] || fail "Usage: $0 [linux|windows|both]"
exec bash "$ROOT/scripts/linux/build.sh" "${1:-linux}" --release
