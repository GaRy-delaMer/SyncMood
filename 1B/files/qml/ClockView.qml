import QtQuick 2.0

Item {
    id: root

    // 0 = Digitale, 1 = Analogique
    property int clockMode: 0
    property int digitalStyle: 0
    // "qml" ou nom du dossier de pack PNG
    property string analogSource: "qml"
    property string packsPath: "file:///fs/images/fmods_mods_data/syncmood/clockPacks/"

    property int timeFormat: 0
    property int numeralStyle: 0
    property bool showSeconds: true
    property bool showDate: true
    property bool showPngDateWindow: false
    property int dateFormat: 2
    property color textColor: "#FFFFFF"
    property color accentColor: "#2E9BFF"

    property bool showBorder: false
    property color borderColor: "#88FFFFFF"
    property int borderWidth: 1
    property int borderRadius: 12
    property real backdropOpacity: 0.0
    property int contentPadding: 10

    property var currentTime: new Date()

    Timer {
        interval: root.showSeconds ? 250 : 1000
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: root.currentTime = new Date()
    }

    Rectangle {
        anchors.fill: parent
        radius: root.borderRadius
        color: Qt.rgba(0, 0, 0, Math.max(0, Math.min(1, root.backdropOpacity)))
        border.color: root.showBorder ? root.borderColor : "transparent"
        border.width: root.showBorder ? root.borderWidth : 0
    }

    Item {
        anchors.fill: parent
        anchors.margins: root.contentPadding

        DigitalClock {
            anchors.fill: parent
            visible: root.clockMode === 0
            now: root.currentTime
            styleIndex: root.digitalStyle
            timeFormat: root.timeFormat
            showSeconds: root.showSeconds
            showDate: root.showDate
            dateFormat: root.dateFormat
            textColor: root.textColor
            accentColor: root.accentColor
        }

        AnalogQmlClock {
            anchors.fill: parent
            visible: root.clockMode === 1 && (root.analogSource === "" || root.analogSource === "qml")
            now: root.currentTime
            numeralStyle: root.numeralStyle
            showSeconds: root.showSeconds
            showDate: root.showDate
            textColor: root.textColor
            accentColor: root.accentColor
        }

        AnalogPngClock {
            anchors.fill: parent
            visible: root.clockMode === 1 && root.analogSource !== "" && root.analogSource !== "qml"
            now: root.currentTime
            packsPath: root.packsPath
            packName: root.analogSource
            showSeconds: root.showSeconds
            showDateWindow: root.showPngDateWindow
            frameColor: root.accentColor
        }
    }
}