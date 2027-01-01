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

    property bool menuOpen: false
    readonly property real btnX: root.mapToItem(null, 0, 0).x

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property int volPercent: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool isMuted: sink && sink.audio ? sink.audio.muted : false
    readonly property int micPercent: source && source.audio ? Math.round(source.audio.volume * 100) : 0
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false

    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: btAdapter ? btAdapter.enabled : false

    property string backlightDevice: "amdgpu_bl1"
    property int curBright: 50
    property int maxBright: 100
    readonly property int brightPercent: maxBright > 0 ? Math.round((curBright / maxBright) * 100) : 0

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    FileView {
        id: curBrightFile
        path: `/sys/class/backlight/${root.backlightDevice}/brightness`
        onLoaded: {
            let v = parseInt(text().trim());
            if (!isNaN(v)) root.curBright = v;
        }
    }

    FileView {
        id: maxBrightFile
        path: `/sys/class/backlight/${root.backlightDevice}/max_brightness`
        onLoaded: {
            let v = parseInt(text().trim());
            if (!isNaN(v) && v > 0) root.maxBright = v;
        }
    }

    Process {
        id: setBrightProc
        onRunningChanged: if (!running) curBrightFile.reload()
    }

    function setBrightness(percent) {
        let clamped = Math.max(5, Math.min(100, Math.round(percent)));
        setBrightProc.command = ["brightnessctl", "set", clamped + "%"];
        setBrightProc.running = true;
    }

    function refreshBrightness() {
        maxBrightFile.reload();
        curBrightFile.reload();
    }

    Row {
        id: triggerRow
        anchors.centerIn: parent
        spacing: 10

        Text {
            text: root.isMuted ? "\udb81\udf5f" : `\udb81\udd7e   ${root.volPercent}%`
            color: root.isMuted ? "#f38ba8" : "#89b4fa"
            font.pixelSize: 12
            font.bold: false
        }

        Text {
            text: root.micMuted ? "\udb80\udf6d" : "\udb80\udf6c"
            color: root.micMuted ? "#f38ba8" : "#a6e3a1"
            font.pixelSize: 12
            font.bold: false
        }

        Text {
            text: root.btEnabled ? "\udb80\udcaf" : "\udb80\udcb2"
            color: root.btEnabled ? "#cba6f7" : "#a6adc8"
            font.pixelSize: 12
            font.bold: false
        }

        Text {
            id: brightText
            text: `\udb80\udcdf   ${root.brightPercent}%`
            color: "#f9e2af"
            font.pixelSize: 12
            font.bold: false
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (!root.menuOpen) root.refreshBrightness();
            root.menuOpen = !root.menuOpen;
        }
        onWheel: (wheel) => {
            // Cek apakah kursor berada di area teks brightness
            let brightStartX = triggerRow.x + brightText.x - 4;
            if (wheel.x >= brightStartX) {
                let delta = wheel.angleDelta.y > 0 ? 5 : -5;
                root.setBrightness(root.brightPercent + delta);
            } else if (root.sink && root.sink.audio) {
                let delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                root.sink.audio.volume = Math.max(0, Math.min(1.0, root.sink.audio.volume + delta));
            }
        }
    }
}
