# simplify-code test cases

Test cases for `ai/skills/simplify-code`, kept outside the skill folder so they are not installed with it. Each case
follows skill-creator's layout (`prompt.md`, `case.yaml`, `graders/`, `place-files.sh`, `files/`):
`place-files.sh` builds the test repository in an empty folder.

| Case | Mode | What it checks |
|---|---|---|
| `inertia-diff` | diff | A Rails, Inertia and Vue branch with the UI smells; files outside the diff stay untouched |
| `inertia-audit` | audit | The same app merged, clean main: a ranked report, the repo unchanged, decoys left alone |
| `rails-diff` | diff | A Rails 8 branch with no remote: hand-rolled Rails features, a one-user factory, dead code |
| `rails-audit` | audit | The same app merged, clean master, no remote: whole-repo findings, nothing changed |
| `invoice-edit-left-alone` | diff | A clean Vue diff whose look-alike smells have reasons: no invented work |

Run them with skill-creator: one run with the skill and one with the previous version per case, then grade against
`graders/`. On 2026-12-14 the skill passed 44 of 44 checks and the `simplify` skill it replaced passed 32.
