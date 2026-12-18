#!/usr/bin/env bash
# Loaded by build.sh. Package the files from the validated export directory.
prepare_package() {
    if ! command -v zip >/dev/null && [[ -x $ROOT/.tools/linux/zip/usr/bin/zip ]]; then
        PATH="$ROOT/.tools/linux/zip/usr/bin:$PATH"
    fi
    checksum=sha256sum
    if [[ $OSTYPE == darwin* ]]; then checksum=gsha256sum; fi
    require_commands zip unzip "$checksum" sed
    arch=x86_64
    if [[ $platform == macos ]]; then arch=universal; fi
    version=""
    archive="KineticOvercharge-$platform.zip"
    destination="$BUILD"
    if [[ $1 == --release ]]; then
        version=$(tr -d '\r' < "$ROOT/game/project.godot" | sed -nE 's/^config\/version="([0-9]+\.[0-9]+\.[0-9]+)"$/\1/p')
        [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'Set config/version in game/project.godot to a version such as "1.0.0".'
        destination="$BUILD/releases"
        archive="KineticOvercharge-v$version-$platform-$arch.zip"
    fi
    output="$BUILD/$platform"
    if $stock; then
        archive="${archive%.zip}-stock.zip"
        output="$output-stock"
    fi
}

package_build() {
    local revision
    run_checked "$logs/licenses.log" "$GODOT" --headless --path "$project" --script "$ROOT/scripts/shared/licenses.gd" -- "$stage/Godot-Licenses.txt"
    [[ -s $stage/Godot-Licenses.txt ]] || fail "Missing licence notices"
    # Keep the trial sheet usable outside the repository.
    sed 's|.scratch/private-playtest/trial.md|trial.md|g;s|\[WebRTC setup\](SETUP.md#webrtc-rooms)|the WebRTC rooms section of SETUP.md in the source repository|g' \
        "$ROOT/PLAY.md" > "$stage/PLAY.md"
    sed -E 's|\[([0-9]+)\]\(issues/[^)]+\)|ticket \1|g;s|../../SETUP.md#host-on-a-linux-vps|PLAY.md#two-pilots|g' \
        "$ROOT/.scratch/private-playtest/trial.md" > "$stage/trial.md"
    revision=$(git -C "$ROOT" describe --always --dirty 2>/dev/null || echo unknown)
    if [[ -n ${version:-} ]]; then
        printf 'Kinetic Overcharge v%s\n%s %s\nGodot %s\nRevision %s\n' \
            "$version" "$platform" "${arch/_/-}" "$("$GODOT" --headless --version)" "$revision" > "$stage/BUILD.txt"
    else
        printf 'Kinetic Overcharge • %s %s\nGodot %s\nRevision %s\n' "$platform" "${arch/_/-}" "$VERSION" "$revision" > "$stage/BUILD.txt"
    fi
    (
        cd "$stage"
        files=(LICENSE.* PLAY.md trial.md Godot-Licenses.txt BUILD.txt)
        if [[ $platform == macos ]]; then
            cp "$exe" "$archive"
        else
            files+=("$exe" "$pack" "$runtime")
        fi
        zip -q "$archive" "${files[@]}"
        unzip -tq "$archive"
        "$checksum" "$archive" > "$archive.sha256"
        mkdir -p "$output" "$destination"
        if [[ $platform == macos ]]; then mv -f "$exe" "$output/"; fi
        for file in "${files[@]}"; do mv -f "$file" "$output/"; done
        mv -f "$archive" "$archive.sha256" "$destination/"
    )
    echo "Built $destination/$archive"
}
