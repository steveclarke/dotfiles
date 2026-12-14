# Inertia: what gets hand-rolled

Read the installed `@inertiajs/*` and `inertia_rails` versions and their changelogs:
each release adds features that replace hand-built code.

- Page props instead of a JSON fetch after the visit
- `router.post`, `patch` or `delete` with a redirect back, or `useForm`, instead of `fetch` then `router.reload()`
- `useForm` (`processing`, `errors`, `isDirty`, `reset`) instead of hand-set request state
- Partial reloads (`only:`) and deferred or optional props instead of a second endpoint for slow data; a partial reload that still computes the page's other props is wasted work
- `usePoll`, prefetching and `WhenVisible` (2.0+) instead of hand-built intervals and observers
- Optimistic updates and live props, where the installed version ships them, instead of hand-built refresh loops
- Shared props for what every page needs, not recomputed for pages that never read them
