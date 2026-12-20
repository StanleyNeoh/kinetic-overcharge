#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
[[ $# == 2 && $2 == *.zip ]] || fail "Usage: $0 SOURCE_DIRECTORY DESTINATION.zip"
require_commands python3 "$checksum"
python3 "$ROOT/v1/tooling/shared/package_local_web.py" "$1" "$2"
(cd "$(dirname -- "$2")" && "$checksum" -- "${2##*/}" > "${2##*/}.sha256")
echo "Browser ZIP for local play and itch.io in $2"
