// A group of settings as one card, as RowGroup draws a custom page's rows: a glass
// outline in the page's colour, its name on an icon tile with a wash and the icon large
// and faint, then its rows with a rule between each. A group of one setting is that row
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: grp
    required property var view
    property var settings: []
    property string title: ""
    property string info: ""  // shown on hovering the title
    property bool locked: false
    property string pageGlyph: "settings"
    property int index: 0  // its place on the page
    readonly property color tint: Theme.accentOf(grp)
    readonly property bool headed: title !== "" && settings.length > 1
    // The first setting's glyph names the group
    readonly property string icon: {
        const s = settings.find(x => x.glyph) || null
        return s ? s.glyph : pageGlyph
    }
    Layout.fillWidth: true
    implicitHeight: col.implicitHeight
    radius: Theme.r(16)
    color: Theme.glassFill(tint)
    border.width: 1
    border.color: Theme.glassEdge(tint)

    Rectangle {
        visible: grp.headed
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 1
        height: head.implicitHeight + 20
        topLeftRadius: grp.radius - 1
        topRightRadius: grp.radius - 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(grp.tint, Theme.effect * 1.6) }
            GradientStop { position: 1; color: "transparent" }
        }
    }
    Icon {
        visible: grp.headed
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 14
        anchors.topMargin: 6
        icon: grp.icon
        size: 40
        fill: true
        color: grp.tint
        opacity: 0.2
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0
        RowLayout {
            id: head
            visible: grp.headed
            Layout.fillWidth: true
            Layout.leftMargin: 12
            Layout.rightMargin: 60
            Layout.topMargin: 10
            Layout.bottomMargin: 10
            spacing: 10
            Rectangle {
                implicitWidth: 28
                implicitHeight: 28
                radius: Theme.r(8)
                color: grp.tint
                Icon {
                    anchors.centerIn: parent
                    icon: grp.icon
                    size: 17
                    fill: true
                    color: Theme.inkOn(grp.tint)
                }
            }
            Text {
                Layout.fillWidth: true
                text: grp.title
                color: Theme.text
                font.pixelSize: 17
                font.weight: Font.Bold
                elide: Text.ElideRight
                TitleTip { tip: grp.info }
            }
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
                    visible: item.index > 0
                    Layout.fillWidth: true
                    Layout.leftMargin: 14
                    Layout.rightMargin: 14
                    implicitHeight: 1
                    color: Qt.alpha(grp.tint, 0.2)
                }
                SettingRow {
                    setting: item.modelData
                    view: grp.view
                    locked: grp.locked
                    pageGlyph: grp.pageGlyph
                }
            }
        }
    }
}
