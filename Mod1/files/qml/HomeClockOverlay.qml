import QtQuick 2.0
import Qt.labs.folderlistmodel 2.1
import HmiGui 1.0

Item {
    id: overlay

    property var homeRoot: null
    property int cornerRadius: 8

    // 0 = Carte, 1 = Digitale, 2 = Analogique, 3 = Photo
    property int currentMode: 2
    property string toastText: ""

    readonly property bool isVertical: cfg.homeButtonsPos >= 4
    readonly property bool alignTop: (cfg.homeButtonsPos === 2 || cfg.homeButtonsPos === 3 || cfg.homeButtonsPos === 5 || cfg.homeButtonsPos === 7)
    readonly property bool alignLeft: (cfg.homeButtonsPos === 1 || cfg.homeButtonsPos === 3 || cfg.homeButtonsPos === 6 || cfg.homeButtonsPos === 7)

    readonly property string clockButtonIconType: {
        if (overlay.currentMode === 1) return "analog";
        if (overlay.currentMode === 2) return "digital";
        return cfg.homeLastClockMode === 2 ? "analog" : "digital";
    }

    SyncMoodConfig {
        id: cfg
        onConfigLoaded: {
            overlay.currentMode = cfg.homeMode;
            if (overlay.homeRoot) {
                overlay.homeRoot.homeClockMode = overlay.currentMode;
            }
            i18n.loadLanguage(cfg.language);
        }
    }

    SyncMoodI18n {
        id: i18n
    }

    FolderListModel {
        id: packsModel
        folder: cfg.packsPath
        showDirs: true
        showFiles: false
        showDotAndDotDot: false
        sortField: FolderListModel.Name
    }

    FolderListModel {
        id: photosModel
        folder: cfg.photosPath
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.PNG", "*.JPG", "*.JPEG"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    readonly property string activeAnalogSource: {
        if (cfg.homeAnalogSource === "" || cfg.homeAnalogSource === "qml") return "qml";
        for (var i = 0; i < packsModel.count; i++) {
            if (packsModel.get(i, "fileName") === cfg.homeAnalogSource) {
                return cfg.homeAnalogSource;
            }
        }
        return "qml";
    }

    readonly property string activeImageName: {
        if (photosModel.count === 0) return "";
        for (var i = 0; i < photosModel.count; i++) {
            if (photosModel.get(i, "fileName") === cfg.homeImageName) {
                return cfg.homeImageName;
            }
        }
        return photosModel.get(0, "fileName");
    }

    readonly property int activeImageIndex: {
        if (photosModel.count === 0) return -1;
        for (var i = 0; i < photosModel.count; i++) {
            if (photosModel.get(i, "fileName") === overlay.activeImageName) {
                return i;
            }
        }
        return 0;
    }

    readonly property string activeImageUrl: overlay.activeImageName !== "" ? (cfg.photosPath + overlay.activeImageName) : ""

    Connections {
        target: overlay.homeRoot
        onShownChanged: {
            if (overlay.homeRoot && overlay.homeRoot.shown) {
                cfg.load();
            }
        }
    }

    Component.onCompleted: {
        cfg.load();
    }

    function showToast(msg) {
        overlay.toastText = msg;
        toastTimer.restart();
    }

    Timer {
        id: toastTimer
        interval: 1500
        repeat: false
        onTriggered: overlay.toastText = ""
    }

    function setMode(mode) {
        overlay.currentMode = mode;
        cfg.homeMode = mode;
        if (mode === 1 || mode === 2) {
            cfg.homeLastClockMode = mode;
        }
        if (overlay.homeRoot) {
            overlay.homeRoot.homeClockMode = mode;
        }
        cfg.save();
    }

    function onClockButtonClicked() {
        if (overlay.currentMode === 1) {
            overlay.setMode(2);
        } else if (overlay.currentMode === 2) {
            overlay.setMode(1);
        } else {
            overlay.setMode(cfg.homeLastClockMode === 2 ? 2 : 1);
        }
    }

    function cycleContent() {
        if (overlay.currentMode === 1) {
            var styleKeys = ["style_classic", "style_stacked", "style_minimal"];
            var nextStyle = (cfg.homeDigitalStyle + 1) % 3;
            cfg.homeDigitalStyle = nextStyle;
            cfg.save();
            overlay.showToast(i18n.t("toast_digital") + " : " + i18n.t(styleKeys[nextStyle]));
        } else if (overlay.currentMode === 2) {
            var list = ["qml"];
            for (var i = 0; i < packsModel.count; i++) {
                list.push(packsModel.get(i, "fileName"));
            }
            var idx = list.indexOf(overlay.activeAnalogSource);
            var nextPack = list[(idx + 1) % list.length];
            cfg.homeAnalogSource = nextPack;
            cfg.save();
            overlay.showToast(i18n.t("toast_face") + " : " + (nextPack === "qml" ? i18n.t("pack_qml") : nextPack));
        } else if (overlay.currentMode === 3) {
            if (photosModel.count > 1) {
                var nextImgIdx = (overlay.activeImageIndex + 1) % photosModel.count;
                cfg.homeImageName = photosModel.get(nextImgIdx, "fileName");
                cfg.save();
                overlay.showToast((nextImgIdx + 1) + " / " + photosModel.count);
            } else if (photosModel.count === 1) {
                overlay.showToast("1 / 1");
            }
        }
    }

    // Masque le bandeau GPS/boussole Ford quand un mode perso est actif (laisse voir le fond d'ecran pur)
    Binding {
        target: overlay.homeRoot ? overlay.homeRoot.leftPanel : null
        property: "opacity"
        when: overlay.homeRoot && overlay.homeRoot.leftPanel && overlay.homeRoot.leftPanel.objectName === "Home_NavigationPanel"
        value: overlay.currentMode === 0 ? 1.0 : 0.0
    }

    // Fond semi-transparent (fume comme les tuiles INFO / Telephone) ou opaque selon reglage
    Rectangle {
        anchors.fill: parent
        radius: overlay.cornerRadius
        color: Qt.rgba(0, 0, 0, Math.max(0, Math.min(1, cfg.homeBackdropOpacity)))
        visible: overlay.currentMode !== 0
        border.color: cfg.homeShowBorder ? "#55FFFFFF" : "transparent"
        border.width: cfg.homeShowBorder ? 1 : 0
    }

    // Modes 1 & 2 : Horloge digitale ou analogique
    ClockView {
        anchors.fill: parent
        anchors.leftMargin: (overlay.isVertical && overlay.alignLeft) ? 30 : 0
        anchors.rightMargin: (overlay.isVertical && !overlay.alignLeft) ? 30 : 0
        visible: overlay.currentMode === 1 || overlay.currentMode === 2
        clockMode: overlay.currentMode === 2 ? 1 : 0
        digitalStyle: cfg.homeDigitalStyle
        analogSource: overlay.activeAnalogSource
        packsPath: cfg.packsPath
        timeFormat: cfg.timeFormat
        numeralStyle: cfg.numeralStyle
        showSeconds: cfg.showSeconds
        showDate: cfg.showDate
        showPngDateWindow: cfg.showPngDateWindow
        dateFormat: cfg.dateFormat
        accentColor: cfg.accentColor
        showBorder: false
        backdropOpacity: 0.0
        contentPadding: 18
    }

    // Mode 3 : Galerie photo (image entiere sans rognage)
    Item {
        anchors.fill: parent
        visible: overlay.currentMode === 3

        Image {
            id: homeImg
            anchors.fill: parent
            anchors.margins: 4
            fillMode: Image.PreserveAspectFit
            source: overlay.activeImageUrl
            cache: false
            smooth: true
            clip: true
            visible: overlay.activeImageUrl !== ""
        }

        Text {
            anchors.centerIn: parent
            width: parent.width - 28
            visible: photosModel.count === 0
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            color: "#CCCCCC"
            font.pixelSize: 17
            text: i18n.t("no_photos") + "\n(/SyncMood/photos/)"
        }
    }

    // Clic direct sur l'horloge ou la photo : bloque la carte et fait defiler
    MouseArea {
        id: tapCycleArea
        anchors.fill: parent
        visible: overlay.currentMode !== 0
        z: 2
        acceptedButtons: Qt.LeftButton
        onClicked: {
            if (typeof ViewController !== "undefined") ViewController.buttonClicked(tapCycleArea);
            overlay.cycleContent();
        }
    }

    // Bandeau toast automatiquement place a l'oppose des boutons
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: overlay.alignTop ? (parent.height - height - 10) : 10
        width: toastLabel.width + 24
        height: 30
        radius: 15
        color: "#CC000000"
        border.color: cfg.accentColor
        border.width: 1
        visible: overlay.toastText !== "" && overlay.currentMode !== 0
        z: 4

        Text {
            id: toastLabel
            anchors.centerIn: parent
            text: overlay.toastText
            color: "white"
            font.pixelSize: 14
            font.bold: true
        }
    }

    // Barre des 3 boutons compacts : [Photo] [Horloge] [Carte]
    Rectangle {
        id: buttonBar
        width: overlay.isVertical ? 44 : (btnGrid.width + 12)
        height: overlay.isVertical ? (btnGrid.height + 12) : 44
        x: overlay.alignLeft ? 8 : (parent.width - width - 8)
        y: overlay.alignTop ? 8 : (parent.height - height - 8)
        radius: 22
        color: Qt.rgba(0, 0, 0, Math.max(0, Math.min(1, cfg.homeButtonsBgOpacity)))
        border.color: cfg.homeButtonsBgOpacity > 0.05 ? "#66FFFFFF" : "transparent"
        border.width: cfg.homeButtonsBgOpacity > 0.05 ? 1 : 0
        opacity: cfg.homeButtonsOpacity
        z: 5

        Grid {
            id: btnGrid
            anchors.centerIn: parent
            columns: overlay.isVertical ? 1 : 3
            rows: overlay.isVertical ? 3 : 1
            spacing: 6

            // Bouton 1 : Photo
            Rectangle {
                width: 34
                height: 34
                radius: 17
                color: overlay.currentMode === 3 ? cfg.accentColor : "#33FFFFFF"

                ModeIcon {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    iconType: "photo"
                    iconsPath: cfg.iconsPath
                }

                MouseArea {
                    id: btnPhoto
                    anchors.fill: parent
                    property bool beepOnClick: true
                    onClicked: {
                        if (typeof ViewController !== "undefined") ViewController.buttonClicked(btnPhoto);
                        overlay.setMode(3);
                    }
                }
            }

            // Bouton 2 : Horloge (bascule Digitale <-> Analogique)
            Rectangle {
                width: 34
                height: 34
                radius: 17
                color: (overlay.currentMode === 1 || overlay.currentMode === 2) ? cfg.accentColor : "#33FFFFFF"

                ModeIcon {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    iconType: overlay.clockButtonIconType
                    iconsPath: cfg.iconsPath
                }

                MouseArea {
                    id: btnClock
                    anchors.fill: parent
                    property bool beepOnClick: true
                    onClicked: {
                        if (typeof ViewController !== "undefined") ViewController.buttonClicked(btnClock);
                        overlay.onClockButtonClicked();
                    }
                }
            }

            // Bouton 3 : Carte
            Rectangle {
                width: 34
                height: 34
                radius: 17
                color: overlay.currentMode === 0 ? cfg.accentColor : "#33FFFFFF"

                ModeIcon {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    iconType: "map"
                    iconsPath: cfg.iconsPath
                }

                MouseArea {
                    id: btnMap
                    anchors.fill: parent
                    property bool beepOnClick: true
                    onClicked: {
                        if (typeof ViewController !== "undefined") ViewController.buttonClicked(btnMap);
                        overlay.setMode(0);
                    }
                }
            }
        }
    }
}