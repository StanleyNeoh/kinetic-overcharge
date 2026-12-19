#!/usr/bin/env bash
set -euo pipefail
usage() { echo "Usage: $0 [--movement-only|--webrtc-only]" >&2; exit 1; }
[[ $# -le 1 ]] || usage
case ${1:-} in
    '') suites=(movement network) ;;
    --movement-only) suites=(movement) ;;
    --webrtc-only) suites=(webrtc) ;;
    *) usage ;;
esac
exec bash "$(dirname -- "$0")/run-tests.sh" "${suites[@]}"
