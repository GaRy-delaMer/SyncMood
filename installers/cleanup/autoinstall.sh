#!/bin/sh

FANCYNAME="SyncMood Cleanup"
VERSION="1.1"

PATH=/fs/rwdata/dev:$PATH

INSTALLED_MODS="/fs/mp/etc/installed_mods.txt"
DATA_DIR="/fs/images/fmods_mods_data/syncmood"
OLD_RW_DIR="/fs/rwdata/fmods/syncmood"
OLD_MP_DIR="/fs/mp/fordhmi/syncmood"

DISPLAY=/fs/tmpfs/status
POPUP=/tmp/popup.txt

output() { echo "${1}" > "$DISPLAY"; sleep "${2}"; }
progress() { echo "PROGRESS ${1}" > "$DISPLAY"; }
displayMessage() { echo "${1}" > "$POPUP"; utserviceutility popup "$POPUP"; exit 0; }

if ! grep -qE "MODS_TOOLS|FMODS_TOOLS" /fs/rwdata/dev/mods_tools.txt; then
    displayMessage "FMods Tools not found. Aborted."
fi

instutility &
sleep 2

output "DEV ${FANCYNAME} v${VERSION} - Full Data Removal" 2
progress 10

# Securite : les 2 mods doivent etre desinstalles d'abord
if [ -f "$INSTALLED_MODS" ]; then
    if grep -qE "^SYNCMOOD_HOME[[:space:]]*$" "$INSTALLED_MODS" || grep -qE "^SYNCMOOD_CALMSCREEN[[:space:]]*$" "$INSTALLED_MODS"; then
        output "ERROR: Uninstall SyncMood Home and CalmScreen first!" 3
        while [ -e /fs/usb0 ]; do sleep 1; done
        exit 0
    fi
fi

# Compte a rebours d'annulation
output "WARNING: Deleting ALL SyncMood data/media in 6s (remove USB to cancel)..." 1
for sec in 5 4 3 2 1; do
    if [ ! -e /fs/usb0 ]; then
        output "Cleanup cancelled." 2
        exit 0
    fi
    output "Deleting in ${sec}s... (remove USB to cancel)" 1
done

progress 35
if [ -d "$DATA_DIR" ]; then
    output "Removing /fs/images/fmods_mods_data/syncmood..." 1
    rm -rf "$DATA_DIR"
    rmdir /fs/images/fmods_mods_data 2>/dev/null
fi

progress 60
if [ -d "$OLD_RW_DIR" ]; then
    output "Removing legacy /fs/rwdata/fmods/syncmood..." 1
    rm -rf "$OLD_RW_DIR"
    rmdir /fs/rwdata/fmods 2>/dev/null
fi

progress 80
if [ -d "$OLD_MP_DIR" ]; then
    output "Removing legacy /fs/mp/fordhmi/syncmood..." 1
    remount_rw.sh
    sleep 1
    rm -rf "$OLD_MP_DIR"
    sync
    remount_ro.sh
fi

sync
progress 100
output "All SyncMood data removed cleanly! Remove USB stick." 2
while [ -e /fs/usb0 ]; do sleep 1; done
exit 0
