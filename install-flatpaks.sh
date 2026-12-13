#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
APPS="$DOTFILES_DIR/packages/flatpak-apps.txt"

require() {
    command -v "$1" >/dev/null 2>&1 || { echo "$1 is required" >&2; exit 1; }
}

require flatpak

flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

while IFS= read -r app; do
    app="${app%%#*}"
    app="$(printf '%s' "$app" | sed 's/[[:space:]]*$//')"
    case "$app" in
        '') continue ;;
    esac
    echo "Installing $app..."
    flatpak install -y flathub "$app"
done < "$APPS"

echo "Installed Flatpak applications:"
flatpak list --app --columns=application,version
