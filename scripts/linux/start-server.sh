#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
[[ $# -le 1 ]] || fail "Usage: $0 ROOM_CODE"
room=${1:-${KO_ROOM:-}}
[[ -n $room && ${#room} -le 32 ]] || fail "Supply a room code of 1–32 characters as an argument or KO_ROOM."
require_commands stdbuf
dir="$BUILD/linux"
[[ -x $dir/KineticOvercharge.x86_64 && -s $dir/KineticOvercharge.pck ]] || fail "Run scripts/linux/build-linux.sh first."
echo "Starting a two-player dedicated server. Press Ctrl+C to stop."
exec stdbuf -oL "$dir/KineticOvercharge.x86_64" --headless -- --server "--room=$room"
