typeset -U path
path=(
    "$HOME/.proto/shims"
    "$HOME/.proto/bin"
    "$HOME/.cargo/bin"
    "$HOME/.local/bin"
    "$HOME/.nix-profile/bin"
    "$HOME/.android/bin"
    "$HOME/go/bin"
    "$HOME/.bun/bin"
    "$HOME/.local/share/npm/bin"
    "$HOME/.local/share/pnpm/bin"
    "$HOME/.TinyTeX/bin/x86_64-linux"
    "$HOME/.TinyTeX/bin/aarch64-linux"
    "$HOME/.plenv/bin"
    "$HOME/.plenv/shims"
    "$HOME/perl5/bin"
    "$HOME/.dotnet"
    "$HOME/.dotnet/tools"
    $path
)

export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PERL5LIB="$HOME/perl5/lib/perl5${PERL5LIB:+:$PERL5LIB}"
export DOTNET_ROOT="$HOME/.dotnet"
export PATH

export PROTO_HOME="$HOME/.proto"
export NPM_CONFIG_PREFIX="$HOME/.local/share/npm"
export PNPM_HOME="$HOME/.local/share/pnpm"

if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -S "$XDG_RUNTIME_DIR/podman/podman.sock" ]; then
    export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
fi

if [ -L "$HOME/.proto/bin/java" ]; then
    _java_bin="$(readlink -f "$HOME/.proto/bin/java")"
    export JAVA_HOME="${_java_bin%/bin/java}"
    unset _java_bin
fi

if [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi
