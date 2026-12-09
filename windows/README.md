# Windows

Windows gets a thin layer: the shell, the everyday tools, Claude Code and Codex.
Agents and builds run in a WSL2 Ubuntu distro on the Linux dotfiles, where the
toolchains (mise, Ruby, Docker) work as they do on Linux.

| File | What it does |
|------|--------------|
| `install.ps1` | Developer Mode, packages, links, git config, Claude Code and Codex |
| `winget-packages.json` | The package list, in `winget import` format (`winget export` writes the same) |
| `winget-packages-machine.json` | The command-line tools, installed for all users (`"Scope": "machine"`) |
| `powershell/profile.ps1` | PowerShell profile: `hugo`, the shell aliases, starship, zoxide |
| `wsl-agents.ps1` | Builds the WSL2 agents distro |
| `wsl-agents-setup.sh` | Root half of `wsl-agents.ps1`, run inside the distro |

## Set up a PC

In Windows PowerShell:

```powershell
winget install --id Git.Git -e
git clone https://github.com/steveclarke/dotfiles.git $HOME\.local\share\dotfiles
cd $HOME\.local\share\dotfiles
powershell -ExecutionPolicy Bypass -File windows\install.ps1
```

Then, for agents:

```powershell
powershell -ExecutionPolicy Bypass -File windows\wsl-agents.ps1
```

Each script asks for one Windows admin approval (UAC) and is safe to re-run.

## What `install.ps1` does

- Turns on Developer Mode.
- Links configs to this repo as stow does on Linux and macOS, in the elevated step:
  Windows refuses to let an elevated process (an SSH login to an admin account, an
  admin terminal) follow a symlink made without elevation ("untrusted mount point"),
  while links made elevated work at both levels. A re-run remakes any link not owned
  by Administrators.
- Links `claude/managed-settings.json` to `C:\Program Files\ClaudeCode\managed-settings.json`.
- Installs `winget-packages.json`, and `winget-packages-machine.json` (the command-line
  tools: rg, fd, jq, delta, lazygit, zoxide, op, bun) for all users in the elevated step,
  so their links in `C:\Program Files\WinGet\Links` work in admin sessions too.
  Packages already present are left at their version.
- Installs Claude Code with its native installer and Codex with npm, if missing.
- Adds `python3.exe` beside `python.exe`; otherwise `python3` is the Microsoft Store stub.
- Links the PowerShell profile (PowerShell 7 and Windows PowerShell 5.1 share it),
  `~/.config/starship.toml` and `%LOCALAPPDATA%\nvim`. A real file already there is
  kept as `<name>.pre-dotfiles`.
- Writes the git config from `~/.dotfilesrc`, as `setups/git.sh` and
  `setups/git-personal.sh` do, plus `core.longpaths` for paths over 260 characters.

Left out on purpose: the mise config (it builds Ruby and other toolchains, which
belong in WSL), the fish, zsh and tmux configs, and SSH keys (copied into WSL by
`wsl-agents.ps1`; on Windows they are set up by hand).

## What `wsl-agents.ps1` does

- Writes `~/.wslconfig` if there is none: 16 GB memory cap, mirrored networking, no
  idle shutdown.
- Installs Ubuntu 24.04 as `agents` under `%LOCALAPPDATA%\WSL\agents`.
- Inside it: the user with passwordless sudo, systemd, no Windows PATH, sshd on
  port 2222 with keys only, linger.
- Copies `~/.dotfilesrc` (with `DOTFILES_INSTALL_GUI=false`) and the primary SSH key
  from Windows, then runs the Linux dotfiles `install.sh`.
- Adds the Hyper-V firewall rule `WSL-agents-ssh` and the scheduled task `WSL agents`,
  which keeps the distro running from sign-in.

`-Name` and `-Port` build a second distro beside the first. Remove one with
`wsl --unregister <name>`, `Unregister-ScheduledTask "WSL <name>"` and, as admin,
`Remove-NetFirewallHyperVRule -Name WSL-<name>-ssh`.

Afterwards, by hand: `claude auth login` inside the distro, and add it to Herdr
from another machine.
