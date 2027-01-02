import QtQuick
import Quickshell
import Quickshell.Io

Row {
    spacing: 8

    FileView {
        id: appsConfig
        path: Qt.resolvedUrl("../apps.json") // ganti jadi "apps.json" jika satu folder dengan file ini
        watchChanges: true
        onFileChanged: reload()
    }

    Repeater {

        model: {
            try {
                return JSON.parse(appsConfig.text())
            } catch (e) {
                return []
            }
        }

        delegate: Rectangle {
            required property var modelData
            height: 32
            width: 32
            radius: 8
            color: pinMouse.containsMouse ? "#45475a" : "#313244"

            Text {
                anchors.centerIn: parent
                text: modelData.icon
                color: "#cdd6f4"
                font.pixelSize: 14
            }

            MouseArea {
                id: pinMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Quickshell.execDetached(modelData.cmd)
            }
        }
    }
}