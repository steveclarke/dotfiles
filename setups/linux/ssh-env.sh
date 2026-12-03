source "${HOME}"/.dotfilesrc
source "${DOTFILES_DIR}"/lib/dotfiles.sh

# Make `ssh host <command>` and Herdr's core (started from an SSH session) find
# mise's tools, Linuxbrew and ~/.local/bin, as on the Arch machines
# (setups/arch/ssh-env.sh). Such commands read no startup file, so PATH comes
# only from pam_env. Ubuntu's sshd runs pam_env twice and the second pass
# re-reads /etc/security/pam_env.conf after /etc/environment, so a PATH line
# there wins. Login shells are unchanged: .bash_profile builds the same order.

conf=/etc/security/pam_env.conf
[[ -f $conf ]] || return 0 2>/dev/null || exit 0

path='@{HOME}/.local/share/mise/shims:/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin:@{HOME}/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin'
line="PATH            DEFAULT=${path}"

grep -qxF "$line" "$conf" && { return 0 2>/dev/null || exit 0; }

config_banner "mise-first PATH for ssh commands"
sudo cp "$conf" "${conf}.bak-ssh-env"
sudo sed -i -E '/^PATH[[:space:]]/d' "$conf"
echo "$line" | sudo tee -a "$conf" >/dev/null
