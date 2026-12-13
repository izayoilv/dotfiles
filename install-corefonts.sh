#!/usr/bin/env bash
set -euo pipefail

# Installs the Microsoft Core Fonts for the Web pack into the user font
# directory. No root or rpm-ostree layer required.
# The fonts are proprietary freeware; see the corefonts project for terms.

FONT_DIR="$HOME/.local/share/fonts/corefonts"
BASE_URL="https://sourceforge.net/projects/corefonts/files/the%20fonts/final"
declare -A SHA256=(
    [andale32.exe]="0524fe42951adc3a7eb870e32f0920313c71f170c859b5f770d82b4ee111e970"
    [arial32.exe]="85297a4d146e9c87ac6f74822734bdee5f4b2a722d7eaa584b7f2cbf76f478f6"
    [arialb32.exe]="a425f0ffb6a1a5ede5b979ed6177f4f4f4fdef6ae7c302a7b7720ef332fec0a8"
    [comic32.exe]="9c6df3feefde26d4e41d4a4fe5db2a89f9123a772594d7f59afd062625cd204e"
    [courie32.exe]="bb511d861655dde879ae552eb86b134d6fae67cb58502e6ff73ec5d9151f3384"
    [georgi32.exe]="2c2c7dcda6606ea5cf08918fb7cd3f3359e9e84338dc690013f20cd42e930301"
    [impact32.exe]="6061ef3b7401d9642f5dfdb5f2b376aa14663f6275e60a51207ad4facf2fccfb"
    [times32.exe]="db56595ec6ef5d3de5c24994f001f03b2a13e37cee27bc25c58f6f43e8f807ab"
    [trebuc32.exe]="5a690d9bb8510be1b8b4fe49f1f2319651fe51bbe54775ddddd8ef0bd07fdac9"
    [verdan32.exe]="c1cb61255e363166794e47664e2f21af8e3a26cb6346eb8d2ae2fa85dd5aad96"
    [webdin32.exe]="64595b5abc1080fba8610c5c34fab5863408e806aafe84653ca8575bed17d75a"
)

die() {
    echo "error: $*" >&2
    exit 1
}

for cmd in curl 7z fc-cache sha256sum; do
    command -v "$cmd" >/dev/null 2>&1 || die "$cmd is required"
done

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

mkdir -p "$FONT_DIR"
for archive in "${!SHA256[@]}"; do
    echo "Downloading $archive..."
    curl --proto '=https' --tlsv1.2 -fsSL --retry 3 "$BASE_URL/$archive/download" -o "$tmpdir/$archive"

    actual="$(sha256sum "$tmpdir/$archive" | awk '{print $1}')"
    [ "$actual" = "${SHA256[$archive]}" ] || die "checksum mismatch for $archive"

    mkdir -p "$tmpdir/extract/$archive"
    7z x -y -o"$tmpdir/extract/$archive" "$tmpdir/$archive" >/dev/null

    while IFS= read -r -d '' font; do
        install -m 0644 "$font" "$FONT_DIR/$(basename "$font")"
    done < <(find "$tmpdir/extract/$archive" -type f -iname '*.ttf' -print0)
done

echo "Rebuilding font cache..."
fc-cache -f >/dev/null 2>&1 || true

echo "Installed Microsoft Core Fonts into $FONT_DIR"
for family in "Times New Roman" "Arial" "Courier New" "Verdana" "Georgia"; do
    printf '  %-16s ' "$family"
    fc-match "$family"
done
