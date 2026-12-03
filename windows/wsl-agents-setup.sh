#!/usr/bin/env bash
#
# Root half of windows/wsl-agents.ps1, run inside the new distro in two phases:
#   bash wsl-agents-setup.sh base <user>
#   bash wsl-agents-setup.sh services <user> <ssh-port>
#
# base: the user (passwordless sudo, default login), systemd on, the Windows PATH
# kept out. The caller then restarts the distro: a fresh image boots without
# systemd, and openssh-server's install fails without it.
# services: sshd on <ssh-port> with keys only, and linger.
# Safe to re-run.

set -euo pipefail

phase="$1"
user="$2"

case "$phase" in
  base)
    id "$user" >/dev/null 2>&1 || useradd -m -s /bin/bash -G sudo "$user"
    echo "$user ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/$user"
    chmod 440 "/etc/sudoers.d/$user"

    cat > /etc/wsl.conf <<EOF
[boot]
systemd=true

[user]
default=$user

[interop]
appendWindowsPath=false
EOF
    ;;

  services)
    port="$3"
    if [ "$(ps -p 1 -o comm=)" != "systemd" ]; then
      echo "systemd is not running; restart the distro after the base phase" >&2
      exit 1
    fi

    # Written before openssh-server is installed: with mirrored networking the
    # distro shares Windows' ports, Windows' own sshd holds 22, and the package's
    # install fails starting sshd there. Ubuntu 24.04 socket-activates sshd and
    # takes the socket's port from this config, drop-ins included.
    mkdir -p /etc/ssh/sshd_config.d
    cat > /etc/ssh/sshd_config.d/10-agents.conf <<EOF
Port $port
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
EOF

    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q
    apt-get install -yq openssh-server git curl
    systemctl daemon-reload
    systemctl enable ssh.socket
    systemctl restart ssh.socket

    # Linger keeps the user's services (herdr-core) running with nobody logged in.
    loginctl enable-linger "$user"
    ;;

  *)
    echo "usage: $0 base <user> | services <user> <ssh-port>" >&2
    exit 2
    ;;
esac
