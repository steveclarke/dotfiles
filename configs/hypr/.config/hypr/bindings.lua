-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end

-- Caps Lock is the push-to-talk key. Superwhisper's own hold key can't be
-- Caps Lock. code:66 is Caps Lock (evdev 58 + 8); input.lua turns its own
-- job off.
if o.dictation_installed and o.dictation_installed() then
  o.bind_hold("code:66", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop", { ignore_mods = true })
end

-- WORKAROUND (2026-12-03, Steve's yes). Remove it once Omarchy defines
-- o.dictation_keys: delete this block, then run
--   superwhisper shortcuts set toggle RightAlt
-- Left in after that, Right Alt would toggle twice per tap.
--
-- Right Alt toggles dictation (tap to start, tap to stop) instead of
-- Omarchy's hold-to-talk. It fires on the key's release, from the raw key
-- event, because:
-- - Superwhisper's Hyprland bridge (~/.config/superwhisper/shortcuts.lua)
--   treats Right Alt as Omarchy's push-to-talk and stops any recording
--   started while it is down, as soon as it comes up. Starting on release
--   leaves nothing for that to stop.
-- - Superwhisper's own RightAlt shortcut binds nothing until Omarchy hands
--   its dictation keys over (o.dictation_keys, not in Omarchy as of 4.5).
-- - A Hyprland release bind on a bare modifier is unreliable; the key event
--   is the edge Superwhisper's bridge itself relies on.
-- A Right Alt used with another key (Alt+Tab with the right hand) is not a tap.
-- Codes are XKB: Right Alt is 108 (evdev 100 + 8). See ~/src/hugo/docs/dictation.md.
if o.dictation_installed and o.dictation_installed() then
  hl.unbind("ALT + Alt_R")
  local right_alt_tap = false
  hl.on("input.keyboard.key", function(code, _, state)
    if code == 108 then
      if state == 1 then
        right_alt_tap = true
      elseif state == 0 and right_alt_tap then
        right_alt_tap = false
        hl.exec_cmd("omarchy-dictation toggle")
      end
    elseif state == 1 then
      right_alt_tap = false
    end
  end)
end

-- Monitor handoff ----------------------------------------------------------
-- The desk monitors are cabled to two machines. This brings them all HERE
-- over DDC/CI instead of menu-diving on the monitor OSD. It runs the Screen
-- Push plugin's engine (github.com/steveclarke/omarchy-screenpush); the desk,
-- its computers and input codes live in ~/.config/screenpush/desks.json,
-- written by the plugin's setup sheet, and are machine-specific.
--
-- One-way on purpose: each machine has its own keyboard now, so the key on
-- each side means "I am here, send me the screens". The earlier toggle was
-- for a Mac with no input device of its own.
--
-- It works blind - Hyprland still gets the keypress with no picture on
-- screen - which is what makes it a real recovery rather than a convenience.
-- It calls the engine directly, not the shell's IPC, so it still works while
-- the shell is dead or restarting. Absolute path: Hyprland launches binds
-- with a PATH that lacks ~/bin and may not go through a shell for "$HOME".
o.bind("SUPER + SHIFT + H", "Bring the monitors to this machine",
  os.getenv("HOME") .. "/.config/omarchy/plugins/io.github.steveclarke.screenpush/bin/screenpush switch this")
