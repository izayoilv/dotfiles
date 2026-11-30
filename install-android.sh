#!/usr/bin/env bash
set -euo pipefail

# Installs the standalone Android CLI and platform-tools.
# SDK platform/build-tools are downloaded by AGP per project.
# Usage: ./install-android.sh [sdk-root]
# Default SDK root: $HOME/Android/Sdk

ANDROID_HOME="${1:-${ANDROID_HOME:-$HOME/Android/Sdk}}"
CLI_HOME="${ANDROID_CLI_HOME:-$HOME/.android}"
CLI_BIN="$CLI_HOME/bin/android"
# Command-line tools 23.0 (build 16111833). Bump this pin deliberately.
CMDTOOLS_URL="${CMDTOOLS_URL:-https://dl.google.com/android/repository/commandlinetools-linux-16111833_latest.zip}"

need() {
    command -v "$1" >/dev/null 2>&1 || { echo "$1 is required" >&2; exit 1; }
}

need curl
need unzip
need java

export ANDROID_HOME
mkdir -p "$ANDROID_HOME"

if [ ! -x "$CLI_BIN" ]; then
    echo "Installing Android CLI (standalone)..."
    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT

    curl -fsSL "$CMDTOOLS_URL" -o "$tmpdir/cmdtools.zip"
    unzip -q -o "$tmpdir/cmdtools.zip" -d "$tmpdir/cmdline-tools"

    # Required for AGP's SDK auto-download on later Gradle builds.
    if [ -x "$tmpdir/cmdline-tools/cmdline-tools/bin/sdkmanager" ]; then
        yes | "$tmpdir/cmdline-tools/cmdline-tools/bin/sdkmanager" \
            --sdk_root="$ANDROID_HOME" --licenses >/dev/null 2>&1 || true
    fi

    # The command-line tools 'android' binary is only a bootstrap; on first run
    # it installs the standalone CLI into ~/.android/bin/android-cli.
    "$tmpdir/cmdline-tools/cmdline-tools/bin/android" -V >/dev/null
    [ -x "$CLI_HOME/bin/android-cli" ] || {
        echo "Android CLI bootstrap failed" >&2
        exit 1
    }
    ln -sf "$CLI_HOME/bin/android-cli" "$CLI_BIN"
    rm -rf "$tmpdir/cmdline-tools"
fi

echo "Updating Android CLI..."
"$CLI_BIN" update

# Platform/build-tools are resolved from each project's compileSdk and
# buildToolsVersion. AGP downloads the matching packages on first build.
echo "Installing/updating platform-tools into $ANDROID_HOME..."
"$CLI_BIN" sdk install platform-tools
"$CLI_BIN" sdk update platform-tools

echo "Installed packages:"
"$CLI_BIN" sdk list

echo "Android CLI ready at $CLI_BIN"
echo "Gradle will download the project's SDK platform/build-tools on first build."
echo "ANDROID_HOME is exported by ~/.zshenv / ~/.profile"
