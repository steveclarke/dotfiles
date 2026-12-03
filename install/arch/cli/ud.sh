#!/usr/bin/env bash

# Allow running directly: bash install/arch/cli/ud.sh
if ! declare -F installing_banner &>/dev/null; then
  DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}"
  [[ -f "${HOME}/.dotfilesrc" ]] && source "${HOME}/.dotfilesrc"
  source "${DOTFILES_DIR}/lib/dotfiles.sh"
fi

_install_ud() (
  set -e
  installing_banner "ud"

  local tmpdir
  tmpdir=$(mktemp -d)
  local arch
  arch=$(uname -m)
  local go_arch="amd64"
  [[ "$arch" == "aarch64" ]] && go_arch="arm64"

  # Find latest CLI release from private repo (cli-v* tags, not app v* tags)
  local tag
  tag=$(gh release list --repo myunio/unio --limit 20 --json tagName --jq '[.[] | select(.tagName | startswith("cli-v"))][0].tagName')
  if [[ -z "$tag" ]]; then
    echo "ud: could not find a cli-v* release on myunio/unio (is gh authenticated?)" >&2
    rm -rf "$tmpdir"
    return 1
  fi
  local version=${tag#cli-v}

  # Skip if already at latest version
  if command -v ud &>/dev/null; then
    local current
    current=$(ud version 2>/dev/null | awk '{print $3}')
    if [[ "$current" == "$version" ]]; then
      success "ud ${version} already installed"
      rm -rf "$tmpdir"
      return 0
    fi
  fi

  gh release download "${tag}" --repo myunio/unio \
    --pattern "ud_${version}_linux_${go_arch}.tar.gz" \
    --dir "$tmpdir"

  tar xzf "${tmpdir}/ud_${version}_linux_${go_arch}.tar.gz" -C "$tmpdir"
  # ~/.local/bin and the per-user completion dirs, so no sudo is needed and
  # install.sh can run unattended.
  install -Dm755 "${tmpdir}/ud" "${HOME}/.local/bin/ud"
  install -Dm644 "${tmpdir}/completions/ud.bash" \
    "${HOME}/.local/share/bash-completion/completions/ud"
  install -Dm644 "${tmpdir}/completions/_ud" \
    "${HOME}/.local/share/zsh/site-functions/_ud"
  install -Dm644 "${tmpdir}/completions/ud.fish" \
    "${HOME}/.local/share/fish/vendor_completions.d/ud.fish"

  rm -rf "$tmpdir"
  success "ud ${version} installed"
)

_install_ud
