// One row: an icon tile, the name (what it is on hovering it), and a value, button or
// chevron on the right. On its own it is a glass card; inside a RowGroup it is `flat`
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: row
    property string icon: "settings"
    property var app: []
    property string title
    property string subtitle  // data that tells list items apart; a description goes in `info`
    property string info: ""  // what it is, shown on hovering the title (TitleTip)
    property string caution: ""  // behind a yellow triangle beside the title
    property string alert: ""  // something to act on, in yellow under the title
    property string value: ""  // a status value, large on the right
    property var badges: []  // [{icon, n, tip, tone}] after the name (CountBadge)
    property string tag: ""
    property bool tagSuccess: false
    property string tone: ""  // tints the row and its badge: Theme.toneColor
    property string button: ""
    property string buttonIcon: ""
    property string buttonKind: "main"  // main (solid), plain (tonal) or danger (red)
    property string trailing: ""
    property bool chevron: false
    property bool expandable: false  // a dropdown: a turning Chevron, open while `expanded`
    property bool expanded: false
    property bool selected: false
    property bool compact: false
    property bool flat: false  // set by RowGroup: no card of its own
    property bool ruled: false  // set by RowGroup: a rule above it
    property int titleLines: 1
    property real bar: -1  // a usage bar under the text, 0 to 1
    property bool rowTaps: true  // false: only the button sends `clicked`
    signal clicked
    Layout.fillWidth: true
    implicitHeight: rowCol.implicitHeight + Theme.pad(compact ? 14 : 22)
    readonly property color accent: Theme.accentOf(row)
    readonly property bool plainCard: !selected && !tone && !compact && !flat
    // A tone, a choice or the pointer as a fill: the whole row, or inset in a group
    readonly property color wash: selected ? Theme.selected
         : tone ? Qt.alpha(Theme.toneColor(tone), hover.hovered ? 0.2 : 0.13)
         : hover.hovered && !expanded ? Qt.alpha(accent, 0.08) : "transparent"
    radius: Theme.r(compact ? 14 : 16)
    opacity: enabled ? 1 : 0.5
    color: flat ? "transparent" : compact ? (hover.hovered ? Theme.hover : "transparent")
         : plainCard ? (hover.hovered && !expanded ? Qt.alpha(accent, 0.08) : Theme.glassFill(accent))
         : wash
    border.width: plainCard ? 1 : tone && !flat ? 1 : 0
    border.color: tone ? Qt.alpha(Theme.toneColor(tone), 0.4) : Theme.glassEdge(accent)
    Behavior on color { ColorAnimation { duration: Theme.ms(120) } }

    Rectangle {
        visible: row.flat
        anchors.fill: parent
        anchors.margins: 4
        radius: Theme.r(12)
        color: row.wash
        border.width: row.tone ? 1 : 0
        border.color: Qt.alpha(Theme.toneColor(row.tone), 0.4)
        Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
    }
    Rectangle {
        visible: row.ruled
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        height: 1
        color: Qt.alpha(row.accent, 0.2)
    }

    ColumnLayout {
        id: rowCol
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Badge { icon: row.icon; app: row.app; tone: row.tone; implicitWidth: 34; implicitHeight: 34 }
            ColumnLayout {
                spacing: 1
                Layout.fillWidth: true
                RowLayout {
                    spacing: 6
                    Layout.fillWidth: true
                    Text {
                        id: titleText
                        text: row.title
                        color: Theme.text
                        font.pixelSize: row.compact ? 15 : 16
                        font.weight: Font.DemiBold
                        wrapMode: Text.Wrap
                        maximumLineCount: row.titleLines
                        elide: Text.ElideRight
                        // Its full width, so the indicators sit right after the name; a
                        // value beside it shrinks before the name is cut
                        Layout.maximumWidth: Math.ceil(titleWidth.advanceWidth) + 1
                        Layout.minimumWidth: row.value !== ""
                            ? Math.min(Layout.maximumWidth, row.width * 0.6) : 0
                        Layout.fillWidth: true
                        TextMetrics { id: titleWidth; font: titleText.font; text: titleText.text }
                        TitleTip { tip: row.info }
                    }
                    Hint { tip: row.caution }
                    Repeater {
                        model: row.badges
                        CountBadge {
                            required property var modelData
                            icon: modelData.icon
                            n: modelData.n
                            tip: modelData.tip
                            tone: modelData.tone || ""
                        }
                    }
                    Item { Layout.fillWidth: true }
                }
                Elided {
                    visible: text !== ""
                    text: row.subtitle
                    color: Theme.dim
                    font.pixelSize: 13
                    Layout.fillWidth: true
                }
                Text {
                    visible: text !== ""
                    text: row.alert
                    color: Theme.caution
                    font.pixelSize: 14
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
            }
            //--- Shrinks to fit rather than cutting the value short
            Text {
                visible: row.value !== ""
                text: row.value
                color: row.tone ? Theme.toneColor(row.tone) : row.accent
                font.pixelSize: 18
                font.weight: Font.Bold
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 12
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.minimumWidth: 40
                Layout.preferredWidth: implicitWidth
                Layout.maximumWidth: implicitWidth
            }
            Chip { tappable: false; visible: row.tag !== ""; text: row.tag; accent: !row.tagSuccess; success: row.tagSuccess }
            Pill {
                visible: row.button !== ""
                text: row.button
                icon: row.buttonIcon
                quiet: row.buttonKind !== "main"
                danger: row.buttonKind === "danger"
                onClicked: row.clicked()
            }
            Icon { visible: row.chevron; icon: "chevron_right" }
            Chevron { visible: row.expandable; open: row.expanded; lit: hover.hovered }
            Icon { visible: row.trailing !== ""; icon: row.trailing; size: 18 }
        }

        Rectangle {
            visible: row.bar >= 0
            Layout.fillWidth: true
            Layout.leftMargin: 46
            implicitHeight: 6
            radius: 3
            color: Qt.alpha(row.accent, 0.15)
            Rectangle {
                height: parent.height
                radius: 3
                width: parent.width * Math.max(0, Math.min(1, row.bar))
                color: row.accent
            }
        }
    }

    HoverHandler { id: hover; cursorShape: row.enabled && row.rowTaps ? Qt.PointingHandCursor : Qt.ArrowCursor }
    TapHandler { enabled: row.rowTaps; gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: row.clicked() }
}
