import QtQuick 2.0

Item {
    id: root

    property var now: new Date()
    // 0 = Classique, 1 = Empile, 2 = Minimal
    property int styleIndex: 0
    // 0 = 24h, 1 = 12h
    property int timeFormat: 0
    property bool showSeconds: true
    property bool showDate: true
    // 0 = 16/12, 1 = 16/12/2026, 2 = Mer. 16 dec., 3 = Mercredi 16 decembre
    property int dateFormat: 2
    property color textColor: "#FFFFFF"
    property color accentColor: "#2E9BFF"

    readonly property real refSize: Math.min(width, height)
    readonly property int hoursRaw: now.getHours()
    readonly property int displayHour: (timeFormat === 1) ? ((hoursRaw % 12) === 0 ? 12 : (hoursRaw % 12)) : hoursRaw
    readonly property string amPm: hoursRaw >= 12 ? "PM" : "AM"
    readonly property string hh: pad2(displayHour)
    readonly property string mm: pad2(now.getMinutes())
    readonly property string ss: pad2(now.getSeconds())

    readonly property string dateStr: {
        var pattern = "ddd dd MMM";
        if (dateFormat === 0) pattern = "dd/MM";
        else if (dateFormat === 1) pattern = "dd/MM/yyyy";
        else if (dateFormat === 3) pattern = "dddd dd MMMM";
        var d = now.toLocaleDateString(Qt.locale(), pattern) || "";
        return d.length > 0 ? (d.charAt(0).toUpperCase() + d.slice(1)) : "";
    }

    readonly property real dateScaleFactor: (dateFormat === 3) ? 0.80 : 1.0

    function pad2(n) {
        return (n < 10 ? "0" : "") + n;
    }

    // ---- Style 0 : Classique + Date ----
    Column {
        anchors.centerIn: parent
        spacing: Math.max(4, root.refSize * 0.04)
        visible: root.styleIndex === 0

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.max(2, root.refSize * 0.015)

            Text {
                text: root.hh + ":" + root.mm
                color: root.textColor
                font.pixelSize: Math.max(24, root.refSize * 0.42)
                font.bold: true
                style: Text.Outline
                styleColor: "#99000000"
            }

            Column {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.refSize * 0.06
                spacing: 0
                visible: root.showSeconds || root.timeFormat === 1

                Text {
                    text: root.amPm
                    visible: root.timeFormat === 1
                    color: root.accentColor
                    font.pixelSize: Math.max(12, root.refSize * 0.11)
                    font.bold: true
                }
                Text {
                    text: ":" + root.ss
                    visible: root.showSeconds
                    color: root.accentColor
                    font.pixelSize: Math.max(14, root.refSize * 0.16)
                    font.bold: true
                }
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(60, root.refSize * 0.65)
            height: 2
            color: root.accentColor
            visible: root.showDate
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(root.width - 12, implicitWidth)
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            visible: root.showDate
            text: root.dateStr
            color: "#DDDDDD"
            font.pixelSize: Math.max(12, root.refSize * 0.12 * root.dateScaleFactor)
            style: Text.Outline
            styleColor: "#99000000"
        }
    }

    // ---- Style 1 : Empile (HH / MM) ----
    Item {
        anchors.fill: parent
        visible: root.styleIndex === 1

        Column {
            anchors.centerIn: parent
            spacing: -root.refSize * 0.08

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.hh
                color: root.accentColor
                font.pixelSize: Math.max(28, root.refSize * 0.44)
                font.bold: true
                style: Text.Outline
                styleColor: "#99000000"
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.mm
                color: root.textColor
                font.pixelSize: Math.max(28, root.refSize * 0.44)
                font.bold: true
                style: Text.Outline
                styleColor: "#99000000"
            }
			Item {
                width: 1
                height: Math.max(4, root.refSize * 0.08)
                visible: root.showDate || root.showSeconds
            }
			Text {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(root.width - 12, implicitWidth)
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                visible: root.showDate || root.showSeconds
                text: (root.showDate ? root.dateStr : "") + (root.showDate && root.showSeconds ? "  •  " : "") + (root.showSeconds ? root.ss : "")
                color: "#DDDDDD"
                font.pixelSize: Math.max(11, root.refSize * 0.10 * root.dateScaleFactor)
            }
        }
    }

    // ---- Style 2 : Minimaliste avec barre laterale ----
    Row {
        anchors.centerIn: parent
        spacing: Math.max(10, root.refSize * 0.065)
        visible: root.styleIndex === 2

        Rectangle {
            width: Math.max(4, root.refSize * 0.03)
            height: Math.max(36, root.refSize * 0.44)
            radius: width / 2
            color: root.accentColor
            anchors.verticalCenter: parent.verticalCenter
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Row {
                spacing: 6
                Text {
                    id: minimalTimeText
                    text: root.hh + ":" + root.mm
                    color: root.textColor
                    font.pixelSize: Math.max(24, root.refSize * 0.33)
                    font.bold: true
                    style: Text.Outline
                    styleColor: "#99000000"
                }
                Text {
                    anchors.baseline: minimalTimeText.baseline
                    visible: root.showSeconds
                    text: root.ss
                    color: root.accentColor
                    font.pixelSize: Math.max(14, root.refSize * 0.17)
                }
            }

            Text {
                visible: root.showDate || root.timeFormat === 1
                width: Math.min(root.width - 48, implicitWidth)
                elide: Text.ElideRight
                text: (root.timeFormat === 1 ? (root.amPm + "  ") : "") + (root.showDate ? root.dateStr : "")
                color: "#CCCCCC"
                font.pixelSize: Math.max(12, root.refSize * 0.11 * root.dateScaleFactor)
            }
        }
    }
}