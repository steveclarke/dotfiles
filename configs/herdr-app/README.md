# Herdr app config

The Herdr desktop app (`herdr-app`) owns `~/.config/herdr-app` and replaces its
shipped layouts and panels on every start. It never writes over these, so they
are stowed here. Themes go to every machine; `settings.json` goes to the Macs
only. `keys.json` is not kept here: every machine runs Herdr's default keys,
which Herdr updates on upgrade only while the file is untouched (2026-12-02).
The printed keys are in `cheatsheets/herdr.html`.

- `settings.json`: zoom, sounds, appearance, and the theme (Catppuccin Mocha in
  dark mode, Latte in light)
- `layouts/herdr-right.json`: Herdr's default layout (`main`, 0.1.19) with the
  sidebar on the right. Herdr has no sidebar-side setting (requested in
  https://github.com/herdrdev/herdr/discussions/4120); its docs move the sidebar
  by swapping the two children of `root` in a copy of the layout. The command
  palette names layouts by file name, so it lists "Layout: Herdr" (left) and
  "Layout: Herdr-right"; each machine remembers its pick. A copy does
  not follow Herdr updates: to take a new `main`, duplicate it again
  (`herdr-app do layout.clone '{"name":"main","as":"herdr-right-new"}'`), swap the
  children and the `sheet-left-margin`/`sheet-right-margin` hidden flags, and
  replace this file.
- `themes/`: Catppuccin Latte, Frappé, Macchiato and Mocha, each setting the
  terminal palette and every panel colour

Herdr writes `settings.json` itself (zoom keys), through the link. It does not
notice a change made to the file behind the link, so settings pulled from
another machine apply the next time Herdr starts. On a machine that had its own
copies, the first stow keeps them as `*.pre-dotfiles`.

Pick another theme in Herdr's theme picker, or
`herdr-app do app.theme --name catppuccin-frappe`. A pick made in the picker
stays on that machine (`layouts/.state/`).
