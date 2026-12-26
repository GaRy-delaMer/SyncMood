import QtQuick 2.0

Item {
    id: root

    property var now: new Date()
    property string packsPath: "file:///fs/images/fmods_mods_data/syncmood/clockPacks/"
    property string packName: ""
    property bool showSeconds: true
    property bool showDateWindow: false
    property color frameColor: "#B0BEC5"

    readonly property string baseUrl: packName !== "" ? (packsPath + packName + "/") : ""
    readonly property real baseW: dialImg.implicitWidth > 0 ? dialImg.implicitWidth : 300
    readonly property real baseH: dialImg.implicitHeight > 0 ? dialImg.implicitHeight : 300
    readonly property real fitScale: Math.min(width / baseW, height / baseH)

    readonly property real s: now.getSeconds()
    readonly property real m: now.getMinutes()
    readonly property real h: now.getHours() % 12
    readonly property real secAngle: s * 6
    readonly property real minAngle: (m * 6) + (s * 0.1)
    readonly property real hourAngle: (h * 30) + (m * 0.5)

    Item {
        id: stage
        anchors.centerIn: parent
        width: root.baseW
        height: root.baseH
        scale: root.fitScale

        Image {
            id: dialImg
            anchors.centerIn: parent
            source: root.baseUrl !== "" ? (root.baseUrl + "dial.png") : ""
            cache: false
            smooth: true
            asynchronous: false
        }

        // Guichet de date creuse optionnel a 3h (place sous les aiguilles)
        DateWindow {
            visible: root.showDateWindow && dialImg.status === Image.Ready
            now: root.now
            width: Math.max(22, stage.width * 0.15)
            height: width
            x: (stage.width * 0.68) - (width / 2)
            y: (stage.height / 2) - (height / 2)
            frameColor: root.frameColor
        }

        Image {
            id: hourImg
            anchors.centerIn: parent
            source: root.baseUrl !== "" ? (root.baseUrl + "hour.png") : ""
            cache: false
            smooth: true
            transform: Rotation {
                origin.x: hourImg.width / 2
                origin.y: hourImg.height / 2
                angle: root.hourAngle
            }
        }

        Image {
            id: minImg
            anchors.centerIn: parent
            source: root.baseUrl !== "" ? (root.baseUrl + "minute.png") : ""
            cache: false
            smooth: true
            transform: Rotation {
                origin.x: minImg.width / 2
                origin.y: minImg.height / 2
                angle: root.minAngle
            }
        }

        Image {
            id: secImg
            anchors.centerIn: parent
            visible: root.showSeconds && status === Image.Ready
            source: root.baseUrl !== "" ? (root.baseUrl + "second.png") : ""
            cache: false
            smooth: true
            transform: Rotation {
                origin.x: secImg.width / 2
                origin.y: secImg.height / 2
                angle: root.secAngle
            }
        }

        Image {
            id: dotImg
            anchors.centerIn: parent
            visible: status === Image.Ready
            source: root.baseUrl !== "" ? (root.baseUrl + "dot.png") : ""
            cache: false
            smooth: true
        }
    }
}