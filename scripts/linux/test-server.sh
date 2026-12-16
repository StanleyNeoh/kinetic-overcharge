#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
require_commands timeout
mkdir -p "$BUILD/logs"
cd "$BUILD/logs"
room="test-$RANDOM-$RANDOM"
: > server.log
timeout -k 3s 25s "$ROOT/scripts/linux/start-server.sh" "$room" >server.log 2>&1 &
server_pid=$!
trap 'kill "$server_pid" 2>/dev/null || true' EXIT
wait_for_host "$server_pid" server.log
clients=()
for n in 1 2; do
    timeout -k 3s 15s "$BUILD/linux/KineticOvercharge.x86_64" --headless --quit-after 150 \
        -- --join=127.0.0.1 "--room=$room" >"client$n.log" 2>&1 &
    clients+=("$!")
done
for pid in "${clients[@]}"; do wait "$pid" || fail "A client failed. See $PWD"; done
for file in client1.log client2.log; do
    check_log "$file"
    grep -qx 'Connected' "$file" || fail "No connection in $PWD/$file"
done
check_log server.log
[[ $(grep -cx 'Pilot joined' server.log) == 2 ]] || fail "Expected two joins. See $PWD/server.log"
echo "Both packaged clients joined the Linux server on loopback."
