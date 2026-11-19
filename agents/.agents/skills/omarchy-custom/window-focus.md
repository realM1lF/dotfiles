# Window Focus Behavior

## Problem

Fenster auf anderem Monitor/Workspace klauen Fokus, sobald sich eine App selbst aktiviert (Chat-Benachrichtigungen, Browser-Automation durch Agenten, Dialoge, Pop-ups).

## Lösung

`focus_on_activate = false` in `~/.config/hypr/looknfeel.lua`:

```lua
hl.config({
  misc = {
    focus_on_activate = false,
  },
})
```

Omarchy-Default (`/usr/share/omarchy/default/hypr/looknfeel.lua`) setzt `focus_on_activate = true`. Einzelne Apps (z. B. Telegram) haben eigene Ausnahmen in `default/hypr/apps/`.

## Prüfen

```bash
hyprctl getoption misc:focus_on_activate   # soll: bool: false
```

## Revert

Block in `looknfeel.lua` entfernen oder auskommentieren, dann `hyprctl reload`.

## Historie

Omarchy 3: gleiche Einstellung in `looknfeel.conf` (siehe `old/window-focus.md`). Bei Migration auf Omarchy 4 (Lua) war der Override verloren gegangen.
