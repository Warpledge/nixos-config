// The Muse Glimmer 1.5 EXL3/TabbyAPI server on eclipse: state, VRAM, start/stop and logs.
// The glimmer wrapper owns the container; this page calls it (api.py's glimmer*).
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: page
    required property var view
    property var st: null
    property string error: ""
    property string busy: ""  // the action running, "" when idle
    property string logs: ""
    property bool showLogs: false
    spacing: 6

    function fmt(bytes) {
        return bytes > 0 ? (bytes / 1073741824).toFixed(1) + " GiB" : "0 GiB";
    }

    function load() {
        Backend.call("glimmerStatus", {}, reply => {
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
        Backend.call("glimmerAct", { action: action }, reply => {
            if (!page)
                return
            busy = ""
            if (!reply.ok) {
                view.say(reply.error)
                return
            }
            if (action === "stop")
                showLogs = false
            view.say(action === "stop" ? "Muse Glimmer stopped" : "Muse Glimmer is ready")
            load()
        })
    }

    function fetchLogs() {
        Backend.call("glimmerLogs", {}, reply => {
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
        info: "Muse Glimmer 1.5 30B through the exl3-rdna4 container. The glimmer command is the source of truth."
        value: page.busy !== "" ? (page.busy === "stop" ? "Stopping" : "Starting")
             : page.st ? (page.st.ready ? "Running" : page.st.running ? (page.st.other !== "" ? "Other model" : "Loading") : "Stopped") : "…"
        tone: page.st && page.st.ready ? "success" : ""
        subtitle: page.st ? (page.st.other !== "" ? "Qwen4 is serving; Start replaces it" : page.st.status) : ""
        alert: page.error
    }
    ListRow {
        icon: "memory"
        title: "Model"
        info: "The EXL3 quant and DFlash2 drafting the wrapper serves."
        value: "Muse Glimmer 1.5 30B (EXL3)"
        subtitle: page.st ? page.st.quant + " · " + (page.st.draft === "none" ? "no drafting" : "DFlash2") : "3.0 bpw · DFlash2"
    }
    ListRow {
        icon: "notes"
        title: "Context"
        info: "The server's context window, slots, drafting and vision."
        value: page.st ? page.st.context : "…"
        subtitle: page.st ? page.st.batch + (page.st.batch === "1" ? " slot" : " slots") + " · " + (page.st.vision ? "vision on" : "vision off") : ""
    }
    ListRow {
        icon: "developer_board"
        title: "VRAM"
        info: "The card's total use, including the desktop. At 128k with the desktop it nearly fills the 16 GiB card."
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
        title: "Start at 128K"
        note: "3.0 bpw, 128k context, one slot, DFlash2 drafting, vision on. Uses almost the whole 16 GiB card."
        action: page.busy !== "" ? "Busy" : "Start"
        enabled: page.busy === ""
        onClicked: page.act("start128")
    }
    ActionRow {
        title: "Start at 64K without drafting"
        note: "Frees about 2 GiB of VRAM for browsers and games; replies are slower."
        action: page.busy !== "" ? "Busy" : "Start"
        enabled: page.busy === ""
        onClicked: page.act("start64nodraft")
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
        color: Theme.inset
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
