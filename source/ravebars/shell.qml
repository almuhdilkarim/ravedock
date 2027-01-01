import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
import "modules"

Variants {
    model: Quickshell.screens

    delegate: Component {
        Scope {
            id: screenScope
            required property var modelData

            PanelWindow {
                id: barWindow
                screen: screenScope.modelData

                anchors {
                    top: true
                    left: true
                    right: true
                }
                implicitHeight: 32
                color: "transparent"

                margins{
                    top:10
                    left: 3
                    right: 3
                }

                property string tunedProfile: "..."
                readonly property var tunedModes: ["powersave", "balanced", "throughput-performance"]

                // FileView diletakkan di luar RowLayout
                FileView {
                    id: appsConfig
                    path: Qt.resolvedUrl("apps.json")
                    watchChanges: true
                    onFileChanged: reload()
                }

                Process {
                    id: getTunedProc
                    command: ["tuned-adm", "active"]
                    running: true
                    stdout: StdioCollector {
                        onStreamFinished: {
                            let parts = text.trim().split(": ");
                            if (parts.length > 1) {
                                barWindow.tunedProfile = parts[1].trim();
                            }
                        }
                    }
                }

                Process {
                    id: setTunedProc
                    onRunningChanged: {
                        if (!running) getTunedProc.running = true;
                    }
                }

                Timer {
                    interval: 2000
                    running: true
                    repeat: true
                    onTriggered: getTunedProc.running = true
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    // ================= ZONA KIRI =================
                    // 1. Launcher Wofi
                    Rectangle {
                        Layout.preferredHeight: 24
                        Layout.preferredWidth: launcherText.implicitWidth + 16
                        radius: 6
                        color: launcherMouse.containsMouse ? "#b4befe" : "#89b4fa"

                        Text {
                            id: launcherText
                            anchors.centerIn: parent
                            text: "  Apps"
                            color: "#1e1e2e"
                            font.pixelSize: 12
                            font.bold: true
                        }

                        MouseArea {
                            id: launcherMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["/bin/bash", Quickshell.env("HOME") + "/.config/quickshell/ravebars/scripting/systmenu"])
                        }
                    }

                    // 2. Pintasan Aplikasi Favorit (apps.json)
                    Row {
                        spacing: 6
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
                                height: 24
                                width: 28
                                radius: 6
                                color: pinMouse.containsMouse ? "#45475a" : "#313244"

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.icon
                                    color: "#cdd6f4"
                                    font.pixelSize: 13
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

                    // 3. Tuned Profiles
                    Rectangle {
                        Layout.preferredHeight: 24
                        Layout.preferredWidth: 28
                        radius: 6
                        color: {
                            if (barWindow.tunedProfile === "powersave") return "#a6e3a1";
                            if (barWindow.tunedProfile === "throughput-performance" || barWindow.tunedProfile === "latency-performance") return "#f38ba8";
                            return "#89b4fa";
                        }

                        Text {
                            id: tunedText
                            anchors.centerIn: parent
                            color: "#1e1e2e"
                            font.pixelSize: 12
                            font.bold: true
                            text: {
                                if (barWindow.tunedProfile === "powersave") return "";
                                if (barWindow.tunedProfile === "throughput-performance") return "\udb82\udc20";
                                return "\uf4a9";
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                let idx = barWindow.tunedModes.indexOf(barWindow.tunedProfile);
                                let nextProfile = barWindow.tunedModes[(idx + 1) % barWindow.tunedModes.length];
                                setTunedProc.command = ["tuned-adm", "profile", nextProfile];
                                setTunedProc.running = true;
                            }
                        }
                    }

                    // SPACER 1
                    Item { Layout.fillWidth: true }

                    // ================= ZONA TENGAH =================
                    // 1. Tanggal
                    Rectangle {
                        Layout.preferredHeight: 24
                        Layout.preferredWidth: dateText.implicitWidth + 16
                        radius: 6
                        color: "#313244"

                        Text {
                            id: dateText
                            anchors.centerIn: parent
                            color: "#cdd6f4"
                            font.pixelSize: 12
                            font.bold: true
                            text: Qt.formatDateTime(new Date(), "ddd, dd MMM yyyy")

                            Timer {
                                interval: 60000
                                running: true
                                repeat: true
                                onTriggered: dateText.text = Qt.formatDateTime(new Date(), "ddd, dd MMM yyyy")
                            }
                        }
                    }

                    // 2. Indikator Workspace Hyprland
                    Row {
                        spacing: 6
                        Repeater {
                            model: Hyprland.workspaces
                            delegate: Rectangle {
                                required property var modelData
                                width: 24
                                height: 22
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
                    }

                    // SPACER 2
                    Item { Layout.fillWidth: true }

                    // ================= ZONA KANAN =================
                    Row {
                        spacing: 8
                        Sysmon {}
                        Syspan { id: syspanBtn }
                    }

                    Row {
                        spacing: 8
                        Power { id: powerBtn }
                    }
                }
            }

            // Popup Menu untuk Syspan (muncul di pojok kanan atas di bawah Syspan)
            SyspanMenu {
                targetScreen: screenScope.modelData
                targetSyspan: syspanBtn
            }

            PowerMenu {
                targetScreen: screenScope.modelData
                targetPower: powerBtn
            }
        }
    }
}
