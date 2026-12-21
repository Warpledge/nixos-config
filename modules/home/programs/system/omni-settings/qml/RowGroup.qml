// One group of rows on a page as one card: its name on an icon tile, then its rows
// with a rule between each. A group holding a single row is just that row (round 3
// design page). Rows are the children that have `flat` (ListRow, ActionRow); anything
// else sits in the card as it is
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: grp
    property string title: ""
    property string icon: "label"
    property string info: ""  // shown on hovering the title
    default property alias content: body.data
    readonly property color tint: Theme.accentOf(grp)
    property int rowCount: 0
    property bool hasOther: false
    property list<Item> actions  // icon buttons at the right of the head
    readonly property bool headed: title !== "" && (actions.length > 0 || !(rowCount === 1 && !hasOther))

    Layout.fillWidth: true
    implicitHeight: col.implicitHeight
    radius: Theme.r(16)
    color: Theme.glassFill(tint)
    border.width: 1
    border.color: Theme.glassEdge(tint)

    //--- The head: a wash fading out to the right, the group's icon large and faint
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
        visible: grp.headed && !grp.actions.length  // the head's buttons take its place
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
            Layout.rightMargin: grp.actions.length ? 8 : 60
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
            Row {
                spacing: 2
                data: grp.actions
            }
        }
        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: 0
            onChildrenChanged: grp.arrange()
        }
    }

    //--- Marks each row flat, rules all but the first shown, and counts them for the
    //--- fold; runs again whenever a row shows or hides
    property var hooked: []
    function arrange() {
        let n = 0, other = false
        const kids = Array.from(body.children)
        hooked = hooked.filter(h => kids.includes(h))
        for (const c of kids) {
            if (c.delegate !== undefined)  // a Repeater: its rows are siblings
                continue
            if (!hooked.includes(c)) {
                hooked.push(c)
                c.visibleChanged.connect(arrange)
                if (c.flat !== undefined)
                    c.flat = true
            }
            if (c.flat === undefined) {
                other = other || c.visible
                continue
            }
            if (c.visible) {
                c.ruled = n > 0
                n++
            }
        }
        rowCount = n
        hasOther = other
    }
    Component.onCompleted: arrange()
}
