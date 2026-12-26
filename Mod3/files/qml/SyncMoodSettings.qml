import QtQuick 2.0
import Qt.labs.folderlistmodel 2.1

import Hmi.Ford.Controls 1.0
import Hmi.Ford.Controls.Settings 1.0
import Hmi.Ford.Popups 1.0
import HmiGui 1.0
import HmiGuiFramework.Controls 1.0
import "../../mods/syncmood"

Item {
    id: root

    property string title: "SyncMood"
    property string icon: "mods/syncmood_icon"
    property var parentLoader: null

    property bool titleButton: true
    property string titleButtonText: i18n.t("btn_reset")

    property string installedModsPath: "file:///fs/mp/etc/installed_mods.txt"
    property bool mod1Installed: false
    property bool mod2Installed: false

    // 0=General, 1=Accueil, 2=Veille, 3=Medias, 4=USB, 5=A propos
    property int activeTab: 0

    property bool busy: false
    property int busyTicks: 0
    property string resultText: ""

    property bool confirmVisible: false
    property string deleteType: ""
    property string deleteName: ""

    property string readmeRaw: ""
    property string readmeFilter: "all" // "all" | "credits" | "home" | "calm" | "syncchron"
    property string readmeHtml: ""

    SyncMoodConfig {
        id: cfg
        onConfigLoaded: {
            i18n.loadLanguage(cfg.language);
            if (root.activeTab === 5) {
                root.loadReadme();
            }
        }
    }

    SyncMoodI18n {
        id: i18n
    }

    FolderListModel { id: langModel;   folder: cfg.langPath;   nameFilters: ["*.json"]; showDirs: false; sortField: FolderListModel.Name }
    FolderListModel { id: packsModel;  folder: cfg.packsPath;  showDirs: true; showFiles: false; showDotAndDotDot: false; sortField: FolderListModel.Name }
    FolderListModel { id: videosModel; folder: cfg.videosPath; nameFilters: ["*.mp4", "*.MP4"]; showDirs: false; sortField: FolderListModel.Name }
    FolderListModel { id: photosModel; folder: cfg.photosPath; nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.PNG", "*.JPG", "*.JPEG"]; showDirs: false; sortField: FolderListModel.Name }

    onParentLoaderChanged: {
        if (parentLoader !== null) {
            root.detectInstalledMods();
            cfg.load();
            cfg.loadFreeSpace();
        }
    }

    function switchTab(idx) {
        activeTab = idx;
        scrollArea.contentY = 0;
        if (idx === 5) {
            loadReadme();
        }
    }

    function detectInstalledMods() {
        try {
            var xhr = new XMLHttpRequest();
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200 || xhr.status === 0) {
                        var m1 = false;
                        var m2 = false;
                        var lines = (xhr.responseText || "").split(/\r?\n/);
                        for (var i = 0; i < lines.length; i++) {
                            var name = lines[i].trim();
                            if (name === "SYNCMOOD_HOME") m1 = true;
                            else if (name === "SYNCMOOD_CALMSCREEN") m2 = true;
                        }
                        root.mod1Installed = m1;
                        root.mod2Installed = m2;
                    }
                }
            };
            xhr.open("GET", root.installedModsPath);
            xhr.send();
        } catch (e) {}
    }

    function loadReadme() {
        var code = i18n.resolveCode().toUpperCase();
        var targetUrl = (code === "EN") ? (cfg.docsPath + "README.md") : (cfg.docsPath + "README_" + code + ".md");
        readTextFile(targetUrl, function(txt) {
            if (txt !== "" || code === "EN") {
                root.readmeRaw = txt;
                root.updateReadmeHtml();
            } else {
                readTextFile(cfg.docsPath + "README.md", function(enTxt) {
                    root.readmeRaw = enTxt;
                    root.updateReadmeHtml();
                });
            }
        });
    }

    function readTextFile(url, cb) {
        try {
            var xhr = new XMLHttpRequest();
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200 || xhr.status === 0) {
                        cb((xhr.responseText || "").trim());
                    } else {
                        cb("");
                    }
                }
            };
            xhr.open("GET", url);
            xhr.send();
        } catch (e) {
            cb("");
        }
    }

    function extractReadmeSection(md, filter) {
        if (!md || md.length === 0) return "";
        if (filter === "all") return md;

        var lines = md.split(/\r?\n/);
        var out = [];
        var inCredits = false;
        var inModBlock = false;
        var inUsbBlock = false;
        var i, line, low;

        for (i = 0; i < lines.length; i++) {
            line = lines[i];
            low = line.toLowerCase();

            if (filter === "credits") {
                if (line.indexOf("## ") === 0) {
                    if (inCredits) break;
                    if (low.indexOf("credit") !== -1 || low.indexOf("crédit") !== -1) {
                        inCredits = true;
                        out.push(line);
                    }
                } else if (inCredits) {
                    out.push(line);
                }
            } else if (filter === "home") {
                if (line.indexOf("1. ") === 0 && low.indexOf("syncmood home") !== -1) {
                    inModBlock = true;
                } else if (inModBlock && (line.indexOf("2. ") === 0 || line.indexOf("## ") === 0)) {
                    break;
                }
                if (inModBlock) out.push(line);
            } else if (filter === "calm") {
                if (line.indexOf("2. ") === 0 && low.indexOf("syncmood calmscreen") !== -1) {
                    inModBlock = true;
                } else if (inModBlock && (line.indexOf("3. ") === 0 || line.indexOf("## ") === 0)) {
                    break;
                }
                if (inModBlock) out.push(line);
            } else if (filter === "syncchron") {
                if (line.indexOf("3. ") === 0 && low.indexOf("syncchron") !== -1) {
                    inModBlock = true;
                } else if (inModBlock && line.indexOf("## ") === 0) {
                    inModBlock = false;
                }
                if (inModBlock) out.push(line);

                if (line.indexOf("## ") === 0 && low.indexOf("/syncmood/") !== -1) {
                    inUsbBlock = true;
                    out.push("");
                    out.push(line);
                } else if (inUsbBlock && line.indexOf("## ") === 0) {
                    inUsbBlock = false;
                } else if (inUsbBlock) {
                    out.push(line);
                }
            }
        }
        return out.length > 0 ? out.join("\n") : md;
    }

    function escapeHtml(s) {
        return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    function formatInlineMd(s) {
        var t = escapeHtml(s);
        t = t.replace(/\*\*([^*]+)\*\*/g, "<b>$1</b>");
        t = t.replace(/`([^`]+)`/g, "<font color='#81D4FA'>$1</font>");
        t = t.replace(/\*([^*]+)\*/g, "<i>$1</i>");
        return t;
    }

    function updateReadmeHtml() {
        var section = extractReadmeSection(root.readmeRaw, root.readmeFilter);
        if (section === "") {
            root.readmeHtml = "<font color='#CCCCCC'>" + escapeHtml(i18n.t("about_missing_readme")) + "</font>";
            return;
        }
        var lines = section.split(/\r?\n/);
        var html = [];
        var inCode = false;
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i];
            var trimmed = line.replace(/^\s+/, "");
            if (trimmed.indexOf("```") === 0) {
                inCode = !inCode;
                continue;
            }
            if (inCode) {
                html.push("<font color='#90CAF9'>" + escapeHtml(line) + "</font>");
                continue;
            }
            if (line.indexOf("# ") === 0) {
                html.push("<font color='#FFFFFF'><b>" + formatInlineMd(line.substring(2)) + "</b></font>");
            } else if (line.indexOf("## ") === 0) {
                html.push("<br/><font color='#2E9BFF'><b>" + formatInlineMd(line.substring(3)) + "</b></font>");
            } else if (trimmed.indexOf("- ") === 0 || trimmed.indexOf("* ") === 0) {
                var indent = (line.length - trimmed.length >= 2) ? "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;" : "&nbsp;&nbsp;";
                html.push(indent + "• " + formatInlineMd(trimmed.substring(2)));
            } else if (trimmed === "") {
                html.push("");
            } else {
                html.push(formatInlineMd(line));
            }
        }
        root.readmeHtml = html.join("<br/>");
    }

    function onTitleButtonClicked() {
        cfg.resetDefaults();
        cfg.save();
        i18n.loadLanguage(cfg.language);
        if (root.activeTab === 5) {
            root.loadReadme();
        }
        resultText = i18n.t("msg_reset_done");
    }

    function back() {
        if (confirmVisible) {
            confirmVisible = false;
            return;
        }
        if (parentLoader) {
            parentLoader.source = "";
            parentLoader.active = false;
        }
    }

    function refreshModels() {
        var p = cfg.packsPath;
        var v = cfg.videosPath;
        var ph = cfg.photosPath;
        var l = cfg.langPath;
        packsModel.folder = ""; packsModel.folder = p;
        videosModel.folder = ""; videosModel.folder = v;
        photosModel.folder = ""; photosModel.folder = ph;
        langModel.folder = ""; langModel.folder = l;
    }

    function askDelete(type, name) {
        deleteType = type;
        deleteName = name;
        confirmVisible = true;
    }

    function executeDelete() {
        var t = deleteType;
        var n = deleteName;
        confirmVisible = false;
        if (t === "" || n === "") return;

        if (t === "pack") {
            if (cfg.homeAnalogSource === n) cfg.homeAnalogSource = "qml";
            if (cfg.calmAnalogSource === n) cfg.calmAnalogSource = "qml";
            cfg.save();
        } else if (t === "photo" && cfg.homeImageName === n) {
            cfg.homeImageName = "";
            cfg.save();
        } else if (t === "video" && cfg.calmVideoName === n) {
            cfg.calmVideoName = "";
            cfg.save();
        }

        sendCommand("del_" + t + ":" + n);
    }

    function sendCommand(cmd) {
        resultText = "";
        busyTicks = 0;
        busy = true;
        try {
            var xhr = new XMLHttpRequest();
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status !== 200 && xhr.status !== 0) {
                        busy = false;
                        resultText = i18n.t("msg_timeout");
                    }
                }
            };
            xhr.open("PUT", cfg.cmdPath);
            xhr.send(cmd);
        } catch (e) {
            busy = false;
            resultText = i18n.t("msg_timeout");
        }
    }

    function pollCommand() {
        try {
            var xhr = new XMLHttpRequest();
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.status === 200 || xhr.status === 0) {
                        var status = (xhr.responseText || "").trim();
                        if (status === "done") {
                            busy = false;
                            resultText = i18n.t("msg_done");
                            refreshModels();
                            cfg.loadFreeSpace();
                            i18n.loadLanguage(cfg.language);
                        } else if (status === "not_found") {
                            busy = false;
                            resultText = i18n.t("msg_not_found");
                        } else if (status === "no_space") {
                            busy = false;
                            resultText = i18n.t("msg_no_space");
                            cfg.loadFreeSpace();
                        }
                    }
                }
            };
            xhr.open("GET", cfg.cmdPath);
            xhr.send();
        } catch (e) {}
    }

    Timer {
        interval: 1000
        repeat: true
        running: busy
        onTriggered: {
            busyTicks = busyTicks + 1;
            if (busyTicks > 90) {
                busy = false;
                resultText = i18n.t("msg_timeout");
            } else {
                pollCommand();
            }
        }
    }

    Component {
        id: packPreviewComp
        Item {
            property string packName: ""
            readonly property string baseUrl: cfg.packsPath + packName + "/"
            readonly property real baseW: dialP.implicitWidth > 0 ? dialP.implicitWidth : 300
            readonly property real baseH: dialP.implicitHeight > 0 ? dialP.implicitHeight : 300

            Item {
                anchors.centerIn: parent
                width: parent.baseW
                height: parent.baseH
                scale: Math.min((parent.parent.width - 10) / width, (parent.parent.height - 10) / height)

                Image { id: dialP; anchors.centerIn: parent; source: parent.parent.baseUrl + "dial.png"; cache: false; smooth: true }
                Image {
                    id: hourP; anchors.centerIn: parent; source: parent.parent.baseUrl + "hour.png"; cache: false; smooth: true
                    transform: Rotation { origin.x: hourP.width / 2; origin.y: hourP.height / 2; angle: 305 }
                }
                Image {
                    id: minP; anchors.centerIn: parent; source: parent.parent.baseUrl + "minute.png"; cache: false; smooth: true
                    transform: Rotation { origin.x: minP.width / 2; origin.y: minP.height / 2; angle: 60 }
                }
                Image {
                    id: dotP; anchors.centerIn: parent; source: parent.parent.baseUrl + "dot.png"; cache: false; smooth: true
                    visible: status === Image.Ready
                }
            }
        }
    }

    Component {
        id: sectionHeaderComp
        Item {
            property string label: ""
            width: scrollArea.width
            height: 46
            Rectangle {
                anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                height: 1; color: "#33FFFFFF"
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter
                text: label; color: cfg.accentColor; font.pixelSize: 22; font.bold: true
            }
        }
    }

    // ================= BARRE D'ONGLETS EN HAUT =================
    Item {
        id: tabBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 60

        Rectangle {
            anchors.fill: parent
            color: "#66000000"
        }
        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
            height: 1; color: "#33FFFFFF"
        }

        Row {
            anchors.centerIn: parent
            spacing: 8

            Repeater {
                model: [
                    { idx: 0, key: "tab_general", show: root.mod1Installed || root.mod2Installed },
                    { idx: 1, key: "tab_home",    show: root.mod1Installed },
                    { idx: 2, key: "tab_calm",    show: root.mod2Installed },
                    { idx: 3, key: "tab_media",   show: root.mod1Installed || root.mod2Installed },
                    { idx: 4, key: "tab_usb",     show: root.mod1Installed || root.mod2Installed },
                    { idx: 5, key: "tab_about",   show: true }
                ]

                delegate: Rectangle {
                    visible: modelData.show
                    width: modelData.show ? 115 : 0
                    height: 44
                    radius: 8
                    color: root.activeTab === modelData.idx ? cfg.accentColor : "#252932"
                    border.color: root.activeTab === modelData.idx ? "#FFFFFF" : "#55FFFFFF"
                    border.width: root.activeTab === modelData.idx ? 2 : 1

                    Text {
                        anchors.centerIn: parent
                        text: i18n.t(modelData.key)
                        color: "white"
                        font.pixelSize: 19
                        font.bold: root.activeTab === modelData.idx
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.switchTab(modelData.idx)
                    }
                }
            }
        }
    }

    // Message si aucun mod installe (hors onglet A propos)
    Item {
        anchors.top: tabBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        visible: !root.mod1Installed && !root.mod2Installed && root.activeTab !== 5
        Text {
            anchors.centerIn: parent; width: parent.width - 60
            wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter
            color: "#CCCCCC"; font.pixelSize: 24
            text: i18n.t("msg_no_mods")
        }
    }

    Flickable {
        id: scrollArea
        anchors.top: tabBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        visible: root.mod1Installed || root.mod2Installed || root.activeTab === 5
        enabled: !busy && !confirmVisible
        clip: true
        contentHeight: (root.activeTab === 0 ? tabGeneral.height
                      : root.activeTab === 1 ? tabHome.height
                      : root.activeTab === 2 ? tabCalm.height
                      : root.activeTab === 3 ? tabMedia.height
                      : root.activeTab === 4 ? tabUsb.height
                      : tabAbout.height) + 30

        // ================= ONGLET 0 : GENERAL =================
        Column {
            id: tabGeneral
            width: scrollArea.width
            spacing: 4
            visible: root.activeTab === 0 && (root.mod1Installed || root.mod2Installed)

            Item {
                width: tabGeneral.width
                height: Math.max(76, langRow.height + 24)
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter
                    text: i18n.t("language"); color: "white"; font.pixelSize: 26
                }
                Flow {
                    id: langRow
                    width: 450
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter
                    layoutDirection: Qt.RightToLeft
                    spacing: 8
                    Rectangle {
                        width: 90; height: 44; radius: 8
                        color: cfg.language === "auto" ? cfg.accentColor : "#2A2A2A"
                        border.color: "#66FFFFFF"; border.width: 1
                        Text { anchors.centerIn: parent; text: i18n.t("lang_auto"); color: "white"; font.pixelSize: 19 }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                cfg.language = "auto";
                                cfg.save();
                                i18n.loadLanguage("auto");
                            }
                        }
                    }
                    Repeater {
                        model: langModel
                        delegate: Rectangle {
                            width: 68; height: 44; radius: 8
                            color: cfg.language === model.fileBaseName ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { anchors.centerIn: parent; text: model.fileBaseName.toUpperCase(); color: "white"; font.pixelSize: 19; font.bold: true }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    cfg.language = model.fileBaseName;
                                    cfg.save();
                                    i18n.loadLanguage(cfg.language);
                                }
                            }
                        }
                    }
                }
            }

            SettingsSwitch {
                text: i18n.t("show_seconds")
                toggled: cfg.showSeconds
                onToggleButtonClicked: { cfg.showSeconds = !cfg.showSeconds; cfg.save(); }
            }

            SettingsSwitch {
                text: i18n.t("show_date")
                toggled: cfg.showDate
                onToggleButtonClicked: { cfg.showDate = !cfg.showDate; cfg.save(); }
            }

            Item {
                width: tabGeneral.width; height: dateFmtFlow.height + 54
                visible: cfg.showDate
                Text { x: 20; y: 10; text: i18n.t("date_format"); color: "white"; font.pixelSize: 24 }
                Flow {
                    id: dateFmtFlow
                    x: 20; y: 46; width: parent.width - 40; spacing: 10
                    Repeater {
                        model: [
                            new Date().toLocaleDateString(Qt.locale(), "dd/MM"),
                            new Date().toLocaleDateString(Qt.locale(), "dd/MM/yyyy"),
                            new Date().toLocaleDateString(Qt.locale(), "ddd dd MMM"),
                            new Date().toLocaleDateString(Qt.locale(), "dddd dd MMMM")
                        ]
                        delegate: Rectangle {
                            width: Math.max(110, fmtText.implicitWidth + 24)
                            height: 44; radius: 8
                            color: cfg.dateFormat === index ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { id: fmtText; anchors.centerIn: parent; text: modelData; color: "white"; font.pixelSize: 18 }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.dateFormat = index; cfg.save(); } }
                        }
                    }
                }
            }

            SettingsSwitch {
                text: i18n.t("show_png_date")
                toggled: cfg.showPngDateWindow
                onToggleButtonClicked: { cfg.showPngDateWindow = !cfg.showPngDateWindow; cfg.save(); }
            }

            SettingsSwitch {
                text: i18n.t("format_12h")
                toggled: cfg.timeFormat === 1
                onToggleButtonClicked: { cfg.timeFormat = (cfg.timeFormat === 1) ? 0 : 1; cfg.save(); }
            }

            Item {
                width: tabGeneral.width; height: 74
                Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: i18n.t("color"); color: "white"; font.pixelSize: 26 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 12
                    Repeater {
                        model: cfg.colorPalette.length
                        delegate: Rectangle {
                            width: 44; height: 44; radius: 22
                            color: cfg.colorPalette[index].hex
                            border.color: cfg.accentColorIndex === index ? "#FFFFFF" : "#44FFFFFF"
                            border.width: cfg.accentColorIndex === index ? 4 : 1
                            MouseArea { anchors.fill: parent; onClicked: { cfg.accentColorIndex = index; cfg.save(); } }
                        }
                    }
                }
            }

            Item {
                width: tabGeneral.width; height: 74
                Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: i18n.t("numerals_qml"); color: "white"; font.pixelSize: 26 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                    Repeater {
                        model: [i18n.t("numerals_arabic"), i18n.t("numerals_roman"), i18n.t("numerals_ticks")]
                        delegate: Rectangle {
                            width: 120; height: 46; radius: 8
                            color: cfg.numeralStyle === index ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { anchors.centerIn: parent; text: modelData; color: "white"; font.pixelSize: 20 }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.numeralStyle = index; cfg.save(); } }
                        }
                    }
                }
            }
        }

        // ================= ONGLET 1 : ACCUEIL (MOD 1) =================
        Column {
            id: tabHome
            width: scrollArea.width
            spacing: 4
            visible: root.activeTab === 1 && root.mod1Installed

            SettingsSwitch {
                text: i18n.t("home_border")
                toggled: cfg.homeShowBorder
                onToggleButtonClicked: { cfg.homeShowBorder = !cfg.homeShowBorder; cfg.save(); }
            }

            Item {
                width: tabHome.width; height: 74
                Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: i18n.t("home_backdrop"); color: "white"; font.pixelSize: 26 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                    Repeater {
                        model: [{ l: "0%", v: 0.0 }, { l: "20%", v: 0.20 }, { l: "40%", v: 0.40 }, { l: "65%", v: 0.65 }, { l: "100%", v: 1.0 }]
                        delegate: Rectangle {
                            width: 72; height: 46; radius: 8
                            color: Math.abs(cfg.homeBackdropOpacity - modelData.v) < 0.05 ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { anchors.centerIn: parent; text: modelData.l; color: "white"; font.pixelSize: 19 }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.homeBackdropOpacity = modelData.v; cfg.save(); } }
                        }
                    }
                }
            }

            Item {
                width: tabHome.width; height: 74
                Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: i18n.t("buttons_opacity"); color: "white"; font.pixelSize: 26 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                    Repeater {
                        model: [{ l: "35%", v: 0.35 }, { l: "65%", v: 0.65 }, { l: "100%", v: 1.0 }]
                        delegate: Rectangle {
                            width: 92; height: 46; radius: 8
                            color: Math.abs(cfg.homeButtonsOpacity - modelData.v) < 0.05 ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { anchors.centerIn: parent; text: modelData.l; color: "white"; font.pixelSize: 20 }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.homeButtonsOpacity = modelData.v; cfg.save(); } }
                        }
                    }
                }
            }

            Item {
                width: tabHome.width; height: 74
                Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: i18n.t("buttons_bg_opacity"); color: "white"; font.pixelSize: 26 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                    Repeater {
                        model: [{ l: "0%", v: 0.0 }, { l: "40%", v: 0.40 }, { l: "60%", v: 0.60 }, { l: "80%", v: 0.80 }]
                        delegate: Rectangle {
                            width: 82; height: 46; radius: 8
                            color: Math.abs(cfg.homeButtonsBgOpacity - modelData.v) < 0.05 ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { anchors.centerIn: parent; text: modelData.l; color: "white"; font.pixelSize: 20 }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.homeButtonsBgOpacity = modelData.v; cfg.save(); } }
                        }
                    }
                }
            }

            Item {
                width: tabHome.width; height: posFlow.height + 56
                Text { x: 20; y: 12; text: i18n.t("buttons_position"); color: "white"; font.pixelSize: 26 }
                Flow {
                    id: posFlow
                    x: 20; y: 50; width: parent.width - 40; spacing: 10
                    Repeater {
                        model: [
                            { bx: 29, by: 29, bw: 24, bh: 6  },
                            { bx: 3,  by: 29, bw: 24, bh: 6  },
                            { bx: 29, by: 3,  bw: 24, bh: 6  },
                            { bx: 3,  by: 3,  bw: 24, bh: 6  },
                            { bx: 47, by: 11, bw: 6,  bh: 24 },
                            { bx: 47, by: 3,  bw: 6,  bh: 24 },
                            { bx: 3,  by: 11, bw: 6,  bh: 24 },
                            { bx: 3,  by: 3,  bw: 6,  bh: 24 }
                        ]
                        delegate: Rectangle {
                            width: 76; height: 54; radius: 8
                            color: cfg.homeButtonsPos === index ? "#263D5C" : "#202020"
                            border.color: cfg.homeButtonsPos === index ? cfg.accentColor : "#55FFFFFF"
                            border.width: cfg.homeButtonsPos === index ? 3 : 1
                            Rectangle {
                                anchors.centerIn: parent; width: 56; height: 38; radius: 4
                                color: "#0C0E12"; border.color: "#77FFFFFF"; border.width: 1
                                Rectangle {
                                    x: modelData.bx; y: modelData.by; width: modelData.bw; height: modelData.bh; radius: 3
                                    color: cfg.homeButtonsPos === index ? cfg.accentColor : "#CCCCCC"
                                }
                            }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.homeButtonsPos = index; cfg.save(); } }
                        }
                    }
                }
            }

            Loader { sourceComponent: sectionHeaderComp; onLoaded: item.label = Qt.binding(function() { return i18n.t("home_analog_pack"); }) }
            Text { x: 20; width: tabHome.width - 40; color: "#AAAAAA"; font.pixelSize: 18; text: i18n.t("long_press_hint") }
            Item {
                width: tabHome.width; height: homePackFlow.height + 16
                Flow {
                    id: homePackFlow; x: 20; width: parent.width - 40; spacing: 10
                    Rectangle {
                        width: 110; height: 110; radius: 8
                        color: cfg.homeAnalogSource === "qml" ? cfg.accentColor : "#2A2A2A"
                        border.color: "#66FFFFFF"; border.width: 1
                        Text { anchors.centerIn: parent; text: i18n.t("pack_qml"); color: "white"; font.pixelSize: 22; font.bold: true }
                        MouseArea { anchors.fill: parent; onClicked: { cfg.homeAnalogSource = "qml"; cfg.save(); } }
                    }
                    Repeater {
                        model: packsModel
                        delegate: Rectangle {
                            width: 110; height: 110; radius: 8; clip: true
                            color: cfg.homeAnalogSource === model.fileName ? cfg.accentColor : "#202020"
                            border.color: "#66FFFFFF"; border.width: 1
                            Loader { anchors.fill: parent; sourceComponent: packPreviewComp; onLoaded: item.packName = model.fileName }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: { cfg.homeAnalogSource = model.fileName; cfg.save(); }
                                onPressAndHold: root.askDelete("pack", model.fileName)
                            }
                        }
                    }
                }
            }
        }

        // ================= ONGLET 2 : VEILLE (MOD 2) =================
        Column {
            id: tabCalm
            width: scrollArea.width
            spacing: 4
            visible: root.activeTab === 2 && root.mod2Installed

            SettingsSwitch {
                text: i18n.t("calm_video_enabled")
                toggled: cfg.calmVideoEnabled
                onToggleButtonClicked: { cfg.calmVideoEnabled = !cfg.calmVideoEnabled; cfg.save(); }
            }

            SettingsSwitch {
                text: i18n.t("calm_clock_enabled")
                toggled: cfg.calmClockEnabled
                onToggleButtonClicked: { cfg.calmClockEnabled = !cfg.calmClockEnabled; cfg.save(); }
            }

            Item {
                width: tabCalm.width; height: 74
                Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: i18n.t("calm_clock_size"); color: "white"; font.pixelSize: 26 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                    Repeater {
                        model: ["75%", "100%", "125%", "145%"]
                        delegate: Rectangle {
                            width: 86; height: 46; radius: 8
                            color: cfg.calmClockScaleIndex === index ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { anchors.centerIn: parent; text: modelData; color: "white"; font.pixelSize: 20 }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.calmClockScaleIndex = index; cfg.save(); } }
                        }
                    }
                }
            }

            SettingsSwitch {
                text: i18n.t("calm_bouncing")
                toggled: cfg.calmBouncing
                onToggleButtonClicked: { cfg.calmBouncing = !cfg.calmBouncing; cfg.save(); }
            }

            Item {
                width: tabCalm.width; height: 74; visible: cfg.calmBouncing
                Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: i18n.t("speed"); color: "white"; font.pixelSize: 26 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                    Repeater {
                        model: [i18n.t("speed_slow"), i18n.t("speed_medium"), i18n.t("speed_fast")]
                        delegate: Rectangle {
                            width: 120; height: 46; radius: 8
                            color: cfg.calmSpeed === index ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { anchors.centerIn: parent; text: modelData; color: "white"; font.pixelSize: 20 }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.calmSpeed = index; cfg.save(); } }
                        }
                    }
                }
            }

            SettingsSwitch {
                text: i18n.t("calm_border")
                toggled: cfg.calmShowBorder
                onToggleButtonClicked: { cfg.calmShowBorder = !cfg.calmShowBorder; cfg.save(); }
            }

            Item {
                width: tabCalm.width; height: 74
                Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter; text: i18n.t("clock_backdrop"); color: "white"; font.pixelSize: 26 }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                    Repeater {
                        model: [{ l: "0%", v: 0.0 }, { l: "35%", v: 0.35 }, { l: "60%", v: 0.6 }, { l: "80%", v: 0.8 }]
                        delegate: Rectangle {
                            width: 82; height: 46; radius: 8
                            color: Math.abs(cfg.calmBackdropOpacity - modelData.v) < 0.05 ? cfg.accentColor : "#2A2A2A"
                            border.color: "#66FFFFFF"; border.width: 1
                            Text { anchors.centerIn: parent; text: modelData.l; color: "white"; font.pixelSize: 20 }
                            MouseArea { anchors.fill: parent; onClicked: { cfg.calmBackdropOpacity = modelData.v; cfg.save(); } }
                        }
                    }
                }
            }

            Loader { sourceComponent: sectionHeaderComp; onLoaded: item.label = Qt.binding(function() { return i18n.t("calm_analog_pack"); }) }
            Text { x: 20; width: tabCalm.width - 40; color: "#AAAAAA"; font.pixelSize: 18; text: i18n.t("long_press_hint") }
            Item {
                width: tabCalm.width; height: calmPackFlow.height + 16
                Flow {
                    id: calmPackFlow; x: 20; width: parent.width - 40; spacing: 10
                    Rectangle {
                        width: 110; height: 110; radius: 8
                        color: cfg.calmAnalogSource === "qml" ? cfg.accentColor : "#2A2A2A"
                        border.color: "#66FFFFFF"; border.width: 1
                        Text { anchors.centerIn: parent; text: i18n.t("pack_qml"); color: "white"; font.pixelSize: 22; font.bold: true }
                        MouseArea { anchors.fill: parent; onClicked: { cfg.calmAnalogSource = "qml"; cfg.save(); } }
                    }
                    Repeater {
                        model: packsModel
                        delegate: Rectangle {
                            width: 110; height: 110; radius: 8; clip: true
                            color: cfg.calmAnalogSource === model.fileName ? cfg.accentColor : "#202020"
                            border.color: "#66FFFFFF"; border.width: 1
                            Loader { anchors.fill: parent; sourceComponent: packPreviewComp; onLoaded: item.packName = model.fileName }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: { cfg.calmAnalogSource = model.fileName; cfg.save(); }
                                onPressAndHold: root.askDelete("pack", model.fileName)
                            }
                        }
                    }
                }
            }
        }

        // ================= ONGLET 3 : MEDIAS (PHOTOS & VIDEOS) =================
        Column {
            id: tabMedia
            width: scrollArea.width
            spacing: 8
            visible: root.activeTab === 3 && (root.mod1Installed || root.mod2Installed)

            Column {
                width: tabMedia.width; spacing: 6
                visible: root.mod1Installed
                Loader { sourceComponent: sectionHeaderComp; onLoaded: item.label = Qt.binding(function() { return i18n.t("section_photos"); }) }
                Text {
                    x: 20; width: tabMedia.width - 40; color: "#AAAAAA"; font.pixelSize: 18
                    text: photosModel.count > 0 ? i18n.t("long_press_hint") : i18n.t("no_photos")
                }
                Item {
                    width: tabMedia.width; height: photosFlow.height + 14
                    Flow {
                        id: photosFlow; x: 20; width: parent.width - 40; spacing: 12
                        Repeater {
                            model: photosModel
                            delegate: Rectangle {
                                width: 140; height: 105; radius: 8; color: "#202020"; clip: true
                                border.color: cfg.homeImageName === model.fileName ? cfg.accentColor : "#55FFFFFF"
                                border.width: cfg.homeImageName === model.fileName ? 4 : 1
                                Image { anchors.fill: parent; anchors.margins: 4; source: cfg.photosPath + model.fileName; fillMode: Image.PreserveAspectCrop; cache: false; smooth: true }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: { cfg.homeImageName = model.fileName; cfg.save(); }
                                    onPressAndHold: root.askDelete("photo", model.fileName)
                                }
                            }
                        }
                    }
                }
            }

            Column {
                width: tabMedia.width; spacing: 6
                visible: root.mod2Installed
                Loader { sourceComponent: sectionHeaderComp; onLoaded: item.label = Qt.binding(function() { return i18n.t("section_videos"); }) }
                Text {
                    x: 20; width: tabMedia.width - 40; color: "#AAAAAA"; font.pixelSize: 18
                    text: (videosModel.count > 0 ? i18n.t("long_press_hint") : i18n.t("no_videos"))
                          + (cfg.freeSpaceText !== "" ? ("   •   " + i18n.t("free_space") + " : " + cfg.freeSpaceText) : "")
                }
                Item {
                    width: tabMedia.width; height: videosFlow.height + 14
                    Flow {
                        id: videosFlow; x: 20; width: parent.width - 40; spacing: 12
                        Repeater {
                            model: videosModel
                            delegate: Rectangle {
                                width: 170; height: 106; radius: 8; color: "#202020"; clip: true
                                border.color: cfg.calmVideoName === model.fileName ? cfg.accentColor : "#55FFFFFF"
                                border.width: cfg.calmVideoName === model.fileName ? 4 : 1
                                Image {
                                    id: vidThumb; anchors.fill: parent; anchors.margins: 4
                                    source: cfg.videosPath + model.fileBaseName + ".png"
                                    fillMode: Image.PreserveAspectCrop; cache: false; smooth: true
                                    visible: status === Image.Ready
                                }
                                Text {
                                    anchors.centerIn: parent; width: parent.width - 14
                                    visible: vidThumb.status !== Image.Ready
                                    text: model.fileBaseName; color: "white"; font.pixelSize: 17
                                    horizontalAlignment: Text.AlignHCenter; elide: Text.ElideMiddle
                                }
                                Rectangle {
                                    anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                                    height: 24; color: "#AA000000"; visible: vidThumb.status === Image.Ready
                                    Text {
                                        anchors.centerIn: parent; width: parent.width - 8
                                        text: model.fileBaseName; color: "white"; font.pixelSize: 13
                                        horizontalAlignment: Text.AlignHCenter; elide: Text.ElideMiddle
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: { cfg.calmVideoName = model.fileName; cfg.save(); }
                                    onPressAndHold: root.askDelete("video", model.fileName)
                                }
                            }
                        }
                    }
                }
            }
        }

        // ================= ONGLET 4 : IMPORTS USB (/SyncMood/) =================
        Column {
            id: tabUsb
            width: scrollArea.width
            spacing: 4
            visible: root.activeTab === 4 && (root.mod1Installed || root.mod2Installed)

            Loader { sourceComponent: sectionHeaderComp; onLoaded: item.label = Qt.binding(function() { return i18n.t("section_imports"); }) }

            ArrowButton { text: i18n.t("import_videos"); visible: root.mod2Installed; onClicked: root.sendCommand("videos") }
            ArrowButton { text: i18n.t("import_photos"); visible: root.mod1Installed; onClicked: root.sendCommand("photos") }
            ArrowButton { text: i18n.t("import_packs"); onClicked: root.sendCommand("packs") }
            ArrowButton { text: i18n.t("import_icons"); onClicked: root.sendCommand("icons") }
            ArrowButton { text: i18n.t("import_lang");  onClicked: root.sendCommand("lang") }

            Item {
                width: tabUsb.width; height: resultText !== "" ? 64 : 0
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 20
                    anchors.right: parent.right; anchors.rightMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    wrapMode: Text.WordWrap; text: resultText; color: "#DDDDDD"; font.pixelSize: 22
                }
            }
        }

        // ================= ONGLET 5 : A PROPOS (STYLE INSTALLATEUR + README) =================
        Column {
            id: tabAbout
            width: scrollArea.width
            spacing: 12
            visible: root.activeTab === 5

            Item {
                width: tabAbout.width; height: 54
                Row {
                    anchors.left: parent.left; anchors.leftMargin: 20; anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Text { text: "SYNCMOOD"; color: "#F5F8FF"; font.pixelSize: 24; font.bold: true }
                    Text { text: "SUITE"; color: "#2E9BFF"; font.pixelSize: 24; font.bold: true }
                }
                Row {
                    anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    Repeater {
                        model: [
                            { key: "all",     labelKey: "about_all" },
                            { key: "credits", labelKey: "about_credits" }
                        ]
                        delegate: Rectangle {
                            width: 126; height: 38; radius: 8
                            color: root.readmeFilter === modelData.key ? cfg.accentColor : "#252932"
                            border.color: root.readmeFilter === modelData.key ? "#FFFFFF" : "#66FFFFFF"
                            border.width: 1
                            Text { anchors.centerIn: parent; text: i18n.t(modelData.labelKey); color: "white"; font.pixelSize: 18; font.bold: root.readmeFilter === modelData.key }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: { root.readmeFilter = modelData.key; root.updateReadmeHtml(); }
                            }
                        }
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 16

                // Carte 1 : SyncMood Home
                Rectangle {
                    width: 238; height: 112; radius: 12
                    color: root.readmeFilter === "home" ? "#263D5C" : "#C0122138"
                    border.color: root.readmeFilter === "home" ? cfg.accentColor : (root.mod1Installed ? "#2ECC71" : "#6678A5D7")
                    border.width: root.readmeFilter === "home" ? 2.5 : 1.4

                    Column {
                        anchors.centerIn: parent; spacing: 6
                        Item {
                            anchors.horizontalCenter: parent.horizontalCenter; width: 46; height: 30
                            Rectangle { anchors.fill: parent; radius: 4; color: "transparent"; border.color: "white"; border.width: 2 }
                            Rectangle { x: 22; y: 0; width: 2; height: 30; color: "white" }
                            Rectangle { x: 23; y: 14; width: 23; height: 2; color: "#2E9BFF" }
                            Rectangle { x: 6; y: 8; width: 12; height: 12; radius: 6; color: "transparent"; border.color: "#2E9BFF"; border.width: 2 }
                        }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "SyncMood Home"; color: "white"; font.pixelSize: 17; font.bold: true }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.mod1Installed ? i18n.t("about_installed") : i18n.t("about_not_installed")
                            color: root.mod1Installed ? "#2ECC71" : "#9AAEC9"; font.pixelSize: 14; font.bold: root.mod1Installed
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: { root.readmeFilter = (root.readmeFilter === "home") ? "all" : "home"; root.updateReadmeHtml(); }
                    }
                }

                // Carte 2 : SyncMood CalmScreen
                Rectangle {
                    width: 238; height: 112; radius: 12
                    color: root.readmeFilter === "calm" ? "#263D5C" : "#C0122138"
                    border.color: root.readmeFilter === "calm" ? cfg.accentColor : (root.mod2Installed ? "#2ECC71" : "#6678A5D7")
                    border.width: root.readmeFilter === "calm" ? 2.5 : 1.4

                    Column {
                        anchors.centerIn: parent; spacing: 6
                        Item {
                            anchors.horizontalCenter: parent.horizontalCenter; width: 46; height: 30
                            Rectangle { anchors.fill: parent; radius: 4; color: "transparent"; border.color: "white"; border.width: 2 }
                            Text { anchors.centerIn: parent; text: "▶"; color: "#2E9BFF"; font.pixelSize: 17 }
                        }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "SyncMood CalmScreen"; color: "white"; font.pixelSize: 17; font.bold: true }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.mod2Installed ? i18n.t("about_installed") : i18n.t("about_not_installed")
                            color: root.mod2Installed ? "#2ECC71" : "#9AAEC9"; font.pixelSize: 14; font.bold: root.mod2Installed
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: { root.readmeFilter = (root.readmeFilter === "calm") ? "all" : "calm"; root.updateReadmeHtml(); }
                    }
                }

                // Carte 3 : SyncChron
                Rectangle {
                    width: 238; height: 112; radius: 12
                    color: root.readmeFilter === "syncchron" ? "#263D5C" : "#C0122138"
                    border.color: root.readmeFilter === "syncchron" ? cfg.accentColor : "#6678A5D7"
                    border.width: root.readmeFilter === "syncchron" ? 2.5 : 1.4

                    Column {
                        anchors.centerIn: parent; spacing: 6
                        Item {
                            anchors.horizontalCenter: parent.horizontalCenter; width: 32; height: 32
                            Rectangle { anchors.fill: parent; radius: 16; color: "transparent"; border.color: "white"; border.width: 2 }
                            Rectangle { x: 15; y: 6; width: 2; height: 11; color: "#2E9BFF" }
                            Rectangle { x: 15; y: 15; width: 9; height: 2; color: "white" }
                        }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "SyncChron"; color: "white"; font.pixelSize: 17; font.bold: true }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: i18n.t("about_resources"); color: "#9AAEC9"; font.pixelSize: 14 }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: { root.readmeFilter = (root.readmeFilter === "syncchron") ? "all" : "syncchron"; root.updateReadmeHtml(); }
                    }
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: tabAbout.width - 40
                height: readmeBodyText.implicitHeight + 32
                radius: 12
                color: "#B80A1424"
                border.color: "#5578A5D7"
                border.width: 1

                Text {
                    id: readmeBodyText
                    x: 16; y: 16
                    width: parent.width - 32
                    textFormat: Text.StyledText
                    wrapMode: Text.WordWrap
                    color: "#E2E8F0"
                    font.pixelSize: 18
                    text: root.readmeHtml
                }
            }
        }
    }

    QuestionDialogBase {
        id: waitingPopup
        anchors.fill: parent
        popupSize: HmiGui.Small
        buttonSpacing: UiTheme.styleRoot.generalMarginBig
        visible: busy

        questionContents: Rectangle {
            color: "transparent"
            anchors.top: parent.top; anchors.topMargin: 45
            anchors.horizontalCenter: parent.horizontalCenter
            width: waitingPopup.definedSize.width; height: waitingPopup.definedSize.height
            TextLabel {
                anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width; horizontalAlignment: Text.AlignHCenter
                text: i18n.t("msg_working")
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#B8000000"
        visible: confirmVisible
        z: 999

        MouseArea { anchors.fill: parent }

        Rectangle {
            anchors.centerIn: parent; width: 520; height: 240; radius: 14
            color: "#1B1E24"; border.color: cfg.accentColor; border.width: 2

            Column {
                anchors.centerIn: parent; width: parent.width - 48; spacing: 20
                Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: "white"; font.pixelSize: 28; font.bold: true; text: i18n.t("delete_title") }
                Text {
                    width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: "#CCCCCC"; font.pixelSize: 22
                    text: (deleteType === "video" ? i18n.t("delete_confirm_video")
                          : (deleteType === "photo" ? i18n.t("delete_confirm_photo")
                          : i18n.t("delete_confirm_pack"))) + "\n" + deleteName
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter; spacing: 24
                    Rectangle {
                        width: 180; height: 54; radius: 10; color: "#333842"; border.color: "#77FFFFFF"; border.width: 1
                        Text { anchors.centerIn: parent; text: i18n.t("btn_cancel"); color: "white"; font.pixelSize: 22 }
                        MouseArea { anchors.fill: parent; onClicked: root.confirmVisible = false }
                    }
                    Rectangle {
                        width: 180; height: 54; radius: 10; color: "#C62828"; border.color: "#FF8A80"; border.width: 1
                        Text { anchors.centerIn: parent; text: i18n.t("btn_delete"); color: "white"; font.pixelSize: 22; font.bold: true }
                        MouseArea { anchors.fill: parent; onClicked: root.executeDelete() }
                    }
                }
            }
        }
    }
}