#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
cd "$ROOT"
bash scripts/linux/setup-godot.sh
bash scripts/linux/run-tests.sh negative scene movement network offline controls gamepad signal webrtc team-network
bash scripts/linux/release.sh both
bash scripts/linux/check-packages.sh
bash scripts/linux/run-tests.sh server packets
echo "Desktop pair verified on Linux. Check native gameplay separately."
