# Elgato Facecam — USB-Webcam

Externe Webcam am Laptop. **Keine** Omarchy-Config nötig — Standard-UVC-Treiber (`uvcvideo`). Interne Kamera bleibt `/dev/video0`–`3`; Facecam bekommt eigene Nodes.

| | |
|---|---|
| Gerät | Elgato Facecam |
| USB-ID | `0fd9:0078` |
| V4L2 (wenn erkannt) | `/dev/video4`, `/dev/video5`, `/dev/media2` |
| Interne Kamera | `/dev/video0`–`3` (nicht verwechseln) |
| Treiber | Kernel `uvcvideo` (kein Extra-Paket) |
| Diagnose | `facecam-check` (`~/dotfiles/scripts/.local/bin/`) |
| System-Fix | `bash ~/dotfiles/system/install.sh` (udev + video-Gruppe) |

## Bekanntes Problem (Sep 2026)

Facecam ging nicht an (LED aus, kein Bild). Kernel-Log zeigte kurz saubere Erkennung, dann `USB disconnect` — Gerät hing nicht stabil am Bus.

**Ursache:** Anschluss über **ThinkPad USB-C Dock** bzw. instabile Verbindung.

**Fix:** Direkt am **Laptop-USB-C** einstecken (kein Dock, kein Hub). Danach erkannt und nutzbar.

Nach **Reboot** oft wieder weg, wenn Kamera am Dock hängt oder gar nicht eingesteckt ist. Erst `facecam-check` laufen lassen.

## Schnellcheck (ein Befehl)

```bash
facecam-check
```

Oder manuell:

```bash
lsusb -d 0fd9:0078
v4l2-ctl --list-devices
journalctl -kf   # beim Ein-/Ausstecken
```

## Troubleshooting (Reihenfolge)

1. **USB** — Aus/ein, direkt am Laptop (nicht Dock/Hub). `lsusb` → `Elgato Facecam` `0fd9:0078`.
2. **Kernel-Log** — `journalctl -kf` beim Einstecken. Sauber: `Found UVC 1.10 device …`. Fehler `device descriptor read/64, error` → Kabel/Port/Hardware.
3. **Video-Device** — `v4l2-ctl --list-devices` → eigenes Gerät mit `/dev/video4`+ (getrennt von `Integrated Camera`).
4. **Berechtigungen** — Gruppe `video`: `groups $USER`. Falls fehlend: `sudo usermod -aG video $USER`, dann **komplett neu einloggen**. Omarchy setzt oft udev-ACL auf `/dev/video*` (`getfacl /dev/video0`); trotzdem `video`-Gruppe sinnvoll.
5. **Bild testen** — `ffplay /dev/video4` oder OBS: Quelle **Video Capture Device (V4L2)** → `/dev/video4` (Pfad kann variieren).

## Persistenter System-Fix

Einmalig (udev gegen USB-Autosuspend + video-Gruppe):

```bash
bash ~/dotfiles/system/install.sh
# danach komplett neu einloggen
```

udev-Regel: `/etc/udev/rules.d/99-elgato-facecam.rules` (Quelle in `~/dotfiles/system/`).

## OBS / Apps

- Quelle: **Video Capture Device (V4L2)**
- Device: **`/dev/video4`** (nicht `video0` = interne Kamera)
- Formate: `v4l2-ctl -d /dev/video4 --list-formats-ext`

## Hinweise

- `usbutils` installiert (`omarchy pkg add usbutils`).
- Device-Nummer (`video4`) kann sich nach Reconnect ändern — immer `v4l2-ctl --list-devices` oder `facecam-check` prüfen.
- Dock (`17ef:a387` ThinkPad USB-C Dock Gen2) am System: Kamera **nicht** darüber.
