import QtQuick
import Quickshell.Io

Row {
    id: root
    spacing: 8

    property string tunedProfile: ""
    property string previousProfile: ""
    property string pendingProfile: ""
    readonly property var tunedModes: ["powersave", "balanced", "throughput-performance"]

    function refreshProfile() {
        getTunedProc.running = false
        getTunedProc.running = true
    }

    Process {
        id: getTunedProc
        command: ["tuned-adm", "active"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(": ")
                if (parts.length > 1) {
                    const active = parts[1].trim()
                    if (!setTunedProc.running) {
                        root.tunedProfile = active
                    }
                }
            }
        }
    }

    Process {
        id: setTunedProc
        running: false
        stderr: SplitParser {
            onRead: data => console.warn("[tuned stderr]", data)
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                root.pendingProfile = ""
                root.refreshProfile()
            } else {
                console.warn("[tuned] gagal ganti profil, rollback ke", root.previousProfile, "exitCode=", exitCode, "status=", exitStatus)
                root.tunedProfile = root.previousProfile
                root.pendingProfile = ""
            }
        }
    }

    Rectangle {
        height: 32
        width: 32
        radius: 6
        opacity: setTunedProc.running ? 0.8 : 1.0
        color: {
            if (root.tunedProfile === "powersave") return "#a6e3a1"
            if (root.tunedProfile === "throughput-performance" || root.tunedProfile === "latency-performance") return "#f38ba8"
            return "#89b4fa"
        }

        Text {
            id: tunedText
            anchors.centerIn: parent
            color: "#1e1e2e"
            font.pixelSize: 12
            font.bold: true
            text: {
                if (root.tunedProfile === "powersave") return "\uf06c"
                if (root.tunedProfile === "throughput-performance") return "\udb82\udc20"
                return "\uf4a9"
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !setTunedProc.running
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                const modes = Array.isArray(root.tunedModes) && root.tunedModes.length > 0
                    ? root.tunedModes
                    : ["powersave", "balanced", "throughput-performance"]
                const idx = modes.indexOf(root.tunedProfile)
                const nextProfile = modes[(idx + 1) % modes.length]

                // 1. Update UI dulu agar terasa instan
                root.previousProfile = root.tunedProfile
                root.pendingProfile = nextProfile
                root.tunedProfile = nextProfile

                // 2. Baru eksekusi tuned di latar belakang
                setTunedProc.command = ["tuned-adm", "profile", nextProfile]
                setTunedProc.running = true
            }
        }
    }
}