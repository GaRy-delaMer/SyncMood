import QtQuick 2.0

Item {
    id: i18n
    visible: false

    property string langDir: "file:///fs/images/fmods_mods_data/syncmood/lang/"
    property string selectedLang: "auto"
    property var dict: ({})

    readonly property var fallbackStrings: ({
        "settings_title": "SyncMood",
        "btn_reset": "Reset",
        "section_common": "General",
        "section_home": "Home Screen (Mod 1)",
        "section_calm": "Calm Screen (Mod 2)",
        "section_packs": "Clock Packs (SyncChron)",
        "section_videos": "Calm Screen Videos",
        "section_photos": "Home Screen Photos",
        "section_imports": "Import from USB (/SyncMood/)",
        "language": "Language",
        "lang_auto": "Auto",
        "show_seconds": "Show seconds",
        "show_date": "Show date",
        "show_png_date": "Date window on PNG packs",
        "date_format": "Date format",
        "format_12h": "12-hour format",
        "color": "Color",
        "numerals_qml": "QML numerals",
        "numerals_arabic": "Arabic",
        "numerals_roman": "Roman",
        "numerals_ticks": "Ticks",
        "style_classic": "Classic",
        "style_stacked": "Stacked",
        "style_minimal": "Minimal",
        "home_border": "Border on clock / photo",
        "buttons_position": "Buttons position",
        "buttons_opacity": "Buttons opacity",
        "buttons_bg_opacity": "Buttons backdrop",
        "home_analog_pack": "Home analog face",
        "calm_video_enabled": "Loop video",
        "calm_clock_enabled": "Show clock",
        "calm_clock_size": "Clock size",
        "calm_bouncing": "Anti burn-in movement",
        "speed": "Speed",
        "speed_slow": "Slow",
        "speed_medium": "Medium",
        "speed_fast": "Fast",
        "calm_border": "Border around clock",
        "clock_backdrop": "Clock backdrop",
        "calm_analog_pack": "Calm analog face",
        "pack_qml": "QML",
        "import_videos": "Import videos",
        "import_photos": "Import photos",
        "import_packs": "Import clock packs",
        "import_icons": "Import button icons",
        "import_lang": "Import translations",
        "free_space": "Free space",
        "no_videos": "No videos installed yet.",
        "no_photos": "No images found.",
        "long_press_hint": "Long press an item to delete it.",
        "delete_title": "Delete?",
        "delete_confirm_video": "Delete this video?",
        "delete_confirm_photo": "Delete this photo?",
        "delete_confirm_pack": "Delete this clock pack?",
        "btn_cancel": "Cancel",
        "btn_delete": "Delete",
        "msg_working": "Please wait...",
        "msg_done": "Operation completed.",
        "msg_not_found": "No matching files found in /SyncMood/ on USB.",
        "msg_no_space": "Not enough free space to import this video.",
        "msg_timeout": "Timeout. Make sure SYNC 3 was rebooted after installation.",
        "msg_reset_done": "Settings reset to defaults.",
        "msg_no_mods": "Install SyncMood Home or SyncMood CalmScreen to configure options.",
        "toast_digital": "Digital",
        "toast_face": "Face",
        "toast_video": "Video",
		"home_backdrop": "Tile backdrop",
		"tab_general": "General",
		"tab_home": "Home",
		"tab_calm": "Calm",
		"tab_media": "Media",
		"tab_usb": "USB","tab_about": "About",
        "about_all": "Full README",
        "about_credits": "Credits",
        "about_installed": "Installed",
        "about_not_installed": "Not installed",
        "about_resources": "Resources",
        "about_missing_readme": "README file not found in /fs/images/fmods_mods_data/syncmood/docs/."
    })

    function resolveCode() {
        if (selectedLang !== "" && selectedLang !== "auto") {
            return selectedLang.toLowerCase();
        }
        var loc = Qt.locale().name || "en";
        var shortCode = loc.split("_")[0].toLowerCase();
        return shortCode.length > 0 ? shortCode : "en";
    }

    function mergeInto(base, extra) {
        var out = {};
        var k;
        for (k in base) {
            if (base.hasOwnProperty(k)) out[k] = base[k];
        }
        if (extra) {
            for (k in extra) {
                if (extra.hasOwnProperty(k)) out[k] = extra[k];
            }
        }
        return out;
    }

    function loadLanguage(codeOverride) {
        if (typeof codeOverride === "string" && codeOverride !== "") {
            selectedLang = codeOverride;
        }
        var code = resolveCode();

        readJson(langDir + "en.json", function(enObj) {
            var baseDict = mergeInto(fallbackStrings, enObj);
            if (code === "en") {
                i18n.dict = baseDict;
                return;
            }
            readJson(langDir + code + ".json", function(localObj) {
                i18n.dict = mergeInto(baseDict, localObj);
            });
        });
    }

    function readJson(url, callback) {
        try {
            var xhr = new XMLHttpRequest();
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    var parsed = null;
                    if (xhr.status === 200 || xhr.status === 0) {
                        var raw = (xhr.responseText || "").trim();
                        if (raw.length > 0) {
                            try { parsed = JSON.parse(raw); } catch (e) {}
                        }
                    }
                    callback(parsed);
                }
            };
            xhr.open("GET", url);
            xhr.send();
        } catch (e) {
            callback(null);
        }
    }

    function t(key) {
        if (dict && dict.hasOwnProperty(key)) return dict[key];
        if (fallbackStrings.hasOwnProperty(key)) return fallbackStrings[key];
        return key;
    }
}