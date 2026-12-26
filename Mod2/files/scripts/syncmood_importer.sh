#!/bin/sh

DATA_DIR="/fs/images/fmods_mods_data/syncmood"
CMD_FILE="${DATA_DIR}/import_cmd.txt"
FREE_FILE="${DATA_DIR}/free_space.txt"
PHOTOS_DEST="${DATA_DIR}/photos"
PACKS_DEST="${DATA_DIR}/clockPacks"
VIDEO_DEST="${DATA_DIR}/videos"
ICONS_DEST="${DATA_DIR}/icons"
LANG_DEST="${DATA_DIR}/lang"
DOCS_DEST="${DATA_DIR}/docs"

USB_ROOT="/fs/usb0/SyncMood"
USB_VIDEOS="${USB_ROOT}/videos"
USB_PHOTOS="${USB_ROOT}/photos"
USB_PACKS="${USB_ROOT}/clockPacks"
USB_ICONS="${USB_ROOT}/icons"
USB_LANG="${USB_ROOT}/lang"
USB_DOCS="${USB_ROOT}/docs"

# Marge minimale de securite sur /fs/images (150 Mo en Ko)
MIN_FREE_KB=153600

mkdir -p /fs/images/fmods_mods_data "$DATA_DIR" "$PHOTOS_DEST" "$PACKS_DEST" "$VIDEO_DEST" "$ICONS_DEST" "$LANG_DEST" "$DOCS_DEST"
chmod 755 /fs/images/fmods_mods_data "$DATA_DIR" "$PHOTOS_DEST" "$PACKS_DEST" "$VIDEO_DEST" "$ICONS_DEST" "$LANG_DEST" "$DOCS_DEST"
if [ ! -f "$CMD_FILE" ]; then
    echo -n "idle" > "$CMD_FILE"
    chmod 644 "$CMD_FILE"
fi

get_avail_kb() {
    DF_RAW=$(df -k "$1" 2>/dev/null)
    IS_512=0
    if [ -z "$DF_RAW" ]; then
        DF_RAW=$(df "$1" 2>/dev/null)
        case "$DF_RAW" in
            *512-blocks*|*512\ blocks*) IS_512=1 ;;
        esac
    fi

    PREV=""
    FOUND=""
    for tok in $DF_RAW; do
        case "$tok" in
            *%)
                case "$PREV" in
                    ''|*[!0-9]*) ;;
                    *) FOUND="$PREV" ;;
                esac
                ;;
        esac
        PREV="$tok"
    done

    case "$FOUND" in
        ''|*[!0-9]*) echo "" ; return 1 ;;
    esac

    if [ "$IS_512" = "1" ]; then
        echo $((FOUND / 2))
    else
        echo "$FOUND"
    fi
}

update_free_space() {
    AVAIL=$(get_avail_kb "/fs/images")
    if [ -n "$AVAIL" ]; then
        MB=$((AVAIL / 1024))
        echo -n "${MB} MB" > "$FREE_FILE"
        chmod 644 "$FREE_FILE"
    fi
}

is_safe_name() {
    case "$1" in
        ""|*/*|*..*|*\\*) return 1 ;;
        *) return 0 ;;
    esac
}

update_free_space

while true; do
    if [ -f "$CMD_FILE" ]; then
        CMD=$(tr -d '\r\n' < "$CMD_FILE")

        if [ "$CMD" = "videos" ]; then
            if [ -d "$USB_VIDEOS" ]; then
                COPIED=0
                NO_SPACE=0
                for vid in "$USB_VIDEOS"/*.mp4 "$USB_VIDEOS"/*.MP4; do
                    [ -f "$vid" ] || continue
                    VNAME=$(basename "$vid")
                    VBASE="${VNAME%.*}"
                    FILE_BYTES=$(wc -c < "$vid" 2>/dev/null)
                    FILE_KB=$(((FILE_BYTES + 1023) / 1024))
                    AVAIL=$(get_avail_kb "/fs/images")

                    if [ -n "$AVAIL" ] && [ "$AVAIL" -lt "$((FILE_KB + MIN_FREE_KB))" ]; then
                        NO_SPACE=1
                        continue
                    fi

                    cp -f "$vid" "${VIDEO_DEST}/${VNAME}"
                    chmod 644 "${VIDEO_DEST}/${VNAME}"

                    if [ -f "${USB_VIDEOS}/${VBASE}.png" ]; then
                        cp -f "${USB_VIDEOS}/${VBASE}.png" "${VIDEO_DEST}/${VBASE}.png"
                        chmod 644 "${VIDEO_DEST}/${VBASE}.png"
                    fi
                    COPIED=1
                done
                sync
                update_free_space

                if [ "$NO_SPACE" = "1" ] && [ "$COPIED" = "0" ]; then
                    echo -n "no_space" > "$CMD_FILE"
                elif [ "$COPIED" = "1" ]; then
                    echo -n "done" > "$CMD_FILE"
                else
                    echo -n "not_found" > "$CMD_FILE"
                fi
            else
                echo -n "not_found" > "$CMD_FILE"
            fi

        elif [ "$CMD" = "photos" ]; then
            if [ -d "$USB_PHOTOS" ]; then
                COPIED=0
                for img in "$USB_PHOTOS"/*.png "$USB_PHOTOS"/*.jpg "$USB_PHOTOS"/*.jpeg "$USB_PHOTOS"/*.PNG "$USB_PHOTOS"/*.JPG "$USB_PHOTOS"/*.JPEG; do
                    [ -f "$img" ] || continue
                    PNAME=$(basename "$img")
                    cp -f "$img" "${PHOTOS_DEST}/${PNAME}"
                    chmod 644 "${PHOTOS_DEST}/${PNAME}"
                    COPIED=1
                done
                sync
                update_free_space
                if [ "$COPIED" = "1" ]; then
                    echo -n "done" > "$CMD_FILE"
                else
                    echo -n "not_found" > "$CMD_FILE"
                fi
            else
                echo -n "not_found" > "$CMD_FILE"
            fi

        elif [ "$CMD" = "packs" ]; then
            if [ -d "$USB_PACKS" ]; then
                COPIED=0

                import_numbered_dir() {
                    SRC_DIR="$1"
                    PREFIX="$2"
                    for dial in "$SRC_DIR"/clockCalm*.png; do
                        [ -f "$dial" ] || continue
                        BASE=$(basename "$dial" .png)
                        NUM=${BASE#clockCalm}
                        [ -n "$NUM" ] || continue
                        DEST="${PACKS_DEST}/${PREFIX}_${NUM}"
                        rm -rf "$DEST"
                        mkdir -p "$DEST"
                        cp -f "$dial" "${DEST}/dial.png"
                        [ -f "${SRC_DIR}/hourCalm${NUM}.png" ] && cp -f "${SRC_DIR}/hourCalm${NUM}.png" "${DEST}/hour.png"
                        [ -f "${SRC_DIR}/minuCalm${NUM}.png" ] && cp -f "${SRC_DIR}/minuCalm${NUM}.png" "${DEST}/minute.png"
                        [ -f "${SRC_DIR}/secCalm${NUM}.png" ]  && cp -f "${SRC_DIR}/secCalm${NUM}.png" "${DEST}/second.png"
                        [ -f "${SRC_DIR}/dotCalm${NUM}.png" ]  && cp -f "${SRC_DIR}/dotCalm${NUM}.png" "${DEST}/dot.png"
                        chmod 755 "$DEST"
                        chmod 644 "$DEST"/*.png
                        COPIED=1
                    done
                }

                for dir in "$USB_PACKS"/*; do
                    [ -d "$dir" ] || continue
                    NAME=$(basename "$dir")
                    is_safe_name "$NAME" || continue
                    if [ -f "$dir/dial.png" ]; then
                        rm -rf "${PACKS_DEST}/${NAME}"
                        mkdir -p "${PACKS_DEST}/${NAME}"
                        cp -f "$dir"/*.png "${PACKS_DEST}/${NAME}/"
                        chmod 755 "${PACKS_DEST}/${NAME}"
                        chmod 644 "${PACKS_DEST}/${NAME}"/*.png
                        COPIED=1
                    else
                        import_numbered_dir "$dir" "$NAME"
                    fi
                done

                import_numbered_dir "$USB_PACKS" "pack"

                sync
                update_free_space
                if [ "$COPIED" = "1" ]; then
                    echo -n "done" > "$CMD_FILE"
                else
                    echo -n "not_found" > "$CMD_FILE"
                fi
            else
                echo -n "not_found" > "$CMD_FILE"
            fi

        elif [ "$CMD" = "icons" ]; then
            if [ -d "$USB_ICONS" ]; then
                COPIED=0
                for ic in "$USB_ICONS"/*.png; do
                    [ -f "$ic" ] || continue
                    INAME=$(basename "$ic")
                    cp -f "$ic" "${ICONS_DEST}/${INAME}"
                    chmod 644 "${ICONS_DEST}/${INAME}"
                    COPIED=1
                done
                sync
                if [ "$COPIED" = "1" ]; then
                    echo -n "done" > "$CMD_FILE"
                else
                    echo -n "not_found" > "$CMD_FILE"
                fi
            else
                echo -n "not_found" > "$CMD_FILE"
            fi

        elif [ "$CMD" = "lang" ]; then
            COPIED=0
            if [ -d "$USB_LANG" ]; then
                for jf in "$USB_LANG"/*.json; do
                    [ -f "$jf" ] || continue
                    JNAME=$(basename "$jf")
                    cp -f "$jf" "${LANG_DEST}/${JNAME}"
                    chmod 644 "${LANG_DEST}/${JNAME}"
                    COPIED=1
                done
                for md in "$USB_LANG"/README*.md; do
                    [ -f "$md" ] || continue
                    MNAME=$(basename "$md")
                    cp -f "$md" "${DOCS_DEST}/${MNAME}"
                    chmod 644 "${DOCS_DEST}/${MNAME}"
                    COPIED=1
                done
            fi
            if [ -d "$USB_DOCS" ]; then
                for md in "$USB_DOCS"/README*.md; do
                    [ -f "$md" ] || continue
                    MNAME=$(basename "$md")
                    cp -f "$md" "${DOCS_DEST}/${MNAME}"
                    chmod 644 "${DOCS_DEST}/${MNAME}"
                    COPIED=1
                done
            fi
            sync
            if [ "$COPIED" = "1" ]; then
                echo -n "done" > "$CMD_FILE"
            else
                echo -n "not_found" > "$CMD_FILE"
            fi

        else
            case "$CMD" in
                del_video:*)
                    TARGET=${CMD#del_video:}
                    if is_safe_name "$TARGET" && [ -f "${VIDEO_DEST}/${TARGET}" ]; then
                        TBASE="${TARGET%.*}"
                        rm -f "${VIDEO_DEST}/${TARGET}" "${VIDEO_DEST}/${TBASE}.png"
                        sync
                        update_free_space
                        echo -n "done" > "$CMD_FILE"
                    else
                        echo -n "not_found" > "$CMD_FILE"
                    fi
                    ;;
                del_photo:*)
                    TARGET=${CMD#del_photo:}
                    if is_safe_name "$TARGET" && [ -f "${PHOTOS_DEST}/${TARGET}" ]; then
                        rm -f "${PHOTOS_DEST}/${TARGET}"
                        sync
                        update_free_space
                        echo -n "done" > "$CMD_FILE"
                    else
                        echo -n "not_found" > "$CMD_FILE"
                    fi
                    ;;
                del_pack:*)
                    TARGET=${CMD#del_pack:}
                    if is_safe_name "$TARGET" && [ -d "${PACKS_DEST}/${TARGET}" ]; then
                        rm -rf "${PACKS_DEST}/${TARGET}"
                        sync
                        update_free_space
                        echo -n "done" > "$CMD_FILE"
                    else
                        echo -n "not_found" > "$CMD_FILE"
                    fi
                    ;;
            esac
        fi
    fi

    sleep 2
done
