#!/bin/sh

MODNAME="SYNCMOOD_HOME"
OTHER_MOD="SYNCMOOD_CALMSCREEN"
FANCYNAME="SyncMood Home"
VERSION="1.0"

PATH=/fs/rwdata/dev:$PATH

USB_DIR="/fs/usb0/SyncMyMod"
FILES_DIR="${USB_DIR}/files"
QML_SRC="${FILES_DIR}/qml"
PATCH_FILE="${FILES_DIR}/patch/master.patch"
SCRIPT_SRC="${FILES_DIR}/scripts/syncmood_importer.sh"
LANG_SRC="${FILES_DIR}/lang"
DOCS_SRC="${FILES_DIR}/docs"

INSTALLED_MODS="/fs/mp/etc/installed_mods.txt"
CORE_DIR="/fs/mp/fordhmi/qml/mods/syncmood"
CUSTOM_DIR="/fs/mp/fordhmi/qml/hmisettings/customsettings"
HOME_QML="/fs/mp/fordhmi/qml/hmihome/Home.qml"
HOME_BAK="/fs/mp/fordhmi/qml/hmihome/Home.qml.syncmood.bak"
DATA_DIR="/fs/images/fmods_mods_data/syncmood"
IMPORTER="/fs/mp/scripts/syncmood_importer.sh"
STARTUP="/fs/mp/scripts/startup_gf.sh"

DISPLAY=/fs/tmpfs/status
POPUP=/tmp/popup.txt

output() { echo "${1}" > "$DISPLAY"; sleep "${2}"; }
progress() { echo "PROGRESS ${1}" > "$DISPLAY"; }
displayMessage() { echo "${1}" > "$POPUP"; utserviceutility popup "$POPUP"; exit 0; }

installationTerminated() {
    IMG_STATUS="${1:-completed}"
    IMG_FILE="${USB_DIR}/installation_${IMG_STATUS}.png"
    if [ -f "$IMG_FILE" ]; then
        slay APP_SUM
        slay -s 9 NAV_Manager
        slay -s 9 fordhmi
        slay HMI_AL
        slay instutility
        display_image -file="$IMG_FILE" -display=2 &
        while [ -e /fs/usb0 ]; do sleep 1; done
        shutdown
    else
        output "Done! Remove USB stick to reboot." 2
        while [ -e /fs/usb0 ]; do sleep 1; done
        output "REBOOT" 3
        shutdown 2>/dev/null || /fs/rwdata/dev/utserviceutility reboot 2>/dev/null
    fi
    exit 0
}

if ! grep -qE "MODS_TOOLS|FMODS_TOOLS" /fs/rwdata/dev/mods_tools.txt; then
    displayMessage "FMods Tools not found. Installation aborted."
fi
chmod a+x /fs/rwdata/dev/*

instutility &
sleep 2

output "DEV ${FANCYNAME} v${VERSION} - SyncMood Suite" 2
progress 5

# ---------------- AUTO-BASCULE : DESINSTALLATION ----------------
if [ -f "$INSTALLED_MODS" ] && grep -qE "^${MODNAME}[[:space:]]*$" "$INSTALLED_MODS"; then
    output "${FANCYNAME} detected. Uninstalling in 6s (remove USB to cancel)..." 1
    for sec in 5 4 3 2 1; do
        if [ ! -e /fs/usb0 ]; then
            output "Uninstall cancelled." 2
            exit 0
        fi
        output "Uninstalling in ${sec}s... (remove USB to cancel)" 1
    done

    if [ ! -f "$HOME_BAK" ]; then
        output "ERROR: Backup Home.qml.syncmood.bak missing!" 2
        installationTerminated "aborted"
    fi

    progress 25
    output "Setting RW permissions..." 1
    remount_rw.sh
    sleep 1

    progress 45
    output "Restoring Home.qml..." 1
    mv -f "$HOME_BAK" "$HOME_QML"
    chmod 644 "$HOME_QML"
    rm -f "${CORE_DIR}/HomeClockOverlay.qml"

    progress 65
    grep -vE "^${MODNAME}[[:space:]]*$" "$INSTALLED_MODS" > /tmp/installed_mods.tmp
    if [ -f /tmp/installed_mods.tmp ]; then
        mv -f /tmp/installed_mods.tmp "$INSTALLED_MODS"
        chmod 644 "$INSTALLED_MODS"
    fi

    if ! grep -q "$OTHER_MOD" "$INSTALLED_MODS" && [ ! -f "${CORE_DIR}/CalmClockOverlay.qml" ]; then
        progress 80
        output "Removing shared SyncMood core..." 1
        rm -rf "$CORE_DIR"
        rm -f "${CUSTOM_DIR}/SyncMoodSettings.qml" "$IMPORTER"
        if [ -f "$STARTUP" ] && grep -q "syncmood_importer.sh" "$STARTUP"; then
            grep -v "syncmood_importer.sh" "$STARTUP" > /tmp/startup_gf.tmp
            [ -s /tmp/startup_gf.tmp ] && mv -f /tmp/startup_gf.tmp "$STARTUP" && chmod 755 "$STARTUP"
        fi
        rm -f /fs/mp/fordhmi/qml/themes/ford-MY20/icons/night/40x40/mods/syncmood_icon_*.png
        rm -f /fs/mp/fordhmi/qml/themes/ford-MY20/icons/day/40x40/mods/syncmood_icon_*.png
        rm -f /fs/mp/fordhmi/qml/themes/ford-MY20/images/night/mods/syncmood_icon.png
        rm -f /fs/mp/fordhmi/qml/themes/ford-MY20/images/day/mods/syncmood_icon.png
    fi

    progress 90
    output "Setting RO permissions..." 1
    remount_ro.sh
    sync; sync; sync

    progress 100
    output "${FANCYNAME} uninstalled. Remove USB stick to reboot." 1
    installationTerminated "uninstalled"
fi

# ---------------- INSTALLATION ----------------
progress 10
output "Checking mod files..." 1
if [ ! -f "$PATCH_FILE" ] || [ ! -f "${QML_SRC}/ClockView.qml" ] || [ ! -f "${QML_SRC}/HomeClockOverlay.qml" ]; then
    output "ERROR: Missing files on USB stick." 2
    installationTerminated "aborted"
fi

progress 20
output "Checking if Home.qml can be patched safely..." 2
if ! /fs/rwdata/dev/patch -l --dry-run -p0 < "$PATCH_FILE" > /fs/usb0/patch.log 2>&1; then
    output "ERROR: Home.qml patch incompatible! Check patch.log on USB." 2
    installationTerminated "aborted"
fi

progress 30
output "Setting RW permissions..." 1
remount_rw.sh
sleep 1

progress 40
output "Installing shared QML core..." 1
mkdir -p "$CORE_DIR"
chmod 755 /fs/mp/fordhmi/qml/mods "$CORE_DIR"
for f in SyncMoodConfig.qml SyncMoodI18n.qml DateWindow.qml ModeIcon.qml DigitalClock.qml AnalogQmlClock.qml AnalogPngClock.qml ClockView.qml HomeClockOverlay.qml; do
    [ -f "${QML_SRC}/${f}" ] && cp -f "${QML_SRC}/${f}" "${CORE_DIR}/"
done
chmod 644 "${CORE_DIR}"/*.qml

progress 55
output "Preparing /fs/images/fmods_mods_data/syncmood..." 1
mkdir -p /fs/images/fmods_mods_data "$DATA_DIR" "${DATA_DIR}/clockPacks" "${DATA_DIR}/photos" "${DATA_DIR}/videos" "${DATA_DIR}/icons" "${DATA_DIR}/lang" "${DATA_DIR}/docs"
chmod 755 /fs/images/fmods_mods_data "$DATA_DIR" "${DATA_DIR}/clockPacks" "${DATA_DIR}/photos" "${DATA_DIR}/videos" "${DATA_DIR}/icons" "${DATA_DIR}/lang" "${DATA_DIR}/docs"
[ -f "${DATA_DIR}/config.json" ] || { echo "{}" > "${DATA_DIR}/config.json"; chmod 644 "${DATA_DIR}/config.json"; }
[ -f "${DATA_DIR}/import_cmd.txt" ] || { echo -n "idle" > "${DATA_DIR}/import_cmd.txt"; chmod 644 "${DATA_DIR}/import_cmd.txt"; }

if [ -d "$LANG_SRC" ]; then
    cp -f "${LANG_SRC}"/*.json "${DATA_DIR}/lang/"
    chmod 644 "${DATA_DIR}/lang"/*.json
fi

if [ -d "$DOCS_SRC" ]; then
    cp -f "${DOCS_SRC}"/README*.md "${DATA_DIR}/docs/"
    chmod 644 "${DATA_DIR}/docs"/README*.md
fi

if [ -d "$CUSTOM_DIR" ] && [ -f "${QML_SRC}/SyncMoodSettings.qml" ]; then
    cp -f "${QML_SRC}/SyncMoodSettings.qml" "${CUSTOM_DIR}/"
    chmod 644 "${CUSTOM_DIR}/SyncMoodSettings.qml"
fi

if [ -f "${FILES_DIR}/icons/syncmood_icon.png" ]; then
    ICON_NIGHT_DIR="/fs/mp/fordhmi/qml/themes/ford-MY20/icons/night/40x40/mods"
    ICON_DAY_DIR="/fs/mp/fordhmi/qml/themes/ford-MY20/icons/day/40x40/mods"
    mkdir -p "$ICON_NIGHT_DIR" "$ICON_DAY_DIR"
    DAY_SRC="${FILES_DIR}/icons/syncmood_icon.png"
    [ -f "${FILES_DIR}/icons/syncmood_icon_day.png" ] && DAY_SRC="${FILES_DIR}/icons/syncmood_icon_day.png"
    for st in active activepressed inactive selected selectedpressed; do
        cp -f "${FILES_DIR}/icons/syncmood_icon.png" "${ICON_NIGHT_DIR}/syncmood_icon_${st}.png"
        cp -f "$DAY_SRC" "${ICON_DAY_DIR}/syncmood_icon_${st}.png"
        chmod 644 "${ICON_NIGHT_DIR}/syncmood_icon_${st}.png" "${ICON_DAY_DIR}/syncmood_icon_${st}.png"
    done
fi

progress 70
output "Installing background importer..." 1
if [ -f "$SCRIPT_SRC" ]; then
    cp -f "$SCRIPT_SRC" "$IMPORTER"
    chmod 755 "$IMPORTER"
    if [ -f "$STARTUP" ] && ! grep -q "syncmood_importer.sh" "$STARTUP"; then
        echo "${IMPORTER} &" >> "$STARTUP"
    fi
fi

progress 80
output "Patching Home.qml..." 1
cp -p "$HOME_QML" "$HOME_BAK"
/fs/rwdata/dev/patch -l -p0 < "$PATCH_FILE"
chmod 644 "$HOME_QML" "$HOME_BAK"

touch "$INSTALLED_MODS"
if ! grep -qE "^${MODNAME}[[:space:]]*$" "$INSTALLED_MODS"; then
    echo "$MODNAME" >> "$INSTALLED_MODS"
    chmod 644 "$INSTALLED_MODS"
fi

progress 90
output "Setting RO permissions..." 1
remount_ro.sh
sync; sync; sync

progress 100
output "Installation completed. Remove USB stick to reboot." 1
installationTerminated "completed"
