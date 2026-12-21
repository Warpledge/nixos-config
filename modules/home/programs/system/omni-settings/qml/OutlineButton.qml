// A small button with an optional icon: a tonal fill of `tint` (the page's colour by
// default, red for a delete), or `filled` solid for a card's main action
import QtQuick
Rectangle {
    id: btn
    property string text
    property string icon: ""
    property color tint: Theme.text  // Theme.text means the page's colour
    property bool filled: false
    property string tip: ""
    signal clicked()
    readonly property color hue: tint === Theme.text ? Theme.accentOf(btn) : tint
    implicitWidth: content.implicitWidth + 26
    implicitHeight: 32
    radius: Theme.r(9)
    color: filled ? (hover.hovered ? Qt.lighter(hue, 1.1) : hue)
        : Qt.alpha(hue, hover.hovered ? 0.3 : 0.18)
    opacity: enabled ? 1 : 0.5
    scale: tap.pressed ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: Theme.ms(120); easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Theme.ms(140) } }
    Behavior on opacity { NumberAnimation { duration: Theme.ms(160) } }
    Row {
        id: content
        anchors.centerIn: parent
        spacing: 5
        Icon {
            visible: btn.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            icon: btn.icon
            size: 16
            fill: true
            color: label.color
        }
        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            text: btn.text
            color: btn.filled ? Theme.inkOn(btn.hue) : btn.hue
            font.pixelSize: 13
            font.weight: Font.Bold
        }
    }
    readonly property point cursor: hover.point.scenePosition
    onCursorChanged: Tip.move(btn, cursor)
    HoverHandler {
        id: hover
        cursorShape: btn.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onHoveredChanged: hovered && btn.tip ? Tip.request(btn, btn.tip, point.scenePosition) : Tip.cancel(btn)
    }
    TapHandler {
        id: tap
        enabled: btn.enabled
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: btn.clicked()
    }
}
