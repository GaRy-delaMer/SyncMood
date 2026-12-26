#!/bin/sh

FANCYNAME="SyncChron"
VERSION="1.0"

PATH=/fs/rwdata/dev:$PATH

USB_ROOT="/fs/usb0/SyncMood"
DATA_DIR="/fs/images/fmods_mods_data/syncmood"
PACKS_DEST="${DATA_DIR}/clockPacks"
PHOTOS_DEST="${DATA_DIR}/photos"
VIDEO_DEST="${DATA_DIR}/videos"
ICONS_DEST="${DATA_DIR}/icons"
LANG_DEST="${DATA_DIR}/lang"
DOCS_DEST="${DATA_DIR}/docs"

DISPLAY=/fs/tmpfs/status
POPUP=/tmp/popup.txt
MIN_FREE_KB=153600

output() { echo "${1}" > "$DISPLAY"; sleep "${2}"; }
progress() { echo "PROGRESS ${1}" > "$DISPLAY"; }
displayMessage() { echo "${1}" > "$POPUP"; utserviceutility popup "$POPUP"; exit 0; }

if ! grep -qE "MODS_TOOLS|FMODS_TOOLS" /fs/rwdata/dev/mods_tools.txt; then
    displayMessage "FMods Tools not found. Aborted."
fi

if [ ! -d "$USB_ROOT" ]; then
    displayMessage "Folder /SyncMood not found on USB."
fi

instutility &
sleep 2
output "DEV ${FANCYNAME} v${VERSION} - SyncMood Resources" 1

mkdir -p "$PACKS_DEST" "$PHOTOS_DEST" "$VIDEO_DEST" "$ICONS_DEST" "$LANG_DEST"
COUNT_P=0; COUNT_PH=0; COUNT_V=0; COUNT_I=0; COUNT_L=0

progress 20
output "Importing clock packs..." 1
if [ -d "${USB_ROOT}/clockPacks" ]; then
    import_numbered_dir() {
        SRC_DIR="$1"
        PREFIX="$2"
        for dial in "$SRC_DIR"/clockCalm*.png; do
            [ -f "$dial" ] || continue
            BASE=$(basename "$dial" .png); NUM=${BASE#clockCalm}
            [ -n "$NUM" ] || continue
            DEST="${PACKS_DEST}/${PREFIX}_${NUM}"
            rm -rf "$DEST" && mkdir -p "$DEST"
            cp -f "$dial" "${DEST}/dial.png"
            [ -f "${SRC_DIR}/hourCalm${NUM}.png" ] && cp -f "${SRC_DIR}/hourCalm${NUM}.png" "${DEST}/hour.png"
            [ -f "${SRC_DIR}/minuCalm${NUM}.png" ] && cp -f "${SRC_DIR}/minuCalm${NUM}.png" "${DEST}/minute.png"
            [ -f "${SRC_DIR}/secCalm${NUM}.png" ]  && cp -f "${SRC_DIR}/secCalm${NUM}.png" "${DEST}/second.png"
            [ -f "${SRC_DIR}/dotCalm${NUM}.png" ]  && cp -f "${SRC_DIR}/dotCalm${NUM}.png" "${DEST}/dot.png"
            chmod 755 "$DEST"; chmod 644 "$DEST"/*.png
            COUNT_P=$((COUNT_P + 1))
        done
    }

    for dir in "${USB_ROOT}/clockPacks"/*; do
        [ -d "$dir" ] || continue
        NAME=$(basename "$dir")
        case "$NAME" in ""|*/*|*..*|*\\*) continue ;; esac
        if [ -f "$dir/dial.png" ]; then
            rm -rf "${PACKS_DEST}/${NAME}" && mkdir -p "${PACKS_DEST}/${NAME}"
            cp -f "$dir"/*.png "${PACKS_DEST}/${NAME}/"
            chmod 755 "${PACKS_DEST}/${NAME}"; chmod 644 "${PACKS_DEST}/${NAME}"/*.png
            COUNT_P=$((COUNT_P + 1))
        else
            import_numbered_dir "$dir" "$NAME"
        fi
    done

    import_numbered_dir "${USB_ROOT}/clockPacks" "pack"
fi

progress 45
output "Importing photos..." 1
if [ -d "${USB_ROOT}/photos" ]; then
    for img in "${USB_ROOT}/photos"/*.png "${USB_ROOT}/photos"/*.jpg "${USB_ROOT}/photos"/*.jpeg "${USB_ROOT}/photos"/*.PNG "${USB_ROOT}/photos"/*.JPG "${USB_ROOT}/photos"/*.JPEG; do
        [ -f "$img" ] || continue
        cp -f "$img" "$PHOTOS_DEST/" && chmod 644 "${PHOTOS_DEST}/$(basename "$img")"
        COUNT_PH=$((COUNT_PH + 1))
    done
fi

progress 65
output "Importing videos (150 MB reserve)..." 1
if [ -d "${USB_ROOT}/videos" ]; then
    for vid in "${USB_ROOT}/videos"/*.mp4 "${USB_ROOT}/videos"/*.MP4; do
        [ -f "$vid" ] || continue
        VNAME=$(basename "$vid"); VBASE="${VNAME%.*}"
        FILE_BYTES=$(wc -c < "$vid" 2>/dev/null)
        FILE_KB=$(((FILE_BYTES + 1023) / 1024))
        AVAIL=$(df -k "$DATA_DIR" 2>/dev/null | awk 'NR==2 {print $4}')
        case "$AVAIL" in ''|*[!0-9]*) AVAIL="" ;; esac
        if [ -n "$AVAIL" ] && [ "$AVAIL" -lt "$((FILE_KB + MIN_FREE_KB))" ]; then
            output "Skipped ${VNAME}: not enough free space" 1
            continue
        fi
        cp -f "$vid" "${VIDEO_DEST}/${VNAME}" && chmod 644 "${VIDEO_DEST}/${VNAME}"
        [ -f "${USB_ROOT}/videos/${VBASE}.png" ] && cp -f "${USB_ROOT}/videos/${VBASE}.png" "${VIDEO_DEST}/${VBASE}.png" && chmod 644 "${VIDEO_DEST}/${VBASE}.png"
        COUNT_V=$((COUNT_V + 1))
    done
fi

progress 82
output "Importing icons and languages..." 1
if [ -d "${USB_ROOT}/icons" ]; then
    for ic in "${USB_ROOT}/icons"/*.png; do
        [ -f "$ic" ] || continue
        cp -f "$ic" "$ICONS_DEST/" && chmod 644 "${ICONS_DEST}/$(basename "$ic")"
        COUNT_I=$((COUNT_I + 1))
    done
fi
if [ -d "${USB_ROOT}/lang" ]; then
    for jf in "${USB_ROOT}/lang"/*.json; do
        [ -f "$jf" ] || continue
        cp -f "$jf" "$LANG_DEST/" && chmod 644 "${LANG_DEST}/$(basename "$jf")"
        COUNT_L=$((COUNT_L + 1))
    done
fi

sync
progress 100
output "Done! ${COUNT_P} packs, ${COUNT_PH} photos, ${COUNT_V} videos, ${COUNT_I} icons, ${COUNT_L} langs." 2
while [ -e /fs/usb0 ]; do sleep 1; done
exit 0