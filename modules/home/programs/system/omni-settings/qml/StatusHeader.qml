// Above everything, one strip: this computer, who's logged in and a row of facts as
// pills, then CPU and memory over the last 5 minutes (api.py's `status` and `usage`)
import QtQuick
import QtQuick.Layouts
import Quickshell

Rectangle {
    id: header
    required property var view
    property var status: null
    property var usage: null
    property var lastTicks: null
    property var cpuHistory: []  // 0 to 1, one sample every 2 s, oldest first
    property var memHistory: []
    readonly property int samples: 150  // 5 minutes
    readonly property real cpu: cpuHistory.length ? cpuHistory[cpuHistory.length - 1] : -1
    readonly property real mem: memHistory.length ? memHistory[memHistory.length - 1] : -1
    property bool barOnly: false  // just the graphs, as over the run page
    implicitHeight: 40
    radius: Theme.r(16)
    color: Theme.inset
    border.width: Theme.cardEdged ? 1 : 0
    border.color: Theme.cardEdge("transparent")

    function refresh() {
        Backend.call("status", {}, reply => { if (reply.ok) header.status = reply.data })
    }
    function push(list, v) { return list.concat([v]).slice(-samples) }
    Component.onCompleted: refresh()
    Connections {
        target: Jobs
        function onEnded(job) { header.refresh() }
    }
    Timer {
        interval: 2000
        repeat: true
        running: header.view.shown
        triggeredOnStart: true
        onTriggered: Backend.call("usage", {}, reply => {
            if (!reply.ok)
                return
            const u = reply.data
            const last = header.lastTicks
            if (last && u.cpuTotal > last.total)
                header.cpuHistory = header.push(header.cpuHistory,
                                                1 - (u.cpuIdle - last.idle) / (u.cpuTotal - last.total))
            header.lastTicks = { total: u.cpuTotal, idle: u.cpuIdle }
            header.memHistory = header.push(header.memHistory, u.memUsed / u.memTotal)
            header.usage = u
        })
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
        if (usage)
            out.push({ icon: "hard_drive", text: `${Fmt.size(usage.diskFree)} free`, tone: "primary",
                       act: () => view.focusOn("main", "overview", "overview:space") })
        // Git as its icon, then the collapsed Git page's badges for what's waiting
        const toGit = () => view.go("main", "git")
        if (git && git.branch)
            return out.concat([{ icon: "fork_right", text: "", tip: `On ${git.branch}`, act: toGit }],
                              view.pageAlerts("git").map(a => ({ icon: a.icon, text: `${a.n}`,
                                                                 tip: a.tip, tone: "caution", act: toGit })))
        return out
    }
    //--- How many pills fit before the graphs, leaving room for the "+N" one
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
            visible: !header.barOnly && !!header.status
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
                font.pixelSize: 15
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
            visible: !header.barOnly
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
                        fill: modelData.tone ? Qt.alpha(Theme.toneColor(modelData.tone), 0.16) : Theme.cardHover
                        ink: modelData.tone ? Theme.toneColor(modelData.tone) : Theme.dim
                    }
                }
                // The pills that didn't fit, named in its tip
                Tag {
                    readonly property var rest: header.facts.slice(header.fit)
                    visible: rest.length > 0
                    text: `+${rest.length}`
                    tip: rest.map(f => f.text || f.tip).join(" · ")
                }
            }
        }

        //--- CPU and memory, each a value and its last 5 minutes; both open Resources
        Graph {
            label: "CPU"
            values: header.cpuHistory
            value: header.cpu
            act: header.openMonitor
        }
        Graph {
            label: "RAM"
            act: header.openMonitor
            values: header.memHistory
            value: header.mem
            tip: header.usage ? `${Fmt.size(header.usage.memUsed)} of ${Fmt.size(header.usage.memTotal)}` : ""
        }
    }
    readonly property var openMonitor: status && status.monitor
        ? () => Quickshell.execDetached(["resources"]) : null

    component Tag: Rectangle {
        id: pill
        property string icon: ""
        property string text: ""
        property string tip: ""
        property color fill: Theme.cardHover
        property color ink: Theme.dim
        property var act: null  // run on a click, when set
        implicitWidth: pillRow.implicitWidth + 20
        implicitHeight: 26
        radius: height / 2
        color: act && tapHover.hovered ? Qt.alpha(ink, 0.28) : fill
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

    component Graph: Item {
        id: graph
        property string label
        property var values: []
        property real value: -1
        property string tip: ""
        property var act: null  // run on a click, when set
        readonly property color tint: value < 0 ? Theme.dim : Theme.loadColor(value)
        // Shares the strip with the pills; over the run page the two split it
        Layout.preferredWidth: header.barOnly ? -1 : 104
        Layout.fillWidth: header.barOnly
        Layout.fillHeight: true
        RowLayout {
            anchors.fill: parent
            spacing: 6
            Text {
                text: graph.label
                color: Theme.dim
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }
            // In an Item: a RowLayout sizes a bare LineGraph by its own path and loops
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 18
                LineGraph {
                    anchors.fill: parent
                    values: graph.values
                    count: header.samples
                    color: graph.tint
                }
            }
            Text {
                text: graph.value < 0 ? "–" : `${Math.round(graph.value * 100)}%`
                color: graph.tint
                font.pixelSize: 13
                font.weight: Font.Bold
                font.features: { "tnum": 1 }
                horizontalAlignment: Text.AlignRight
                Layout.preferredWidth: 30
            }
        }
        readonly property point cursor: hover.point.scenePosition
        onCursorChanged: Tip.move(graph, cursor)
        HoverHandler {
            id: hover
            onHoveredChanged: hovered && graph.tip ? Tip.request(graph, graph.tip, point.scenePosition) : Tip.cancel(graph)
        }
        HoverHandler { enabled: !!graph.act; cursorShape: Qt.PointingHandCursor }
        TapHandler {
            enabled: !!graph.act
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: graph.act()
        }
    }
}
