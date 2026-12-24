#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh"
mode=
web=false
for arg in "$@"; do
    case $arg in
        --web) web=true ;;
        --editor-only|--install-only)
            [[ -z $mode ]] || fail "Choose one setup mode."
            mode=$arg ;;
        *) fail "Usage: $0 [--editor-only|--install-only] [--web]" ;;
    esac
done
[[ $HOST_PLATFORM == macos || $(uname -sm) == 'Linux x86_64' ]] || fail "Use macOS or Linux x86-64."
require_commands unzip "$checksum" "$archive_checksum" mktemp install
mkdir -p "$TOOLS"
stage=$(mktemp -d "$TOOLS/install.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
# Optional unprivileged fallback for minimal Ubuntu 24.04 containers.
if [[ $HOST_PLATFORM == linux && ${KO_LOCAL_FONTS:-0} == 1 && ! -s $TOOLS/fonts/etc/fonts/fonts.conf ]]; then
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
    printf '%s  %s\n' "$sha" "$archive" | "$archive_checksum" --check - || fail "Checksum mismatch for $name"
}

if [[ $HOST_PLATFORM == linux ]]; then
    editor_sha=282e94c68452b889e85f8ce42bc08ddc3bab8fce0633c567ddd4856c02e1942a
    if [[ ! -f $GODOT ]] || ! echo "$editor_sha  $GODOT" | sha256sum --check --status; then
        fetch "$editor.zip" 3b56f9fe8f0ea24c9af9ed820d6f7897664aef4aa0fba5fa8cfc2ed6022782bba1a7a1ca69b940e680b0e942b3e154c651db1609c9eb9c96f31f2fad8352193b
        unzip -q "$archive" "$editor" -d "$stage"
        install -m 755 "$stage/$editor" "$GODOT"
    elif [[ ! -x $GODOT ]]; then
        chmod +x "$GODOT"
    fi
fi
check_editor
echo "Godot $VERSION ready at $GODOT"
if $web || [[ -z $mode ]]; then
    manifest="$ROOT/v2/tooling/shared/templates.sha256"
    if $web; then manifest="$ROOT/v2/tooling/shared/web.sha256"; fi
    mkdir -p "$TEMPLATES"
    if ! (cd "$TEMPLATES" && "$checksum" --status --strict -c "$manifest"); then
        files=()
        while read -r hash file; do
            [[ $file =~ ^[a-z0-9_]+[a-z0-9_.]*$ ]] || fail "Invalid template manifest"
            files+=("$file")
        done < "$manifest"
        (( ${#files[@]} )) || fail "Empty template manifest"
        fetch "$templates" 1a9f118018565249d83751c9278940b08c1c00bf5c02951a55741a122cefed497fe7178832ec3818b3887f7adab03b0e4f07b0526080325292d2a08679f7e307
        unzip -qj "$archive" "${files[@]/#/templates/}" -d "$stage"
        (cd "$stage" && "$checksum" --strict -c "$manifest")
        for part in "${files[@]}"; do
            install -m 755 "$stage/$part" "$TEMPLATES/$part"
        done
    fi
    echo "Export templates ready at $TEMPLATES"
fi
if [[ $mode == --install-only ]]; then exit 0; fi
import_game
echo "Ink imported. See v2/game/README.md for verification commands."
