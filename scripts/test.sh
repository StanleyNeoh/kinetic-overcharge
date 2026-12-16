#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
[[ $# == 0 || ( $# == 1 && $1 == --movement-only ) ]] || fail "Usage: $0 [--movement-only]"
import_game
logs="$BUILD/logs"
engine=("$GODOT" --headless --path "$ROOT/game" --script)
run_checked "$logs/movement.log" "${engine[@]}" res://tests/run.gd
grep -E '^COMPLETE [1-9][0-9]* checks, 0 failures$' "$logs/movement.log" || fail "Missing movement pass marker. See $logs/movement.log"
run_checked "$logs/loss.log" "${engine[@]}" res://tests/loss.gd
grep -qx "LOSS failures=0" "$logs/loss.log" || fail "Missing loss pass marker."
if [[ ${1:-} == --movement-only ]]; then exit 0; fi

# Wait for the actual listen event. Both processes have a bounded lifetime.
room="test-$RANDOM-$RANDOM"
host_log="$logs/host.log"
guest_log="$logs/guest.log"
: > "$host_log"
timeout -k 3s 25s "${engine[@]}" res://tests/network.gd -- --host --room="$room" >"$host_log" 2>&1 &
host_pid=$!
trap 'kill "$host_pid" 2>/dev/null || true' EXIT
wait_for_host "$host_pid" "$host_log"
result=0
timeout -k 3s 25s "${engine[@]}" res://tests/network.gd -- --join=127.0.0.1 --room="$room" >"$guest_log" 2>&1 || result=1
wait "$host_pid" || result=1
trap - EXIT
for log in "$host_log" "$guest_log"; do
    check_log "$log"
    grep -H -E '^NETWORK frames=[1-9][0-9]* motion=true catches=1$' "$log" || result=1
done
[[ $result == 0 ]] || fail "Network test failed. See $host_log and $guest_log"

# Repeat with both pilots joining a dedicated authority.
server_log="$logs/dedicated.log"
: > "$server_log"
timeout -k 3s 25s "${engine[@]}" res://tests/network.gd -- --server --room="$room" >"$server_log" 2>&1 &
host_pid=$!
trap 'kill "$host_pid" 2>/dev/null || true' EXIT
wait_for_host "$host_pid" "$server_log"
clients=()
for n in 1 2; do
    timeout -k 3s 25s "${engine[@]}" res://tests/network.gd -- --dedicated-test --join=127.0.0.1 --room="$room" >"$logs/pilot$n.log" 2>&1 &
    clients+=("$!")
done
for pid in "${clients[@]}" "$host_pid"; do wait "$pid" || result=1; done
trap - EXIT
check_log "$server_log"
grep -qx 'SERVER catches=1' "$server_log" || result=1
for log in "$logs/pilot1.log" "$logs/pilot2.log"; do
    check_log "$log"
    grep -H -E '^NETWORK frames=[1-9][0-9]* motion=true catches=1$' "$log" || result=1
done
[[ $result == 0 ]] || fail "Dedicated catch failed. See $logs"
