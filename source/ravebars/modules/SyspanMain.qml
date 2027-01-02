import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import QtQuick

Rectangle {
    id: root
    height: 32
    width: triggerRow.implicitWidth + 16
    radius: 6
    color: menuOpen ? "#45475a" : "#313244"

    // Konfigurasi tampilan terpusat
    readonly property int iconSize: 15
    readonly property int labelSize: 12

    // State menu & posisi
    property bool menuOpen: false
    readonly property real btnX: root.mapToItem(null, 0, 0).x

    // State audio (PipeWire)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property int volPercent: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool isMuted: sink && sink.audio ? sink.audio.muted : false
    readonly property int micPercent: source && source.audio ? Math.round(source.audio.volume * 100) : 0
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false

    // State Bluetooth
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: btAdapter ? btAdapter.enabled : false

    // State Brightness
    property string backlightDevice: "amdgpu_bl1"
    property int curBright: 50
    property int maxBright: 100
    readonly property int brightPercent: maxBright > 0 ? Math.round((curBright / maxBright) * 100) : 0

    // Helper: Figure space (\u2007) agar lebar angka 1 digit konsisten dengan 2 digit
    function padNum(val) {
        return val < 10 ? "\u2007" + val : "" + val;
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    // --- Data Sources & Actions (Single Responsibility) ---
    FileView {
        id: curBrightFile
        path: `/sys/class/backlight/${root.backlightDevice}/brightness`
        onLoaded: {
            const v = parseInt(text().trim());
            if (!isNaN(v)) root.curBright = v;
        }
    }

    FileView {
        id: maxBrightFile
        path: `/sys/class/backlight/${root.backlightDevice}/max_brightness`
        onLoaded: {
            const v = parseInt(text().trim());
            if (!isNaN(v) && v > 0) root.maxBright = v;
        }
    }

    Process {
        id: setBrightProc
        onRunningChanged: if (!running) curBrightFile.reload()
    }

    function setBrightness(percent) {
        const clamped = Math.max(5, Math.min(100, Math.round(percent)));
        setBrightProc.command = ["brightnessctl", "set", clamped + "%"];
        setBrightProc.running = true;
    }

    function refreshBrightness() {
        maxBrightFile.reload();
        curBrightFile.reload();
    }

    // --- Layout Utama (Data-Driven Repeater) ---
    Row {
        id: triggerRow
        anchors.centerIn: parent
        spacing: 12

        Repeater {
            id: itemsRepeater
            model: [
                {
                    icon: root.isMuted ? "\udb81\udf5f" : "\udb81\udd7e",
                    label: root.isMuted ? "" : `${root.padNum(root.volPercent)}%`,
                    color: root.isMuted ? "#f38ba8" : "#89b4fa"
                },
                {
                    icon: root.micMuted ? "\udb80\udf6d" : "\udb80\udf6c",
                    label: "",
                    color: root.micMuted ? "#f38ba8" : "#a6e3a1"
                },
                {
                    icon: root.btEnabled ? "\udb80\udcaf" : "\udb80\udcb2",
                    label: "",
                    color: root.btEnabled ? "#cba6f7" : "#a6adc8"
                },
                {
                    icon: "\udb80\udcdf",
                    label: `${root.padNum(root.brightPercent)}%`,
                    color: "#f9e2af"
                }
            ]

            delegate: Row {
                required property var modelData
                spacing: 6
                anchors.verticalCenter: parent ? parent.verticalCenter : undefined

                Text {
                    text: modelData.icon
                    color: modelData.color
                    font.pixelSize: root.iconSize
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    visible: modelData.label !== ""
                    text: modelData.label
                    color: modelData.color
                    font.pixelSize: root.labelSize
                    font.features: ({ "tnum": 1 })
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    // --- Interaksi Klik & Scroll ---
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (!root.menuOpen) root.refreshBrightness();
            root.menuOpen = !root.menuOpen;
        }
        onWheel: (wheel) => {
            // Mengambil item ke-4 (indeks 3: Brightness) secara dinamis dari Repeater
            const brightItem = itemsRepeater.itemAt(3);
            const brightStartX = brightItem ? (triggerRow.x + brightItem.x - 4) : (root.width / 2);

            if (wheel.x >= brightStartX) {
                const delta = wheel.angleDelta.y > 0 ? 5 : -5;
                root.setBrightness(root.brightPercent + delta);
            } else if (root.sink && root.sink.audio) {
                const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                root.sink.audio.volume = Math.max(0, Math.min(1.0, root.sink.audio.volume + delta));
            }
        }
    }
}
