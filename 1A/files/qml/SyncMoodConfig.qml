import QtQuick 2.0

Item {
    id: cfg
    visible: false

    property string dataRoot: "file:///fs/images/fmods_mods_data/syncmood/"
    property string configPath: dataRoot + "config.json"
    property string cmdPath: dataRoot + "import_cmd.txt"
    property string freeSpacePath: dataRoot + "free_space.txt"
    property string packsPath: dataRoot + "clockPacks/"
    property string photosPath: dataRoot + "photos/"
    property string videosPath: dataRoot + "videos/"
    property string iconsPath: dataRoot + "icons/"
    property string langPath: dataRoot + "lang/"
    property string docsPath: dataRoot + "docs/"
    
    property string freeSpaceText: ""

    signal configLoaded()

    readonly property var colorPalette: [
        { key: "color_white",  hex: "#FFFFFF" },
        { key: "color_blue",   hex: "#2E9BFF" },
        { key: "color_cyan",   hex: "#00E5FF" },
        { key: "color_red",    hex: "#FF3B30" },
        { key: "color_amber",  hex: "#FF9F0A" },
        { key: "color_green",  hex: "#30D158" },
        { key: "color_gold",   hex: "#FFD60A" }
    ]

    readonly property var scalePresets: [0.75, 1.0, 1.25, 1.45]

    // ---- Commun ----
    // "auto" ou code langue (ex. "fr", "en", "de", "es"...)
    property string language: "auto"
    // 0 = 24h, 1 = 12h
    property int timeFormat: 0
    property bool showSeconds: true
    property bool showDate: true
    // Guichet date creuse a 3h sur les packs PNG (desactive par defaut)
    property bool showPngDateWindow: false
    // 0 = 16/12, 1 = 16/12/2026, 2 = Mer. 16 dec., 3 = Mercredi 16 decembre
    property int dateFormat: 2
    property int accentColorIndex: 1
    // 0 = Arabes (1-12), 1 = Romains (I-XII), 2 = Index seuls
    property int numeralStyle: 0

    // ---- Accueil (Mod 1 : SYNCMOOD_HOME) ----
    // 0 = Carte, 1 = Digitale, 2 = Analogique, 3 = Photo
    property int homeMode: 0
    // Dernier mode horloge actif (1 = Digitale, 2 = Analogique)
    property int homeLastClockMode: 1
    // 0 = Classique, 1 = Empile, 2 = Minimal
    property int homeDigitalStyle: 0
    // "qml" ou nom du dossier de pack PNG
    property string homeAnalogSource: "qml"
    property string homeImageName: ""
    // 0=BD(H), 1=BG(H), 2=HD(H), 3=HG(H), 4=DB(V), 5=DH(V), 6=GB(V), 7=GH(V)
    property int homeButtonsPos: 3
    property real homeButtonsOpacity: 0.65
    property real homeButtonsBgOpacity: 0.60
    property bool homeShowBorder: true
	property real homeBackdropOpacity: 0.35

    // ---- CalmScreen (Mod 2 : SYNCMOOD_CALMSCREEN) ----
    property bool calmVideoEnabled: true
    property string calmVideoName: ""
    property bool calmClockEnabled: true
    // 0 = Digitale, 1 = Analogique
    property int calmClockMode: 0
    // 0 = 75%, 1 = 100%, 2 = 125%, 3 = 145%
    property int calmClockScaleIndex: 1
    property int calmDigitalStyle: 0
    property string calmAnalogSource: "qml"
    property bool calmBouncing: true
    // 0 = Lente, 1 = Moyenne, 2 = Rapide
    property int calmSpeed: 1
    property bool calmShowBorder: true
    property real calmBackdropOpacity: 0.35

    readonly property color accentColor: {
        var idx = accentColorIndex;
        if (idx < 0 || idx >= colorPalette.length) idx = 0;
        return colorPalette[idx].hex;
    }

    readonly property real calmClockScale: {
        var idx = calmClockScaleIndex;
        if (idx < 0 || idx >= scalePresets.length) idx = 1;
        return scalePresets[idx];
    }

    readonly property real bounceStep: {
        if (calmSpeed === 0) return 0.25;
        if (calmSpeed === 2) return 0.85;
        return 0.45;
    }

    function resetDefaults() {
        language = "auto";
        timeFormat = 0;
        showSeconds = true;
        showDate = true;
        showPngDateWindow = false;
        dateFormat = 2;
        accentColorIndex = 1;
        numeralStyle = 0;
        homeMode = 0;
        homeLastClockMode = 1;
        homeDigitalStyle = 0;
        homeAnalogSource = "qml";
		homeBackdropOpacity = 0.35;
        homeImageName = "";
        homeButtonsPos = 3;
        homeButtonsOpacity = 0.65;
        homeButtonsBgOpacity = 0.60;
        homeShowBorder = true;
        calmVideoEnabled = true;
        calmVideoName = "";
        calmClockEnabled = true;
        calmClockMode = 0;
        calmClockScaleIndex = 1;
        calmDigitalStyle = 0;
        calmAnalogSource = "qml";
        calmBouncing = true;
        calmSpeed = 1;
        calmShowBorder = true;
        calmBackdropOpacity = 0.35;
    }

    function applyObject(obj) {
        if (!obj) return;
        if (typeof obj.language === "string")             language = obj.language;
        if (typeof obj.timeFormat === "number")           timeFormat = obj.timeFormat;
        if (typeof obj.showSeconds === "boolean")         showSeconds = obj.showSeconds;
        if (typeof obj.showDate === "boolean")            showDate = obj.showDate;
        if (typeof obj.showPngDateWindow === "boolean")   showPngDateWindow = obj.showPngDateWindow;
        if (typeof obj.dateFormat === "number")           dateFormat = obj.dateFormat;
        if (typeof obj.accentColorIndex === "number")     accentColorIndex = obj.accentColorIndex;
        if (typeof obj.numeralStyle === "number")         numeralStyle = obj.numeralStyle;

        if (typeof obj.homeMode === "number")             homeMode = obj.homeMode;
        if (typeof obj.homeLastClockMode === "number")    homeLastClockMode = obj.homeLastClockMode;
        if (typeof obj.homeDigitalStyle === "number")     homeDigitalStyle = obj.homeDigitalStyle;
        if (typeof obj.homeAnalogSource === "string")     homeAnalogSource = obj.homeAnalogSource;
        if (typeof obj.homeImageName === "string")        homeImageName = obj.homeImageName;
        if (typeof obj.homeButtonsPos === "number")       homeButtonsPos = obj.homeButtonsPos;
        if (typeof obj.homeButtonsOpacity === "number")   homeButtonsOpacity = obj.homeButtonsOpacity;
        if (typeof obj.homeButtonsBgOpacity === "number") homeButtonsBgOpacity = obj.homeButtonsBgOpacity;
        if (typeof obj.homeShowBorder === "boolean")      homeShowBorder = obj.homeShowBorder;
		if (typeof obj.homeBackdropOpacity === "number")  homeBackdropOpacity = obj.homeBackdropOpacity;

        if (typeof obj.calmVideoEnabled === "boolean")    calmVideoEnabled = obj.calmVideoEnabled;
        if (typeof obj.calmVideoName === "string")        calmVideoName = obj.calmVideoName;
        if (typeof obj.calmClockEnabled === "boolean")    calmClockEnabled = obj.calmClockEnabled;
        if (typeof obj.calmClockMode === "number")        calmClockMode = obj.calmClockMode;
        if (typeof obj.calmClockScaleIndex === "number")  calmClockScaleIndex = obj.calmClockScaleIndex;
        if (typeof obj.calmDigitalStyle === "number")     calmDigitalStyle = obj.calmDigitalStyle;
        if (typeof obj.calmAnalogSource === "string")     calmAnalogSource = obj.calmAnalogSource;
        if (typeof obj.calmBouncing === "boolean")        calmBouncing = obj.calmBouncing;
        if (typeof obj.calmSpeed === "number")            calmSpeed = obj.calmSpeed;
        if (typeof obj.calmShowBorder === "boolean")      calmShowBorder = obj.calmShowBorder;
        if (typeof obj.calmBackdropOpacity === "number")  calmBackdropOpacity = obj.calmBackdropOpacity;
    }

    function toJsonString() {
        return JSON.stringify({
            language: language,
            timeFormat: timeFormat,
            showSeconds: showSeconds,
            showDate: showDate,
            showPngDateWindow: showPngDateWindow,
            dateFormat: dateFormat,
            accentColorIndex: accentColorIndex,
            numeralStyle: numeralStyle,
            homeMode: homeMode,
            homeLastClockMode: homeLastClockMode,
            homeDigitalStyle: homeDigitalStyle,
            homeAnalogSource: homeAnalogSource,
            homeImageName: homeImageName,
            homeButtonsPos: homeButtonsPos,
            homeButtonsOpacity: homeButtonsOpacity,
            homeButtonsBgOpacity: homeButtonsBgOpacity,
            homeShowBorder: homeShowBorder,
			homeBackdropOpacity: homeBackdropOpacity,
            calmVideoEnabled: calmVideoEnabled,
            calmVideoName: calmVideoName,
            calmClockEnabled: calmClockEnabled,
            calmClockMode: calmClockMode,
            calmClockScaleIndex: calmClockScaleIndex,
            calmDigitalStyle: calmDigitalStyle,
            calmAnalogSource: calmAnalogSource,
            calmBouncing: calmBouncing,
            calmSpeed: calmSpeed,
            calmShowBorder: calmShowBorder,
            calmBackdropOpacity: calmBackdropOpacity
        });
    }

    function load() {
        try {
            var xhr = new XMLHttpRequest();
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200 || xhr.status === 0) {
                        var raw = (xhr.responseText || "").trim();
                        if (raw.length > 0) {
                            try {
                                cfg.applyObject(JSON.parse(raw));
                            } catch (e) {}
                        }
                    }
                    cfg.configLoaded();
                }
            };
            xhr.open("GET", cfg.configPath);
            xhr.send();
        } catch (e) {
            cfg.configLoaded();
        }
    }

    function save() {
        try {
            var xhr = new XMLHttpRequest();
            xhr.open("PUT", cfg.configPath);
            xhr.send(cfg.toJsonString());
        } catch (e) {}
    }

    function loadFreeSpace() {
        try {
            var xhr = new XMLHttpRequest();
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200 || xhr.status === 0) {
                        cfg.freeSpaceText = (xhr.responseText || "").trim();
                    }
                }
            };
            xhr.open("GET", cfg.freeSpacePath);
            xhr.send();
        } catch (e) {}
    }
}