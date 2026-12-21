// Above everything, one strip on the frame: this computer, who's logged in and a row
// of facts as pills (api.py's `status`); the pills that don't fit fold into "+N",
// which shows them in a popout while hovered
import QtQuick
import QtQuick.Layouts

Item {
    id: header
    required property var view
    property var status: null
    implicitHeight: 40
    z: 3  // the "+N" popout reaches over the page well below

    function refresh() {
        Backend.call("status", {}, reply => { if (reply.ok) header.status = reply.data })
    }
    Component.onCompleted: refresh()
    Connections {
        target: Jobs
        function onEnded(job) { header.refresh() }
    }

    //--- "7.2.11-zen1" reads as "zen 7.2.11"; anything else stays as it is
    function kernelName(k) {
        const m = /^([\d.]+)-([a-z]+)\d*$/.exec(k || "")
        return m ? `${m[2]} ${m[1]}` : k
    }
    //--- The NixOS manual's notes for "NixOS 26.11"'s release
    function releaseNotes(release) {
        const v = (/(\d+\.\d+)/.exec(release || "") || ["", ""])[1]
        Qt.openUrlExternally(`https://nixos.org/manual/nixos/unstable/release-notes#sec-release-${v}`)
    }
    //--- Each pill's `act` opens what it describes. The generation and whether changes
    //--- wait live in OmniView's bottom bar instead
    readonly property var facts: {
        const out = []
        const info = view.info
        const st = status
        const git = view.gitCounts
        // The hostname leads the strip as its title (nameTag), not as a pill
        if (info)
            out.push({ icon: "person", text: info.user, tone: "primary", tip: "Who's logged in",
                       act: () => view.go("system", "people") })
        if (st)
            out.push({ icon: "", text: st.release, tone: "info", act: () => releaseNotes(st.release) })
        if (info && info.wm)
            out.push({ icon: "view_column", text: info.wm, tone: "primary",
                       act: () => view.focusOn("system", "page:System", "machine:windowManager") })
        if (st)
            out.push({ icon: "memory", text: kernelName(st.kernel), tone: "primary",
                       act: () => view.focusOn("system", "page:System", "machine:kernel") })
        // Git as its icon, then the collapsed Git page's badges for what's waiting
        const toGit = () => view.go("main", "git")
        if (git && git.branch)
            return out.concat([{ icon: "fork_right", text: "", tip: `On ${git.branch}`, act: toGit }],
                              view.pageAlerts("git").map(a => ({ icon: a.icon, text: `${a.n}`,
                                                                 tip: a.tip, tone: "caution", act: toGit })))
        return out
    }
    //--- How many pills fit, leaving room for the "+N" one
    readonly property int fit: {
        const room = pillArea.width
        let w = 0, n = 0
        for (let i = 0; i < measure.count; i++) {
            const item = measure.itemAt(i)
            if (!item)
                break
            const next = w + item.implicitWidth + (n ? 6 : 0)
            const more = i < measure.count - 1 ? 44 : 0
            if (next + more > room)
                break
            w = next
            n++
        }
        return n
    }
    readonly property var rest: facts.slice(fit)

    //--- Off screen, to measure each pill (`fit`)
    Row {
        visible: false
        Repeater {
            id: measure
            model: header.facts
            Tag { required property var modelData; icon: modelData.icon; text: modelData.text }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 7
        anchors.rightMargin: 10
        spacing: 12

        //--- The NixOS logo (nixos-icons, beside the QML) and this computer's name
        RowLayout {
            id: nameTag
            visible: !!header.status
            Layout.leftMargin: 6
            spacing: 8
            Image {
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                sourceSize: Qt.size(44, 44)
                source: Qt.resolvedUrl("nix-snowflake.png")
                smooth: true
                mipmap: true
            }
            Text {
                text: header.status ? header.status.hostname : ""
                color: nameHover.hovered ? Theme.highlight : Theme.text
                font.pixelSize: 16
                font.weight: Font.Bold
                Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
            }
            HoverHandler { id: nameHover; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                gesturePolicy: TapHandler.ReleaseWithinBounds
                onTapped: header.view.go("system", "page:System")
            }
        }

        Item {
            id: pillArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Repeater {
                    model: header.facts.slice(0, header.fit)
                    Tag {
                        required property var modelData
                        icon: modelData.icon
                        text: modelData.text
                        tip: modelData.tip || ""
                        act: modelData.act || null
                        tone: modelData.tone || ""
                    }
                }
                Tag {
                    id: moreTag
                    visible: header.rest.length > 0
                    text: `+${header.rest.length}`
                }
            }
        }
    }

    //--- The pills that didn't fit, in their own colours, while "+N" or this is hovered
    Rectangle {
        id: popout
        readonly property bool wanted: moreHover.hovered || popHover.hovered
        visible: opacity > 0 && header.rest.length > 0
        opacity: wanted || linger.running ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.ms(120) } }
        onWantedChanged: if (!wanted) linger.restart()
        Timer { id: linger; interval: 250 }
        x: Math.min(moreTag.mapToItem(header, 0, 0).x, header.width - width - 4)
        y: header.height + 2
        width: popCol.implicitWidth + 20
        height: popCol.implicitHeight + 20
        radius: Theme.r(14)
        color: Theme.toast
        border.width: 1
        border.color: Theme.rule
        Column {
            id: popCol
            anchors.centerIn: parent
            spacing: 6
            Repeater {
                model: header.rest
                Tag {
                    required property var modelData
                    icon: modelData.icon
                    text: modelData.text || modelData.tip || ""
                    tip: modelData.text ? modelData.tip || "" : ""
                    act: modelData.act || null
                    tone: modelData.tone || ""
                }
            }
        }
        HoverHandler { id: popHover }
    }
    // Over the "+N" pill, which sits inside the layout
    Item {
        x: moreTag.mapToItem(header, 0, 0).x
        y: moreTag.mapToItem(header, 0, 0).y
        width: moreTag.width
        height: moreTag.height
        visible: moreTag.visible
        HoverHandler { id: moreHover }
    }

    component Tag: Rectangle {
        id: pill
        property string icon: ""
        property string text: ""
        property string tip: ""
        property string tone: ""  // Theme.toneColor ("primary" is the accent), "" for dim
        readonly property color ink: tone ? Theme.toneColor(tone) : Theme.dim
        property var act: null  // run on a click, when set
        implicitWidth: pillRow.implicitWidth + 20
        implicitHeight: 26
        radius: height / 2
        color: act && tapHover.hovered ? Qt.alpha(ink, 0.3) : Qt.alpha(ink, tone ? 0.18 : 0.14)
        Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
        readonly property point cursor: tipHover.point.scenePosition
        onCursorChanged: Tip.move(pill, cursor)
        HoverHandler {
            id: tipHover
            onHoveredChanged: hovered && pill.tip ? Tip.request(pill, pill.tip, point.scenePosition) : Tip.cancel(pill)
        }
        HoverHandler { id: tapHover; enabled: !!pill.act; cursorShape: Qt.PointingHandCursor }
        TapHandler {
            enabled: !!pill.act
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: pill.act()
        }
        Row {
            id: pillRow
            anchors.centerIn: parent
            spacing: 5
            Icon {
                visible: pill.icon !== ""
                anchors.verticalCenter: parent.verticalCenter
                icon: pill.icon
                size: 15
                fill: true
                color: pill.ink
            }
            Text {
                visible: pill.text !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: pill.text
                color: pill.ink
                font.pixelSize: 13
                font.weight: Font.Bold
            }
        }
    }
}
