// A pill button with an optional icon. Solid for the main action; `quiet` is a tonal
// fill of the page's colour for the others, red with `danger` (solid red without)
import QtQuick
Rectangle {
    id: pill
    property alias text: pillText.text
    property string icon: ""
    property bool quiet: false
    property bool danger: false
    readonly property color accent: Theme.accentOf(pill)
    readonly property color tint: danger ? Theme.error : accent
    readonly property bool lit: hover.hovered && enabled
    signal clicked
    implicitWidth: content.implicitWidth + 28
    implicitHeight: 34
    radius: Math.min(height / 2, Theme.r(17))
    opacity: enabled ? 1 : 0.45
    // Lifts a little under the cursor, like the cards' hover, and dips when pressed
    scale: tap.pressed ? 0.97 : lit ? 1.03 : 1
    Behavior on scale { NumberAnimation { duration: Theme.ms(140); easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
    color: quiet ? Qt.alpha(tint, lit ? 0.3 : 0.2) : lit ? Qt.lighter(tint, 1.12) : tint
    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6
        Icon {
            visible: pill.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            icon: pill.icon
            size: 17
            fill: true
            color: pillText.color
        }
        Text {
            id: pillText
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 14
            font.weight: Font.Bold
            color: pill.quiet ? pill.tint : pill.danger ? Theme.inkError : Theme.inkOn(pill.tint)
        }
    }
    HoverHandler { id: hover; cursorShape: pill.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
    // Takes the press, so a dialog closing on release doesn't hand it to what's below
    TapHandler { id: tap; gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: pill.clicked() }
}
