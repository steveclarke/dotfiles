# Simplification checklist

Shared by the simplify-code skill and by reviewers that gate pull requests. Each
item is a smell, not a rule: code with a reason stays (see "Not a finding"). A
project's own lean or overbuild rules win over this list.

Before polishing code, ask whether it needs to exist: code that can go without
changing behavior is deleted, not polished.

## Every change (what a diff shows)

- Duplication: one mechanism written two ways, or a local copy of a helper the project already has
- Dead code: code only its own tests call, or the old path and its tests left behind after a replacement
- A wrapper, factory, base class, option or layer with one user
- A pattern inconsistent with the surrounding code
- Hand-rolled code for what the platform, standard library or framework provides
- Tests of scaffolding or framework behavior rather than of what the code does
- Committed generated files

In UI code:

- Data fetched on mount that the page or a prop already carries
- A write followed by a full page or data reload, instead of the response or the framework's form helper
- Props copied into local state and kept in step with a watcher, instead of read or computed
- Busy, error or dirty flags set by hand around a request the framework's form helper tracks
- A request counter guarding stale replies where an abort or a debounced watcher would do
- Heavy per-row components (menus, pickers, dialogs) mounted before they are opened
- JavaScript doing what CSS can: layout, breakpoints, show and hide, hover, transitions
- A success message that repeats what the screen already shows

On the server:

- Work for props or fields nothing reads
- Data preloaded, then queried again; a query per row in a loop, serializer or policy
- An inline rescue that repeats a shared handler
- The same constant, rule or regex defined in several files

## Whole codebase (audit only: needs a search across the repo)

- Dead files, exports, routes, jobs and dependencies
- One mechanism written several ways across files (tokens, slugs, locks, error shapes, date maths)
- A rule copied across apps or packages instead of living once
- Features the installed framework versions ship that the code still builds by hand
- Dependencies barely used, or doing what another dependency already does
- Components left unused when their page changed

## Not a finding

- Data no prop can carry, such as a page reached by URL in a client-rendered app
- A draft copy that a form edits before saving
- Copies kept because a shared helper would need a flag per caller or come out longer
- Two flows that look alike but differ in their rules or permissions
- A browser feature that would need a fallback in browsers the project supports
- A wrapper the project's lint rules require in place of the raw API
- Code whose reason is written down (a comment, a decision record, the project's docs)
