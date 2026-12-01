#!/usr/bin/env bash
set -euo pipefail

# Installs Determinate Nix (multi-user) and the NixOS development tools.
# Run as your normal user; the installer invokes sudo for system changes.
# Target: Fedora Atomic with SELinux enabled.

NIXPKGS="github:NixOS/nixpkgs/nixos-26.05"
TOOLS=(
    # NixOS workflow
    deploy-rs
    nixos-anywhere
    nixos-generators
    nixd
    nixfmt
    statix
    deadnix
    # Build and store inspection
    nix-output-monitor
    nvd
    nix-tree
    nix-du
    # Binary cache
    cachix
    # Secrets tooling; pick sops-nix or agenix later
    sops
    age
    ssh-to-age
    # Learning and packaging helpers
    manix
    nix-init
)

need() {
    command -v "$1" >/dev/null 2>&1 || { echo "$1 is required" >&2; exit 1; }
}

need curl

if [ ! -e /nix/receipt.json ]; then
    echo "Installing Determinate Nix..."
    curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix |
        sh -s -- install --no-modify-profile --diagnostic-endpoint=""
else
    echo "Determinate Nix is already installed."
fi

# Load the multi-user daemon profile for this shell.
if [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    # shellcheck disable=SC1091
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
elif [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
    # shellcheck disable=SC1091
    . "$HOME/.nix-profile/etc/profile.d/nix.sh"
else
    echo "Nix profile not found after installation" >&2
    exit 1
fi

echo "Installing NixOS development tools from $NIXPKGS..."
PACKAGES=()
for tool in "${TOOLS[@]}"; do
    PACKAGES+=("$NIXPKGS#$tool")
done
nix profile install "${PACKAGES[@]}"

echo "Installed Nix tools:"
for tool in nix nixd deploy nixos-anywhere nixos-generate nixfmt statix deadnix nom nvd nix-tree nix-du cachix sops age ssh-to-age manix nix-init; do
    printf '  %-14s %s\n' "$tool" "$(command -v "$tool" || echo missing)"
done
