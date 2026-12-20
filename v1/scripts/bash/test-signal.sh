#!/usr/bin/env bash
set -eu
[[ $# -le 1 ]] || { echo "Usage: $0 [port]" >&2; exit 1; }
export KO_SIGNAL_TEST_PORT=${1:-39080}
exec bash "$(dirname -- "$0")/run-tests.sh" signal
