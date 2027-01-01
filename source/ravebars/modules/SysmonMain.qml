import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

Rectangle {
    id: root
    height: 32
    width: statsRow.implicitWidth + 16
    radius: 6
    color: "#313244"

    property string netSpeed: "0K/s"
    property int cpuUsage: 0
    property int ramUsage: 0
    property int cpuTemp: 0

    property real prevIdle: 0
    property real prevTotal: 0
    property real prevRx: 0
    property real prevTx: 0

    readonly property var battery: UPower.displayDevice
    readonly property int batPercent: battery ? Math.round(battery.percentage * 100) : -1
    readonly property bool batCharging: battery ? battery.state === UPowerDeviceState.Charging : false

    function formatSpeed(bytesPerSec) {
        if (bytesPerSec >= 1048576) return (bytesPerSec / 1048576).toFixed(1) + "M";
        if (bytesPerSec >= 1024) return Math.round(bytesPerSec / 1024) + "K";
        return Math.round(bytesPerSec) + "B";
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: {
            let line = text().split("\n")[0];
            let parts = line.trim().split(/\s+/);
            if (parts[0] === "cpu") {
                let user = parseFloat(parts[1]), nice = parseFloat(parts[2]);
                let sys = parseFloat(parts[3]), idle = parseFloat(parts[4]);
                let iowait = parseFloat(parts[5]), irq = parseFloat(parts[6]);
                let softirq = parseFloat(parts[7]);

                let total = user + nice + sys + idle + iowait + irq + softirq;
                let diffIdle = idle - root.prevIdle;
                let diffTotal = total - root.prevTotal;

                if (root.prevTotal > 0 && diffTotal > 0) {
                    root.cpuUsage = Math.round(((diffTotal - diffIdle) / diffTotal) * 100);
                }
                root.prevIdle = idle;
                root.prevTotal = total;
            }
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            let lines = text().split("\n");
            let total = 0, avail = 0;
            for (let i = 0; i < lines.length; i++) {
                if (lines[i].startsWith("MemTotal:")) total = parseInt(lines[i].split(/\s+/)[1]);
                else if (lines[i].startsWith("MemAvailable:")) avail = parseInt(lines[i].split(/\s+/)[1]);
            }
            if (total > 0) {
                root.ramUsage = Math.round(((total - avail) / total) * 100);
            }
        }
    }

    FileView {
        id: netFile
        path: "/proc/net/dev"
        onLoaded: {
            let lines = text().split("\n");
            let rx = 0, tx = 0;
            for (let i = 2; i < lines.length; i++) {
                let line = lines[i].trim();
                if (!line || line.startsWith("lo:") || line.startsWith("veth") || line.startsWith("docker")) continue;
                let parts = line.replace(":", " ").trim().split(/\s+/);
                if (parts.length >= 10) {
                    rx += parseFloat(parts[1]);
                    tx += parseFloat(parts[9]);
                }
            }
            if (root.prevRx > 0) {
                let down = (rx - root.prevRx) / 2;
                let up = (tx - root.prevTx) / 2;
                root.netSpeed = `↓${formatSpeed(down)} ↑${formatSpeed(up)}`;
            }
            root.prevRx = rx;
            root.prevTx = tx;
        }
    }

    FileView {
        id: tempFile
        path: "/sys/class/thermal/thermal_zone0/temp"
        onLoaded: {
            let raw = parseInt(text().trim());
            if (!isNaN(raw)) root.cpuTemp = Math.round(raw / 1000);
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload();
            memFile.reload();
            netFile.reload();
            tempFile.reload();
        }
    }

    Row {
        id: statsRow
        anchors.centerIn: parent
        spacing: 16

        Text {
            text: `${root.netSpeed}`
            color: "#89dceb"
            font.pixelSize: 12
            font.bold: true
        }

        Text {
            text: `   ${root.cpuUsage}%`
            color: root.cpuUsage > 80 ? "#f38ba8" : "#89b4fa"
            font.pixelSize: 12
            font.bold: false
        }

        Text {
            text: `  ${root.cpuTemp}°C`
            color: root.cpuTemp > 80 ? "#f38ba8" : "#fab387"
            font.pixelSize: 12
            font.bold: false
        }

        Text {
            text: `    ${root.ramUsage}%`
            color: root.ramUsage > 85 ? "#f38ba8" : "#cba6f7"
            font.pixelSize: 12
            font.bold: false
        }

        Text {
            visible: root.batPercent >= 0
            text: {
                let p = root.batPercent;
                let icon = "";

                if (root.batCharging) {
                    if (p >= 95)      icon = "\udb80\udc85"; //    Charging 100%
                    else if (p >= 80) icon = "\udb80\udc8b"; //    Charging 80-94%
                    else if (p >= 60) icon = "\udb80\udc89"; //    Charging 60-79%
                    else if (p >= 40) icon = "\udb80\udc88"; //    Charging 40-59%
                    else if (p >= 20) icon = "\udb80\udc86"; //    Charging 20-39%
                    else              icon = "\udb82\udc9c"; //    Charging < 20%
                } else {
                    // Ikon saat TIDAK CHARGING (berbeda tiap persentase)
                    if (p >= 95)      icon = "\udb80\udc79"; //    Full 95-100%
                    else if (p >= 80) icon = "\udb80\udc81"; //    80-94%
                    else if (p >= 60) icon = "\udb80\udc7f"; //    60-79%
                    else if (p >= 40) icon = "\udb80\udc7d"; //    40-59%
                    else if (p >= 20) icon = "\udb80\udc7b"; //    20-39%
                    else              icon = "\udb80\udc83"; //    Alert < 20%
                }

                return `${icon}   ${p}%`;
            }
            color: root.batCharging ? "#a6e3a1" : (root.batPercent <= 20 ? "#f38ba8" : "#f9e2af")
            font.pixelSize: 12
            font.bold: false
        }
    }
}
