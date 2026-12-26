import QtQuick 2.0

Item {
    id: root

    property var now: new Date()
    // 0 = Arabes (1-12), 1 = Romains (I-XII), 2 = Index seuls
    property int numeralStyle: 0
    property bool showSeconds: true
    property bool showDate: true
    property color textColor: "#FFFFFF"
    property color accentColor: "#2E9BFF"
    property color dialFillColor: "#40000000"

    readonly property real clockSize: Math.min(width, height) * 0.88
    readonly property real s: now.getSeconds()
    readonly property real m: now.getMinutes()
    readonly property real h: now.getHours() % 12
    readonly property real secAngle: s * 6
    readonly property real minAngle: (m * 6) + (s * 0.1)
    readonly property real hourAngle: (h * 30) + (m * 0.5)

    readonly property var arabicLabels: ["12","1","2","3","4","5","6","7","8","9","10","11"]
    readonly property var romanLabels:  ["XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"]

    Item {
        id: face
        anchors.centerIn: parent
        width: root.clockSize
        height: root.clockSize

        // Cadran
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: root.dialFillColor
            border.color: root.accentColor
            border.width: Math.max(2, face.width * 0.015)
        }

        // 60 graduations
        Repeater {
            model: 60
            Item {
                width: face.width
                height: face.height
                rotation: index * 6

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: face.width * 0.035
                    width: (index % 5 === 0) ? Math.max(2, face.width * 0.014) : Math.max(1, face.width * 0.006)
                    height: (index % 5 === 0)
                            ? (root.numeralStyle === 2 ? face.width * 0.085 : face.width * 0.045)
                            : face.width * 0.022
                    radius: width / 2
                    color: (index % 5 === 0) ? root.textColor : "#88FFFFFF"
                }
            }
        }

        // Chiffres Arabes ou Romains
        Repeater {
            model: root.numeralStyle === 2 ? 0 : 12

            Text {
                property real angleRad: ((index * 30) - 90) * Math.PI / 180
                property real radiusPos: face.width * 0.36

                text: root.numeralStyle === 1 ? root.romanLabels[index] : root.arabicLabels[index]
                color: (index % 3 === 0) ? root.accentColor : root.textColor
                font.pixelSize: Math.max(11, face.width * (root.numeralStyle === 1 ? 0.075 : 0.095))
                font.bold: (index % 3 === 0)
                x: (face.width / 2) + Math.cos(angleRad) * radiusPos - (width / 2)
                y: (face.height / 2) + Math.sin(angleRad) * radiusPos - (height / 2)
            }
        }

        // Guichet de date creuse a 3h (place sous les aiguilles)
        DateWindow {
            visible: root.showDate
            now: root.now
            width: Math.max(22, face.width * 0.145)
            height: width
            x: (face.width * 0.67) - (width / 2)
            y: (face.height / 2) - (height / 2)
            frameColor: root.accentColor
        }

        // Aiguille des heures
        Item {
            anchors.fill: parent
            rotation: root.hourAngle
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: (parent.height / 2) - height
                width: Math.max(4, parent.width * 0.028)
                height: parent.height * 0.25
                radius: width / 2
                color: root.textColor
                antialiasing: true
            }
        }

        // Aiguille des minutes
        Item {
            anchors.fill: parent
            rotation: root.minAngle
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: (parent.height / 2) - height
                width: Math.max(3, parent.width * 0.018)
                height: parent.height * 0.35
                radius: width / 2
                color: root.textColor
                antialiasing: true
            }
        }

        // Aiguille des secondes (avec petit contrepoids)
        Item {
            anchors.fill: parent
            rotation: root.secAngle
            visible: root.showSeconds
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: (parent.height / 2) - (height * 0.80)
                width: Math.max(2, parent.width * 0.010)
                height: parent.height * 0.44
                radius: width / 2
                color: root.accentColor
                antialiasing: true
            }
        }

        // Pivot central
        Rectangle {
            id: centerPivot
            anchors.centerIn: parent
            width: Math.max(8, face.width * 0.055)
            height: width
            radius: width / 2
            color: root.accentColor
            border.color: root.textColor
            border.width: Math.max(1, face.width * 0.008)
        }
    }
}