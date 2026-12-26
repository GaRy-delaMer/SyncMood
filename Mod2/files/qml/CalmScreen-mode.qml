import QtQuick 2.0
import QtQuick.Layouts 1.0
import QtQuick.Controls 1.0
import QtQml 2.0
import HmiSettings 1.0
import HmiGui 1.0
import HmiGuiFramework 1.0
import HmiGuiFramework.Controls 1.0
import Hmi.Ford 1.0
import Hmi.Ford.Controls 1.0
import Hmi.Ford.Views 1.0
import Hmi.Ford.Controls.Settings 1.0

import HmiMedia 1.0
import HmiCore 1.0
import Hmi.Ford.Controls.Climate 1.0
import HmiHome 1.0
import AL2HMIBridge 1.0 as AL2HMIBridge

FullScreenView
{
    id: calmScreenMode
    objectName: "CalmScreenMode"
    domain: HmiGui.CalmDomain
    showStatusBarWidgets: true
    transientsAllowed: true

    Rectangle
    {
        id: mainCalmScreenDisplayArea
        objectName: "CalmScreenMode_mainCalmScreenDisplayArea"
        anchors.fill: parent
        color: "transparent"
        visible: calmOverlayLoader.status !== Loader.Ready

        TextLabel {
            id: calmScreenTime
            objectName: "CalmScreenMode_calmScreenTime"
            anchors.right: seperatorImage.left
            anchors.rightMargin: ( UiTheme.styleRoot.generalMarginBig + 10 )
            anchors.verticalCenter: seperatorImage.verticalCenter
            variation: HmiGui.EnormousLabelVariation
            color: UiTheme.palette.barFontColor
            text: FormattingUtils.formatTimeShortNoAP(AL2HMIBridge.clockSource.hour,
                                                      AL2HMIBridge.clockSource.minute)
        }
        HmiImage
        {
            id:seperatorImage
            objectName: "CalmScreenMode_seperatorImage"
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: UiTheme.styleRoot.generalMarginBig
            source:UiTheme.palette.image("linedivider_2x117")
        }

        TextLabel
        {
            id: dateText
            objectName: "CalmScreenMode_dateText"

            property string dateFormatNoYear: HmiMarketPropertyStore.getProperty(AL2HMIBridge.globalSource.destinationCountry,
                                                                                 "dateFormatNoYear")
            anchors {
                verticalCenter: calmScreenTime.verticalCenter
                left: seperatorImage.right
                leftMargin: ( UiTheme.styleRoot.generalMarginBig + 10 )
            }
            variation: HmiGui.SemiBigLabelVariation
            color: UiTheme.palette.barSecondaryFontColor
            text: dateFormatNoYear === "MMM dd" ?
                      new Date().toLocaleDateString(Qt.locale(), qsTr("dddd, \nMMMM dd" , "DateFormat_NOTR")) :
                      new Date().toLocaleDateString(Qt.locale(), qsTr("dddd, \ndd MMMM" , "DateFormat_NOTR"))

            Binding on text {
                when:ViewController.rightToLeftLanguageActive
                value:new Date().toLocaleDateString(Qt.locale(), "dddd" + "\u060C" + "\nMMMM ") + new Date().toLocaleDateString(Qt.locale("en_EN"), "dd")
            }
        }
    }

    MouseArea {
        id: calmScreenMouseArea
        objectName: "CalmScreenMode_calmScreenMouseArea"
        anchors.fill: parent
        visible: calmOverlayLoader.status !== Loader.Ready

        onClicked: {
            _rootStateController.exitCalmMode();
        }
    }

    Loader {
        id: calmOverlayLoader
        anchors.fill: parent
        z: 10
        source: "/fs/mp/fordhmi/qml/mods/syncmood/CalmClockOverlay.qml"
        onLoaded: {
            item.calmRoot = calmScreenMode;
        }
    }
}