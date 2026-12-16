#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
[[ $# == 0 || ( $# == 1 && $1 == --editor-only ) ]] || fail "Usage: $0 [--editor-only]"
[[ $(uname -sm) == 'Linux x86_64' ]] || fail "Use Linux x86-64 or follow the manual setup in SETUP.md."
require_commands unzip sha512sum mktemp install
mkdir -p "$TOOLS"
stage=$(mktemp -d "$TOOLS/install.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
# Optional unprivileged fallback for minimal Ubuntu 24.04 containers.
if [[ ${KO_LOCAL_FONTS:-0} == 1 && ! -s $TOOLS/fonts/etc/fonts/fonts.conf ]]; then
    require_commands apt-get dpkg-deb curl
    apt-get --print-uris download fontconfig-config libfontconfig1 libfreetype6 libpng16-16t64 > "$stage/fonts.list"
    while read -r uri file bytes digest; do
        [[ $digest == SHA512:* ]] || fail "Expected a SHA512 digest from apt for $file"
        uri=${uri//\'/}
        curl -fsSL --retry 2 --proto '=https' "${uri/#http:/https:}" -o "$stage/package.deb"
        printf '%s  %s\n' "${digest#SHA512:}" "$stage/package.deb" | sha512sum -c -
        dpkg-deb -x "$stage/package.deb" "$stage/fonts"
    done < "$stage/fonts.list"
    mv "$stage/fonts" "$TOOLS/fonts"
    use_local_fonts
fi
base="https://github.com/godotengine/godot-builds/releases/download/$VERSION-stable"
editor="Godot_v$VERSION-stable_linux.x86_64"
templates="Godot_v$VERSION-stable_export_templates.tpz"

# Pinned from the official release SHA512-SUMS.txt. Verify local copies too.
fetch() {
    local name=$1 sha=$2
    if [[ -n ${KO_ARCHIVES:-} ]]; then
        archive="$KO_ARCHIVES/$name"
        [[ -f $archive ]] || fail "Missing $archive"
    else
        require_commands curl
        archive="$stage/$name"
        curl --fail --location --retry 3 --proto '=https' --output "$archive" "$base/$name"
    fi
    printf '%s  %s\n' "$sha" "$archive" | sha512sum --check - || fail "Checksum mismatch for $name"
}

if [[ ! -x $GODOT ]]; then
    fetch "$editor.zip" 5bccbed65a94b82c7c319fdb15719ee8113a6e503976cc54e16f1c61fe95f3d74e5e40b8449b5bb89ff7f424574c20af01a4f5ef08b389e4dc338b245185b0b9
    unzip -q "$archive" "$editor" -d "$stage"
    install -m 755 "$stage/$editor" "$GODOT"
fi
check_editor
echo "Godot $VERSION ready at $GODOT"
if [[ ${1:-} != --editor-only ]]; then
    files=(linux_release.x86_64 windows_release_x86_64.exe windows_release_x86_64_console.exe)
    for file in "${files[@]}"; do
        if [[ ! -s $TEMPLATES/$file ]]; then
            fetch "$templates" 8a65c73541184fbcf1a7afedb37c9c15ed0f3babdaafe36ff47ccc515548ac84bc7563ba5b94c253e6085b121ac608b7e03d35dfc0b2c8c690a646a8755b57e5
            unzip -qj "$archive" "${files[@]/#/templates/}" -d "$stage"
            mkdir -p "$TEMPLATES"
            for part in "${files[@]}"; do
                install -m 755 "$stage/$part" "$TEMPLATES/$part"
            done
            break
        fi
    done
    echo "Desktop release templates ready at $TEMPLATES"
fi
import_game
echo "Project imported. Run scripts/test.sh next."
