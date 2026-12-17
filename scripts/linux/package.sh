#!/usr/bin/env bash
# Loaded by build.sh. Package the files from the validated export directory.
prepare_package() {
    if ! command -v zip >/dev/null && [[ -x $ROOT/.tools/linux/zip/usr/bin/zip ]]; then
        PATH="$ROOT/.tools/linux/zip/usr/bin:$PATH"
    fi
    require_commands zip unzip sha256sum sed
    version=""
    archive="KineticOvercharge-$platform.zip"
    destination="$BUILD"
    if [[ $1 == --release ]]; then
        version=$(sed -nE 's/^config\/version="([0-9]+\.[0-9]+\.[0-9]+)"\r?$/\1/p' "$ROOT/game/project.godot")
        [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'Set config/version in game/project.godot to a version such as "1.0.0".'
        destination="$BUILD/releases"
        archive="KineticOvercharge-v$version-$platform-x86_64.zip"
    fi
}

package_build() {
    local revision
    run_checked "$logs/licenses.log" "$GODOT" --headless --path "$ROOT/game" --script "$ROOT/scripts/shared/licenses.gd" -- "$stage/Godot-Licenses.txt"
    [[ -s $stage/Godot-Licenses.txt ]] || fail "Missing licence notices"
    # Keep the trial sheet usable outside the repository.
    sed 's|.scratch/private-playtest/trial.md|trial.md|g;s|\[WebRTC setup\](SETUP.md#webrtc-rooms)|the WebRTC rooms section of SETUP.md in the source repository|g' \
        "$ROOT/PLAY.md" > "$stage/PLAY.md"
    sed -E 's|\[([0-9]+)\]\(issues/[^)]+\)|ticket \1|g;s|../../SETUP.md#host-on-a-linux-vps|PLAY.md#two-pilots|g' \
        "$ROOT/.scratch/private-playtest/trial.md" > "$stage/trial.md"
    revision=$(git -C "$ROOT" describe --always --dirty 2>/dev/null || echo unknown)
    if [[ -n ${version:-} ]]; then
        printf 'Kinetic Overcharge v%s\n%s x86-64\nGodot %s\nRevision %s\n' \
            "$version" "$platform" "$("$GODOT" --headless --version)" "$revision" > "$stage/BUILD.txt"
    else
        printf 'Kinetic Overcharge • %s x86-64\nGodot %s\nRevision %s\n' "$platform" "$VERSION" "$revision" > "$stage/BUILD.txt"
    fi
    (
        cd "$stage"
        files=("$exe" "$pack" "$runtime" LICENSE.* PLAY.md trial.md Godot-Licenses.txt BUILD.txt)
        zip -q "$archive" "${files[@]}"
        unzip -tq "$archive"
        sha256sum "$archive" > "$archive.sha256"
        mkdir -p "$BUILD/$platform" "$destination"
        for file in "${files[@]}"; do mv -f "$file" "$BUILD/$platform/"; done
        mv -f "$archive" "$archive.sha256" "$destination/"
    )
    echo "Built $destination/$archive"
}
