source "${HOME}"/.dotfilesrc
source "${DOTFILES_DIR}"/lib/dotfiles.sh

# On WSL2 the clock follows Windows: WSL keeps the VM in step with the host.
# systemd-timesyncd, on in Ubuntu by default, sets it to NTP as well, and the
# two disagree by however far Windows' clock is off. Each sync then steps the
# clock back (on windesk, about a second every 32 seconds), so code that
# orders writes by the time they were made sees a later write as earlier.
# Windows keeps its own clock on NTP, so WSL's sync alone is enough.

grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null || { return 0 2>/dev/null || exit 0; }
systemctl is-enabled systemd-timesyncd >/dev/null 2>&1 || { return 0 2>/dev/null || exit 0; }

config_banner "Clock from Windows only (no systemd-timesyncd on WSL)"
sudo systemctl disable --now systemd-timesyncd
