// The Qwen4 EXL3/TabbyAPI server on eclipse: state, VRAM, start/stop and logs.
// The qwen4 wrapper owns the container; this page calls it (api.py's qwen4*).
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: page
    required property var view
    property var st: null
    property string error: ""
    readonly property bool ready: !!st || error !== ""
    property string busy: ""  // the action running, "" when idle
    property string logs: ""
    property bool showLogs: false
    spacing: 6

    function fmt(bytes) {
        return bytes > 0 ? (bytes / 1073741824).toFixed(1) + " GiB" : "0 GiB";
    }

    function load() {
        Backend.call("qwen4Status", {}, reply => {
            if (!page)
                return
            if (reply.ok) {
                st = reply.data
                error = ""
            } else {
                error = reply.error
            }
        })
    }

    function act(action) {
        busy = action
        Backend.call("qwen4Act", { action: action }, reply => {
            if (!page)
                return
            busy = ""
            if (!reply.ok) {
                view.say(reply.error)
                return
            }
            if (action === "stop")
                showLogs = false
            view.say(action === "stop" ? "Qwen4 stopped" : "Qwen4 is ready")
            load()
        })
    }

    function fetchLogs() {
        Backend.call("qwen4Logs", {}, reply => {
            if (!page)
                return
            if (reply.ok) {
                logs = reply.data
                showLogs = true
            } else {
                view.say(reply.error)
            }
        })
    }

    Component.onCompleted: load()
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: page.load()
    }

    ListRow {
        icon: "dns"
        title: "Server"
        info: "Qwen4 35B A3B through the exl3-rdna4 container. The qwen4 command is the source of truth."
        value: page.busy !== "" ? (page.busy === "stop" ? "Stopping" : "Starting")
             : page.st ? (page.st.ready ? "Running" : page.st.running ? (page.st.other !== "" ? "Other model" : "Loading") : "Stopped") : "…"
        tone: page.st && page.st.ready ? "success" : ""
        subtitle: page.st ? (page.st.other !== "" ? "Muse Glimmer is serving; Start replaces it" : page.st.status) : ""
        alert: page.error
    }
    ListRow {
        icon: "memory"
        title: "Model"
        info: "The EXL3 quant and DFlash2 drafting the wrapper serves."
        value: "Qwen4 35B A3B (EXL3)"
        subtitle: "3.65 bpw · DFlash2"
    }
    ListRow {
        icon: "notes"
        title: "Context"
        info: "The server's context window. The 1M preset needs the desktop logged out."
        value: page.st ? page.st.context : "…"
        subtitle: page.st ? "SPLIT " + page.st.split + " · " + page.st.batch + " slots" : ""
    }
    ListRow {
        icon: "developer_board"
        title: "VRAM"
        info: "The card's total use, including the desktop. The server alone holds about 12 GiB at 256k."
        value: page.st ? page.fmt(page.st.vram_used) + " / " + page.fmt(page.st.vram_total) : "…"
        subtitle: "card total, desktop included"
        bar: page.st && page.st.vram_total > 0 ? page.st.vram_used / page.st.vram_total : -1
    }
    ListRow {
        icon: "link"
        title: "API"
        info: "TabbyAPI's OpenAI-compatible endpoint and its own chat page."
        value: "127.0.0.1:8096"
        button: "Open UI"
        onClicked: Qt.openUrlExternally("http://127.0.0.1:8096/ui/")
    }

    ActionRow {
        title: "Start at 256K"
        note: "The daily profile: 256k context, four slots, vision on, SPLIT 160."
        action: page.busy !== "" ? "Busy" : "Start"
        enabled: page.busy === ""
        onClicked: page.act("start")
    }
    ActionRow {
        title: "Start at 1M"
        note: "Native 1M context, one slot, no vision. Needs the desktop logged out."
        action: page.busy !== "" ? "Busy" : "Start"
        enabled: page.busy === ""
        onClicked: page.act("start1m")
    }
    ActionRow {
        title: "Stop"
        note: "Frees the card for games."
        action: page.busy !== "" ? "Busy" : "Stop"
        destructive: true
        enabled: page.busy === "" && page.st && page.st.running
        onClicked: page.act("stop")
    }
    ActionRow {
        title: "Logs"
        note: "The container's last 120 lines."
        action: page.showLogs ? "Hide" : "Show"
        enabled: page.st && page.st.running
        onClicked: page.showLogs ? (page.showLogs = false) : page.fetchLogs()
    }
    Rectangle {
        visible: page.showLogs
        Layout.fillWidth: true
        implicitHeight: 260
        radius: Theme.r(14)
        color: Theme.itemFill(false)
        border.width: 1
        border.color: Theme.rule
        Flickable {
            anchors.fill: parent
            anchors.margins: 12
            contentHeight: logText.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Text {
                id: logText
                width: parent.width
                text: page.logs
                color: Theme.text
                font.family: "monospace"
                font.pixelSize: 11
                wrapMode: Text.WrapAnywhere
            }
        }
    }
}
