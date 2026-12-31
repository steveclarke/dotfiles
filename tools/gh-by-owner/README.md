# gh by owner

`gh` with several sign-ins, picked from the command. A fine-grained GitHub token covers one owner (a person or an
organization), and `gh` keeps one token per user, so `gh auth switch` cannot hold two tokens of the same person.
`GH_CONFIG_DIR` can: each owner has a sign-in folder of its own, and `gh` here sets the variable and runs the real `gh`.

| Place | Holds |
|---|---|
| `~/.config/gh` | The normal sign-in: the person's own repositories, public ones, and any owner without a folder |
| `~/.config/gh-owners/<owner>` | That owner's sign-in (`hosts.yml`, mode 0600) |

mise puts this folder first (`gh = ["path:...", "latest"]` in `configs/mise`), a
[documented version form](https://mise.jdx.dev/dev-tools/), and keeps the real `gh` installed and updated as the second.
With no sign-in in `~/.config/gh-owners`, or with `GH_TOKEN`, `GITHUB_TOKEN` or `GH_CONFIG_DIR` set, it is the real `gh`.

## Which owner

The first of these that names one:

1. `-R`, `--repo`, `--owner` or `--org`.
2. A `https://github.com/...` address given as an argument, or `gh repo view owner/name`.
3. For `gh api`, the path, then an `owner` field, then the GraphQL or search text.
4. `GH_REPO`.
5. The current folder's remote, in `gh`'s order: the one `gh repo set-default` chose, `upstream`, `github`, `origin`.

`value-flags` lists, from `gh`'s own help, each command's flags that take a value, so a value is never read as a
repository. A `gh` update that adds one fails the tests; write the list again from the real `gh`, without this machine's
extensions:

```sh
gh=$(ls ~/.local/share/mise/installs/gh/latest/gh_*/bin/gh)
XDG_DATA_HOME=/nonexistent "$gh" help reference | tools/gh-by-owner/list-value-flags > tools/gh-by-owner/value-flags
```

`gh auth token` follows 4 and 5. A script that runs outside a repository names it: `GH_REPO=owner/name gh auth token`.

## git over HTTPS

git asks `gh auth git-credential`, and passes the repository's path once this is set:

```sh
git config --global credential.https://github.com.useHttpPath true
```

## Checks

A fine-grained token [cannot call the Checks API](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#fine-grained-personal-access-tokens-limitations),
which `gh pr checks` uses. `pr-checks` answers it from commit statuses and Actions jobs, with `gh`'s columns, JSON
fields and exit codes, and hands any argument it does not know to the real `gh`. A check made by a GitHub App other than
Actions cannot be read with these tokens, so a pass may be incomplete: `pr-checks` says so on stderr each time it reports
one. When GitHub closes the gap, `pr-checks` and the block in `gh` that calls it are deleted.

`gh pr view --json statusCheckRollup` has no replacement: `gh pr checks <number> --json name,state,bucket,link` is the
way to ask.

## Tests

`bats test/gh-by-owner.bats`
