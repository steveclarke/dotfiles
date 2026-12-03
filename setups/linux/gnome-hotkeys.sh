# GNOME desktops only (not WSL or a headless box).
if ! command -v gnome-shell >/dev/null 2>&1; then
  return 0 2>/dev/null || exit 0
fi

# TODO: These don't seem to work on Ubuntu 24.04. Seetting them manually in the
# settings GUI works for now.
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-1 "['<Super>1']"
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-2 "['<Super>2']"
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-3 "['<Super>3']"

gsettings set org.gnome.settings-daemon.plugins.media-keys terminal "['<Super>e']"
