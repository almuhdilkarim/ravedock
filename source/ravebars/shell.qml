import Quickshell
import Quickshell.Io
import Quickshell.Wayland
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

             

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    // ===== left-zone
                    Row {
                        spacing: 8
                        MypoolMain {} // 1. Shortcut
                        MyappsMain {} // 1. Shortcut
                        TunedsMain {} // 1. Tuned Profiles
                    }

    
                    // ===== spacer
                    Item { Layout.fillWidth: true }

                    // ===== mids-zone
                    Row {
                        spacing: 8
                        WatchsMain {} // 1. Datetime
                        SpacesMain {} // 2. Workspace
                    }

                    // ===== spacer
                    Item { Layout.fillWidth: true }

                    // ===== right-zone
                    Row {
                        spacing: 8
                        SysmonMain {}
                        SyspanMain { id: syspanBtn }
                        PowersMain { id: powersBtn }
                    }
                }
            }

            // Popup Menu untuk Syspan (muncul di pojok kanan atas di bawah Syspan)
            SyspanNavs {
                targetScreen: screenScope.modelData
                targetSyspan: syspanBtn
            }

            PowersNavs {
                targetScreen: screenScope.modelData
                targetPower: powersBtn
            }
        }
    }
}
