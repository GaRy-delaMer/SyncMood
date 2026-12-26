import QtQuick 2.0
import Qt.labs.folderlistmodel 2.1
import QtMultimedia 5.6
import HmiGui 1.0

Item {
    id: overlay

    property var calmRoot: null
    property real dx: (Math.random() < 0.5 ? 1 : -1)
    property real dy: (Math.random() < 0.5 ? 1 : -1)

    readonly property bool isActive: calmRoot ? calmRoot.visible : visible

    SyncMoodConfig {
        id: cfg
        onConfigLoaded: {
            overlay.syncVideoState();
            if (!cfg.calmBouncing) {
                overlay.centerBouncer();
            }
        }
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
        id: videosModel
        folder: cfg.videosPath
        nameFilters: ["*.mp4", "*.MP4"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    readonly property string activeAnalogSource: {
        if (cfg.calmAnalogSource === "" || cfg.calmAnalogSource === "qml") return "qml";
        for (var i = 0; i < packsModel.count; i++) {
            if (packsModel.get(i, "fileName") === cfg.calmAnalogSource) {
                return cfg.calmAnalogSource;
            }
        }
        return "qml";
    }

    readonly property string activeVideoUrl: {
        if (videosModel.count === 0) return "";
        for (var i = 0; i < videosModel.count; i++) {
            if (videosModel.get(i, "fileName") === cfg.calmVideoName) {
                return cfg.videosPath + cfg.calmVideoName;
            }
        }
        return cfg.videosPath + videosModel.get(0, "fileName");
    }

    readonly property bool videoPlayingMode: cfg.calmVideoEnabled && overlay.activeVideoUrl !== ""

    function syncVideoState() {
        if (!overlay.videoPlayingMode) {
            if (videoPlayer.playbackState !== MediaPlayer.StoppedState) {
                videoPlayer.stop();
            }
            return;
        }
        if (overlay.isActive) {
            videoPlayer.play();
        } else {
            videoPlayer.stop();
            videoPlayer.seek(0);
        }
    }

    function centerBouncer() {
        bouncer.x = Math.max(0, (overlay.width - bouncer.width) / 2);
        bouncer.y = Math.max(0, (overlay.height - bouncer.height) / 2);
    }

    function cycleClockFace() {
        if (cfg.calmClockMode === 0) {
            cfg.calmDigitalStyle = (cfg.calmDigitalStyle + 1) % 3;
            cfg.save();
        } else {
            var list = ["qml"];
            for (var i = 0; i < packsModel.count; i++) {
                list.push(packsModel.get(i, "fileName"));
            }
            var idx = list.indexOf(overlay.activeAnalogSource);
            cfg.calmAnalogSource = list[(idx + 1) % list.length];
            cfg.save();
        }
    }

    Connections {
        target: overlay.calmRoot
        onVisibleChanged: {
            if (overlay.calmRoot && overlay.calmRoot.visible) {
                cfg.load();
                overlay.syncVideoState();
            } else {
                overlay.syncVideoState();
            }
        }
    }

    Component.onCompleted: {
        cfg.load();
    }

    onWidthChanged:  { if (!cfg.calmBouncing) overlay.centerBouncer(); }
    onHeightChanged: { if (!cfg.calmBouncing) overlay.centerBouncer(); }

    Rectangle {
        anchors.fill: parent
        color: overlay.videoPlayingMode ? "black" : "transparent"

        MediaPlayer {
            id: videoPlayer
            objectName: "videoPlayer"
            source: overlay.activeVideoUrl
            muted: true
            loops: MediaPlayer.Infinite
            onSourceChanged: overlay.syncVideoState()
        }

        VideoOutput {
            id: videoOutput
            anchors.fill: parent
            fillMode: VideoOutput.PreserveAspectFit
            source: videoPlayer
            visible: overlay.videoPlayingMode
        }

        // Appui hors de l'horloge : quitter l'ecran de veille
        MouseArea {
            anchors.fill: parent
            onClicked: { _rootStateController.exitCalmMode(); }
        }

        Item {
            id: bouncer
            objectName: "CalmScreenMode_bouncer"
            visible: cfg.calmClockEnabled

            property real scaleFactor: cfg.calmClockScale
            property int baseGutter: 56
            property int rawWidth: cfg.calmClockMode === 0 ? (440 + baseGutter) : (270 + baseGutter)
            property int rawHeight: cfg.calmClockMode === 0 ? (cfg.showDate ? 180 : 140) : 270

            x: 40
            y: 40
            width: Math.min(overlay.width, Math.round(rawWidth * scaleFactor))
            height: Math.min(overlay.height, Math.round(rawHeight * scaleFactor))

            onWidthChanged:  { if (!cfg.calmBouncing) overlay.centerBouncer(); }
            onHeightChanged: { if (!cfg.calmBouncing) overlay.centerBouncer(); }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                onClicked: { mouse.accepted = true; }
            }

            ClockView {
                anchors.fill: parent
                clockMode: cfg.calmClockMode
                digitalStyle: cfg.calmDigitalStyle
                analogSource: overlay.activeAnalogSource
                packsPath: cfg.packsPath
                timeFormat: cfg.timeFormat
                numeralStyle: cfg.numeralStyle
                showSeconds: cfg.showSeconds
                showDate: cfg.showDate
                showPngDateWindow: cfg.showPngDateWindow
                dateFormat: cfg.dateFormat
                accentColor: cfg.accentColor

                showBorder: cfg.calmShowBorder
                borderColor: "#88FFFFFF"
                borderWidth: 1
                borderRadius: 14
                backdropOpacity: cfg.calmBackdropOpacity
                contentPadding: Math.max(10, Math.round(14 * bouncer.scaleFactor))
            }

            MouseArea {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: switchButton.left
                onClicked: overlay.cycleClockFace()
            }

            Rectangle {
                id: switchButton
                width: Math.max(38, Math.round(44 * Math.min(1.2, bouncer.scaleFactor)))
                height: width
                radius: width / 2
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 8
                anchors.rightMargin: 8
                color: Qt.rgba(0, 0, 0, Math.max(0.2, Math.min(1, cfg.homeButtonsBgOpacity)))
                border.color: "#88FFFFFF"
                border.width: 1

                ModeIcon {
                    anchors.centerIn: parent
                    width: Math.round(parent.width * 0.58)
                    height: width
                    iconType: cfg.calmClockMode === 0 ? "analog" : "digital"
                    iconsPath: cfg.iconsPath
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        cfg.calmClockMode = (cfg.calmClockMode === 0) ? 1 : 0;
                        cfg.save();
                        if (!cfg.calmBouncing) {
                            overlay.centerBouncer();
                        }
                    }
                }
            }
        }

        Timer {
            interval: 25
            repeat: true
            running: overlay.isActive && cfg.calmClockEnabled && cfg.calmBouncing
            onTriggered: {
                var step = cfg.bounceStep;
                var maxX = Math.max(0, overlay.width - bouncer.width);
                var maxY = Math.max(0, overlay.height - bouncer.height);
                var nx = bouncer.x + (overlay.dx * step);
                var ny = bouncer.y + (overlay.dy * step);
                if (nx <= 0) {
                    nx = 0;
                    overlay.dx = Math.abs(overlay.dx);
                } else if (nx >= maxX) {
                    nx = maxX;
                    overlay.dx = -Math.abs(overlay.dx);
                }
                if (ny <= 0) {
                    ny = 0;
                    overlay.dy = Math.abs(overlay.dy);
                } else if (ny >= maxY) {
                    ny = maxY;
                    overlay.dy = -Math.abs(overlay.dy);
                }
                bouncer.x = nx;
                bouncer.y = ny;
            }
        }
    }
}