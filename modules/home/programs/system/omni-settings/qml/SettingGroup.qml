// A group of settings as one card: its name, then its rows with a rule between each.
// A wash of the accent fades across it, and it rises a little under the pointer
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

Rectangle {
    id: grp
    required property var view
    property var settings: []
    property string title: ""
    property string info: ""  // shown on hovering the title
    property bool locked: false
    property string pageGlyph: "settings"
    property int index: 0  // its place on the page, which picks its rows' tile colour
    Layout.fillWidth: true
    implicitHeight: col.implicitHeight
    radius: Theme.r(16)
    color: Theme.inset
    border.width: Theme.cardEdged ? 1 : 0
    border.color: Theme.cardEdge("transparent")

    HoverHandler { id: lift }
    transform: Translate {
        y: lift.hovered ? -2 : 0
        Behavior on y { NumberAnimation { duration: Theme.ms(160); easing.type: Easing.OutCubic } }
    }
    RectangularShadow {
        z: -1
        anchors.fill: parent
        radius: grp.radius
        offset.y: 4
        blur: 16
        color: Qt.alpha("black", 0.45)
        opacity: lift.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.ms(160) } }
    }
    Rectangle {
        anchors.fill: parent
        radius: grp.radius
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(Theme.primary, Theme.effect * 1.6) }
            GradientStop { position: 0.7; color: "transparent" }
        }
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        RowLayout {
            visible: grp.title !== ""
            Layout.fillWidth: true
            Layout.margins: 12
            Layout.bottomMargin: 8
            spacing: 6
            Text {
                text: grp.title
                color: Theme.text
                font.pixelSize: 13
                font.weight: Font.Bold
                TitleTip { tip: grp.info }
            }
            Item { Layout.fillWidth: true }
        }
        Repeater {
            model: grp.settings
            ColumnLayout {
                id: item
                required property var modelData
                required property int index
                Layout.fillWidth: true
                spacing: 0
                Rectangle {
                    visible: item.index > 0 || grp.title !== ""
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Theme.rule
                }
                SettingRow {
                    setting: item.modelData
                    view: grp.view
                    locked: grp.locked
                    pageGlyph: grp.pageGlyph
                    tileRole: Theme.roleAt(grp.index)
                }
            }
        }
    }
}
