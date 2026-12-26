import QtQuick 2.0

Rectangle {
    id: root

    property var now: new Date()
    property color frameColor: "#B0BEC5"
    property color dayColor: "#FFFFFF"
    property color monthColor: "#CFD8DC"

    readonly property int dayNum: now.getDate()
    readonly property string dayStr: (dayNum < 10 ? "0" : "") + dayNum
    readonly property string monthShort: {
        var raw = now.toLocaleDateString(Qt.locale(), "MMM") || "";
        raw = raw.replace(/\./g, "").trim();
        return raw.toUpperCase();
    }

    radius: Math.max(2, Math.min(width, height) * 0.14)
    border.color: root.frameColor
    border.width: 1
    clip: true

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0B0D11" }
        GradientStop { position: 0.45; color: "#151921" }
        GradientStop { position: 1.0; color: "#232934" }
    }

    // Ombre interne haut (effet creuse / enfonce)
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.max(2, parent.height * 0.14)
        color: "#99000000"
    }

    // Ombre interne gauche
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: Math.max(1, parent.width * 0.08)
        color: "#77000000"
    }

    // Fin reflet biseaute bas
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: "#55FFFFFF"
    }

    // Fin reflet biseaute droite
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 1
        color: "#33FFFFFF"
    }

    Column {
        anchors.centerIn: parent
        spacing: -Math.max(1, root.height * 0.06)

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.dayStr
            color: root.dayColor
            font.pixelSize: Math.max(9, root.height * 0.46)
            font.bold: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.monthShort
            color: root.monthColor
            font.pixelSize: Math.max(7, root.height * 0.25)
            font.bold: true
        }
    }
}