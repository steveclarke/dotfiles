# Herdr app config

The Herdr desktop app (`herdr-app`) owns `~/.config/herdr-app` and replaces its
shipped layouts and panels on every start. It never writes over these, so they
are stowed here. Themes go to every machine; `settings.json` goes to the Macs
only. `keys.json` is not kept here: every machine runs Herdr's default keys,
which Herdr updates on upgrade only while the file is untouched (2026-12-02).
The printed keys are in `cheatsheets/herdr.html`.

- `settings.json`: zoom, sounds, appearance, and the theme (Catppuccin Mocha in
  dark mode, Latte in light)
- Layouts are not kept here: `herdr-left` and `herdr-right` (Herdr's default with
  the sidebar on each side, with role colours) are rebuilt after each Herdr update
  by Hugo's `tools/herdr-agent-roles/install`.
- `themes/`: Catppuccin Latte, Frappé, Macchiato and Mocha, each setting the
  terminal palette and every panel colour

Herdr writes `settings.json` itself (zoom keys), through the link. It does not
notice a change made to the file behind the link, so settings pulled from
another machine apply the next time Herdr starts. On a machine that had its own
copies, the first stow keeps them as `*.pre-dotfiles`.

Pick another theme in Herdr's theme picker, or
`herdr-app do app.theme --name catppuccin-frappe`. A pick made in the picker
stays on that machine (`layouts/.state/`).
