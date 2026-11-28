# Orca: X11 statt Wayland (GPU-Crash-Workaround)

## Problem
Orca (Electron) killt auf AMD Radeon 680M + Hyprland/Wayland wiederholt den GPU-Prozess (SIGKILL), danach den Renderer. Kein OOM.

## Fix (dotfiles / versioniert)
Stow-Paket `scripts` in `~/dotfiles/`:

| Symlink | Quelle |
|---------|--------|
| `~/.local/bin/orca-gui` | `scripts/.local/bin/orca-gui` |
| `~/.local/share/applications/orca-ide.desktop` | `scripts/.local/share/applications/orca-ide.desktop` |

Der Wrapper startet immer:

```bash
APPIMAGE_EXTRACT_AND_RUN=1
ELECTRON_OZONE_PLATFORM_HINT=x11
exec ~/Applications/Orca.AppImage --ozone-platform=x11
```

## Nach Orca-Update
- AppImage unter `~/Applications/Orca.AppImage` darf ersetzt werden.
- Wenn Orca die Desktop-Datei als echte Datei neu schreibt (Symlink kaputt): Dotfiles-Version wieder verlinken:

```bash
rm -f ~/.local/share/applications/orca-ide.desktop
ln -s ~/dotfiles/scripts/.local/share/applications/orca-ide.desktop ~/.local/share/applications/orca-ide.desktop
update-desktop-database ~/.local/share/applications
```

## Install / Stow
`scripts` ist teils schon manuell verlinkt (`facecam-check` absolut). Neue Dateien analog:

```bash
ln -sf ~/dotfiles/scripts/.local/bin/orca-gui ~/.local/bin/orca-gui
ln -sf ~/dotfiles/scripts/.local/share/applications/orca-ide.desktop ~/.local/share/applications/orca-ide.desktop
```
