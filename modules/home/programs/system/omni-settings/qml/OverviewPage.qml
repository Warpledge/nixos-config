// The Maintenance page (id "overview"): updates, pinned versions, freeing space and
// earlier versions
import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: page
    required property var view
    property var ov: null
    property bool versionsOpen: false  // whether the older generations are listed
    readonly property bool scheduleOpen: view.cardOpen("overview:schedule")
    readonly property var scheduleGroups: ov && view.info.pages["overview"]
        ? view.info.pages["overview"].groups : []
    readonly property var versions: ov ? ov.generations : []
    readonly property var current: versions.find(g => g.running) || versions[0] || null
    readonly property var older: versions.filter(g => !!current && g.number !== current.number)
    property string error: ""
    readonly property bool ready: !!ov || error !== ""
    property bool checking: false
    property var updates: null  // checkUpdates' reply
    property string updateError: ""
    property var picked: ({})  // source name -> ticked
    property var notesSource: null  // the source whose release notes are open
    property var notes: null  // changelog's reply
    property string notesError: ""
    property int compareNumber: 0
    readonly property bool admin: !!view.info && view.info.admin
    readonly property int behind: view.gitCounts ? view.gitCounts.behind : 0  // as of the last fetch
    readonly property int pickedCount: updates ? updates.changes.filter(c => picked[c.name]).length : 0
    // The open banner's facts (OmniView's PageSection): running version and sources
    readonly property var facts: !ov ? [] : [
        { icon: "history", text: current ? String(current.number) : "–",
          tip: current ? `Running version ${current.number}, built ${Fmt.when(current.when).toLowerCase()}` : "" },
        { icon: "update", tone: updates && updates.changes.length ? "caution" : "",
          text: checking ? "Checking" : !updates ? Fmt.day(ov.updated)
              : updates.changes.length ? `${updates.changes.length} newer` : "Up to date",
          tip: `Sources locked ${Fmt.day(ov.updated)} (${Fmt.ago(ov.updated)})` }
    ]
    spacing: 8

    function load() {
        Backend.call("overview", {}, reply => {
            if (!page)
                return  // the tab was left before the reply came
            if (reply.ok)
                ov = reply.data
            else
                error = reply.error
        })
    }

    Component.onCompleted: load()

    Connections {
        target: Jobs
        function onEnded(job) {
            // The checked versions are in flake.lock now
            if (job.kind === "update" && job.outcome === "ok" && !job.preview)
                page.updates = null
            if (job.kind === "pull")
                Backend.call("gitSummary", {}, reply => { if (reply.ok) page.view.gitCounts = reply.data })
            page.load()
        }
    }

    //--- The header's pills jump to these sections (OmniView's focusOn)
    Connections {
        target: page.view
        function onFocusRequested(key) {
            const to = { "overview:sources": updatesHead, "overview:space": spaceHead,
                         "overview:versions": versionsHead }[key]
            if (to)
                page.view.scrollToItem(to)
        }
    }

    function canStart() { return view.canStart() }

    function restart() {
        view.ask({ heading: "Restart now?", body: "Save your work in other apps first.",
                   buttons: [{ label: "Restart", value: "restart" }] },
                 () => Quickshell.execDetached(["systemctl", "reboot"]))
    }

    function collect() {
        if (!canStart())
            return
        const c = ov.cleanUp
        const kept = `the newest ${c.keep}` + (c.since ? ` and any made in the last ${c.since}` : "")
        const first = c.doomed.length
            ? `This deletes ${c.doomed.length} of the ${c.total} system generations `
              + `(${c.doomed[0]} to ${c.doomed[c.doomed.length - 1]}), keeping ${kept}. `
            : `No generation is old enough to delete yet; the clean-up keeps ${kept}. `
        let body = first + "Home-manager generations follow the same rule.\n\n"
            + "Garbage collection then deletes every store path no remaining generation uses, "
            + "and the boot menu drops the deleted ones. You can't switch back to them."
        if (c.schedule)
            body += `\n\nThe same clean-up also runs on its own (${c.schedule}).`
        view.ask({
            heading: "Clean up old versions?",
            body: body + (c.doomed.length ? "\n\nWorking out how much space it frees…" : ""),
            buttons: [{ label: "Clean Up", value: "clean", danger: true }]
        }, () => view.startJob("collect", {}))
        if (c.doomed.length)
            Backend.call("freed", {}, reply => {
                if (view.dialog.showing && view.dialog.heading === "Clean up old versions?")
                    view.dialog.body = body + (reply.ok && reply.data
                        ? `\n\nThe old system generations alone free about ${Fmt.size(reply.data)}, `
                          + "more with other unused store paths." : "")
            })
    }

    function optimise() {
        if (!canStart())
            return
        view.ask({
            heading: "Optimize the Nix store?",
            body: "Replaces identical files in the store with hard links, so each copy takes space "
                  + "once. Nothing is deleted and every app keeps working. It can take a few "
                  + "minutes; the space it freed is shown when it finishes.",
            buttons: [{ label: "Optimize", value: "optimise" }]
        }, () => view.startJob("optimise", {}))
    }

    function check() {
        checking = true
        updates = null
        updateError = ""
        Backend.call("checkUpdates", {}, reply => {
            checking = false
            if (!reply.ok) {
                updateError = reply.error
                return
            }
            updates = reply.data
            const p = {}
            for (const c of updates.changes)
                p[c.name] = true
            picked = p
        })
    }

    //--- One source's release notes, read from GitHub when the row asks for them
    function showNotes(src) {
        notesSource = src
        notes = null
        notesError = ""
        view.sheet = notesSheet
        Backend.call("changelog", { repo: src.repo, before: src.before, after: src.after,
                                    old: src.old, new: src.new }, reply => {
            if (!page)
                return
            if (reply.ok)
                page.notes = reply.data
            else
                page.notesError = reply.error
        })
    }

    function update() {
        if (!canStart())
            return
        const names = updates.changes.filter(c => picked[c.name]).map(c => c.name)
        if (!names.length) {
            view.say("Pick at least one source to update")
            return
        }
        const some = names.length < updates.changes.length
        const which = some ? `${names.length} of the ${updates.changes.length} sources`
                           : `${updates.changes.length} sources`
        view.ask({
            heading: "Update this computer?",
            body: `${which} move to their newest versions (nix flake update), then the system `
                  + "rebuilds and switches. If systemd, glibc, niri or xwayland-satellite change, it "
                  + "switches at the next restart instead, since switching those live has frozen the "
                  + "desktop.\n\nPreview only builds and shows what would change, then puts "
                  + "flake.lock back.",
            buttons: [{ label: "Preview", value: "build", quiet: true },
                      { label: "At Next Restart", value: "boot", quiet: true },
                      { label: "Update Now", value: "auto" }]
        }, mode => view.startJob("update", some ? { mode, inputs: names } : { mode, lock: updates.lock }))
    }

    function pull() {
        if (!canStart())
            return
        const n = behind
        view.ask({
            heading: "Get the config's new commits?",
            body: `Pulls ${n} new commit${n === 1 ? "" : "s"} into the config (git pull --rebase, `
                  + "or a merge once you've merged upstream yourself), keeping your own commits, "
                  + "then the system rebuilds and switches. If "
                  + "systemd, glibc, niri or xwayland-satellite change, it switches at the next restart "
                  + "instead.\n\nPreview only builds and shows what would change, then puts the "
                  + "config back.",
            buttons: [{ label: "Preview", value: "build", quiet: true },
                      { label: "At Next Restart", value: "boot", quiet: true },
                      { label: "Pull Now", value: "auto" }]
        }, mode => view.startJob("pull", { mode }))
    }

    function rollback(g) {
        if (!canStart())
            return
        view.ask({
            heading: `Switch to version ${g.number}?`,
            body: `Rolls back to generation ${g.number}, made ${Fmt.when(g.when).toLowerCase()}. Your `
                  + "settings files stay as they are, so the next rebuild goes back to them.",
            buttons: [{ label: "At Next Restart", value: "boot", quiet: true },
                      { label: "Switch Now", value: "auto" }]
        }, mode => view.startJob("activate", { mode, number: g.number, generation: g.path }))
    }

    Text {
        visible: !page.ov
        text: page.error || "Loading…"
        color: page.error ? Theme.error : Theme.dim
        wrapMode: Text.Wrap
        Layout.fillWidth: true
        Layout.margins: 6
    }

    //--- Waiting for a restart
    ListRow {
        visible: !!page.ov && (page.ov.pending > 0 || page.ov.newKernel !== "")
        icon: "restart_alt"
        title: page.ov && page.ov.pending ? "Restart to finish" : "Restart to use the new kernel"
        alert: !page.ov ? "" : page.ov.pending ? `Version ${page.ov.pending} starts the next time you restart.`
                                               : `Linux ${page.ov.newKernel} is installed.`
        button: "Restart"
        onClicked: page.restart()
    }
    ListRow {
        visible: !!page.ov && !!page.ov.lastFailed
        icon: "warning"
        tone: "error"
        title: "Last Failed Run"
        alert: page.ov && page.ov.lastFailed
            ? `${page.ov.lastFailed.title}, ${Fmt.when(page.ov.lastFailed.when).toLowerCase()}: ${page.ov.lastFailed.heading}`
            : ""
        chevron: true
        onClicked: page.view.sheet = failedSheet
    }

    //--- Updates
    RowGroup {
        id: updatesHead
        visible: !!page.ov
        title: "Updates"
        icon: "update"
        info: "Whether newer versions of the config's sources are out"
        ListRow {
            visible: !!page.ov && page.behind > 0
            icon: "download"
            title: "Config"
            alert: `${page.behind} new commit${page.behind === 1 ? "" : "s"} to pull into the config`
            tone: "caution"
            button: page.admin ? "Pull" : ""
            buttonIcon: "download"
            onClicked: if (page.admin) page.pull()
        }
        ListRow {
            visible: !!page.ov
            icon: page.checking ? "progress_activity" : "update"
            title: "Sources"
            info: page.ov ? "The flake inputs this config is built from, such as nixpkgs. Locked "
                            + `${Fmt.day(page.ov.updated)} (${Fmt.ago(page.ov.updated)}).` : ""
            caution: page.admin ? "" : "Only an admin can update this computer"
            value: !page.ov ? ""
                : page.checking ? "Checking…"
                : !page.updates ? Fmt.day(page.ov.updated)
                : !page.updates.changes.length ? "Up to date"
                : `${page.updates.changes.length} newer`
            alert: page.updateError ? `Couldn't check: ${page.updateError}` : ""
            button: page.checking || !page.admin ? "" : page.updates ? "Check Again" : "Check"
            buttonIcon: "refresh"
            buttonKind: page.updates ? "plain" : "main"
            onClicked: if (!page.checking && page.admin) page.check()
        }
        Repeater {
            model: page.updates ? page.updates.changes : []
            Rectangle {
                id: srcRow
                required property var modelData
                Layout.fillWidth: true
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                implicitHeight: 52
                radius: Theme.r(12)
                color: srcHover.hovered ? Qt.alpha(Theme.accentOf(srcRow), 0.08) : "transparent"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 12
                    Icon {
                        icon: page.picked[modelData.name] ? "check_box" : "check_box_outline_blank"
                        fill: !!page.picked[modelData.name]
                        color: page.picked[modelData.name] ? Theme.accentOf(srcRow) : Theme.dim
                    }
                    Text {
                        text: modelData.name
                        color: Theme.text
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        TitleTip { tip: `${Fmt.day(modelData.old)}  →  ${Fmt.day(modelData.new)}` }
                    }
                    IconButton {
                        visible: modelData.repo !== ""
                        icon: "notes"
                        tip: "What changed"
                        onClicked: page.showNotes(modelData)
                    }
                    IconButton {
                        visible: modelData.link !== ""
                        icon: "open_in_new"
                        tip: "All the changes on GitHub"
                        onClicked: Qt.openUrlExternally(modelData.link)
                    }
                }
                HoverHandler { id: srcHover; cursorShape: Qt.PointingHandCursor }
                TapHandler {
                    gesturePolicy: TapHandler.ReleaseWithinBounds
                    onTapped: {
                        const p = Object.assign({}, page.picked)
                        p[modelData.name] = !p[modelData.name]
                        page.picked = p
                    }
                }
            }
        }
        OutlineButton {
            visible: !!page.updates && page.updates.changes.length > 0
            Layout.alignment: Qt.AlignRight
            Layout.margins: 10
            filled: true
            icon: "system_update_alt"
            enabled: page.pickedCount > 0
            text: !page.updates || page.pickedCount === page.updates.changes.length ? "Update Now"
                : `Update ${page.pickedCount} of ${page.updates.changes.length}`
            onClicked: page.update()
        }
    }

    //--- Pinned Versions: what a flake update never moves
    PinnedVersions { visible: !!page.ov; view: page.view; Layout.fillWidth: true }

    //--- Free Up Space, and the machine's maintenance.* schedule, shut until wanted
    RowGroup {
        id: spaceHead
        visible: !!page.ov
        title: "Free Up Space"
        icon: "delete_sweep"
        info: "Ways to get disk space back from the Nix store"
        ActionRow {
            enabled: page.admin
            icon: "delete_sweep"
            title: "Clean up old versions"
            note: "Garbage collection: deletes old system versions and the packages only they use."
            action: "Clean Up"
            destructive: true
            onClicked: page.collect()
        }
        ActionRow {
            enabled: page.admin
            icon: "compress"
            title: "Optimize the Nix store"
            note: "Hard-links identical files in the store. Deletes nothing."
            action: "Optimize"
            buttonIcon: "compress"
            onClicked: page.optimise()
        }
        ListRow {
            visible: page.scheduleGroups.length > 0
            icon: "schedule"
            title: "Schedule"
            info: page.scheduleGroups.length ? page.scheduleGroups[0].description : ""
            expandable: true
            expanded: page.scheduleOpen
            onClicked: page.view.setCardOpen("overview:schedule", !page.scheduleOpen)
        }
        Reveal {
            id: scheduleList
            open: page.scheduleOpen && page.scheduleGroups.length > 0
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            Layout.bottomMargin: open ? 8 : 0
            spacing: 6
            Repeater {
                model: scheduleList.shown ? page.scheduleGroups : []
                SettingGroup {
                    required property var modelData
                    settings: modelData.settings
                    view: page.view
                    locked: !page.view.info.direct
                    pageGlyph: "schedule"
                }
            }
        }
    }

    //--- Shell settings; under niri they're on the Niri tab's Shell page
    QuickLinks {
        visible: !!page.ov && page.view.info.wm !== "niri" && shown.length > 0
        Layout.fillWidth: true
        links: page.view.links
        order: page.view.info.quick
    }

    //--- Earlier versions; the row keeps the running one and opens the rest
    RowGroup {
        id: versionsHead
        visible: page.versions.length > 0
        title: "Versions"
        icon: "history"
        info: "Generations: each rebuild saves one, and the boot menu keeps the last ten"
        ListRow {
            visible: !!page.current
            icon: page.current && page.current.running ? "radio_button_checked" : "history"
            tone: page.current && page.current.running ? "success" : ""
            title: page.current ? `Version ${page.current.number}` : ""
            info: !page.current ? ""
                : "Generations: each rebuild saves one, and the boot menu keeps the last ten. "
                  + "Switching back leaves your settings files as they are."
                  + [page.older.length
                         ? `${page.older.length} earlier `
                           + (page.older.length === 1 ? "generation" : "generations") : "",
                     // The header shows the running one's
                     page.current.version && !page.current.running
                         ? "NixOS " + page.current.version.split(".").slice(0, 2).join(".") : "",
                     page.current.kernel && !page.current.running ? `Linux ${page.current.kernel}` : ""]
                    .filter(t => t).map(t => `\n${t}`).join("")
            value: page.current ? Fmt.when(page.current.when) : ""
            tag: !page.current ? "" : page.current.running ? "Running"
                : page.current.next ? "Next start" : ""
            tagSuccess: true
            expandable: page.older.length > 0
            expanded: page.versionsOpen
            onClicked: if (page.older.length) page.versionsOpen = !page.versionsOpen
        }
        Reveal {
            id: olderList
            open: page.versionsOpen && page.older.length > 0
            spacing: 0
            Repeater {
                model: olderList.shown ? page.older : []
                Item {
                    id: gen
                    required property var modelData
                    readonly property var g: modelData
                    readonly property color tint: Theme.accentOf(gen)
                    Layout.fillWidth: true
                    implicitHeight: genRow.implicitHeight + 22
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        height: 1
                        color: Qt.alpha(gen.tint, 0.2)
                    }
                    RowLayout {
                        id: genRow
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12
                        Badge {
                            implicitWidth: 34
                            implicitHeight: 34
                            icon: gen.g.running ? "radio_button_checked" : "history"
                            tone: gen.g.running ? "success" : ""
                        }
                        Text {
                            Layout.fillWidth: true
                            text: `Version ${gen.g.number}`
                            color: Theme.text
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            TitleTip {
                                tip: [gen.g.version ? "NixOS " + gen.g.version.split(".").slice(0, 2).join(".") : "",
                                      gen.g.kernel ? `Linux ${gen.g.kernel}` : "",
                                      gen.g.booted && !gen.g.running ? "Started with" : ""]
                                    .filter(t => t).join(" · ")
                            }
                        }
                        Text {
                            text: Fmt.when(gen.g.when)
                            color: gen.tint
                            font.pixelSize: 16
                            font.weight: Font.Bold
                        }
                        Chip { tappable: false; visible: gen.g.next && !gen.g.running; accent: true; text: "Next start" }
                        IconButton {
                            visible: !gen.g.running
                            icon: "difference"
                            tip: "Compare with now"
                            onClicked: {
                                page.compareNumber = gen.g.number
                                page.view.sheet = compareSheet
                            }
                        }
                        Pill {
                            visible: !gen.g.running
                            enabled: page.admin
                            quiet: true
                            icon: "swap_horiz"
                            text: "Switch"
                            onClicked: page.rollback(gen.g)
                        }
                    }
                }
            }
        }
    }

    //--------------------------------------------------------------------//
    //-- Sheets
    //--------------------------------------------------------------------//
    Component {
        id: compareSheet
        Sheet {
            id: cmp
            property var diff: null
            property string err: ""
            title: `Version ${page.compareNumber} and Now`
            onBack: page.view.sheet = null
            Component.onCompleted: Backend.call("compare", { number: page.compareNumber }, reply => {
                if (reply.ok) diff = reply.data
                else err = reply.error
            })
            Text {
                text: `What switching from the running version to version ${page.compareNumber} would change.`
                color: Theme.dim
                font.pixelSize: 15
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                Layout.margins: 6
            }
            Text {
                visible: !cmp.diff
                text: cmp.err ? `Couldn't compare: ${cmp.err}` : "Comparing…"
                color: cmp.err ? Theme.error : Theme.dim
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                Layout.margins: 6
            }
            Loader {
                active: !!cmp.diff
                Layout.fillWidth: true
                sourceComponent: DiffView { diff: cmp.diff }
            }
        }
    }

    Component {
        id: notesSheet
        Sheet {
            id: rel
            property int open: -1  // the release whose notes are shown
            readonly property var data: page.notes
            title: page.notesSource ? `${page.notesSource.name} notes` : "Release notes"
            onBack: page.view.sheet = null
            actions: [
                Pill {
                    quiet: true
                    visible: !!page.notesSource && !!page.notesSource.link
                    text: "All the Changes"
                    onClicked: Qt.openUrlExternally(page.notesSource.link)
                }
            ]
            Text {
                Layout.fillWidth: true
                Layout.margins: 6
                text: !page.notesSource ? ""
                    : `What ${page.notesSource.name} says changed between `
                      + `${Fmt.day(page.notesSource.old)} and ${Fmt.day(page.notesSource.new)}.`
                color: Theme.dim
                font.pixelSize: 15
                wrapMode: Text.Wrap
            }
            Text {
                visible: !rel.data && !page.notesError
                Layout.fillWidth: true
                Layout.margins: 6
                text: "Reading GitHub…"
                color: Theme.dim
            }
            Text {
                visible: page.notesError !== ""
                Layout.fillWidth: true
                Layout.margins: 6
                text: page.notesError
                color: Theme.error
                wrapMode: Text.Wrap
            }
            Text {
                visible: !!rel.data && !rel.data.releases.length && !rel.data.commits
                Layout.fillWidth: true
                Layout.margins: 6
                text: "Nothing was published between these two versions."
                color: Theme.dim
                wrapMode: Text.Wrap
            }
            Section {
                visible: !!rel.data && rel.data.releases.length > 0
                text: rel.data && rel.data.releases.length === 1 ? "Release"
                    : `${rel.data ? rel.data.releases.length : 0} releases`
            }
            Repeater {
                model: rel.data && rel.data.releases ? rel.data.releases : []
                Rectangle {
                    id: release
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    implicitHeight: releaseCol.implicitHeight + 20
                    radius: 14
                    color: Theme.itemFill(false)
                    ColumnLayout {
                        id: releaseCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 10
                        anchors.leftMargin: 14
                        spacing: 4
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: release.modelData.tag
                                    color: Theme.text
                                    font.pixelSize: 16
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    text: [release.modelData.name !== release.modelData.tag
                                           ? release.modelData.name : "",
                                           Fmt.day(release.modelData.when)].filter(t => t).join(" · ")
                                    color: Theme.dim
                                    font.pixelSize: 13
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                            IconButton {
                                visible: release.modelData.url !== ""
                                icon: "open_in_new"
                                onClicked: Qt.openUrlExternally(release.modelData.url)
                            }
                            Chevron {
                                open: rel.open === release.index
                            }
                        }
                        Reveal {
                            open: rel.open === release.index
                            gap: releaseCol.spacing
                            Text {
                                Layout.fillWidth: true
                                text: release.modelData.body || "The release has no notes."
                                color: Theme.dim
                                font.pixelSize: 13
                                wrapMode: Text.Wrap
                            }
                        }
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler {
                        gesturePolicy: TapHandler.ReleaseWithinBounds
                        onTapped: rel.open = rel.open === release.index ? -1 : release.index
                    }
                }
            }
            Section {
                visible: !!rel.data && !!rel.data.commits
                text: rel.data && rel.data.commits
                    ? `${rel.data.commits.total} commit${rel.data.commits.total === 1 ? "" : "s"}`
                    : ""
            }
            Repeater {
                model: rel.data && rel.data.commits ? rel.data.commits.items : []
                Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: commit.implicitHeight + 18
                    radius: 14
                    color: Theme.itemFill(false)
                    RowLayout {
                        id: commit
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.margins: 10
                        anchors.leftMargin: 14
                        spacing: 10
                        Text {
                            text: modelData.sha
                            color: Theme.primary
                            font.family: "monospace"
                            font.pixelSize: 13
                        }
                        Text {
                            text: modelData.subject
                            color: Theme.text
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        IconButton {
                            visible: modelData.url !== ""
                            icon: "open_in_new"
                            onClicked: Qt.openUrlExternally(modelData.url)
                        }
                    }
                }
            }
        }
    }

    Component {
        id: failedSheet
        Sheet {
            id: failed
            property var run: null
            title: "Last Failed Run"
            onBack: page.view.sheet = null
            Component.onCompleted: Backend.call("failedLog", {}, reply => run = reply.ok ? reply.data : null)
            actions: [
                Pill {
                    quiet: true
                    text: "Copy the Errors"
                    visible: !!failed.run && !!failed.run.errors
                    onClicked: {
                        Quickshell.clipboardText = failed.run.errors
                        page.view.say("Errors copied")
                    }
                },
                Pill {
                    quiet: true
                    text: "Copy the Log"
                    enabled: !!failed.run
                    onClicked: {
                        Quickshell.clipboardText = failed.run.log
                        page.view.say("Log copied")
                    }
                },
                Pill {
                    danger: true
                    text: "Forget It"
                    onClicked: Backend.call("forgetFailed", {}, () => {
                        page.view.sheet = null
                        page.load()
                    })
                }
            ]
            Text {
                text: failed.run ? failed.run.heading : "Loading…"
                color: Theme.text
                font.pixelSize: 16
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                Layout.leftMargin: 6
            }
            Text {
                visible: !!failed.run
                text: failed.run ? `${failed.run.title}, ${Fmt.when(failed.run.when).toLowerCase()}. ${failed.run.reason}` : ""
                color: Theme.dim
                font.pixelSize: 15
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                Layout.leftMargin: 6
            }
            Section { text: "Log" }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: logText.implicitHeight + 20
                radius: 14
                color: Theme.itemFill(false)
                TextEdit {
                    id: logText
                    x: 12
                    y: 10
                    width: parent.width - 24
                    readOnly: true
                    selectByMouse: true
                    text: failed.run ? failed.run.log : ""
                    color: Theme.dim
                    selectionColor: Theme.primary
                    font.family: "monospace"
                    font.pixelSize: 12
                    wrapMode: TextEdit.WrapAnywhere
                }
            }
        }
    }
}
