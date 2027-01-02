import QtQuick
import Quickshell
import Quickshell.Io

Row {
    id: root
    spacing: 8

    property var apps: []
    property string iconFontFamily: "" // isi jika perlu, mis. "Symbols Nerd Font"

    function parseApps(raw) {
        try {
            const parsed = JSON.parse(raw)
            return Array.isArray(parsed) ? parsed : []
        } catch (e) {
            console.warn("apps.json parse error:", e)
            return []
        }
    }

    FileView {
        id: appsConfig
        path: Qt.resolvedUrl("../apps.json")
        watchChanges: true
        onLoaded: root.apps = root.parseApps(text())
        onFileChanged: {
            reload()
            root.apps = root.parseApps(text())
        }
    }

    Repeater {
        model: root.apps

        delegate: Rectangle {
            required property var modelData
            height: 32
            width: 32
            radius: 8
            color: pinMouse.pressed ? "#585b70" : (pinMouse.containsMouse ? "#45475a" : "#313244")

            Behavior on color {
                ColorAnimation { duration: 100 }
            }

            Text {
                anchors.centerIn: parent
                text: modelData.icon ?? ""
                color: "#cdd6f4"
                font.pixelSize: 14
                font.family: root.iconFontFamily !== "" ? root.iconFontFamily : font.family
            }

            MouseArea {
                id: pinMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const raw = modelData.cmd
                    const cmd = raw && raw.length > 0 ? Array.from(raw) : []
                    if (cmd.length > 0 && typeof cmd[0] === "string" && cmd[0].length > 0) {
                        Quickshell.execDetached(cmd)
                    } else {
                        console.warn("Invalid cmd for app:", modelData.name, JSON.stringify(raw))
                    }
                }
            }
        }
    }
}