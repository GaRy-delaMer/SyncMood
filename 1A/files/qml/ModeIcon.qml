import QtQuick 2.0

Item {
    id: root

    // "photo" | "digital" | "analog" | "map"
    property string iconType: "map"
    property string iconsPath: "file:///fs/images/fmods_mods_data/syncmood/icons/"
    property color strokeColor: "#FFFFFF"

    readonly property string fileName: {
        if (iconType === "photo")   return "btn_photo.png";
        if (iconType === "digital") return "btn_digital.png";
        if (iconType === "analog")  return "btn_analog.png";
        return "btn_map.png";
    }

    Image {
        id: customImg
        anchors.fill: parent
        source: root.iconsPath + root.fileName
        fillMode: Image.PreserveAspectFit
        smooth: true
        cache: false
        visible: status === Image.Ready
    }

    // Repli vectoriel : Digital
    Text {
        anchors.centerIn: parent
        visible: customImg.status !== Image.Ready && root.iconType === "digital"
        text: "12"
        color: root.strokeColor
        font.pixelSize: Math.max(11, root.height * 0.56)
        font.bold: true
    }

    // Repli vectoriel : Analogique
    Item {
        anchors.centerIn: parent
        width: Math.min(root.width, root.height) * 0.82
        height: width
        visible: customImg.status !== Image.Ready && root.iconType === "analog"

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.color: root.strokeColor
            border.width: Math.max(1.5, width * 0.1)
        }
        Rectangle {
            x: (parent.width - width) / 2
            y: parent.height * 0.2
            width: Math.max(1.5, parent.width * 0.1)
            height: parent.height * 0.34
            color: root.strokeColor
        }
        Rectangle {
            x: parent.width * 0.45
            y: (parent.height - height) / 2
            width: parent.width * 0.32
            height: Math.max(1.5, parent.height * 0.1)
            color: root.strokeColor
        }
    }

    // Repli vectoriel : Photo
    Item {
        anchors.centerIn: parent
        width: Math.min(root.width, root.height) * 0.84
        height: width * 0.78
        visible: customImg.status !== Image.Ready && root.iconType === "photo"

        Rectangle {
            anchors.fill: parent
            radius: 2
            color: "transparent"
            border.color: root.strokeColor
            border.width: Math.max(1.5, width * 0.08)
        }
        Rectangle {
            x: parent.width * 0.18
            y: parent.height * 0.20
            width: parent.width * 0.22
            height: width
            radius: width / 2
            color: root.strokeColor
        }
        Rectangle {
            x: parent.width * 0.18
            y: parent.height * 0.65
            width: parent.width * 0.64
            height: Math.max(1.5, parent.height * 0.14)
            color: root.strokeColor
        }
    }

    // Repli vectoriel : Carte (repere GPS)
    Item {
        anchors.centerIn: parent
        width: Math.min(root.width, root.height) * 0.80
        height: width
        visible: customImg.status !== Image.Ready && root.iconType === "map"

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.08
            width: parent.width * 0.56
            height: width
            radius: width / 2
            color: "transparent"
            border.color: root.strokeColor
            border.width: Math.max(1.5, width * 0.16)
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.56
            width: parent.width * 0.28
            height: parent.height * 0.28
            color: root.strokeColor
            rotation: 45
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.26
            width: parent.width * 0.20
            height: width
            radius: width / 2
            color: root.strokeColor
        }
    }
}