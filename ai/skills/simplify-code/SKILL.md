---
name: simplify-code
description: "Finds code that does more than its job needs (duplication, dead code, needless abstraction, hand-rolled copies of what the platform or framework provides) and removes it. On a branch with changes it cleans up the diff; with nothing to diff, or when asked for an audit, it writes a ranked whole-codebase report and changes nothing. Quality, not bugs. Use on 'simplify', 'clean this up', 'simplification audit', and from ship."
---

# Simplify code

Strict on each change, plus a periodic report on the whole codebase. Reviewers
that gate pull requests read the same `references/checklist.md`.

## 1. Pick the mode

A path, commit range or PR named: review just that as a diff. An audit asked
for: audit. Otherwise run `scripts/scope` (in this skill's folder) from the repo
root and follow its `mode:` line:

- `diff`: review the changes it lists.
- `audit`, when the request was for the diff or branch (as from `ship`): say
  there is nothing to review against that base, and stop.
- `audit`, when nothing was named: say so in one line ("No changes against
  master; auditing the whole codebase instead"), then audit.
- `unknown`: report what it printed and ask for the base.

## 2. Read the rules

The repo's own simplify, lean or overbuild rules first (a doc, a skill, its
`AGENTS.md`); they win where they differ. Then `references/checklist.md`, and
the stack references the repo uses: `rails.md`, `vue-nuxt.md`, `inertia.md`,
`flutter.md`. A framework feature counts only if the locked version has it.

## 3. Diff mode

Apply the checklist's "Every change" section to what the diff adds or changes.

- Fix what is clearly correct and keeps behavior; when a fix leaves something
  with no user (an endpoint, a helper, a test), remove that too.
- Report instead of fixing what needs judgment: a design change, a public API
  the diff did not create, anything outside the diff.
- Run the tests and linters for the files you changed; undo any fix that breaks them.
- Report one line per fix, then the findings left for judgment with reasons.
  A clean diff is a good result: say so in one line.

## 4. Audit mode

Change no tracked file. Apply the whole checklist across the codebase, with the
repo's dead-code tools where present (knip for JavaScript). Grep for callers
before calling anything dead. Split a large codebase by area, re-check each
finding against the code, and mark any taken on a sub-agent's word.

Write the report where the caller says, else to
`${TMPDIR:-/tmp}/simplification-audit-<repo>-<date>.md`, and give its path.
Sections: header (repo, commit, date, scope, tools run, what was not run);
bottom line (lines that can go, what people would notice); findings, highest
impact first (what, file:line, the simpler thing, lines saved, counted or
estimated, how checked); smaller items; checked and found fine; not covered;
recurring patterns, as candidates for the checklist.

Cleanup, not a bug hunt: correctness and security belong to a code-review skill.
