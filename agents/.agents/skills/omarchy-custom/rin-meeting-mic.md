# rin.meeting-mic — Meeting Mic (DeepFilterNet)

Bar-Widget + Panel für **AI-Rauschfilter** auf dem PC (Meet/Teams). Earbuds bleiben **Output**; Upload-Mic = virtuelles **Rin Meeting Mic**.

| | |
|---|---|
| Plugin-Quelle | `~/dotfiles/omarchy/.config/omarchy/plugins/rin.meeting-mic/` |
| Symlink | `~/.config/omarchy/plugins/rin.meeting-mic` → diese Quelle |
| PipeWire-Config | `~/dotfiles/omarchy/.config/pipewire/pipewire.conf.d/rin-meeting-mic.conf` |
| PipeWire-Symlink | `~/.config/pipewire/pipewire.conf.d/rin-meeting-mic.conf` → Dotfiles |
| State (nicht git) | `~/.local/share/rin-meeting-mic/state.json` |
| Paket | `deepfilternet-plus-bin` (AUR) → `/usr/lib/ladspa/libdeep_filter_ladspa.so` |
| Bar-Slot | `~/.config/omarchy/shell.json` right, nach `omarchy.bluetooth` (shell.json **nicht** im Repo) |
| Keybind | `SUPER+SHIFT+V` → `lib/toggle.sh` in `~/dotfiles/hyprland/.config/hypr/bindings.lua` |

**Wichtig:** Config liegt in `pipewire.conf.d/`, **nicht** `filter-chain.conf.d/` (läuft im Haupt-PipeWire-Daemon).

## Klicks

| Klick / Taste | Aktion |
|---|---|
| Links | Meeting Mode togglen (Default-Mic ↔ Rin Meeting Mic) |
| Rechts | Panel: Status, Presets, Setup, Mic-Name kopieren |
| Mitte | Status neu laden |
| `SUPER+SHIFT+V` | Gleicher Toggle wie Linksklick |

## Meet / Teams

1. Widget **AN** (oder Default-Mic = `rin_meeting_mic`)
2. In **Google Meet** oder **Microsoft Teams**: Mikrofon **`Rin Meeting Mic`** wählen (nicht Earbud direkt)
3. Built-in Noise Suppression in Meet/Teams **zusätzlich** an lassen kann helfen

Filter reduziert Tastatur/Lüfter gut. **Kollegen-Stimmen im selben Raum** nur begrenzt (DeepFilterNet ≠ Krisp BVC).

## Presets

| Preset | Attenuation | PipeWire |
|---|---|---|
| light | 12 dB | `set-preset.sh light` |
| office | 24 dB (Default) | `set-preset.sh office` |
| strong | 36 dB | `set-preset.sh strong` |

Preset ändert `pipewire.conf.d/rin-meeting-mic.conf` + restart wireplumber/pipewire.

## Erstinstallation

```bash
omarchy pkg aur add deepfilternet-plus-bin
ln -sfn ~/dotfiles/omarchy/.config/omarchy/plugins/rin.meeting-mic ~/.config/omarchy/plugins/rin.meeting-mic
mkdir -p ~/.config/pipewire/pipewire.conf.d
ln -sfn ~/dotfiles/omarchy/.config/pipewire/pipewire.conf.d/rin-meeting-mic.conf ~/.config/pipewire/pipewire.conf.d/rin-meeting-mic.conf
~/.config/omarchy/plugins/rin.meeting-mic/lib/setup.sh --install
# shell.json: { "id": "rin.meeting-mic" } nach omarchy.bluetooth
omarchy-shell shell rescanPlugins
hyprctl reload
```

## Scripts

| Script | Zweck |
|---|---|
| `lib/status.sh` | JSON für Widget (ready, meeting_mode, mic names) |
| `lib/toggle.sh` | Default-Source umschalten via `pactl` |
| `lib/setup.sh` | Deps + PipeWire-Symlink + Audio-Reload |
| `lib/set-preset.sh` | light/office/strong |

## Enable / Reload

```bash
omarchy plugin validate ~/dotfiles/omarchy/.config/omarchy/plugins/rin.meeting-mic
# QML hot-reload on save; sonst:
omarchy-shell shell rescanPlugins
```

Nach PipeWire-Edit: `systemctl --user restart wireplumber pipewire pipewire-pulse`

## Nicht hier

- DSP in Earbud-Firmware (closed)
- `filter-chain.conf.d/` (separater Daemon, wird nicht genutzt)
- `/usr/share/omarchy/`: nie schreiben
