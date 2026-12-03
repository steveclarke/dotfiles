# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/steve/.docker/bin"
# End of Docker Desktop section.

# Login-shell startup, read by `bash -lc` — which is how process-compose and
# other dev stacks shell out (zsh is the interactive shell, but the stacks use
# bash). This is the bash twin of configs/zsh/.zshenv.
#
# macOS `/usr/libexec/path_helper` (run from /etc/profile in any login shell)
# front-loads the system dirs onto PATH, so /usr/bin/ruby (system 2.6) shadows
# the mise-managed toolchain. Keep the mise shims ahead of it so dev-stack and
# agent processes resolve repo-managed Ruby/Node/etc. This runs after
# /etc/profile, so the prepend wins.

# ~/.local/bin (ud, out, hc, mise on Ubuntu). Ubuntu's ~/.profile adds it, but
# bash skips ~/.profile when this file exists.
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) PATH="$HOME/.local/bin:$PATH" ;;
esac

# Linuxbrew, where Ubuntu and WSL machines get outport and process-compose.
# ~/.bashrc loads it for interactive shells only, so `bash -lc` needs it here.
# Loaded before the shims block below, which keeps mise's shims first.
if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

_mise_shims="$HOME/.local/share/mise/shims"
if [[ -d "$_mise_shims" ]]; then
  # Move shims to the FRONT — remove any existing occurrence, then prepend — so
  # it wins even when an inherited PATH already lists it after /usr/bin.
  PATH=":${PATH}:"
  PATH="${PATH//:${_mise_shims}:/:}"
  PATH="${PATH#:}"
  PATH="${PATH%:}"
  PATH="${_mise_shims}:${PATH}"
  export PATH
fi
unset _mise_shims

# Docker Desktop CLI plugins (appended; Docker Desktop keeps trying to add this)
if [[ -d "$HOME/.docker/bin" ]]; then
  case ":$PATH:" in
    *":$HOME/.docker/bin:"*) ;;
    *) export PATH="$PATH:$HOME/.docker/bin" ;;
  esac
fi

# For interactive login shells, load the normal interactive config.
if [[ $- == *i* && -f "$HOME/.bashrc" ]]; then
  source "$HOME/.bashrc"
fi
# Rust/cargo on PATH. Appended by rustup, guarded by hand: this file is shared
# across machines and sourcing a missing .cargo/env breaks shell startup.
[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# gog keeps its Google token in a file keyring on Linux; this unlocks it without a desktop
# prompt. The password file is per machine and never in this repo (Hugo docs/gws-cli.md).
[[ -r "$HOME/.config/gogcli/keyring-password" ]] && export GOG_KEYRING_PASSWORD="$(<"$HOME/.config/gogcli/keyring-password")"
