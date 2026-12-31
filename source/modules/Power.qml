import QtQuick

Rectangle {
    id: root
    height: 24
    width: 28
    radius: 6
    color: menuOpen ? "#f38ba8" : (powerMouse.containsMouse ? "#45475a" : "#313244")

    property bool menuOpen: false

    Text {
        anchors.centerIn: parent
        text: "\udb81\udc25" // Ikon Power (  )
        color: root.menuOpen ? "#1e1e2e" : "#f38ba8"
        font.pixelSize: 13
        font.bold: true
    }

    MouseArea {
        id: powerMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.menuOpen = !root.menuOpen
    }
}
