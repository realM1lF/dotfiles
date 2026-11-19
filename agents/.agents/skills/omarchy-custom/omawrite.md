# Omawrite – Markdown-Typografie

Eingerichtet am 2026-10-11. Omawrite ist eine eigenständige Qt-App; Omarchy-
Shell-Plugins können ihren Editor nicht direkt anpassen. Deshalb gibt es einen
lokalen Fork auf Basis der installierten Version v0.5.0.

## Orte

- Quellcode: `~/.local/share/omawrite-custom`, Branch `rin/markdown-typography`
- Anwendung: `~/.local/share/omawrite-custom/bin/omawrite-custom`
- CLI-Override: `~/.local/bin/omawrite`
- Desktop-Override: `~/.local/share/applications/omawrite.desktop`
- Build/Installation: `~/.local/share/omawrite-custom/bin/install-local`
- Details: `~/.local/share/omawrite-custom/LOCAL-TYPOGRAPHY.md`

Keine Paketdatei unter `/usr/` wurde verändert. Der lokale Launcher verwendet
denselben App-Namen, dieselben Einstellungen, Themefarben und Recovery-Orte
wie Omawrite. Normale Markdown-Dateien bleiben kompatibel.

## Änderungen

H1–H6 sind abgestuft (2.0/1.65/1.35/1.18/1.08/1.0 × Textgröße).
Überschriften, Absätze, Listen, Zitate und Code haben eigene Abstandsregeln;
Leerzeilen bleiben im Quelltext, werden visuell aber kompakter dargestellt.
Listen und Zitate haben hängende Einzüge. Fenced-Code wird nicht als
Überschrift formatiert. Die Darstellung folgt der Desktop-Textskalierung.

Die Regelerkennung liegt in `src/markdownstyle.h`, die Abstände in
`Backend::formatTypographyBlocks()`, die Schriftgrößen im Markdown-Highlighter.
Der Installer baut zuerst und verlangt eine erfolgreiche Testsuite, bevor er
die lokale Anwendung ersetzt. 14 Tests bestanden, einschließlich Undo/Redo,
mehrzeiliger Einfügungen, unverändertem Markdown beim Speichern und Skalierung.
Die Qt-Material-Dialoge melden im Offscreen-Test bestehende Binding-Warnungen.

Erweiterung am 2026-10-11: Syntax wird pro bearbeitetem/markiertem Element
eingeblendet. Inaktive Überschriften verbergen Rauten; aktive Links zeigen
vollständige Syntax und URL. Das gilt auch für Fett, Kursiv, Durchstreichung
und Inline-Code. Code-Fences werden beim Bearbeiten des Codeblocks sichtbar.
Listen zeigen Aufzählungspunkte, Zitate eine Linie, Trennlinien eine echte
Linie; aktive Zeilen zeigen wieder ihre Quellsyntax. Die aktuellen Suchtreffer
können verborgene URLs sichtbar machen. Highlighter und Cursorbewegung teilen
dieselben tatsächlich versteckten Bereiche, damit sichtbare Syntax normal
bearbeitet werden kann. Auswahl, Cursorbewegung und Fokus ändern weder Text
noch Undo-Historie. Dekorationen folgen dem Layout auch nach einem Umbruch.
Alle 16 Tests bestehen, darunter echte Mausklicks, Auswahl, Pfeiltasten,
Geometrie der Dekorationen und unveränderter Markdown-Quelltext beim Speichern.
Der Installer sichert auch die vorherige lokale Anwendung und ersetzt sie atomar.

## Updates / Rückweg

Omarchy-Updates überschreiben den lokalen Fork nicht. Upstream-Änderungen
werden allerdings nicht automatisch übernommen; nach Qt-Updates kann ein
Neubau mit `bin/install-local` erforderlich sein.

Einmalig die Paketversion starten: `/usr/bin/omawrite`.

Für den dauerhaften Rückweg nur die beiden lokalen Launcher entfernen und
`update-desktop-database ~/.local/share/applications` ausführen. Dokumente,
Recovery und Einstellungen bleiben erhalten. Vor dem erneuten Installieren
vorhandene Benutzer-Launcher sichert der Installer unter `backups/` im Fork.
