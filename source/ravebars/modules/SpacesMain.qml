import QtQuick
import Quickshell
import Quickshell.Io
import QtQuick.Layouts
import Quickshell.Hyprland

Repeater {
    model: Hyprland.workspaces

    delegate: Rectangle {
        required property var modelData
        width: 32
        height: 32
        radius: 6
        color: modelData.active ? "#89b4fa" : "#313244"

        Text {
            anchors.centerIn: parent
            text: modelData.id
            color: modelData.active ? "#1e1e2e" : "#cdd6f4"
            font.bold: modelData.active
            font.pixelSize: 12
        }

        MouseArea {
            anchors.fill: parent
            onClicked: modelData.activate()
        }
    }
}