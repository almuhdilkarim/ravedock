import QtQuick
import Quickshell.Io

Row {

    property string tunedProfile: "..."
    readonly property var tunedModes: ["powersave", "balanced", "throughput-performance"]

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

    Rectangle {
        height: 32
        width: 32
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
}