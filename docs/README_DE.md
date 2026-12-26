# SyncMood Suite (Ford SYNC 3.4)

Modulare Anpassungssuite für Ford SYNC 3.4 (getestet auf Build `3.4.26057`) mit gemeinsam genutzter QML-Uhren-Engine, **Custom Settings v1.1**-Oberfläche mit Tabs, eigenem Tag-/Nacht-Einstellungssymbol, JSON-Mehrsprachigkeit (`EN`, `FR`, `DE` + Community-Dateien), **ohne Abhängigkeit** von `Enhanced Calm Screen` und mit Auto-Toggle-Installern (`Installieren / Deinstallieren`).

## Credits & Inspirationen
Diese Suite wurde von Grund auf neu entwickelt und orientiert sich an folgenden Mods und Ressourcen der FMods-Community:
- **Custom Settings v1.1** — *Au{R}oN | A-TEAM* (`www.fmods.net`) — genutzt als Einstellungsmenü-Basis.
- **Enhanced Calm Screen v2.0** — *Au{R}oN | A-TEAM* (`www.fmods.net`) — Inspiration für den Ruhebildschirm mit Videoschleife und USB-Import.
- **Home Clock / Maps Switcher v1.2** — *Radzio442* (`www.fmods.net`) — Inspiration für das Umschalten des Kartenbereichs auf dem Startbildschirm (`PunchThroughBackground`).
- **CalmScreen Clock Video / Calm Clock** — *Kompiler* (`www.fmods.net`) — Inspiration für die bewegliche Uhr und das Uhrenpaket-Format `clockCalmNN.png`.
- **FMods Jailbreak & FMods Tools** — *A-TEAM* (`www.fmods.net`).
- Besonderer Dank an **my-ford-focus.de** (`@MyFordFocus`) für die hilfreichen SYNC 3- und FORScan-Anleitungen.

## Enthaltene Mods
1. **SyncMood Home** (`SYNCMOOD_HOME`)
   - Ersetzt den Kartenbereich des Startbildschirms durch eine anpassbare Rauchglas-Kachel (ideal für Hintergrundbilder wie `CUSTOM_BACKGROUNDS`).
   - 3 kompakte Schaltflächen in der Reihenfolge **`[Foto] [Uhr] [Karte]`** (`Uhr` wechselt Digital ↔ Analog; Tippen auf Uhr oder Foto wechselt Stile, PNG-Zifferblätter oder Fotos).
   - 4 anpassbare Farb-PNG-Symbole (`btn_map.png`, `btn_digital.png`, `btn_analog.png`, `btn_photo.png`) mit automatischem QML-Vektor-Fallback.
   - 8 Positionen (Standard: oben links horizontal), Toast-Hinweis auf der gegenüberliegenden Seite, Deckkraft & Hintergrundkontrast der Schaltflächen, optionaler Rahmen und Kachel-Hintergrund (`0%`–`100%`).
2. **SyncMood CalmScreen** (`SYNCMOOD_CALMSCREEN`)
   - 100 % eigenständiger Ruhebildschirm mit `.mp4`-Videoschleifen in `/fs/images/fmods_mods_data/syncmood/videos/` (150 MB Sicherheitsreserve).
   - Optionale passende `.png`-Vorschaubilder und Anzeige des freien Speicherplatzes in den Einstellungen.
   - Bewegliche Uhr gegen Einbrennen (EIN/AUS + Geschwindigkeit), einstellbare Größe (`75% / 100% / 125% / 145%`), optionaler Rahmen & dunkler Hintergrund sowie geteiltes Digital/Analog-Umschaltsymbol.
   - Transparenter Hintergrund ohne Video (zeigt das eigene Hintergrundbild).
3. **SyncChron** (Ressourcen & Pakete)
   - Installiert/importiert PNG-Uhrenpakete, Fotos, Videoschleifen, Schaltflächen-Symbole und Community-Übersetzungen — ohne Systemdateien zu ändern oder neu zu starten.

## Gemeinsame Uhren & Datum
- **3 reine QML-Digitalstile** (`Klassisch`, `Gestapelt`, `Minimal`) mit 4 lokalisierten Datumsformaten, 12h/24h-Modus, Sekunden EIN/AUS und 7 Akzentfarben.
- **Reine QML-Vektor-Analoguhr** (`Arabisch`, `Römisch` oder `Indizes`) mit realistischem, **vertieftem Datumsfenster bei 3 Uhr** unter den Zeigern.
- **PNG-Uhrenpakete** mit **10:10-Vorschau** in den Einstellungen und separatem Schalter für das 3-Uhr-Datumsfenster (standardmäßig aus).

## Voraussetzungen & Kompatibilität
- Jailbreak auf SYNC 3.4 mit **FMods Tools** (`MODS_TOOLS` / `FMODS_TOOLS`)
- Empfohlen: **Custom Settings v1.1** (5-Tab-Oberfläche: `Allgemein | Start | Ruhe | Medien | USB`)
- Kompatibel mit: `CUSTOM_BACKGROUNDS`, `DATE_MOD` *(optional — `Datum anzeigen` kann abgeschaltet werden)*, `VIDEO_SUPPORT`
- Inkompatibel mit: `HOME_MOD`, `ENHANCED_CALM_SCREEN`, `CALM_CLOCK` *(vorher deinstallieren)*

## Installation / Deinstallation
- Den Inhalt von **`SyncMood_Home.zip`**, **`SyncMood_CalmScreen.zip`** und/oder **`SyncChron_Resources.zip`** in das Stammverzeichnis eines FAT32-USB-Sticks kopieren.
- `SyncMood Home` und `SyncMood CalmScreen` nutzen ein **einziges Auto-Toggle-`autoinstall.sh`**:
  - Nicht installiert → Installation mit `instutility`-Fortschrittsbalken und **`installation_completed.png`**.
  - Bereits installiert → 6-Sekunden-Countdown (USB abziehen zum Abbrechen), stellt `.syncmood.bak` wieder her und zeigt **`installation_uninstalled.png`**.
  - Fehler / Konflikt → bricht sicher ab und zeigt **`installation_aborted.png`**.
- Der gemeinsame QML-Kern und `syncmood_importer.sh` werden erst entfernt, wenn **beide** Mods deinstalliert wurden.

## USB-Ordnerstruktur (`/SyncMood/`)
```text
/SyncMood/
  clockPacks/   # Unterordner mit dial.png, Multi-Zifferblatt-Ordner mit clockCalmNN.png ODER flache clockCalmNN.png (+ hourCalm/minuCalm/secCalm/dotCalm)
  photos/       # *.png, *.jpg, *.jpeg für die Startbildschirm-Galerie (unbeschnitten)
  videos/       # *.mp4 + optionales *.png-Vorschaubild mit gleichem Namen (z. B. night.mp4 + night.png)
  icons/        # btn_map.png, btn_digital.png, btn_analog.png, btn_photo.png (transparentes PNG, 48x48 oder 64x64)
  lang/         # Community-Übersetzungsdateien (z. B. es.json, it.json, pl.json)
```

## Verwaltung der Ressourcen
- Öffne **Einstellungen → Custom Settings → SyncMood**.
- Nutze den Tab **USB**, um Videos, Fotos, Uhrenpakete, Symbole oder Übersetzungen zu importieren (keine Flash-Schreibvorgänge im Leerlauf; kein Remount nötig, da alles in `/fs/images/fmods_mods_data/` liegt).
- **Langes Drücken** auf ein Video, Foto oder PNG-Uhrenpaket zum Löschen (mit Bestätigungsdialog).

## Build aus dem Quellcode (Windows 11)
1. `make_icons.ps1` und `make_install_images.ps1` ausführen.
2. `build_syncmood_zips.ps1` ausführen (erzwingt `UTF-8` ohne BOM + Unix-`LF`, löscht `staging/` und erstellt die 3 `.zip`-Archive in `dist/`).

## Übersetzungen
1. Kopiere `en.json`, benenne die Datei um (z. B. `es.json`) und übersetze die Werte.
2. *(Optional)* Um auch den Tab **Über** im Fahrzeug zu übersetzen, kopiere `README.md`, benenne die Datei in Großbuchstaben um (`README_<CODE>.md`, z. B. `README_ES.md`) und übersetze den Text (behalte die `## `-Überschriften und die Mod-Namen `SyncMood Home`, `SyncMood CalmScreen`, `SyncChron` bei). Fehlt diese Datei, zeigt SYNC 3 automatisch die englische Version (`README.md`).
3. Lege `es.json` (und optional `README_ES.md`) auf dem USB-Stick in `/SyncMood/lang/` ab und tippe in den Einstellungen auf **USB → Übersetzungen importieren**.

## Hinweis
Keine urheberrechtlich geschützten Markenlogos oder persönlichen Medien in öffentliche Repositories aufnehmen. Eigene Pakete können einfach in `Mod3/SyncMood/clockPacks/` abgelegt werden. Vor Änderungen immer ein Backup erstellen.