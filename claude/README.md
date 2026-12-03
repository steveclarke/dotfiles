# Claude Code settings

Claude Code's settings live in two files, deliberately split.

## `managed-settings.json` (this directory — shared)

Symlinked by `configs/stow.sh` to the system managed-settings path:

| Platform | Path |
|----------|------|
| macOS | `/Library/Application Support/ClaudeCode/managed-settings.json` |
| Linux | `/etc/claude-code/managed-settings.json` |
| Windows | `C:\Program Files\ClaudeCode\managed-settings.json`, linked by `windows/install.ps1` |

Those are root-owned directories, so the symlink is created with `sudo` (on Windows, with one admin approval).

This file holds only settings written by hand: permissions, hooks,
plugins, attribution, env. Claude Code never writes to it.

It lives outside `configs/` because stow packages mirror `$HOME`, and this file
does not go into `$HOME` — same reason `omarchy-plugins/` sits outside.

## `~/.claude/settings.json` (machine-local — NOT in this repo)

A real file on each machine. Claude Code writes here whenever you change
something in the UI: effort level, theme, model, the auto mode environment
survey. That survey describes the machine's infrastructure — internal
hostnames, trusted repos, where sensitive data lives — which is why it must
never land in this repo. **This repo is public.**

## Migrating a machine

```
cp -L ~/.claude/settings.json /tmp/claude-settings-backup.json   # snapshot first
cd ~/.local/share/dotfiles && git pull
dotfiles up                                                       # prompts for sudo
```

The pull deletes `configs/claude/.claude/settings.json`, so it will abort if that
machine's Claude Code wrote into the tracked file:

```
git checkout -- configs/claude/.claude/settings.json
git pull
```

That's safe — you have the snapshot, and the migration recovers the committed
version from git history regardless. It also writes its own backup to
`~/.claude/settings.json.pre-split.<timestamp>` (mode 600) before touching
anything.

Settings are recovered from the last committed version, so a theme or effort
level that only ever existed in that machine's UI comes back at the committed
value. Restore from the snapshot by editing `~/.claude/settings.json` directly.

`dotfiles stow` creates the managed symlink itself and will prompt for your sudo
password. Don't run the underlying `sudo ln` by hand — there's no need, and doing
it manually makes it look like the tooling is broken when it isn't.

Pull everything before stowing, and stow once. Stowing against a half-pulled repo
just means doing it again.

Verify:

```
ls -l ~/.claude/settings.json    # must NOT be a symlink
readlink "/Library/Application Support/ClaudeCode/managed-settings.json"   # macOS
readlink /etc/claude-code/managed-settings.json                            # Linux
claude plugin list               # plugins should be enabled
```

`enabledPlugins` is only ever set in the managed file, so plugins showing as
enabled means the managed file is being read.

Two verification traps, both of which produced wrong answers during the rollout:

- **`claude auto-mode config` does not show merged settings.** It prints the auto
  mode classifier's own rule text. `permissions`, `statusLine`, and `spinnerVerbs`
  never appear in it, so grepping for them returns nothing whether or not the
  managed file loaded. Fine as a "runs without erroring" smoke test, useless as
  proof.
- **`claude plugin list` reports `Scope:` inconsistently.** It showed `managed` on
  one machine and `user` on another with an identical setup. Judge by whether the
  plugins are enabled, not by the scope label.

`claude config list` is not a subcommand — it drops into an interactive session.
Don't script against it.

## The one rule

**Never put a key in `managed-settings.json` that Claude Code writes at
runtime.** Managed settings are the highest precedence and cannot be overridden
by anything, including CLI flags. If `effortLevel` is in the managed file, you
change it mid-session, and the next launch silently reverts it.

Machine-side keys, as of this writing: `model`, `effortLevel`, `advisorModel`,
`theme`, `tui`, `voiceEnabled`, `autoDreamEnabled`, `agentPushNotifEnabled`,
`remoteControlAtStartup`, `skipWorkflowUsageWarning`, `skipAutoPermissionPrompt`,
`autoMode`.

Rule of thumb: if you can change it from inside Claude Code, it belongs in the
machine file.

## Why managed settings rather than a shared user file

`~/.claude/settings.json` is both your config and Claude Code's scratchpad —
there's no way to make it read-only or to point part of it elsewhere. Managed
settings is the only scope that merges with the user file on every launch path
(terminal, IDE extension, cron) without a wrapper or alias.

Verified behaviour (Claude Code, August 2026): the symlink is followed, arrays
concatenate across scopes, and keys the managed file omits fall through to the
user file. See <https://code.claude.com/docs/en/settings>.

## Caveat

Whatever can write the managed file controls the highest-precedence config on
the machine, and no CLI flag can override it. Keep this file small and boring.

## `statusline.sh` (shared)

The status line every machine shows: folder, git branch and state, model and
effort, a context bar, and the week's usage left. `managed-settings.json` runs
it straight from this directory, so nothing is stowed. Needs `jq` and a Nerd Font.
