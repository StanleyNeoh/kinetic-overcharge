#!/usr/bin/env bash
# Share the Bash export and packaging pipeline with Linux.
if [[ $# == 0 ]]; then set -- macos; fi
exec bash "$(dirname -- "$0")/../linux/release.sh" "$@"
