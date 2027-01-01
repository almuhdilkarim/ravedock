import QtQuick
import Quickshell.Io
import QtQuick.Layouts

// 1. Launcher Wofi
Rectangle {
    height: 32
    width: launcherContent.implicitWidth + 32
    radius: 6
    color: launcherMouse.containsMouse ? "#b4befe" : "#89b4fa"

    Row {
        id: launcherContent
        anchors.centerIn: parent
        spacing: 8

        Text {
            text: ""
            color: "#1e1e2e"
            font.pixelSize: 16 // Ukuran khusus ikon
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: "MENU"
            color: "#1e1e2e"
            font.pixelSize: 11 // Ukuran khusus teks
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: launcherMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["/bin/bash", Quickshell.env("HOME") + "/.config/quickshell/ravebars/scripting/systmenu"])
    }
}