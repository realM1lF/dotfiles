# Omarchy 4.0.6 → 4.5.0 – Update-Playbook

Vorbereitet am **2026-11-19**. Hyprland bleibt auf 0.56.2, Kernel 7.2.8 → 7.2.15 (Reboot nötig),
Voxtype 1.1.1 → 1.3.0. 98 neue Migrationen.

## Schon erledigt (vor dem Update)

- Backup: `~/Backups/omarchy-pre-4.5-2026-11-19/` (configs.tar.gz, dotfiles.bundle, voxtype-config.toml,
  hyprctl-Dumps, pacman-Liste, SHA256SUMS). `/home` ist **nicht** im Snapper-Snapshot (`@home`).
- Dotfiles: Commits `8f0babf` (Baseline) und `3f3eae0` (Vorbereitung), nicht gepusht.
- `bindings.lua`: split-monitor-workspaces lädt nur noch ohne `o.workspaces` (also nur < 4.5);
  `hl.unbind("SUPER + Q")` vor dem @-Binding (4.5: SUPER+Q = Close window, Binds stapeln sich).
- Parakeet-Modell für Voxtype heruntergeladen (ohne Aktivierung):
  `~/.local/share/voxtype/models/parakeet-tdt-0.6b-v3-int8` (640 MB, ONNX).

## Nach dem Update – in dieser Reihenfolge

### 0. Zustand prüfen

```bash
omarchy version                      # 4.5.0
hyprctl configerrors                 # leer
git -C ~/dotfiles status && git -C ~/dotfiles diff   # erwartet: Dictation-Block am Ende von bindings.lua
ls -la ~/.config/hypr/               # Symlinks intakt?
hyprctl workspaces -j | jq -r 'group_by(.monitor)[] | "\(.[0].monitor): \([.[].id]|sort)"'   # Laptop = 1–10
cat ~/.local/state/omarchy/monitor-workspaces   # Blockzuordnung pro Monitor
```

### 1. Bar: Stock-Workspaces-Widget zurück

`rin.workspaces` ist überflüssig – das 4.5-Stock-Widget zeigt pro Monitor dessen 1–10 und markiert pro
Monitor. In `~/.config/omarchy/shell.json` `rin.workspaces` → `omarchy.workspaces`. Symlink
`~/.config/omarchy/plugins/rin.workspaces` danach entfernen (Quelle bleibt im Repo als Referenz).
Clone `~/.config/hypr/plugins/split-monitor-workspaces` nach erfolgreichem Test löschen.

Weitere Bar-Migrationen (kosmetisch): `centerAnchor` wird zu centerBegin/center/centerEnd,
Keyboard-Layout nach rechts, Weltuhr `omarchy.elsewhen` nach der Uhr.

### 2. Diktat: Voxtype mit Parakeet TDT v3, Taste ALT+SPACE

Entscheidung User: Parakeet (Deutsch), nur Omarchy-Default **ALT+SPACE** (Toggle).
Push-to-Talk per rechter Alt geht auf dem Keychron K4 nicht (Mac-Modus: kein rechtes Alt; Win-Modus: AltGr).

- In `bindings.lua` den eigenen Block „Voxtype dictation“ (`SUPER + CTRL + SPACE`) entfernen
  → Konflikt mit Background-Switcher weg.
- Von Migration `1793477875` angehängten Block (SUPER+CTRL+X, F9) entfernen.
- `cat ~/.config/omarchy/defaults/dictation` → `voxtype`.
- Voxtype umstellen:
  ```bash
  voxtype setup onnx --enable                     # ONNX (AVX2)-Variante, kann sudo wollen
  voxtype config set engine parakeet
  voxtype config set parakeet.model parakeet-tdt-0.6b-v3-int8
  systemctl --user restart voxtype
  voxtype info engines; voxtype info variants     # parakeet aktiv, ONNX (AVX2) läuft
  ```
- Test: ALT+SPACE, deutschen Satz sprechen, ALT+SPACE.
- Rückweg: `voxtype setup onnx --disable`, `voxtype config set engine whisper`, Backup-Config.

### 3. Theme Rins: wieder alle Fenster leicht transparent

4.5 taggt nicht mehr alle Fenster mit `default-opacity`; transparent sind nur noch Opt-ins
(`o.transparent_window`, Tag `transparent-window`: Terminals, Omawrite, 1Password, Nautilus).
Die Rins-Regel in `~/.config/omarchy/themes/rins/hyprland.lua` (Tag `default-opacity`) greift ins Leere.

Entscheidung User: **alle** Fenster leicht durchscheinend wie bisher (0.935 / 0.91), aber wie in 4.0.6
opak lassen: Browser (chromium-/firefox-based, aktiv 1.0 / inaktiv 0.985), YouTube-/Zoom-Webapps,
PiP und Meet-PiP, Steam, RetroArch, DaVinci Resolve, QEMU, Hermes HUD, WebcamOverlay,
`zoom|vlc|mpv|org.kde.kdenlive|com.obsproject.Studio|com.github.PintaProject.Pinta|imv|org.gnome.NautilusPreviewer`.
Danach `omarchy theme set Rins`, prüfen mit `hyprctl clients -j | jq '.[] | {class, tags}'` und Screenshot.

### 4. Grok-Wrapper reparieren

Migration `1790863209` schreibt `~/.local/bin/grok` über `omarchy-mise-install grok` neu – in der alten
Form `exec mise x "grok" -- "grok" "$@"` (Rekursionsgefahr, siehe Memory „mise wrapper recursion“).
Zurück auf `exec mise x "grok" -- "$(mise which "grok")" "$@"`.

### 5. mise prüfen

Migrationen entfernen aus `~/.config/mise/config.toml`: `<tool> = "latest"`-Einträge der Default-Agents,
den Node-Pin `26.8.1` und `[settings.upgrade] auto_prune = false`. Eigene Wrapper (mit `mise which`)
bleiben, weil sie nicht exakt den Omarchy-Templates entsprechen. Test (darf nicht hängen):

```bash
for c in pi gh claude codex copilot crush opencode grok hunk; do timeout 15 $c --version >/dev/null 2>&1 && echo "ok $c" || echo "FAIL $c"; done
```

### 6. Neue Default-Tasten (zur Info)

SUPER+Q Close (bei uns überschrieben), SUPER+M Minimize to dock, SUPER+SHIFT+Q Rechner,
SUPER+CTRL+N Netzwerk (war Nightlight), SUPER+CTRL+T Theme-Menü, SUPER+SHIFT+T btop,
SUPER+grave Quake-Konsole, SUPER+SHIFT+CTRL+Pfeil Fenster auf anderen Monitor.

### 7. Abschluss

- Reboot (Kernel), danach Schritt 0 nochmal.
- Doku aktualisieren: workspaces-widget.md (abgelöst), dotfiles.md, rins-theme.md, neue Diktat-Notiz.
- Dotfiles committen (Push nur nach Rückfrage).
