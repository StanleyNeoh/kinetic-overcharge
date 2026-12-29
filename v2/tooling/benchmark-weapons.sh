#!/usr/bin/env bash
# Compare two Linux release builds. Run from the repository root.
source "$(dirname -- "$0")/../scripts/bash/common.sh"
[[ $HOST_PLATFORM == linux ]] || fail "This benchmark uses the Linux x86-64 template."
require_commands git tar sed cmp node timeout sha256sum find sort xargs
check_editor
[[ -f $TEMPLATES/linux_release.x86_64 ]] || fail "Run bash v2/scripts/bash/setup-godot.sh first."
baseline=$(git -C "$ROOT" rev-parse --verify --end-of-options "${1:-567f919}^{commit}")
blocks=${2:-4}
[[ $blocks =~ ^[1-9][0-9]*$ ]] || fail "Expected a positive number of four-launch blocks."
pin=()
if [[ -n ${KO_BENCH_CPUS:-} ]]; then
    require_commands taskset
    pin=(taskset -c "$KO_BENCH_CPUS")
    "${pin[@]}" true || fail "Invalid KO_BENCH_CPUS."
fi
export KO_V2_ART="$ROOT/v2/concepts/round-2"
mkdir -p "$BUILD/v2-game/weapon-perf"
work=$(mktemp -d "$BUILD/v2-game/weapon-perf/compare.XXXXXXXX")
log="$work/runs.log"
echo "Working directory $work"
printf 'BASELINE %s\nBLOCKS %s\n' "$baseline" "$blocks" >"$log"
mkdir -p "$work"/{before,after}/game
git -C "$ROOT" archive "$baseline:v2/game" | tar -xf - -C "$work/before/game"
tar -C "$GAME" --exclude=.godot -cf - . | tar -xf - -C "$work/after/game"

for build in before after; do
    echo "Building $build"
    out="$work/$build"
    game="$out/game"
    # Only the two copies get the benchmark entry point. The export preset
    # excludes tests, so copy the same current fixture to the root of each.
    cp "$work/after/game/tests/weapon_performance.gd" "$game/weapon_bench.gd"
    sed 's@res://tests/weapon_performance.gd@res://weapon_bench.gd@' \
        "$work/after/game/tests/weapon_performance.tscn" >"$game/weapon_bench.tscn"
    sed -i 's@^run/main_scene="res://main.tscn"@run/main_scene="res://weapon_bench.tscn"@' "$game/project.godot"
    grep -q '^run/main_scene="res://weapon_bench.tscn"' "$game/project.godot" || fail "Unexpected entry point."
    # Identify the staged game, including the fixture, before Godot import.
    digest=$(cd "$game" && find . -type f ! -path './tests/*' -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum)
    printf 'GAME %s %s\n' "$build" "${digest%% *}" >>"$log"
    run_checked "$out/import.log" "$GODOT" --headless --path "$game" --import
    run_checked "$out/export.log" "$GODOT" --headless --path "$game" --export-release Linux "$out/bench.x86_64"
    chmod +x "$out/bench.x86_64"
done

launch() (
    local label=$1 build=$2
    shift 2
    local out="$work/$build" profile="$work/$label-$build"
    mkdir -p "$profile"
    export XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache"
    echo "RUN $label $build" | tee -a "$log"
    run_checked "$profile/output.log" "${pin[@]}" "$out/bench.x86_64" --headless --fixed-fps 60 -- "$@"
    grep -qx 'WEAPON PERFORMANCE COMPLETE 6' "$profile/output.log" || fail "Incomplete $label $build"
    cat "$profile/output.log" >>"$log"
)

# Trace I/O and the full byte comparison never run during the timed series.
for build in before after; do launch trace "$build" --trace="$work/$build/trace.bin"; done
cmp "$work/before/trace.bin" "$work/after/trace.bin"
trace=$(sha256sum "$work/after/trace.bin")
printf 'MATCH %s %s\n' "$(stat -c %s "$work/after/trace.bin")" "${trace%% *}" | tee -a "$log"
run=0
for ((i=0; i<blocks; i++)); do
    for build in before after after before; do
        ((++run))
        launch "$run" "$build"
    done
done
node "$ROOT/v2/tooling/compare-weapons.mjs" "$log"
