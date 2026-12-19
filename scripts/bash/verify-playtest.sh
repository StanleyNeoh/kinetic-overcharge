#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
cd "$ROOT"
for script in scripts/bash/*.sh scripts/powershell/*.ps1; do
    name=${script##*/}
    name=${name%.*}
    [[ -f scripts/bash/$name.sh && -f scripts/powershell/$name.ps1 ]] || fail "Missing counterpart for $script"
done
bash scripts/bash/setup-godot.sh
bash scripts/bash/run-tests.sh negative scene movement network offline controls gamepad signal webrtc team-network
bash scripts/bash/release.sh both
bash scripts/bash/check-packages.sh
if [[ $HOST_PLATFORM == macos ]]; then bash scripts/bash/build.sh macos; fi
bash scripts/bash/run-tests.sh server packets
echo "Desktop pair verified on $HOST_PLATFORM. Check native gameplay separately."
