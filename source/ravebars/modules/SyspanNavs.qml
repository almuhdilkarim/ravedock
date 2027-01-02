import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id : root
    required property var targetSyspan
    required property var targetScreen
    screen : targetScreen
    visible : targetSyspan
        ? targetSyspan.menuOpen
        : false
    anchors {
        top : true
        right : true
    }
    margins {
        top : 38
        right : 12
    }
    WlrLayershell.layer : WlrLayer.Overlay
    exclusionMode : ExclusionMode.Ignore
    focusable : true
    implicitWidth : 290
    implicitHeight : panelCol.implicitHeight + 28
    color : "transparent" // Menutup popup otomatis saat klik di luar menu atau menekan Esc
    HyprlandFocusGrab {
        active : root.visible
        windows : [root
        ]
        onCleared : {
            if (targetSyspan) 
                targetSyspan.menuOpen = false
            
        }
    }
    
    Rectangle {
        anchors.fill : parent
        radius : 10
        color : "#1e1e2e"
        border.color : "#45475a"
        border.width : 1 // Tutup juga jika tombol Escape ditekan

        // Deteksi posisi kursor di dalam/luar kotak menu
        HoverHandler {
            id: menuHover
            onHoveredChanged: {
                if (hovered) {
                    closeTimer.stop();
                } else if (root.visible) {
                    closeTimer.start();
                }
            }
        }

        // Jeda 300ms sebelum menutup agar tidak terlalu sensitif saat kursor tersenggol
        Timer {
            id: closeTimer
            interval: 300
            repeat: false
            onTriggered: {
                if (!menuHover.hovered && targetSyspan) {
                    targetSyspan.menuOpen = false;
                }
            }
        }

        // Jalankan timer jika popup dibuka tetapi kursor belum masuk ke area popup
        Connections {
            target: root
            function onVisibleChanged() {
                if (root.visible && !menuHover.hovered) {
                    closeTimer.restart();
                } else {
                    closeTimer.stop();
                }
            }
        }

        Keys.onEscapePressed : {
            if (targetSyspan) 
                targetSyspan.menuOpen = false
            
        }
        focus : root.visible
        ColumnLayout {
            id : panelCol
            anchors.left : parent.left
            anchors.right : parent.right
            anchors.top : parent.top
            anchors.margins : 14
            spacing : 12 // --- 1. AUDIO OUTPUT ---
            RowLayout {
                Layout.fillWidth : true
                spacing : 8
                Text {
                    text : targetSyspan.isMuted
                        ? "  "
                        : "  "
                    color : targetSyspan.isMuted
                        ? "#f38ba8"
                        : "#89b4fa"
                    font.pixelSize : 15
                    MouseArea {
                        anchors.fill : parent
                        cursorShape : Qt.PointingHandCursor
                        onClicked : if (targetSyspan.sink && targetSyspan.sink.audio) 
                            targetSyspan
                                .sink
                                .audio
                                .muted = ! targetSyspan
                                .sink
                                .audio
                                .muted
                        
                    }
                }
                Rectangle {
                    Layout.fillWidth : true
                    height : 8
                    radius : 4
                    color : "#313244"
                    Rectangle {
                        width : parent.width * Math.min(1, targetSyspan.volPercent / 100)
                        height : parent.height
                        radius : 4
                        color : targetSyspan.isMuted
                            ? "#6c7086"
                            : "#89b4fa"
                    }
                    MouseArea {
                        anchors.fill : parent
                        cursorShape : Qt.PointingHandCursor
                        function updateVol(mx) {
                            if (targetSyspan.sink && targetSyspan.sink.audio) {
                                targetSyspan
                                    .sink
                                    .audio
                                    .volume = Math.max(0, Math.min(1.0, mx / width))
                            }
                        }
                        onClicked : (m) => updateVol(m.x)
                        onPositionChanged : (m) => {
                            if (pressed) 
                                updateVol(m.x)
                            
                        }
                    }
                }
                Text {
                    text : targetSyspan.volPercent + "%"
                    color : "#cdd6f4"
                    font.pixelSize : 11
                    Layout.preferredWidth : 32
                    horizontalAlignment : Text.AlignRight
                }
            } // --- 2. AUDIO INPUT (MIC) ---
            RowLayout {
                Layout.fillWidth : true
                spacing : 8
                Text {
                    text : targetSyspan.micMuted
                        ? "  "
                        : "  "
                    color : targetSyspan.micMuted
                        ? "#f38ba8"
                        : "#a6e3a1"
                    font.pixelSize : 15
                    MouseArea {
                        anchors.fill : parent
                        cursorShape : Qt.PointingHandCursor
                        onClicked : if (targetSyspan.source && targetSyspan.source.audio) 
                            targetSyspan
                                .source
                                .audio
                                .muted = ! targetSyspan
                                .source
                                .audio
                                .muted
                        
                    }
                }
                Rectangle {
                    Layout.fillWidth : true
                    height : 8
                    radius : 4
                    color : "#313244"
                    Rectangle {
                        width : parent.width * Math.min(1, targetSyspan.micPercent / 100)
                        height : parent.height
                        radius : 4
                        color : targetSyspan.micMuted
                            ? "#6c7086"
                            : "#a6e3a1"
                    }
                    MouseArea {
                        anchors.fill : parent
                        cursorShape : Qt.PointingHandCursor
                        function updateMic(mx) {
                            if (targetSyspan.source && targetSyspan.source.audio) {
                                targetSyspan
                                    .source
                                    .audio
                                    .volume = Math.max(0, Math.min(1.0, mx / width))
                            }
                        }
                        onClicked : (m) => updateMic(m.x)
                        onPositionChanged : (m) => {
                            if (pressed) 
                                updateMic(m.x)
                            
                        }
                    }
                }
                Text {
                    text : targetSyspan.micPercent + "%"
                    color : "#cdd6f4"
                    font.pixelSize : 11
                    Layout.preferredWidth : 32
                    horizontalAlignment : Text.AlignRight
                }
            } // --- 3. BRIGHTNESS ---
            RowLayout {
                Layout.fillWidth : true
                spacing : 8
                Text {
                    text : "  "
                    color : "#f9e2af"
                    font.pixelSize : 15
                }
                Rectangle {
                    Layout.fillWidth : true
                    height : 8
                    radius : 4
                    color : "#313244"
                    Rectangle {
                        width : parent.width * Math.min(1, targetSyspan.brightPercent / 100)
                        height : parent.height
                        radius : 4
                        color : "#f9e2af"
                    }
                    MouseArea {
                        anchors.fill : parent
                        cursorShape : Qt.PointingHandCursor
                        onClicked : (m) => targetSyspan.setBrightness((m.x / width) * 100)
                        onPositionChanged : (m) => {
                            if (pressed) 
                                targetSyspan.setBrightness((m.x / width) * 100)
                            
                        }
                    }
                }
                Text {
                    text : targetSyspan.brightPercent + "%"
                    color : "#cdd6f4"
                    font.pixelSize : 11
                    Layout.preferredWidth : 32
                    horizontalAlignment : Text.AlignRight
                }
            }
            Rectangle {
                Layout.fillWidth : true
                height : 1
                color : "#313244"
            } // --- 4. BLUETOOTH ---
            RowLayout {
                Layout.fillWidth : true
                Text {
                    text : targetSyspan.btEnabled
                        ? "    Bluetooth On"
                        : "    Bluetooth Off"
                    color : targetSyspan.btEnabled
                        ? "#cba6f7"
                        : "#a6adc8"
                    font.pixelSize : 12
                    font.bold : true
                    Layout.fillWidth : true
                }
                Rectangle {
                    width : 44
                    height : 22
                    radius : 11
                    color : targetSyspan.btEnabled
                        ? "#cba6f7"
                        : "#45475a"
                    Text {
                        anchors.centerIn : parent
                        text : targetSyspan.btEnabled
                            ? "ON"
                            : "OFF"
                        color : targetSyspan.btEnabled
                            ? "#1e1e2e"
                            : "#cdd6f4"
                        font.pixelSize : 10
                        font.bold : true
                    }
                    MouseArea {
                        anchors.fill : parent
                        cursorShape : Qt.PointingHandCursor
                        onClicked : if (targetSyspan.btAdapter) 
                            targetSyspan.btAdapter.enabled = ! targetSyspan.btAdapter.enabled
                        
                    }
                }
            }
            Column {
                Layout.fillWidth : true
                spacing : 4
                visible : targetSyspan.btEnabled && Bluetooth
                    .devices
                    .values
                    .length > 0
                Repeater {
                    model : Bluetooth.devices
                    delegate : Rectangle {
                        required property var modelData
                        width : parent.width
                        height : 26
                        radius : 6
                        color : devMouse.containsMouse
                            ? "#313244"
                            : "transparent"
                        RowLayout {
                            anchors.fill : parent
                            anchors.leftMargin : 8
                            anchors.rightMargin : 8
                            Text {
                                text : modelData.name || modelData.address
                                color : modelData.connected
                                    ? "#a6e3a1"
                                    : "#cdd6f4"
                                font.pixelSize : 11
                                elide : Text.ElideRight
                                Layout.fillWidth : true
                            }
                            Text {
                                text : modelData.connected
                                    ? "Connected"
                                    : "Connect"
                                color : modelData.connected
                                    ? "#a6e3a1"
                                    : "#89b4fa"
                                font.pixelSize : 10
                            }
                        }
                        MouseArea {
                            id : devMouse
                            anchors.fill : parent
                            hoverEnabled : true
                            cursorShape : Qt.PointingHandCursor
                            onClicked : modelData.connected = ! modelData.connected
                        }
                    }
                }
            }
        }
    }
}