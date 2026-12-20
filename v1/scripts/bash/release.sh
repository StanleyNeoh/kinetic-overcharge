#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
if [[ $# == 0 ]]; then set -- "$HOST_PLATFORM"; fi
if [[ $1 == --stock-windows ]]; then set -- windows "$@"; fi
[[ $# == 1 || ( $# == 2 && $2 == --stock-windows ) ]] || fail "Usage: $0 [linux|windows|macos|both|all] [--stock-windows]"
exec bash "$ROOT/v1/scripts/bash/build.sh" "$@" --release
