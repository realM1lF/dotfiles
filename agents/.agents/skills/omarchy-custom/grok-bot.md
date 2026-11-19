# Grok Bot

Grok Bot (xAI Desktop-Agent) – Electron-App, AUR-Paket `grok-bot-bin`.

## Installation

Grok Bot wird über das AUR-Paket **`grok-bot-bin`** installiert und verwaltet.

```bash
yay -S grok-bot-bin
```

## Pfade

| Was | Pfad |
|-----|------|
| Binary (Wrapper) | `/usr/bin/grok-bot` |
| Electron-App | `/opt/Grok Bot/` |
| User-Daten | `~/.config/Grok Bot/` |
| Desktop-Entry | `/usr/share/applications/grok-bot.desktop` |
| AUR-Cache / PKGBUILD | `~/.cache/yay/grok-bot-bin/` |

## Update-Prozess

Grok Bot zeigt in-app „Update required" wenn die aktuelle Version serverseitig nicht mehr unterstützt wird. Die In-App-Buttons „Download the latest version" und „Restart to update" **funktionieren nicht zuverlässig unter Arch/Omarchy**, weil das Paket über pacman verwaltet wird.

### Richtig updaten (über AUR)

```bash
# 1. Grok Bot schließen (über Tray oder:)
killall grok-bot

# 2. AUR-Paket aktualisieren
yay -S grok-bot-bin

# 3. Falls yay nach sudo-Passwort fragt und kein Terminal offen ist:
#    Paket manuell mit pkexec installieren:
yay -S --nobuild grok-bot-bin   # nur bauen, nicht installieren
pkexec pacman -U ~/.cache/yay/grok-bot-bin/grok-bot-bin-<VERSION>-x86_64.pkg.tar.zst

# 4. Grok Bot starten
grok-bot &
```

### Alternative: `omarchy update`

Ein reguläres `omarchy update` aktualisiert alle Pakete inkl. AUR und damit auch Grok Bot.

## Versionshistorie auf diesem System

| Datum | Von | Nach |
|-------|-----|------|
| 2026-11-04 | – | 0.78.4 (Erstinstallation) |
| 2026-11-10 | 0.78.4 | 0.79.3 |
| 2026-11-16 | 0.79.3 | 1.1.0 |

## Hinweise

- Die heruntergeladenen `.rpm`-Dateien in `~/Downloads/` sind **nicht nötig** – das AUR-Paket lädt die `.deb`-Variante selbst herunter und konvertiert sie.
- Alte RPMs können bedenkenlos gelöscht werden:
  ```bash
  rm ~/Downloads/grok-bot-*.rpm
  ```
