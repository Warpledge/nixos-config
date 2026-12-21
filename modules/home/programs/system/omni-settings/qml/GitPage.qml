// The Git page: where the config repo stands (api.py's `git`), and its backup
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: page
    required property var view
    property var repo: null
    property string error: ""
    readonly property bool ready: !!repo || error !== ""
    property bool loading: false
    property bool saving: false
    property bool pushOpen: false
    property bool recentOpen: false
    readonly property string web: repo && repo.repo ? `https://github.com/${repo.repo}` : ""
    readonly property bool admin: !!view.info && view.info.admin
    spacing: 8

    //--- An empty url turns backups off (api.py's `setBackup`)
    function setBackup(url) {
        saving = true
        Backend.call("setBackup", { url }, reply => {
            if (!page)
                return
            saving = false
            view.say(reply.ok ? (reply.data || "Saved") : reply.error)
            if (reply.ok)
                refresh(true)
        })
    }

    //--- force: Refresh's shorter wait between fetches; cached: the last fetch's results
    //--- without fetching, so the page shows before a fetch that's due
    function refresh(force, cached) {
        if (!cached)
            loading = true
        Backend.call("git", { force, cached: !!cached }, reply => {
            if (!page)
                return  // the tab was left before the reply came
            if (!cached)
                loading = false
            else if (repo)
                return
            if (!reply.ok) {
                error = reply.error
                return
            }
            error = ""
            repo = reply.data
            const counts = { changed: repo.changed.length + repo.moreChanged, ahead: repo.outgoing.length,
                             behind: repo.incoming.length }
            if (repo.prs !== null)
                counts.prs = repo.prs.length
            view.gitCounts = counts
        })
    }

    Component.onCompleted: {
        refresh(false, true)
        refresh(false)
    }
    // The local counts every minute; gitstate decides when to fetch again
    Timer { interval: 60000; repeat: true; running: page.view.shown; onTriggered: page.refresh(false) }

    //--- The repo and Refresh; what waits in it shows on the page's banner (pageFacts)
    ListRow {
        icon: "folder"
        title: page.view.info.flake
        info: "Where the config repo stands"
              + (page.repo && page.repo.repo ? `, on github.com/${page.repo.repo}` : "") + "."
        alert: page.error
        button: page.loading ? "Reading…" : "Refresh"
        buttonIcon: "refresh"
        buttonKind: "plain"
        rowTaps: false
        onClicked: if (!page.loading) page.refresh(true)
    }
    Text {
        visible: !page.repo && !page.error
        text: "Loading…"
        color: Theme.dim
        Layout.margins: 6
    }

    //--- Status
    RowGroup {
        visible: !!page.repo
        title: "Status"
        icon: "info"
        ListRow {
            icon: "commit"
            title: "Branch"
            info: "The branch this config is on, and the remote branch it pulls from"
            caution: page.repo && !page.repo.upstream ? "Not tracking a remote, so there's nothing to pull" : ""
            value: !page.repo ? "" : page.repo.upstream ? `${page.repo.branch} → ${page.repo.upstream}`
                                                        : page.repo.branch
        }
        ListRow {
            icon: "history"
            title: "Commits"
            info: "How many commits the repo has in all"
            value: page.repo && page.repo.total ? `${page.repo.total}` : ""
        }
        ListRow {
            icon: "sync"
            tone: page.repo && page.repo.fetchErr ? "error" : ""
            title: "Last Fetched"
            info: "When the remote was last checked for new commits, at most every 5 minutes"
            value: !page.repo ? "" : page.repo.fetched ? Fmt.when(page.repo.fetched) : "Never"
            alert: page.repo && page.repo.fetchErr ? `Couldn't fetch now: ${page.repo.fetchErr}` : ""
        }
    }

    //--- Backup
    RowGroup {
        visible: !!page.repo
        title: "Backup"
        icon: "cloud_upload"
        info: "Pushing this computer's and your own settings folders to a repo of your own"
        ListRow {
            icon: page.repo && page.repo.backup ? "cloud_done" : "cloud_off"
            tone: page.repo && page.repo.backup ? "success" : ""
            title: page.repo && page.repo.backup ? "Backing up to" : "Not backed up"
            subtitle: page.repo && page.repo.backup ? page.repo.backup : ""
            info: !page.repo ? ""
                : page.repo.backup ? "Each successful rebuild commits and pushes this computer's and "
                                     + "your own settings folders there."
                : "Paste an empty repo you own (e.g. a private GitHub repo) to keep your own settings "
                  + "folders there. Updates still come from the repo above."
            titleLines: 1
            button: page.repo && page.repo.backup && page.admin && !page.saving ? "Stop" : ""
            buttonIcon: "cloud_off"
            buttonKind: "danger"
            rowTaps: false
            onClicked: if (page.admin && !page.saving && page.repo && page.repo.backup)
                page.view.ask({ heading: "Stop backing up?",
                                body: "Rebuilds stop committing and pushing your settings folders. What's "
                                      + "already in the backup repo stays there.",
                                buttons: [{ label: "Stop Backups", value: "stop", danger: true }] },
                              () => page.setBackup(""))
        }
        RowLayout {
            visible: !!page.repo && page.admin
            Layout.fillWidth: true
            Layout.margins: 10
            Layout.topMargin: 2
            spacing: 8
            Field {
                id: backupField
                icon: "link"
                placeholder: page.repo && page.repo.backup ? "Another repo's address"
                                                           : "https://github.com/you/my-nixos-backup.git"
                onAccepted: if (text.trim()) page.setBackup(text.trim())
            }
            Pill {
                enabled: !page.saving && backupField.text.trim() !== ""
                icon: "cloud_upload"
                text: page.saving ? "Backing Up…" : "Back Up Here"
                onClicked: page.setBackup(backupField.text.trim())
            }
        }
    }

    //--- Changed files
    RowGroup {
        visible: !!page.repo && page.repo.changed.length > 0
        title: "Changed Files"
        icon: "edit_note"
        Repeater {
            model: page.repo ? page.repo.changed : []
            ListRow {
                required property var modelData
                compact: true
                icon: ({ conflict: "error", deleted: "delete", added: "add", new: "add" })[modelData.state] || "edit"
                title: modelData.path
                tag: modelData.state
                tagSuccess: modelData.state === "added" || modelData.state === "new"
                rowTaps: false
            }
        }
        Text {
            visible: !!page.repo && page.repo.moreChanged > 0
            text: page.repo ? `And ${page.repo.moreChanged} more` : ""
            color: Theme.dim
            font.pixelSize: 13
            Layout.margins: 12
            Layout.topMargin: 2
        }
    }

    //--- Open pull requests
    RowGroup {
        visible: !!page.repo
        title: "Open Pull Requests"
        icon: "merge"
        ListRow {
            visible: !!page.repo && (page.repo.prs === null || page.repo.prs.length === 0)
            icon: page.repo && page.repo.prs !== null ? "check" : "cloud_off"
            tone: !page.repo || !page.repo.repo ? "" : page.repo.limited ? "caution" : page.repo.prErr ? "error" : "success"
            title: !page.repo ? "" : !page.repo.repo ? "The origin remote isn't on GitHub"
                 : page.repo.limited ? "GitHub's limit for requests without signing in is used up"
                 : page.repo.prErr ? "Couldn't reach GitHub"
                 : "No open pull requests"
            alert: !page.repo ? "" : page.repo.limited ? "Sign in with gh auth login, or try again within the hour."
                 : page.repo.prErr || ""
            trailing: page.web !== "" ? "open_in_new" : ""
            onClicked: if (page.web) Qt.openUrlExternally(`${page.web}/pulls`)
        }
        Repeater {
            model: page.repo && page.repo.prs ? page.repo.prs : []
            ListRow {
                required property var modelData
                icon: "merge"
                titleLines: 2
                title: `#${modelData.number} ${modelData.title}`
                subtitle: [modelData.author, modelData.branch,
                           modelData.updated ? `updated ${Fmt.ago(modelData.updated)}` : ""].filter(t => t).join(" · ")
                tag: modelData.draft ? "Draft" : ""
                trailing: modelData.url ? "open_in_new" : ""
                onClicked: if (modelData.url) Qt.openUrlExternally(modelData.url)
            }
        }
    }

    //--- Commits to push; the newest row opens the rest
    RowGroup {
        visible: !!page.repo && page.repo.outgoing.length > 0
        title: page.repo ? `To Push (${page.repo.outgoing.length})` : "To Push"
        icon: "arrow_upward"
        CommitRow {
            commit: page.repo && page.repo.outgoing.length ? page.repo.outgoing[0] : null
            web: page.web
            expandable: !!page.repo && page.repo.outgoing.length > 1
            open: page.pushOpen
            onToggled: page.pushOpen = !page.pushOpen
        }
        Reveal {
            id: pushRest
            open: page.pushOpen
            spacing: 0
            Repeater {
                model: pushRest.shown && page.repo ? page.repo.outgoing.slice(1) : []
                CommitRow { required property var modelData; commit: modelData; web: page.web; flat: true; ruled: true }
            }
        }
    }
    RowGroup {
        visible: !!page.repo && page.repo.incoming.length > 0
        title: "To Pull"
        icon: "arrow_downward"
        Repeater {
            model: page.repo ? page.repo.incoming : []
            CommitRow { required property var modelData; commit: modelData; web: page.web }
        }
    }

    //--- Recent commits; the newest row opens the rest
    RowGroup {
        visible: !!page.repo && page.repo.recent.length > 0
        title: "Recent Commits"
        icon: "history"
        CommitRow {
            commit: page.repo && page.repo.recent.length ? page.repo.recent[0] : null
            web: page.web
            expandable: !!page.repo && page.repo.recent.length > 1
            open: page.recentOpen
            onToggled: page.recentOpen = !page.recentOpen
        }
        Reveal {
            id: recentRest
            open: page.recentOpen
            spacing: 0
            Repeater {
                model: recentRest.shown && page.repo ? page.repo.recent.slice(1) : []
                CommitRow { required property var modelData; commit: modelData; web: page.web; flat: true; ruled: true }
            }
        }
    }

    component CommitRow: ListRow {
        property var commit: null
        property string web: ""
        property bool open: false
        signal toggled
        icon: "commit"
        titleLines: 2
        title: commit ? commit.subject : ""
        subtitle: commit ? `${commit.short} · ${commit.author} · ${Fmt.when(commit.when)}` : ""
        expanded: open
        trailing: !expandable && web ? "open_in_new" : ""
        onClicked: {
            if (expandable)
                toggled()
            else if (web)
                Qt.openUrlExternally(`${web}/commit/${commit.hash}`)
        }
    }
}
