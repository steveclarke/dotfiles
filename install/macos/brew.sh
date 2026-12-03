#!/usr/bin/env bash
source "${DOTFILES_DIR}"/lib/dotfiles.sh

if ! is_installed brew; then
  echo "ERROR: Homebrew not installed. Run prereq first."
  exit 1
fi

# Cache sudo credentials for packages that may require it
cache_sudo_credentials

# Install CLI packages from main Brewfile
installing_banner "Homebrew CLI packages"
if [[ -f "${DOTFILES_DIR}/Brewfile" ]]; then
  cd "${DOTFILES_DIR}" || exit
  brew_trust_brewfile_taps "${DOTFILES_DIR}/Brewfile"
  brew bundle --file=Brewfile
  cd - || exit
else
  echo "WARNING: No Brewfile found in ${DOTFILES_DIR}"
fi

# Install GUI applications from Brewfile.macos only if DOTFILES_INSTALL_GUI is true
if [ "${DOTFILES_INSTALL_GUI^^}" = "TRUE" ]; then
  installing_banner "Homebrew GUI applications"
  if [[ -f "${DOTFILES_DIR}/Brewfile.macos" ]]; then
    cd "${DOTFILES_DIR}" || exit
    brew bundle --file=Brewfile.macos
    cd - || exit
  else
    echo "WARNING: No Brewfile.macos found in ${DOTFILES_DIR}"
  fi
else
  echo "Skipping GUI applications (DOTFILES_INSTALL_GUI not set to true)"
fi

echo "Homebrew package installation complete!" 
