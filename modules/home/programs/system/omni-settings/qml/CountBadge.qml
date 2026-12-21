// A count with its icon, the words in its tip ("5" and an edit icon for "5 changed"):
// on rows, page banners and the status strip
import QtQuick

Rectangle {
    id: cb
    property string icon
    property var n
    property string tip
    property string tone: ""  // Theme.toneColor, or "" for the page's accent
    readonly property color tint: tone ? Theme.toneColor(tone) : Theme.accentOf(cb)
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 24
    radius: 12
    color: Qt.alpha(tint, hover.hovered ? 0.3 : 0.18)
    Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 3
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            icon: cb.icon
            size: 15
            fill: true
            color: cb.tint
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: cb.n
            color: cb.tint
            font.pixelSize: 13
            font.weight: Font.Bold
        }
    }
    readonly property point cursor: hover.point.scenePosition
    onCursorChanged: Tip.move(cb, cursor)
    HoverHandler {
        id: hover
        onHoveredChanged: hovered ? Tip.request(cb, cb.tip, point.scenePosition) : Tip.cancel(cb)
    }
}
