# SyncMood Suite (Ford SYNC 3.4)

Modular customization suite for Ford SYNC 3.4 (tested on build `3.4.26057`) featuring a shared QML clock engine, **Custom Settings v1.1** tabbed UI, custom Day/Night settings icon, multi-language JSON support (`EN`, `FR`, `DE` + community packs), **zero dependency** on `Enhanced Calm Screen`, and auto-toggle installers (`Install / Uninstall`).

## Credits & Inspirations
This suite was rewritten from scratch and was inspired by the following FMods community mods and resources:
- **Custom Settings v1.1** — *Au{R}oN | A-TEAM* (`www.fmods.net`) — used as the settings menu framework.
- **Enhanced Calm Screen v2.0** — *Au{R}oN | A-TEAM* (`www.fmods.net`) — inspiration for looping video Calm Screen and USB import workflow.
- **Home Clock / Maps Switcher v1.2** — *Radzio442* (`www.fmods.net`) — inspiration for toggling the Home screen map tile via `PunchThroughBackground`.
- **CalmScreen Clock Video / Calm Clock** — *Kompiler* (`www.fmods.net`) — inspiration for the moving clock and `clockCalmNN.png` watch pack format.
- **FMods Jailbreak & FMods Tools** — *A-TEAM* (`www.fmods.net`).
- Special thanks to **my-ford-focus.de** (`@MyFordFocus`) for helpful SYNC 3 & FORScan guides.

## Included Mods
1. **SyncMood Home** (`SYNCMOOD_HOME`)
   - Replaces the Home screen mini-map tile with a customizable smoked-glass overlay (compatible with wallpapers such as `CUSTOM_BACKGROUNDS`).
   - 3 compact buttons in order **`[Photo] [Clock] [Map]`** (`Clock` switches Digital ↔ Analog; tapping the clock or photo cycles styles, PNG faces, or photos).
   - 4 customizable color PNG icons (`btn_map.png`, `btn_digital.png`, `btn_analog.png`, `btn_photo.png`) with automatic pure-QML vector fallback.
   - 8 bar positions (default: top-left horizontal), opposite toast indicator, button opacity & backdrop contrast controls, optional tile border, and adjustable tile backdrop (`0%`–`100%`).
2. **SyncMood CalmScreen** (`SYNCMOOD_CALMSCREEN`)
   - 100% standalone Calm Screen with looping `.mp4` videos stored on `/fs/images/fmods_mods_data/syncmood/videos/` (150 MB free-space safety check).
   - Optional matching `.png` video thumbnails and free-space display in Settings.
   - Moving anti burn-in clock (ON/OFF + speed), adjustable size (`75% / 100% / 125% / 145%`), optional border & dark backdrop, and shared Digital/Analog switch icon.
   - Transparent background when video is disabled or absent (shows your wallpaper).
3. **SyncChron** (Resources & Packs)
   - Installs/imports PNG clock packs, photos, looping videos, custom button icons, and community translation JSONs — no system files modified and no reboot required.

## Shared Clocks & Date
- **3 pure-QML digital styles** (`Classic`, `Stacked`, `Minimal`) with 4 localized date formats, 12h/24h mode, seconds toggle, and 7 accent colors.
- **Pure-QML vector analog clock** (`Arabic`, `Roman`, or `Ticks`) with a realistic **recessed 3 o'clock date window** placed beneath the hands.
- **PNG watch packs** with **10:10 preview** in Settings and a separate optional toggle for the 3 o'clock date window (off by default).

## Requirements & Compatibility
- Jailbroken SYNC 3.4 with **FMods Tools** (`MODS_TOOLS` / `FMODS_TOOLS`)
- Recommended: **Custom Settings v1.1** (provides the 5-tab `SyncMood` settings UI: `General | Home | Calm | Media | USB`)
- Compatible with: `CUSTOM_BACKGROUNDS`, `DATE_MOD` *(optional — you can turn off `Show date` if already shown in the top bar)*, `VIDEO_SUPPORT`
- Incompatible with: `HOME_MOD`, `ENHANCED_CALM_SCREEN`, `CALM_CLOCK` *(uninstall them before installing SyncMood)*

## Installation / Uninstallation
- Copy the contents of **`SyncMood_Home.zip`**, **`SyncMood_CalmScreen.zip`**, and/or **`SyncChron_Resources.zip`** to the root of a FAT32 USB drive.
- `SyncMood Home` and `SyncMood CalmScreen` use a **single auto-toggle `autoinstall.sh`**:
  - Not installed → installs with `instutility` progress bar and shows **`installation_completed.png`**.
  - Already installed → 6-second countdown (unplug USB to cancel), restores the original `.syncmood.bak` file, and shows **`installation_uninstalled.png`**.
  - Error / conflict → stops safely and shows **`installation_aborted.png`**.
- The shared QML core and background importer (`syncmood_importer.sh`) are removed only when **both** Home and CalmScreen are uninstalled.

## USB Resource Layout (`/SyncMood/`)
```text
/SyncMood/
  clockPacks/   # Subfolders with dial.png, multi-dial subfolders with clockCalmNN.png, OR flat clockCalmNN.png (+ hourCalm/minuCalm/secCalm/dotCalm)
  photos/       # *.png, *.jpg, *.jpeg for Home Screen gallery (displayed uncropped)
  videos/       # *.mp4 + optional matching *.png thumbnail (e.g. night.mp4 + night.png)
  icons/        # btn_map.png, btn_digital.png, btn_analog.png, btn_photo.png (48x48 or 64x64 transparent PNG)
  lang/         # Community translation files (e.g. es.json, it.json, pl.json)
```

## Managing Resources
- Open **Settings → Custom Settings → SyncMood**.
- Use the **USB** tab to import videos, photos, clock packs, icons, or translations (zero flash writes while idle; no remount needed since media lives in `/fs/images/fmods_mods_data/`).
- **Long press** any video, photo, or PNG clock pack to delete it (with confirmation dialog).

## Building from Source (Windows 11)
1. Run `make_icons.ps1` and `make_install_images.ps1`.
2. Run `build_syncmood_zips.ps1` (enforces `UTF-8` without BOM + Unix `LF`, cleans up `staging/`, outputs the 3 `.zip` archives into `dist/`).

## Translations
1. Copy `en.json`, rename it (e.g. `es.json`), and translate the values.
2. *(Optional)* To also translate the in-car **About** tab, copy `README.md`, rename it `README_<CODE>.md` in uppercase (e.g. `README_ES.md`), and translate the text while keeping the `## ` section headings and mod names (`SyncMood Home`, `SyncMood CalmScreen`, `SyncChron`). If omitted, SYNC 3 automatically falls back to English (`README.md`).
3. Place `es.json` (and optionally `README_ES.md`) in `/SyncMood/lang/` on your USB drive and tap **USB → Import translations** in Settings.

## Note on Third-Party Assets
Do not include copyrighted watch brand logos or personal media in public repositories. Users can drop their own packs into `Mod3/SyncMood/clockPacks/`. Always back up your files before modding.

![Aperçu de SyncMood](../dist/ScreenShots.png)