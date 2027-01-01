import QtQuick

Rectangle {
    height: 32
    width: 90
    radius: 6
    color: "#313244"

    Text {
        id: dateText
        anchors.centerIn: parent
        color: "#cdd6f4"
        font.pixelSize: 12
        font.bold: true
        // Format: "06:14:05 AM" (ganti ke "ddd, dd MMM yyyy • hh:mm:ss AP" jika ingin pakai tanggal)
        text: Qt.formatDateTime(new Date(), "hh:mm:ss AP")

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: dateText.text = Qt.formatDateTime(new Date(), "hh:mm:ss AP")
        }
    }
}
