import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root
    required property var targetPower
    required property var targetScreen

    screen: targetScreen
    visible: targetPower ? targetPower.menuOpen : false

    // Menyimpan aksi yang sedang menunggu konfirmasi (null jika belum ada)
    property var pendingAction: null

    onVisibleChanged: {
        if (!visible) pendingAction = null;
    }

    anchors {
        top: true
        right: true
    }
    margins {
        top: 38
        right: 12
    }

    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    focusable: true

    implicitWidth: 210
    implicitHeight: menuCol.implicitHeight + 20
    color: "transparent"

    HyprlandFocusGrab {
        active: root.visible
        windows: [root]
        onCleared: {
            if (targetPower) targetPower.menuOpen = false
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: "#1e1e2e"
        border.color: "#45475a"
        border.width: 1

        HoverHandler {
            id: menuHover
            onHoveredChanged: {
                if (hovered) closeTimer.stop();
                else if (root.visible && !root.pendingAction) closeTimer.start();
            }
        }

        Timer {
            id: closeTimer
            interval: 350
            repeat: false
            onTriggered: {
                if (!menuHover.hovered && !root.pendingAction && targetPower) {
                    targetPower.menuOpen = false;
                }
            }
        }

        Connections {
            target: root
            function onVisibleChanged() {
                if (root.visible && !menuHover.hovered) closeTimer.restart();
                else closeTimer.stop();
            }
        }

        Keys.onEscapePressed: {
            if (root.pendingAction) {
                root.pendingAction = null;
            } else if (targetPower) {
                targetPower.menuOpen = false;
            }
        }
        focus: root.visible

        ColumnLayout {
            id: menuCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            spacing: 4

            // ================= DAFTAR MENU UTAMA =================
            Repeater {
                model: [
                    {
                        label: "Lock",
                        icon: "\udb80\udf3e",
                        color: "#89b4fa",
                        confirm: false,
                        cmd: ["hyprlock"]
                    },
                    {
                        label: "Logout",
                        icon: "\udb80\udf43",
                        color: "#f9e2af",
                        confirm: true,
                        cmd: ["sh", "-c", "hyprctl dispatch exit || loginctl terminate-session \"$XDG_SESSION_ID\""]
                    },
                    {
                        label: "Suspend",
                        icon: "\udb81\udcb2",
                        color: "#cba6f7",
                        confirm: false,
                        // Kunci layar dulu (hyprlock), tunggu 1 detik, lalu suspend
                        cmd: ["sh", "-c", "pidof hyprlock || hyprlock & sleep 1 && systemctl suspend"]
                    },
                    {
                        label: "Hibernate",
                        icon: "\udb80\udc44",
                        color: "#94e2d5",
                        confirm: false,
                        // Kunci layar dulu (hyprlock), tunggu 1 detik, lalu hibernate
                        cmd: ["sh", "-c", "pidof hyprlock || hyprlock & sleep 1 && systemctl hibernate"]
                    },
                    {
                        label: "Reboot",
                        icon: "\udb81\udf09",
                        color: "#fab387",
                        confirm: true,
                        cmd: ["systemctl", "reboot"]
                    },
                    {
                        label: "Shutdown",
                        icon: "\udb81\udc25",
                        color: "#f38ba8",
                        confirm: true,
                        cmd: ["systemctl", "poweroff"]
                    }
                ]

                delegate: Rectangle {
                    required property var modelData
                    visible: root.pendingAction === null
                    Layout.fillWidth: true
                    height: 30
                    radius: 6
                    color: itemMouse.containsMouse ? "#313244" : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 10

                        Text {
                            text: modelData.icon
                            color: modelData.color
                            font.pixelSize: 14
                        }

                        Text {
                            text: modelData.label
                            color: "#cdd6f4"
                            font.pixelSize: 12
                            font.bold: itemMouse.containsMouse
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (modelData.confirm) {
                                // Tampilkan konfirmasi untuk Logout / Reboot / Shutdown
                                root.pendingAction = modelData;
                            } else {
                                if (targetPower) targetPower.menuOpen = false;
                                Quickshell.execDetached(modelData.cmd);
                            }
                        }
                    }
                }
            }

            // ================= PANEL KONFIRMASI =================
            ColumnLayout {
                visible: root.pendingAction !== null
                Layout.fillWidth: true
                spacing: 10

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: root.pendingAction ? `Do You Realy ${root.pendingAction.label}?` : ""
                    color: "#cdd6f4"
                    font.pixelSize: 12
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    // Tombol Batal
                    Rectangle {
                        Layout.fillWidth: true
                        height: 28
                        radius: 6
                        color: cancelMouse.containsMouse ? "#45475a" : "#313244"

                        Text {
                            anchors.centerIn: parent
                            text: "Batal"
                            color: "#cdd6f4"
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: cancelMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.pendingAction = null
                        }
                    }

                    // Tombol Eksekusi
                    Rectangle {
                        Layout.fillWidth: true
                        height: 28
                        radius: 6
                        color: root.pendingAction ? root.pendingAction.color : "#f38ba8"

                        Text {
                            anchors.centerIn: parent
                            text: root.pendingAction ? root.pendingAction.label : "Ya"
                            color: "#1e1e2e"
                            font.pixelSize: 12
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                let cmd = root.pendingAction.cmd;
                                root.pendingAction = null;
                                if (targetPower) targetPower.menuOpen = false;
                                Quickshell.execDetached(cmd);
                            }
                        }
                    }
                }
            }
        }
    }
}
