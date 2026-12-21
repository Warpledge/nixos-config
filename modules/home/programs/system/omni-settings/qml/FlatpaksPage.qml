// The Flatpaks page: Flatpak's own switch, the apps and runtimes installed,
// updates and clean-up, and Flathub search. An app's switch uninstalls or
// reinstalls it right away, and Install puts a Flathub app in the user's installation.
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: page
    required property var view
    property var fp: null  // api.py's `flatpaks`
    property string error: ""
    readonly property bool ready: !!fp || error !== ""
    property string busy: ""  // the running job: an app's key, "update", "unused" or "repair"
    property string progress: ""  // its latest line from flatpak
    property bool checking: false
    property var found: null  // flatpakUpdates' names
    property string checkError: ""
    property bool runtimesOpen: false
    readonly property var setting: view.info.pages["flatpaks"]
    spacing: 6

    function load() {
        Backend.call("flatpaks", {}, reply => {
            if (!page)
                return  // the tab was left before the reply came
            if (reply.ok)
                fp = reply.data
            else
                error = reply.error
        })
    }

    Component.onCompleted: load()

    function run(action, key, extra) {
        if (busy) {
            view.say("Wait for the running Flatpak job to finish")
            return
        }
        busy = key || action
        progress = ""
        Backend.stream("flatpakRun", Object.assign({ action, key }, extra || {}), line => progress = line, reply => {
            busy = ""
            if (reply.ok) {
                view.say(reply.data)
                if (action === "update")
                    found = []
                if (action === "flathub")
                    page.search()
            } else {
                const [heading, ...rest] = reply.error.split("\n\n")
                view.ask({ heading, body: rest.join("\n\n"), cancel: false,
                           buttons: [{ label: "OK", value: true }] }, () => {})
            }
            load()
        })
    }

    function check() {
        checking = true
        found = null
        checkError = ""
        Backend.call("flatpakUpdates", {}, reply => {
            checking = false
            if (reply.ok)
                found = reply.data
            else
                checkError = reply.error
        })
    }

    function toggle(app, on) {
        if (on) {
            run("install", app.key)
            return
        }
        view.ask({
            heading: `Uninstall ${app.name}?`,
            body: app.bundle
                ? `It came from a downloaded file, so to get it back you install that file again. `
                  + `Its settings and files in ~/.var/app/${app.id} stay.`
                : `Its settings and files in ~/.var/app/${app.id} stay, so switching it on brings it back as it was.`,
            buttons: [{ label: "Uninstall", value: true, danger: true }]
        }, () => run("uninstall", app.key))
    }

    //--- Flathub search: flatpak's local appstream data, so no request per key
    property var results: null  // flatpakSearch's {results, count}
    property string searchError: ""
    function search() {
        const text = hubField.text.trim()
        if (text.length < 2) {
            results = null
            return
        }
        Backend.call("flatpakSearch", { text }, reply => {
            if (!page || hubField.text.trim() !== text)
                return  // left, or typed on since
            results = reply.ok ? reply.data : null
            searchError = reply.ok ? "" : reply.error
        })
    }
    Timer { id: searchDelay; interval: 300; onTriggered: page.search() }

    function install(r) {
        view.ask({ heading: `Install ${r.name}?`,
                   body: `From Flathub, for you alone (${r.id}).`,
                   buttons: [{ label: "Install", value: true }] },
                 () => run("flathub", "flathub:" + r.id, { id: r.id, name: r.name }))
    }

    function where(ref) { return ref.installation === "system" ? "Everyone" : "Just you" }

    //--- Flatpak's own switch, a machine setting like any other
    Repeater {
        model: page.setting ? page.setting.groups : []
        SettingGroup {
            required property var modelData
            settings: modelData.settings
            view: page.view
            locked: !page.view.info.direct
            pageGlyph: "widgets"
        }
    }
    Text {
        visible: !page.view.info.direct
        text: "Only an admin can turn Flatpak on or off. It's on or off for everyone who uses this computer."
        color: Theme.caution
        font.pixelSize: 13
        wrapMode: Text.Wrap
        Layout.fillWidth: true
        Layout.leftMargin: 6
    }

    Text {
        visible: !page.fp
        text: page.error || "Loading…"
        color: page.error ? Theme.error : Theme.dim
        wrapMode: Text.Wrap
        Layout.fillWidth: true
        Layout.margins: 6
    }
    ListRow {
        visible: !!page.fp && !page.fp.installed
        icon: "info"
        title: "Flatpak isn't installed"
        info: "Turn Flatpak on and apply, and its apps show up here. "
              + "It starts working after the rebuild that turns it on."
    }

    ColumnLayout {
        visible: !!page.fp && page.fp.installed
        Layout.fillWidth: true
        spacing: 6

        //--- Flatseal
        RowGroup {
            title: "Permissions"
            icon: "shield"
            ListRow {
                icon: "shield"
                app: ["com.github.tchx84.Flatseal.desktop", "com.github.tchx84.Flatseal"]
                title: "Flatseal"
                info: "Change what each Flatpak app may reach: files, devices and the network"
                alert: page.fp && page.fp.flatseal ? ""
                    : "Not installed yet. It installs in the background after the rebuild that turned Flatpak on."
                button: page.fp && page.fp.flatseal ? "Open" : ""
                onClicked: if (page.fp.flatseal) Backend.call("flatseal", {})
            }
        }

        //--- Updates
        RowGroup {
            title: "Updates"
            icon: "update"
            ListRow {
                icon: page.checking || page.busy ? "progress_activity" : "update"
                title: "Apps and Runtimes"
                tone: page.busy === "update" || page.checking ? "" : page.checkError ? "error"
                    : page.found === null ? "" : page.found.length ? "caution" : "success"
                info: page.found && page.found.length
                    ? `Newer versions of: ${page.found.slice(0, 6).join(", ")}${page.found.length > 6 ? "…" : ""}`
                    : "Looks for newer versions of every Flatpak app and the runtimes they use"
                subtitle: !page.busy ? ""
                    : page.progress || { update: "Updating…", unused: "Removing…", repair: "Repairing…" }[page.busy]
                value: page.busy === "update" ? "Updating…"
                    : page.checking ? "Checking…"
                    : page.checkError || page.found === null ? ""
                    : !page.found.length ? "Up to date"
                    : `${page.found.length} to update`
                alert: page.checkError && !page.checking ? `Couldn't check: ${page.checkError}` : ""
            }
        }
        //--- Every Flatpak action together: tidy-ups outlined, the update filled
        Flow {
            Layout.fillWidth: true
            layoutDirection: Qt.RightToLeft
            spacing: 8
            OutlineButton {
                filled: true
                enabled: !page.checking && !page.busy
                text: page.found && page.found.length ? "Update All" : page.found ? "Check Again" : "Check for Updates"
                onClicked: page.found && page.found.length ? page.run("update") : page.check()
            }
            OutlineButton {
                enabled: !page.busy
                text: "Remove Unused"
                tip: "Uninstalls runtimes and extensions no installed app needs"
                onClicked: page.run("unused")
            }
            OutlineButton {
                enabled: !page.busy
                text: "Repair"
                tip: "Checks every installed file and downloads again any that are missing or damaged"
                onClicked: page.run("repair")
            }
        }

        //--- Apps
        RowGroup {
            title: "Installed Apps"
            icon: "widgets"
            info: "Switching an app off uninstalls it and keeps its settings and files, so switching it on "
                  + "brings it back as it was."
            Repeater {
                model: page.fp && page.fp.installed ? page.fp.apps.concat(page.fp.off.map(a => Object.assign({ off: true }, a))) : []
                AppRow { required property var modelData; app: modelData }
            }
            ListRow {
                visible: !!page.fp && page.fp.installed && !page.fp.apps.length && !page.fp.off.length
                icon: "widgets"
                title: "No Flatpak apps yet"
                info: "Search Flathub below, or browse flathub.org."
                trailing: "open_in_new"
                onClicked: Qt.openUrlExternally("https://flathub.org")
            }
        }

        //--- Flathub
        RowGroup {
            title: "Get Apps from Flathub"
            icon: "search"
            info: "Installs for you alone, straight away. Prefer the app's switch under Default Packages "
                  + "when the config has one."
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 52
                radius: 14
                color: Theme.itemFill(false)
                Field {
                    id: hubField
                    anchors.fill: parent
                    anchors.margins: 8
                    icon: "search"
                    placeholder: "Search Flathub"
                    onTextChanged: searchDelay.restart()
                }
            }
            Text {
                visible: page.searchError !== ""
                text: page.searchError
                color: Theme.error
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                Layout.leftMargin: 6
            }
            Repeater {
                model: page.results ? page.results.results : []
                ListRow {
                    required property var modelData
                    readonly property bool working: page.busy === "flathub:" + modelData.id
                    icon: working ? "progress_activity" : "widgets"
                    app: [modelData.id + ".desktop", modelData.id]
                    title: modelData.name
                    subtitle: working ? page.progress || "Installing…" : modelData.id
                    info: modelData.description + (modelData.version ? ` (${modelData.version})` : "")
                    value: modelData.installed ? "Installed" : ""
                    tone: modelData.installed ? "success" : ""
                    button: modelData.installed || page.busy ? "" : "Install"
                    onClicked: page.install(modelData)
                }
            }
            Text {
                visible: !!page.results && (page.results.count === 0 || page.results.count > page.results.results.length)
                text: !page.results ? "" : page.results.count === 0 ? "Nothing on Flathub matches."
                    : `${page.results.count - page.results.results.length} more: type more of the name.`
                color: Theme.dim
                font.pixelSize: 13
                Layout.leftMargin: 6
            }
        }

        //--- Runtimes
        Rectangle {
            visible: !!page.fp && page.fp.installed && page.fp.runtimes.length > 0
            Layout.fillWidth: true
            implicitHeight: rtCol.implicitHeight + 22
            radius: 14
            color: Theme.itemFill(false)
            ColumnLayout {
                id: rtCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 11
                anchors.leftMargin: 10
                anchors.rightMargin: 12
                spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    Badge { icon: "extension" }
                    RowLayout {
                        spacing: 6
                        Layout.fillWidth: true
                        Text {
                            text: page.fp && page.fp.installed ? `Runtimes (${page.fp.runtimes.length})` : ""
                            color: Theme.text
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
                            TitleTip { tip: "Shared parts the apps run on" }
                        }
                        Item { Layout.fillWidth: true }
                    }
                    Text {
                        text: page.fp && page.fp.installed ? Fmt.size(page.fp.runtimeBytes) : ""
                        color: Theme.accentOf(rtCol)
                        font.pixelSize: 22
                        font.weight: Font.Bold
                    }
                    Chevron {
                        open: page.runtimesOpen
                    }
                    TapHandler {
                        gesturePolicy: TapHandler.ReleaseWithinBounds
                        onTapped: page.runtimesOpen = !page.runtimesOpen
                    }
                }
                Reveal {
                    id: runtimes
                    open: page.runtimesOpen
                    gap: rtCol.spacing
                    spacing: rtCol.spacing
                    Repeater {
                        model: runtimes.shown && page.fp && page.fp.installed ? page.fp.runtimes : []
                        ColumnLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.leftMargin: 50
                            spacing: 0
                            Text {
                                text: modelData.id
                                color: Theme.text
                                font.pixelSize: 15
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: [modelData.branch, page.where(modelData), modelData.size].filter(t => t).join(" · ")
                                color: Theme.dim
                                font.pixelSize: 13
                            }
                        }
                    }
                }
            }
        }
    }

    //--- One app: installed, or switched off here
    component AppRow: Rectangle {
        id: appRow
        property var app
        readonly property bool working: page.busy === app.key
        readonly property bool flatsealItself: app.id === "com.github.tchx84.Flatseal" && app.installation === "system"
        Layout.fillWidth: true
        implicitHeight: appLayout.implicitHeight + 22
        radius: 14
        color: Theme.itemFill(false)
        RowLayout {
            id: appLayout
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 10
            anchors.rightMargin: 12
            spacing: 10
            Badge {
                icon: appRow.working ? "progress_activity" : "widgets"
                app: appRow.working ? [] : [appRow.app.id + ".desktop", appRow.app.id]
            }
            ColumnLayout {
                spacing: 1
                Layout.fillWidth: true
                Text {
                    text: appRow.app.name
                    color: Theme.text
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: appRow.working ? (page.progress || "Working…")
                        : appRow.app.off ? `${page.where(appRow.app)}\nSwitched off. Switch it on to install it again.`
                        : [appRow.app.version, page.where(appRow.app), appRow.app.size].filter(t => t).join(" · ")
                          + (appRow.app.bundle ? " · from a downloaded file" : "")
                    color: Theme.dim
                    font.pixelSize: 13
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    visible: !!appRow.app.missing
                    text: `Can't start: it needs the ${appRow.app.runtime} runtime, which isn't installed`
                    color: Theme.caution
                    font.pixelSize: 13
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
            }
            Pill {
                visible: !!appRow.app.missing && !page.busy
                text: "Install Runtime"
                onClicked: page.run("runtime", appRow.app.key)
            }
            IconButton {
                visible: !appRow.app.off && !!page.fp && page.fp.flatseal && !appRow.flatsealItself
                icon: "shield"
                onClicked: Backend.call("flatseal", { app: appRow.app.id })
            }
            Chip { tappable: false; visible: appRow.flatsealItself; accent: true; text: "Comes with Flatpak" }
            IconButton {
                visible: !!appRow.app.off
                icon: "close"
                onClicked: Backend.call("flatpakForget", { key: appRow.app.key }, () => page.load())
            }
            Toggle {
                visible: !appRow.flatsealItself
                enabled: !page.busy
                checked: !appRow.app.off
                onToggled: on => page.toggle(appRow.app, on)
            }
        }
    }
}
