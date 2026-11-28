-- Personal keybindings.
-- Loaded after Omarchy defaults (see ~/.config/hypr/hyprland.lua).

-- Per-monitor workspaces.
-- Omarchy >= 4.5 ships them natively (default/hypr/monitor-workspaces.lua sets
-- o.workspaces before this file loads). The two must not run together: both
-- renumber workspaces on monitor changes and would fight. So the
-- split-monitor-workspaces package is only a fallback for older Omarchy.
-- Docs: ~/dotfiles/agents/.agents/skills/omarchy-custom/split-monitor-workspaces.md
local smw_ok, smw = false, nil
if not o.workspaces then
  -- Lua package, branch release/0.56.x, cloned to
  -- ~/.config/hypr/plugins/split-monitor-workspaces (NOT in dotfiles).
  package.path = package.path .. ";./?.lua;./?/init.lua"
  smw_ok, smw = pcall(require, "plugins.split-monitor-workspaces")
  if not smw_ok then
    o.exec_on_start(
      "notify-send -u critical Hyprland 'split-monitor-workspaces Lua package missing: ~/.config/hypr/plugins/split-monitor-workspaces'")
  end
end

if smw_ok then
  smw.setup({
    workspace_count = 10,               -- workspaces per monitor
    keep_focused = false,               -- don't force focus after reload
    enable_notifications = true,        -- popup notifications on workspace switch
    enable_persistent_workspaces = true,-- always create all workspaces per monitor
    enable_wrapping = false,            -- no wrap-around when cycling
  })

  -- Remove Omarchy default workspace bindings (SUPER+1..10 via keycode, SUPER+TAB).
  for ws = 1, 10 do
    local key = "code:" .. tostring(ws + 9)
    hl.unbind("SUPER + " .. key)
    hl.unbind("SUPER + SHIFT + " .. key)
  end
  hl.unbind("SUPER + TAB")
  hl.unbind("SUPER + SHIFT + TAB")

  -- Per-monitor workspaces: SUPER+1..0 switches, SUPER+SHIFT+1..0 moves window.
  for i = 1, smw.get_amount_of_workspaces() do
    local n = tostring(i)
    if n == "10" then n = "0" end
    hl.bind("SUPER + " .. n, smw.workspace(n),
      { description = "Switch to workspace " .. i .. " (this monitor)" })
    hl.bind("SUPER + SHIFT + " .. n, smw.move_to_workspace_silent(n),
      { description = "Move window to workspace " .. i .. " (this monitor)" })
  end

  -- Cycle workspaces on the current monitor.
  hl.bind("SUPER + TAB", smw.cycle_workspaces("next"),
    { description = "Next workspace (this monitor)" })
  hl.bind("SUPER + SHIFT + TAB", smw.cycle_workspaces("prev"),
    { description = "Previous workspace (this monitor)" })
end

-- Focus next/previous monitor (independent of the workspace implementation).
-- NOTE: these override Omarchy defaults (SUPER+SHIFT+N was "Editor",
-- SUPER+SHIFT+M was "Music") — unbound on purpose.
-- (hl.unbind + o.bind instead of o.rebind: o.rebind only exists from 4.5 on.)
hl.unbind("SUPER + SHIFT + N")
hl.unbind("SUPER + SHIFT + M")
o.bind("SUPER + SHIFT + N", "Focus next monitor", hl.dsp.focus({ monitor = "+1" }))
o.bind("SUPER + SHIFT + M", "Focus previous monitor", hl.dsp.focus({ monitor = "-1" }))

-- Type @ with Cmd + Q (Keychron K4 in Mac mode has no right Option/AltGr key:
-- right of the spacebar there is only Command/Super, fn, Control, so AltGr+Q
-- is impossible in Mac mode). Injects MOD5+Q (= @ on the de layout) via
-- send_key_state with explicit mods. A virtual keyboard (wtype) won't do: the
-- physically held modifier merges into the injected chord at the seat (same
-- reasoning as default/hypr/bindings/clipboard.lua). The down/up split avoids
-- stuck/repeating synthetic key state.
local function send_at_once()
  hl.dispatch(hl.dsp.send_key_state({ mods = "MOD5", key = "Q", state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = "MOD5", key = "Q", state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end
-- Omarchy 4.5 binds SUPER+Q to "Close window"; binds stack in Hyprland, so
-- without the unbind Cmd+Q would type @ AND close the window.
hl.unbind("SUPER + Q")
hl.bind("SUPER + Q", send_at_once, { description = "Type @" })

-- Monitor layouts: SUPER+F7 = work (3 monitors + laptop), SUPER+F8 = home (laptop + Xiaomi).
o.bind("SUPER + F7", "Work monitor layout",
  os.getenv("HOME") .. "/.config/hypr/scripts/workspace-setup.sh work")
o.bind("SUPER + F8", "Home monitor layout",
  os.getenv("HOME") .. "/.config/hypr/scripts/workspace-setup.sh home")

-- Companion TUI. Overrides Omarchy default (ChatGPT webapp).
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "Companion",
  os.getenv("HOME") .. "/.config/omarchy/plugins/rin.companion/toggle.sh")

-- Meeting Mic (DeepFilterNet virtual mic for Meet/Teams).
o.bind("SUPER + SHIFT + V", "Meeting Mic",
  os.getenv("HOME") .. "/.config/omarchy/plugins/rin.meeting-mic/lib/toggle.sh")

-- Voxtype dictation (Keychron K4 Mac: Fn+F9 is XF86AudioNext, not F9 — Hypr F9 bind never fires).
if o.cmd_present("voxtype") then
  o.bind("SUPER + CTRL + SPACE", "Start dictation (push-to-talk)",
    "voxtype record start")
  o.bind("SUPER + CTRL + SPACE", "Stop dictation (push-to-talk)",
    "voxtype record stop", { release = true })
end

-- Placetel phone widget (bar popup).
o.bind("SUPER + SHIFT + R", "Placetel",
  "omarchy-shell shell toggle dome.placetel '{}'")

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.bind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end
