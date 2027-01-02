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

    // Konfigurasi tampilan terpusat
    readonly property int iconSize: 15
    readonly property int labelSize: 12

    // State data sistem
    property string netIcon: "\udb83\udc9c"
    property string netText: "down"
    property int cpuUsage: 0
    property int ramUsage: 0
    property int cpuTemp: 0

    // State kalkulasi CPU
    property real prevIdle: 0
    property real prevTotal: 0

    // State baterai (UPower)
    readonly property var battery: UPower.displayDevice
    readonly property int batPercent: battery ? Math.round(battery.percentage * 100) : -1
    readonly property bool batCharging: battery ? battery.state === UPowerDeviceState.Charging : false

    // Helper: Figure space (\u2007) agar lebar 1 digit identik dengan 2 digit
    function padNum(val) {
        return val < 10 ? "\u2007" + val : "" + val;
    }

    // Helper: Penentuan ikon baterai terpisah dari UI
    function getBatteryIcon(percent, charging) {
        const chargingIcons = ["\udb82\udc9c", "\udb80\udc86", "\udb80\udc88", "\udb80\udc89", "\udb80\udc8b", "\udb80\udc85"];
        const normalIcons   = ["\udb80\udc83", "\udb80\udc7b", "\udb80\udc7d", "\udb80\udc7f", "\udb80\udc81", "\udb80\udc79"];
        const idx = percent >= 95 ? 5 : Math.min(4, Math.floor(percent / 20));
        return charging ? chargingIcons[idx] : normalIcons[idx];
    }

    // --- Data Sources ---
    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: {
            const parts = text().split("\n")[0].trim().split(/\s+/);
            if (parts[0] !== "cpu") return;

            const idle = parseFloat(parts[4]);
            const total = parts.slice(1, 8).reduce((sum, val) => sum + parseFloat(val), 0);

            if (root.prevTotal > 0 && total > root.prevTotal) {
                const diffTotal = total - root.prevTotal;
                const diffIdle = idle - root.prevIdle;
                root.cpuUsage = Math.round(((diffTotal - diffIdle) / diffTotal) * 100);
            }
            root.prevIdle = idle;
            root.prevTotal = total;
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            let total = 0, avail = 0;
            for (const line of text().split("\n")) {
                if (line.startsWith("MemTotal:")) total = parseInt(line.split(/\s+/)[1]);
                else if (line.startsWith("MemAvailable:")) avail = parseInt(line.split(/\s+/)[1]);
            }
            if (total > 0) root.ramUsage = Math.round(((total - avail) / total) * 100);
        }
    }

    FileView {
        id: routeFile
        path: "/proc/net/route"
        onLoaded: {
            const defaultRoute = text().split("\n").slice(1)
                .map(line => line.trim().split(/\s+/))
                .find(parts => parts.length >= 2 && parts[1] === "00000000");

            const iface = defaultRoute ? defaultRoute[0] : "";

            if (iface.startsWith("wl")) {
                root.netIcon = "\udb81\udda9";
                root.netText = "wifi";
            } else if (iface.startsWith("en") || iface.startsWith("eth")) {
                root.netIcon = "\udb80\ude00";
                root.netText = "wire";
            } else if (iface !== "") {
                root.netIcon = "\udb80\ude00";
                root.netText = iface;
            } else {
                root.netIcon = "\udb83\udc9c";
                root.netText = "down";
            }
        }
    }

    FileView {
        id: tempFile
        path: "/sys/class/thermal/thermal_zone0/temp"
        onLoaded: {
            const raw = parseInt(text().trim());
            if (!isNaN(raw)) root.cpuTemp = Math.round(raw / 1000);
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: [statFile, memFile, routeFile, tempFile].forEach(f => f.reload())
    }

    // --- Layout Utama (Data-Driven Repeater) ---
    Row {
        id: statsRow
        anchors.centerIn: parent
        spacing: 16

        Repeater {
            model: [
                {
                    icon: root.netIcon,
                    label: root.netText,
                    color: root.netText === "down" ? "#f38ba8" : "#89dceb",
                    bold: true,
                    tabular: false,
                    show: true
                },
                {
                    icon: "",
                    label: `${root.padNum(root.cpuUsage)}%`,
                    color: root.cpuUsage > 80 ? "#f38ba8" : "#89b4fa",
                    bold: false,
                    tabular: true,
                    show: true
                },
                {
                    icon: "",
                    label: `${root.padNum(root.cpuTemp)}°C`,
                    color: root.cpuTemp > 80 ? "#f38ba8" : "#fab387",
                    bold: false,
                    tabular: true,
                    show: true
                },
                {
                    icon: "",
                    label: `${root.padNum(root.ramUsage)}%`,
                    color: root.ramUsage > 85 ? "#f38ba8" : "#cba6f7",
                    bold: false,
                    tabular: true,
                    show: true
                },
                {
                    icon: root.getBatteryIcon(root.batPercent, root.batCharging),
                    label: `${root.padNum(root.batPercent)}%`,
                    color: root.batCharging ? "#a6e3a1" : (root.batPercent <= 20 ? "#f38ba8" : "#f9e2af"),
                    bold: false,
                    tabular: true,
                    show: root.batPercent >= 0
                }
            ]

            delegate: Row {
                required property var modelData
                visible: modelData.show
                spacing: 6
                anchors.verticalCenter: parent ? parent.verticalCenter : undefined

                Text {
                    text: modelData.icon
                    color: modelData.color
                    font.pixelSize: root.iconSize
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: modelData.label
                    color: modelData.color
                    font.pixelSize: root.labelSize
                    font.bold: modelData.bold
                    font.features: modelData.tabular ? ({ "tnum": 1 }) : ({})
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
