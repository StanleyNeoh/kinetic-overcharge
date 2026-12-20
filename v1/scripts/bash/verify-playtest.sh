#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
cd "$ROOT"
for script in v1/scripts/bash/*.sh v1/scripts/powershell/*.ps1; do
    name=${script##*/}
    name=${name%.*}
    [[ -f v1/scripts/bash/$name.sh && -f v1/scripts/powershell/$name.ps1 ]] || fail "Missing counterpart for $script"
done
bash v1/scripts/bash/setup-godot.sh
bash v1/scripts/bash/run-tests.sh negative scene movement network offline controls gamepad signal webrtc team-network
bash v1/scripts/bash/release.sh both
bash v1/scripts/bash/check-packages.sh
if [[ $HOST_PLATFORM == macos ]]; then bash v1/scripts/bash/build.sh macos; fi
bash v1/scripts/bash/run-tests.sh server packets
echo "Desktop pair verified on $HOST_PLATFORM. Check native gameplay separately."
