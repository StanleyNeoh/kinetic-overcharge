#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
[[ $# == 0 || ( $# == 1 && $1 == --movement-only ) ]] || fail "Usage: $0 [--movement-only]"
import_game
logs="$BUILD/logs"
engine=("$GODOT" --headless --path "$ROOT/game" --script)
run_checked "$logs/movement.log" "${engine[@]}" res://tests/run.gd
grep -E '^COMPLETE [1-9][0-9]* checks, 0 failures$' "$logs/movement.log" || fail "Missing movement pass marker. See $logs/movement.log"
export KO_BUILD=$(git -C "$ROOT" describe --always --dirty 2>/dev/null || echo unknown)
for preset in baseline quick; do
    log="$logs/route-$preset.log"
    run_checked "$log" "${engine[@]}" res://tests/route.gd -- --tuning="$preset"
    grep "^ROUTE $preset .*pass=true$" "$log" || fail "Missing route result. See $log"
done
run_checked "$logs/arena.log" "${engine[@]}" res://tests/arena_routes.gd
grep "^ARENA pass=true$" "$logs/arena.log" || fail "Missing arena result. See $logs/arena.log"
if [[ ${1:-} == --movement-only ]]; then exit 0; fi

# Wait for the actual listen event. Both processes have a bounded lifetime.
room="test-$RANDOM-$RANDOM"
host_log="$logs/host.log"
guest_log="$logs/guest.log"
: > "$host_log"
timeout -k 3s 25s "${engine[@]}" res://tests/network.gd -- --host --tuning=quick --room="$room" >"$host_log" 2>&1 &
host_pid=$!
trap 'kill "$host_pid" 2>/dev/null || true' EXIT
wait_for_host "$host_pid" "$host_log"
result=0
timeout -k 3s 25s "${engine[@]}" res://tests/network.gd -- --expect-quick --join=127.0.0.1 --room="$room" >"$guest_log" 2>&1 || result=1
wait "$host_pid" || result=1
trap - EXIT
for log in "$host_log" "$guest_log"; do
    check_log "$log"
    grep -H -E '^NETWORK frames=[1-9][0-9]* motion=true catches=1$' "$log" || result=1
done
[[ $result == 0 ]] || fail "Network test failed. See $host_log and $guest_log"
