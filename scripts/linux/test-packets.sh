#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
check_editor
require_commands timeout stdbuf cmp
cmp "$BUILD/windows/KineticOvercharge.pck" "$BUILD/linux/KineticOvercharge.pck" || fail "Build a matching desktop pair first."
logs="$BUILD/logs/packets"
mkdir -p "$logs"
XDG_DATA_HOME=$(mktemp -d "$BUILD/.packets.XXXXXXXX")
pids=()
cleanup() {
    for pid in "${pids[@]}"; do kill "$pid" 2>/dev/null || true; done
    rm -rf -- "$XDG_DATA_HOME"
}
trap cleanup EXIT
run_trial() {
    local mode=$1
    local -a expectation=()
    if [[ $mode == *-safe ]]; then expectation=(--expect-safe); fi
    shift
    room="trial-$RANDOM-$RANDOM"
    host="$logs/$mode-host.log"
    : > "$host"
    timeout -k 2s 35s stdbuf -oL "$BUILD/linux/KineticOvercharge.x86_64" --headless -- --server "--room=$room" "$@" >"$host" 2>&1 &
    server=$!
    pids=("$server")
    wait_for_host "$server" "$host"
    client=(timeout -k 2s 25s "$GODOT" --headless --main-pack "$BUILD/windows/KineticOvercharge.pck" --script "$ROOT/scripts/linux/packet_trial.gd" -- "--room=$room" "${expectation[@]}")
    first="$logs/$mode-observer.log"
    second="$logs/$mode-pilot.log"
    "${client[@]}" --observer --join=127.0.0.1 >"$first" 2>&1 &
    observer=$!
    pids+=("$observer")
    for i in {1..100}; do
        if grep -qx 'Connected' "$first"; then break; fi
        sleep 0.05
    done
    grep -qx 'Connected' "$first" || { cat "$first"; fail "Observer failed to join"; }
    "${client[@]}" "--${mode%%-*}" >"$second" 2>&1 || { cat "$second"; fail "Moving pilot failed"; }
    wait "$observer" || { cat "$first"; fail "Observer failed"; }
    kill "$server"
    wait "$server" || true
    pids=()
    for file in "$host" "$first" "$second"; do
        check_log "$file"
        grep '^CHASE ' "$file" > "$file.events"
        cmp "$host.events" "$file.events"
    done
    for file in "$first" "$second"; do grep -H '^TRIAL ' "$file"; done
    grep '^LAND ' "$second" > "$second.landing"
}
run_trial clean
run_trial impaired
cmp "$logs/clean-pilot.log.landing" "$logs/impaired-pilot.log.landing"
run_trial clean-safe --no-impact
run_trial impaired-safe --no-impact
cmp "$logs/clean-safe-pilot.log.landing" "$logs/impaired-safe-pilot.log.landing"
echo 'Clean and impaired landings match. Both peers agree with the server.'
