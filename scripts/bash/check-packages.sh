#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
if [[ ${1:-} != --legacy ]]; then
    check_editor
    cd "$ROOT"
    revision=$(git describe --always --dirty 2>/dev/null || echo unknown)
    exec "$GODOT" --headless --script "$ROOT/tooling/shared/check_packages.gd" -- "$ROOT" "$revision"
fi
cd "$BUILD"
stage=$(mktemp -d "$BUILD/.check.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
for platform in linux windows; do
    archive="KineticOvercharge-$platform.zip"
    "$checksum" -c "$archive.sha256"
    unzip -q "$archive" -d "$stage/$platform"
    (
        cd "$stage/$platform"
        ext=exe
        lib=dll
        if [[ $platform == linux ]]; then ext=x86_64; lib=so; fi
        runtime="libwebrtc_native.$platform.template_release.x86_64.$lib"
        addon="$ROOT/game/addons/webrtc_native"
        cmp "$runtime" "$addon/lib/$runtime"
        for notice in "$addon"/LICENSE.*; do cmp "$notice" "${notice##*/}"; done
        cmp "KineticOvercharge.$ext" "$BUILD/$platform/KineticOvercharge.$ext"
        cmp KineticOvercharge.pck "$BUILD/$platform/KineticOvercharge.pck"
        for file in KineticOvercharge.pck BUILD.txt Godot-Licenses.txt PLAY.md trial.md; do
            [[ -s $file ]] || fail "Missing $file in $archive"
        done
        grep -Fq '(trial.md)' PLAY.md || fail "Missing trial link in $archive"
        grep -Fx "Revision $(git -C "$ROOT" describe --always --dirty)" BUILD.txt
        grep -Fx "Godot $VERSION" BUILD.txt
    )
done
cmp "$stage/linux/KineticOvercharge.pck" "$stage/windows/KineticOvercharge.pck"
"$checksum" "$stage/linux/KineticOvercharge.pck"
