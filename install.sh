#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)-$$"

backup() {
    local dest="$1"
    [ -e "$dest" ] || [ -L "$dest" ] || return 0
    [ -L "$dest" ] && return 0
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/$(basename "$dest")"
    echo "Backed up $dest -> $BACKUP_DIR/"
}

link() {
    local source="$1"
    local dest="$2"
    backup "$dest"
    rm -rf "$dest"
    ln -sfn "$source" "$dest"
}

copy() {
    local source="$1"
    local dest="$2"
    backup "$dest"
    rm -f "$dest"
    cp -p "$source" "$dest"
}

render() {
    local source="$1"
    local dest="$2"
    backup "$dest"
    rm -f "$dest"
    sed "s|@HOME@|${HOME//&/\\&}|g" "$source" > "$dest"
}

link "$DOTFILES_DIR/home/.gitconfig"        "$HOME/.gitconfig"
link "$DOTFILES_DIR/home/.zshenv"           "$HOME/.zshenv"
link "$DOTFILES_DIR/home/.profile"          "$HOME/.profile"
link "$DOTFILES_DIR/home/.bash_profile"     "$HOME/.bash_profile"
link "$DOTFILES_DIR/home/.bashrc"           "$HOME/.bashrc"
link "$DOTFILES_DIR/home/.npmrc"            "$HOME/.npmrc"
link "$DOTFILES_DIR/home/.commitlintrc.json" "$HOME/.commitlintrc.json"

mkdir -p "$HOME/.proto" "$HOME/.config/uv" "$HOME/.gradle" "$HOME/.config/git"
link "$DOTFILES_DIR/config/proto/.prototools" "$HOME/.proto/.prototools"
link "$DOTFILES_DIR/config/git/template" "$HOME/.config/git/template"
link "$DOTFILES_DIR/config/uv/uv.toml"        "$HOME/.config/uv/uv.toml"
link "$DOTFILES_DIR/config/gradle/gradle.properties" "$HOME/.gradle/gradle.properties"

link "$DOTFILES_DIR/config/nvim"       "$HOME/.config/nvim"
link "$DOTFILES_DIR/config/zsh"        "$HOME/.config/zsh"
link "$DOTFILES_DIR/config/starship"   "$HOME/.config/starship"
link "$DOTFILES_DIR/config/sheldon"    "$HOME/.config/sheldon"
link "$DOTFILES_DIR/config/fastfetch"  "$HOME/.config/fastfetch"
link "$DOTFILES_DIR/config/ghostty"    "$HOME/.config/ghostty"
mkdir -p "$HOME/.config/fontconfig"
link "$DOTFILES_DIR/config/fontconfig/fonts.conf" "$HOME/.config/fontconfig/fonts.conf"
bat_config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/bat"
mkdir -p "$bat_config_dir"
link "$DOTFILES_DIR/config/bat/config" "$bat_config_dir/config"

mkdir -p "$HOME/.config/environment.d"
link "$DOTFILES_DIR/config/environment.d/99-ssh-auth-sock.conf" "$HOME/.config/environment.d/99-ssh-auth-sock.conf"

mkdir -p "$HOME/.config/opencode"
render "$DOTFILES_DIR/config/opencode/opencode.json"  "$HOME/.config/opencode/opencode.json"
copy "$DOTFILES_DIR/config/opencode/cli.json"        "$HOME/.config/opencode/cli.json"
link "$DOTFILES_DIR/config/opencode/agents"          "$HOME/.config/opencode/agents"
link "$DOTFILES_DIR/config/opencode/commands"        "$HOME/.config/opencode/commands"
link "$DOTFILES_DIR/config/opencode/skills"          "$HOME/.config/opencode/skills"
link "$DOTFILES_DIR/config/opencode/plugins"         "$HOME/.config/opencode/plugins"
link "$DOTFILES_DIR/config/opencode/instructions"    "$HOME/.config/opencode/instructions"

echo "Dotfiles installed successfully."
