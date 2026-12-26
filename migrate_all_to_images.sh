#!/bin/sh

OLD_DIR="/fs/rwdata/fmods/syncmood"
NEW_DIR="/fs/images/fmods_mods_data/syncmood"

REPORT="/fs/usb0/migration_report.txt"
POPUP="/tmp/popup.txt"

echo "=== SyncMood Full Migration to /fs/images $(date) ===" > "$REPORT"

# Espace initial
echo "--- Initial df -k ---" >> "$REPORT"
df -k /fs/rwdata /fs/images >> "$REPORT" 2>&1

mkdir -p /fs/images/fmods_mods_data "$NEW_DIR"
chmod 755 /fs/images/fmods_mods_data "$NEW_DIR"

if [ -d "$OLD_DIR" ]; then
    echo "--- Copying everything from /fs/rwdata to /fs/images ---" >> "$REPORT"
    cp -rf "${OLD_DIR}"/* "${NEW_DIR}/" >> "$REPORT" 2>&1
    sync
    echo "--- Removing old folder on /fs/rwdata ---" >> "$REPORT"
    rm -rf "$OLD_DIR"
    sync
fi

# Nettoyage d'anciennes videos sur /fs/mp/ si existantes
if [ -d "/fs/mp/fordhmi/syncmood/videos" ]; then
    mkdir -p "${NEW_DIR}/videos"
    cp -rf /fs/mp/fordhmi/syncmood/videos/* "${NEW_DIR}/videos/" 2>/dev/null
fi

echo "--- Final df -k ---" >> "$REPORT"
df -k /fs/rwdata /fs/images >> "$REPORT" 2>&1

echo "--- New folder contents ---" >> "$REPORT"
ls -la "$NEW_DIR" >> "$REPORT" 2>&1

echo "Migration finished: everything moved to /fs/images/fmods_mods_data/syncmood/ !" > "$POPUP"
/fs/rwdata/dev/utserviceutility popup "$POPUP"

exit 0