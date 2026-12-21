#!/usr/bin/env bash
set -eu
if [[ $# -gt 1 ]]; then echo "Usage: $0 [windows|linux|macos|both|all]" >&2; exit 1; fi
exec bash "$(dirname -- "$0")/build.sh" "$@" --release
