# Vue and Nuxt: what gets hand-rolled

Check versions in the lockfile first.

- `computed` instead of a ref kept in step with `watch`
- `defineModel` (Vue 3.4+) instead of a prop plus an update event
- `v-if` for heavy, rarely shown content; `v-show` only for cheap content toggled often
- VueUse, where installed, instead of hand-written listeners, debounce, observers, storage or clipboard code
- Nuxt's `useFetch` or `useAsyncData` instead of fetching in `onMounted`
- The installed component library's tabs, modals, menus and toasts instead of a local copy
- CSS instead of script: `:hover`, `:focus-within`, `:has()`, container and media queries, `position: sticky`, `<dialog>`, `popover`, transitions
- Server-rendering code in an app that never renders on the server
- Dead files, exports and dependencies: `knip`
