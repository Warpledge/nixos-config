// Omni Settings' content, the same in the window and (later) DMS's slideout.
// Pending changes live here until Review hands them to api.py and the job service.
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell

Item {
    id: omni

    signal closeRequested

    property int edge: 6  // gap between the view and the window's edges
    property real frameRadius: 0  // the corners of what holds the view (DMS's slideout)
    readonly property int gap: 8  // between the header, tab rail, pages and bottom bar
    readonly property int railWidth: 56  // the tab rail down the right edge
    readonly property int wellRadius: Theme.r(24)  // the page well's curves into the frame
    readonly property int railItem: 46  // each tab's row on the rail
    property var info: null
    property string loadError: ""
    property var stale: null  // api.py's `stale`, when the settings files don't evaluate
    property string tab: "main"
    // Accent spread "tabs" colours each tab by its place on the rail
    Binding {
        target: Theme
        property: "tabIndex"
        value: omni.info ? omni.info.tabs.findIndex(t => t.id === omni.tab) : -1
    }
    property string page: "overview"
    property bool picking: false
    property bool reviewing: false
    property bool running: false
    property bool attached: false
    property string toast: ""

    property var pending: ({})
    readonly property int pendingCount: Object.keys(pending).length
    property string scope: ""  // a machine, or "" for all of them
    property var lists: ({})

    //--- Git's counts for the page list (changed, ahead, behind, prs), every minute
    property var gitCounts: null
    readonly property string gitTag: {
        const c = gitCounts
        if (!c)
            return ""
        const parts = [c.changed ? `${c.changed} changed` : "", c.ahead ? `${c.ahead} to push` : "",
                       c.behind ? `${c.behind} to pull` : "", c.prs ? `${c.prs} PR${c.prs === 1 ? "" : "s"}` : ""]
        return parts.filter(p => p).join(" · ") || "In step"
    }
    // False while DMS's panel is hidden, which keeps the view loaded
    readonly property bool shown: !!Window.window && Window.window.visible
    Timer {
        interval: 60000
        repeat: true
        running: !!omni.info && omni.shown
        triggeredOnStart: true
        onTriggered: {
            Backend.call("gitSummary", {}, reply => { if (reply.ok) omni.gitCounts = reply.data })
            Backend.call("firmwareSummary", {}, reply => { if (reply.ok) omni.firmwareUpdates = reply.data })
            Backend.call("summaries", {}, reply => { if (reply.ok) omni.summaries = reply.data })
        }
    }
    //--- api.py's `summaries`: cached update counts and backups, every minute
    property var summaries: null
    //--- Tabs with a page that has something waiting get a dot
    readonly property var tabAlerts: {
        const c = gitCounts || {}
        const u = summaries && summaries.updates
        return { main: !!(c.changed || c.ahead || c.behind || (u && (u.upstream || u.fixed))),
                 hardware: firmwareUpdates > 0 }
    }
    //--- Firmware updates waiting, for the page list; the Firmware page updates it too
    property int firmwareUpdates: 0
    signal firmwareChecked(var data)

    //--- Services running now, for the page list; Running Now updates it too
    property int servicesRunning: -1
    onInfoChanged: {
        answerRebuild()
        if (info && servicesRunning < 0)
            Backend.call("services", {}, reply => {
                if (reply.ok)
                    servicesRunning = reply.data.filter(u => u.active === "active").length
            })
        // Looked up in the background, so the Packages tab has its icons ready
        if (info)
            Theme.queueIcons(Object.values(info.pages).reduce((all, pg) => pg.groups
                .reduce((acc, g) => acc.concat((g.settings || []).map(s => s.icon)), all), []))
    }

    //--- Every DMS link the pages carry
    readonly property var links: !info ? [] : Object.values(info.pages)
        .reduce((all, pg) => pg.groups.reduce((acc, g) => acc.concat(g.links), all), [])
        .concat(info.shellLinks.reduce((acc, c) => acc.concat(c.links), []))

    readonly property var settings: {
        const out = {}
        if (info)
            for (const pg of Object.values(info.pages))
                for (const g of pg.groups)
                    for (const s of g.settings) {
                        out[s.key] = s
                        if (s.pair)
                            out[s.pair.key] = s.pair
                    }
        if (info && info.userPackages)
            out[info.userPackages.key] = info.userPackages
        if (info && info.keybinds)
            out[info.keybinds.key] = info.keybinds
        if (info && info.windowRules)
            out[info.windowRules.key] = info.windowRules
        if (info && info.sideRail)
            out[info.sideRail.key] = info.sideRail
        if (info && info.env)
            out[info.env.key] = info.env
        if (info && info.autostart)
            out[info.autostart.key] = info.autostart
        if (info && info.mimeTypes)
            out[info.mimeTypes.key] = info.mimeTypes
        if (info && info.gpuOffload)
            out[info.gpuOffload.key] = info.gpuOffload
        if (info && info.steamGames)
            out[info.steamGames.key] = info.steamGames
        return out
    }
    readonly property var navItems: {
        const out = []
        if (info)
            for (const t of info.tabs)
                for (const g of info.nav[t.id])
                    for (const it of g.items)
                        out.push(Object.assign({ tab: t.id, group: g.title }, it))
        // User Packages: one item per category, saved or pending, after All
        const at = out.findIndex(i => i.id === "userpackages") + 1
        if (at > 0)
            out.splice(at, 0, ...packageCategories.map(c => ({ tab: "packages", group: "User Packages",
                id: `userpackages:${c}`, title: c, icon: ["folder"], custom: true,
                subtitle: `${userPackages(false)[c] ? userPackages(false)[c].length : 0} installed. `
                          + "Move one to list it under another category." })))
        return out
    }
    readonly property var current: navItems.find(i => i.id === page) || null
    readonly property string tabTitle: info ? (info.tabs.find(t => t.id === tab) || { title: "" }).title : ""
    //--- "› This Computer › Devices" after the tab's name, each part once
    readonly property string crumb: !current ? ""
        : [current.group, current.title].filter((v, i, a) => v && v !== tabTitle && a.indexOf(v) === i)
              .map(v => `›  ${v}`).join("   ")
    //--- The current tab's pages, in its scroll order. Search sits pinned above the
    //--- Packages scroll, and All user packages shows only while there's no category
    readonly property var tabPages: navItems.filter(i => i.tab === tab && i.id !== "packages"
                                                    && !(i.id === "userpackages" && packageCategories.length))
    readonly property var scopes: !info ? [] : [{ id: info.machine, title: `This computer (${info.machine})` }]
        .concat(info.userMachines.filter(m => m !== info.machine).map(m => ({ id: m, title: m })))
        .concat([{ id: "", title: "All computers" }])

    //--------------------------------------------------------------------//
    //-- Loading
    //--------------------------------------------------------------------//
    function reload() {
        Backend.call("load", {}, reply => {
            if (!reply.ok) {
                loadError = reply.error
                if (reply.settings)
                    Backend.call("stale", {}, r => stale = r.ok && r.data.items.length ? r.data : null)
                return
            }
            loadError = ""
            stale = null
            const first = !info
            info = reply.data
            if (first) {
                scope = info.machine
                const ui = info.ui || {}
                const set = keys => (keys || []).reduce((o, k) => (o[k] = true, o), {})
                closedPages = set(ui.closedPages)
                closedCards = set(ui.closed)
            }
            // Keep changes that still differ from what the files now hold
            const kept = {}
            for (const [k, v] of Object.entries(pending))
                if (settings[k] && !same(v, scopedValue(settings[k])))
                    kept[k] = v
            pending = kept
        })
    }

    function loadList(name) {
        if (lists[name] !== undefined)
            return
        Backend.call("list", { name }, reply => {
            lists = Object.assign({}, lists, { [name]: reply.ok ? reply.data : [] })
            if (!reply.ok)
                say(reply.error)
        })
    }

    Component.onCompleted: {
        reload()
        Jobs.setShown(shown)
    }
    onShownChanged: Jobs.setShown(shown)

    Connections {
        target: Jobs
        function onEnded(job) {
            if (job.kind === "apply" && job.outcome === "ok" && !job.preview)
                omni.pending = {}
            omni.reload()
            if (job.kind === "firmware")
                Backend.call("firmware", { fresh: true }, reply => {
                    if (reply.ok) {
                        omni.firmwareUpdates = reply.data.updates
                        omni.firmwareChecked(reply.data)
                    }
                })
        }
        function onJobChanged() {
            // A job already running when the view opened
            if (!omni.attached) {
                omni.attached = true
                if (Jobs.running)
                    omni.running = true
            }
        }
    }

    //--------------------------------------------------------------------//
    //-- Values and Pending Changes
    //--------------------------------------------------------------------//
    function same(a, b) { return JSON.stringify(a) === JSON.stringify(b) }

    //--- What a row shows: user settings as on the computer picked in Change For
    function scopedValue(s) {
        if (s.key.startsWith("user:") && scope && info && scope !== info.machine
                && s.elsewhere && scope in s.elsewhere)
            return s.elsewhere[scope]
        return s.value
    }

    function valueOf(s) { return s.key in pending ? pending[s.key] : scopedValue(s) }

    function change(s, v) {
        const p = Object.assign({}, pending)
        if (same(v, scopedValue(s)))
            delete p[s.key]
        else
            p[s.key] = v
        pending = p
    }

    function discard() { pending = {} }

    //--- Settings the templates dropped: an admin who can edit the files removes
    //--- them here, anyone else through the helper as a job
    function removeStale() {
        if (!stale.direct) {
            startJob("clean", {})
            return
        }
        Backend.call("removeStale", {}, reply => {
            say(reply.ok ? "Old settings removed" : reply.error)
            reload()
        })
    }

    //--- An app switch's reset (api.py's resetApp)
    function resetApp(s) {
        const r = s.resettable
        ask({ heading: `Reset ${r.app} settings?`,
              body: `Every setting the config sets for ${r.app} goes back to the config's value, losing `
                    + `what was changed in ${r.app}; settings the config leaves alone stay as they are. `
                    + `The old file is kept as ${r.file}.old.${r.extra}`,
              buttons: [{ label: "Reset", value: "reset", danger: true }] },
            () => Backend.call("resetApp", { key: s.key },
                               reply => say(reply.ok ? `${r.app} settings reset` : reply.error)))
    }

    //--------------------------------------------------------------------//
    //-- User Packages
    //--------------------------------------------------------------------//

    //--- The userPackages categories, {name: [packages]}, with pending changes or as saved
    function userPackages(saved) {
        const s = info ? info.userPackages : null
        const v = !s ? null : saved ? scopedValue(s) : valueOf(s)
        const out = {}
        if (v && typeof v === "object" && !Array.isArray(v))
            for (const [c, n] of Object.entries(v))
                out[c] = n.slice()
        return out
    }

    function setUserPackages(groups) {
        const out = {}
        for (const [c, n] of Object.entries(groups))
            if (n.length)
                out[c] = n
        change(info.userPackages, out)
    }

    function flatPackages(groups) { return Object.values(groups).reduce((all, n) => all.concat(n), []) }

    function categoryOf(groups, attr) { return Object.keys(groups).find(c => groups[c].includes(attr)) || "" }

    //--- Where attr stands: "installed", "adding" (on Apply), "removing", or ""
    function packageState(attr) {
        const now = flatPackages(userPackages(false)).includes(attr)
        const saved = flatPackages(userPackages(true)).includes(attr)
        return now ? (saved ? "installed" : "adding") : saved ? "removing" : ""
    }

    function pickCategory(attr, current, done) { categories.open(attr, current, done) }

    readonly property var packageCategories: {
        const now = userPackages(false), saved = userPackages(true)
        const cats = Object.keys(now).filter(c => now[c].length)
        for (const c of Object.keys(saved))
            if (saved[c].length && !cats.includes(c))
                cats.push(c)
        return cats.sort((a, b) => a.toLowerCase().localeCompare(b.toLowerCase()))
    }

    //--- How many nixpkgs names Search has (api.py's packageNames), once per window;
    //--- -1 until its index is read
    property int packageCount: -1
    property string packageError: ""
    function loadPackageNames() {
        if (packageCount >= 0 || packageError)
            return
        Backend.call("packageNames", {}, reply => {
            if (!reply.ok)
                packageError = reply.error
            else if (reply.data.missing)
                packageError = reply.data.missing
            else
                packageCount = reply.data.count
        })
    }

    //--- Package details (api.py's packagePreviews) by name, kept for the window
    property var packageInfo: ({})
    function describe(attrs) {
        const missing = attrs.filter(a => !(a in packageInfo))
        if (!missing.length)
            return
        Backend.stream("packagePreviews", { attrs: missing }, line => {
            let d
            try {
                d = JSON.parse(line)
            } catch (e) {
                return
            }
            packageInfo = Object.assign({}, packageInfo, { [d.attr]: d })
        })
    }

    //--- As api.py's shown()
    function shownOf(s, v) {
        if (s.kind === "bool")
            return v ? "On" : "Off"
        if (v !== null && typeof v === "object" && !Array.isArray(v)) {
            const values = Object.values(v)
            if (!values.every(x => Array.isArray(x)))
                return values.length ? `${values.length} entr${values.length === 1 ? "y" : "ies"}` : "Not set"
            const n = values.reduce((a, x) => a + x.length, 0)
            const c = Object.keys(v).length
            return n ? `${n} in ${c} categor${c === 1 ? "y" : "ies"}` : "Not set"
        }
        const nullChoice = v === null && s.kind === "choice" && s.choices.find(c => c.value === null)
        if (nullChoice && nullChoice.label !== "None")
            return nullChoice.label
        if (v === null || v === undefined || v === "" || (Array.isArray(v) && !v.length))
            return "Not set"
        if (Array.isArray(v))
            return v.join(", ")
        const pool = s.kind === "choice" ? s.choices : s.kind === "pick" ? (lists[s.data] || []) : []
        const hit = pool.find(c => same(c.value, v))
        return hit ? hit.label : String(v)
    }

    function setScope(id) {
        if (id === scope)
            return
        if (pendingCount) {
            say("Apply or discard your changes first")
            return
        }
        scope = id
    }

    function scopeTitle() {
        return scope === "" ? "all your computers" : scope === info.machine ? "this computer" : scope
    }

    //--- Review's machine: the Change For pick for app settings, null for all of them
    function machineArg() {
        if (!Object.keys(pending).some(k => k.startsWith("user:")))
            return info.machine
        return scope === "" ? null : scope
    }

    //--- Every change is for another computer, so nothing here rebuilds
    function elsewhere() {
        return !!info && scope !== "" && scope !== info.machine && pendingCount > 0
            && Object.keys(pending).every(k => k.startsWith("user:"))
    }

    function needsRestart() {
        return Object.keys(pending).some(k => k.startsWith("machine:") && settings[k]
                                              && /restart/i.test(settings[k].note))
    }

    function apply(mode) {
        if (elsewhere() && info.direct) {
            Backend.call("save", { changes: pending, machine: scope }, reply => {
                if (!reply.ok) {
                    say(`Nothing was saved: ${reply.error}`)
                    return
                }
                reviewing = false
                say(`Saved for ${scope}; it takes effect when ${scope} rebuilds`)
                pending = {}
                reload()
            })
            return
        }
        startJob("apply", { changes: pending, machine: machineArg(), mode })
    }

    //--- Starts a job service job and shows its run page; lastJob lets a
    //--- finished preview start the same job for real
    property var lastJob: null
    function startJob(kind, args) {
        Jobs.start(kind, args, reply => {
            if (!reply.ok) {
                say(reply.error)
                return
            }
            lastJob = kind === "person" ? null : { kind, args }  // not kept: a password
            reviewing = false
            running = true
        })
    }

    //--- Runs the previewed job again, switching
    function runPreviewed() {
        const kind = lastJob.kind
        if (kind === "apply")
            apply("switch")
        else
            startJob(kind, Object.assign({}, lastJob.args,
                                        { mode: kind === "update" || kind === "pull" ? "auto" : "switch" }))
    }

    //--- Whether a job may start now; says why not
    function canStart() {
        if (!info || !info.canApply || !info.admin)
            return false
        if (pendingCount) {
            say("Apply or discard your changes first")
            return false
        }
        if (Jobs.running) {
            say("Another job is running; wait for it to finish")
            return false
        }
        return true
    }

    function rebuild() {
        if (!canStart())
            return
        ask({
            heading: "Rebuild now?",
            body: "Rebuilds from your settings files as they are (nixos-rebuild switch). At Next "
                  + "Restart uses nixos-rebuild boot; Preview only builds and shows what would change.",
            buttons: [{ label: "Preview", value: "build", quiet: true },
                      { label: "At Next Restart", value: "boot", quiet: true },
                      { label: "Rebuild Now", value: "switch" }]
        }, mode => startJob("rebuild", { mode }))
    }

    //--- The panel's rebuild IPC call; canStart() needs info, so it waits for the load
    property bool rebuildWanted: false
    signal rebuildAnswered()
    function answerRebuild() {
        if (!rebuildWanted || !info)
            return
        rebuildAnswered()
        rebuild()
    }
    onRebuildWantedChanged: answerRebuild()

    //--- A collapsed page's status in its title tip: {text, alert}, or null
    function pageSummary(pid, model) {
        const plural = (n, word) => `${n} ${word}${n === 1 ? "" : "s"}`
        if (pid === "git" && gitCounts) {
            const c = gitCounts
            return { text: `${c.branch ? c.branch + " · " : ""}${gitTag}`, alert: !!(c.changed || c.ahead || c.behind) }
        }
        // An update due (maintenance.updateReminderDays), then Pinned Versions' cached check
        if (pid === "overview" && summaries) {
            const u = summaries.updates
            const due = summaries.updateDue ? [`packages ${summaries.updateDue} days old`] : []
            const parts = due.concat(u ? [u.upstream ? `${plural(u.upstream, "update")} upstream` : "",
                               u.fixed ? `${plural(u.fixed, "disabled package")} fixed` : ""].filter(p => p) : [])
            return parts.length ? { text: parts.join(" · "), alert: true } : null
        }
        if (pid === "backups" && summaries && summaries.backups.length) {
            const last = Math.max(...summaries.backups.map(b => b.last || 0))
            return { text: summaries.backups.map(b => b.title).join(", ")
                           + (last ? ` · last ${Fmt.ago(last)}` : " · none yet"), alert: false }
        }
        if (pid === "firmware" && firmwareUpdates > 0)
            return { text: `${plural(firmwareUpdates, "update")} waiting`, alert: true }
        if (pid === "page:Services" && servicesRunning >= 0)
            return { text: `${servicesRunning} running`, alert: false }
        // A generated page: its first values, a switch by its name while it's on
        if (model && !pid.startsWith("doc:")) {
            const parts = []
            for (const g of model.groups)
                for (const s of g.settings) {
                    const v = valueOf(s)
                    if (s.kind === "bool") {
                        if (v)
                            parts.push(s.title)
                    } else if (!(s.kind === "list" && !(v || []).length)) {
                        parts.push(s.kind === "number" ? `${s.title} ${shownOf(s, v)}` : shownOf(s, v))
                    }
                }
            if (parts.length)
                return { text: parts.slice(0, 3).join(" · ") + (parts.length > 3 ? " …" : ""), alert: false }
        }
        return null
    }

    //--- A page's key facts as small badges on its open banner ({icon, text, tip,
    //--- tone}); a page's own `facts` property wins (PageSection)
    function pageFacts(pid) {
        const plural = (n, word) => `${n} ${word}${n === 1 ? "" : "s"}`
        const c = gitCounts
        if (pid === "git" && c) {
            const out = c.branch ? [{ icon: "fork_right", text: c.branch, tip: `On ${c.branch}` }] : []
            return out.concat(pageAlerts("git").map(a => ({ icon: a.icon, text: `${a.n}`, tip: a.tip,
                                                            tone: "caution" })))
        }
        if (pid === "firmware" && firmwareUpdates > 0)
            return [{ icon: "memory", text: `${firmwareUpdates}`, tone: "caution",
                      tip: `${plural(firmwareUpdates, "update")} waiting` }]
        if (pid === "backups" && summaries && summaries.backups.length) {
            const last = Math.max(...summaries.backups.map(b => b.last || 0))
            return last ? [{ icon: "history", text: Fmt.ago(last), tip: `Last backup ${Fmt.ago(last)}` }] : []
        }
        if (pid === "page:Services" && servicesRunning >= 0)
            return [{ icon: "play_circle", text: `${servicesRunning}`, tip: `${servicesRunning} running` }]
        return []
    }

    //--- What waits on a page, as icon and count badges on its collapsed header
    function pageAlerts(pid) {
        const out = []
        const add = (n, icon, tip) => { if (n > 0) out.push({ n, icon, tip }) }
        const c = gitCounts
        if (pid === "git" && c) {
            add(c.changed, "edit", `${c.changed} changed`)
            add(c.ahead, "arrow_upward", `${c.ahead} to push`)
            add(c.behind, "arrow_downward", `${c.behind} to pull`)
        }
        const u = summaries && summaries.updates
        if (pid === "overview" && u) {
            add(u.upstream, "download", `${u.upstream} upstream`)
            add(u.fixed, "build", `${u.fixed} disabled fixed`)
        }
        if (pid === "firmware")
            add(firmwareUpdates, "memory", `${firmwareUpdates} waiting`)
        return out
    }

    //--- Scrolls the tab bar so the current tab shows whole
    //--- Opens or closes settings search (the tab rail's button; typing opens it too)
    function openSearch(open) {
        picking = open
        if (open)
            search.input.forceActiveFocus()
        else {
            search.text = ""
            omni.forceActiveFocus()
        }
    }

    //--- Scrolls the page chips so the current one shows
    function showChip(item) {
        const f = chipsFlick
        if (f.contentWidth <= f.width)
            return
        const left = item.x - 24, right = item.x + item.width + 24
        if (left < f.contentX)
            f.contentX = Math.max(0, left)
        else if (right > f.contentX + f.width)
            f.contentX = Math.min(f.contentWidth - f.width, right - f.width)
    }

    function startReview() {
        if (!info || !info.canApply || Jobs.running)
            return
        reviewing = true
        review.load()
    }

    //--- A modal question: ask({heading, body, buttons}, done(value))
    function ask(spec, done) { dialog.open(spec, done) }
    readonly property alias dialog: confirm

    //--- A Sheet component shown over everything; null closes it
    property Component sheet: null

    function closeRun() {
        if (Jobs.job && Jobs.job.ended)
            Jobs.request("dismiss")
        running = false
    }

    //--------------------------------------------------------------------//
    //-- Navigation and Small Actions
    //--------------------------------------------------------------------//
    //--- A tab is one scroll of its pages: go() to another tab builds its pages out
    //--- of sight, to a page in this tab scrolls there
    //--- Shows a tab, and scrolls to one of its pages, opening it unless `keepShut`
    function go(tabId, pageId, keepShut) {
        picking = false
        search.text = ""
        omni.forceActiveFocus()
        if (pageId === "packages") {
            if (tabId !== tab)
                go(tabId)
            packageSearch.focusField()
            return
        }
        if (pageId && !keepShut && !pageOpen(pageId))
            setPageOpen(pageId, true)
        if (tabId === tab) {
            if (pageId)
                scrollTo(pageId)
            return
        }
        packageSearch.close()
        const ts = Object.assign({}, tabState)
        ts[tab] = { page, offset: anchorOffset }
        tabState = ts
        pageIn.stop()
        scrollAnim.stop()
        reveal = 0
        rise = 14
        tab = tabId
        const kept = tabState[tabId]
        const target = pageId || (kept ? kept.page : "")
        page = tabPages.some(i => i.id === target) ? target : tabPages.length ? tabPages[0].id : ""
        anchorPage = page
        anchorOffset = !pageId && kept && kept.page === page ? kept.offset : 0
        setY(0)
        waiting = true
        revealCap.restart()
        Qt.callLater(showPage)
        if (tabId === "packages")
            packageSearch.focusField()
    }

    //--- The scroll: the page whose section holds the top of the view is `page`, and
    //--- that section stays still while sections above it load or change height
    property var tabState: ({})  // tab -> {page, offset} for coming back to it
    property string anchorPage: "overview"
    property real anchorOffset: 0  // contentY less the anchor section's y
    property bool adjusting: false
    function section(pid) {
        for (let i = 0; i < sections.count; i++) {
            const s = sections.itemAt(i)
            if (s && s.pid === pid)
                return s
        }
        return null
    }
    function maxY() { return Math.max(0, bodyFlick.contentHeight - bodyFlick.height) }
    function setY(y) {
        adjusting = true
        bodyFlick.contentY = Math.max(0, Math.min(y, maxY()))
        adjusting = false
    }
    function snapToAnchor() {
        const s = section(anchorPage)
        if (s && s.visible)
            setY(s.y + anchorOffset)
    }
    function sectionMoved(s) {
        if (s.pid === anchorPage && !bodyFlick.dragging && !bodyFlick.flicking && !scrollAnim.running)
            snapToAnchor()
    }
    //--- After the user scrolls: the page now at the top, or the last one at the bottom
    function spy() {
        if (adjusting || scrollAnim.running)
            return
        const y = bodyFlick.contentY
        let hit = null
        for (let i = 0; i < sections.count; i++) {
            const s = sections.itemAt(i)
            if (s && s.visible && (s.y <= y + bodyFlick.height / 4 || !hit))
                hit = s
        }
        if (!hit)
            return
        if (y >= maxY() - 2 && maxY() > 0)
            for (let i = sections.count - 1; i >= 0; i--) {
                const s = sections.itemAt(i)
                if (s && s.visible) {
                    hit = s
                    break
                }
            }
        page = hit.pid
        anchorTop()
    }
    //--- The section under the view's top edge stays put, so a dropdown opened
    //--- anywhere in view pushes what's below it down instead of what's above up
    function anchorTop() {
        const top = topSection()
        if (!top)
            return
        anchorPage = top.pid
        anchorOffset = bodyFlick.contentY - top.y
    }
    //--- The page whose header has scrolled out above the view while its body still
    //--- fills the top, which the pinned header stands in for
    property var pinned: null
    function updatePin() {
        const s = topSection(), y = bodyFlick.contentY
        pinned = s && s.open && y > s.headBottom - 4 && y < s.y + s.height - 56 ? s : null
    }
    //--- The section under the view's top edge
    function topSection() {
        const y = bodyFlick.contentY
        let top = null
        for (let i = 0; i < sections.count; i++) {
            const s = sections.itemAt(i)
            if (s && s.visible && (s.y <= y || !top))
                top = s
        }
        return top
    }
    function scrollTo(pid) {
        const s = section(pid)
        if (!s)
            return
        page = pid
        anchorPage = pid
        anchorOffset = 0
        scrollAnim.stop()
        scrollAnim.to = Math.max(0, Math.min(s.y, maxY()))
        scrollAnim.start()
    }
    //--- Scrolls to something inside an open page, a little below the top edge
    function scrollToItem(item) {
        const y = item.mapToItem(bodyFlick.contentItem, 0, 0).y - 16
        scrollAnim.stop()
        scrollAnim.to = Math.max(0, Math.min(y, maxY()))
        scrollAnim.start()
    }
    //--- Opens a page, then asks whatever answers to `key` inside it (a SettingRow by
    //--- its setting key, an OverviewPage section) to come into view, once the tab has
    //--- built and the page has opened
    signal focusRequested(string key)
    function focusOn(tabId, pageId, key) {
        focusTimer.interval = tabId !== tab ? 800 : 400
        focusTimer.key = key
        go(tabId, pageId)
        focusTimer.restart()
    }
    Timer {
        id: focusTimer
        property string key
        onTriggered: omni.focusRequested(key)
    }
    NumberAnimation {
        id: scrollAnim
        target: bodyFlick
        property: "contentY"
        duration: Theme.ms(380)
        easing.type: Easing.OutCubic
        // A section above that grew meanwhile moved the target
        onFinished: omni.anchorTop()
    }

    //--- Pages (Docs notes too) and group cards start open; the ones shut are kept in
    //--- api.py's UI_STATE
    property var closedPages: ({})
    property var closedCards: ({})
    function pageOpen(pid) { return !closedPages[pid] }
    function cardOpen(key) { return !closedCards[key] }
    function shut(set, key, open) {
        const c = Object.assign({}, set)
        if (open)
            delete c[key]
        else
            c[key] = true
        return c
    }
    function setCardOpen(key, open) {
        closedCards = shut(closedCards, key, open)
        saveUi()
    }
    function setPageOpen(pid, open) {
        closedPages = shut(closedPages, pid, open)
        saveUi()
    }
    function openNote(pid, open) { setPageOpen(pid, open) }
    //--- The current tab's pages: any open, and opening or closing them all at once
    readonly property bool anyOpen: tabPages.some(i => !closedPages[i.id])
    //--- A section holding one page of its own name (PageSection's soleNamed)
    function soleNamed(n) {
        const p = tabPages[n], prev = tabPages[n - 1], next = tabPages[n + 1]
        return (!prev || prev.group !== p.group) && p.title === p.group
            && (!next || next.group !== p.group)
    }
    function setAllOpen(open) {
        const c = Object.assign({}, closedPages)
        for (const i of tabPages) {
            if (open)
                delete c[i.id]
            else
                c[i.id] = true
        }
        closedPages = c
        saveUi()
    }
    function saveUi() {
        Backend.call("saveUi", { closedPages: Object.keys(closedPages), closed: Object.keys(closedCards) }, () => {})
    }

    //--- A new tab fades in and rises into place once its pages have their data
    //--- (each page's `ready`)
    property real reveal: 1
    property real rise: 0
    property bool waiting: false
    function tabReady() {
        for (let i = 0; i < sections.count; i++) {
            const s = sections.itemAt(i)
            if (s && !s.ready)
                return false
        }
        return true
    }
    function showPage() {
        if (!waiting || !tabReady() && revealCap.running)
            return
        waiting = false
        revealCap.stop()
        snapToAnchor()
        pageIn.start()
    }
    // A slow backend call shows the page's own "Loading…" after this long
    Timer { id: revealCap; interval: 700; onTriggered: omni.showPage() }
    ParallelAnimation {
        id: pageIn
        NumberAnimation { target: omni; property: "reveal"; to: 1; duration: Theme.ms(220); easing.type: Easing.OutQuad }
        NumberAnimation { target: omni; property: "rise"; to: 0; duration: Theme.ms(300); easing.type: Easing.OutCubic }
    }

    function openFile(rel) {
        const path = rel.startsWith("/") ? rel : `${info.flake}/${rel}`
        Quickshell.execDetached((Config.editor.launch || ["xdg-open"]).concat([path]))
    }

    //--- A toast; `action` ({label, run}) adds a button and keeps it up longer
    property var toastAction: null
    function say(text, action) {
        toast = text
        toastAction = action || null
        toastTimer.interval = action ? 6000 : 3000
        toastTimer.restart()
    }

    Timer { id: toastTimer; interval: 3000; onTriggered: { omni.toast = ""; omni.toastAction = null } }

    //--- Search: pages, then settings, then DMS's own settings
    readonly property var results: {
        const q = search.text.trim().toLowerCase()
        if (!q || !info)
            return []
        const out = navItems.filter(i => i.title.toLowerCase().includes(q))
            .map(i => ({ kind: "page", tab: i.tab, page: i.id, title: i.title, subtitle: i.group, icon: i.icon }))
        for (const [pid, pg] of Object.entries(info.pages)) {
            const item = navItems.find(i => i.id === pid)
            if (!item)
                continue
            for (const g of pg.groups)
                for (const s of g.settings)
                    if (s.title.toLowerCase().includes(q) || s.subtitle.toLowerCase().includes(q))
                        out.push({ kind: "page", tab: item.tab, page: pid, title: s.title,
                                   subtitle: `${g.collapsed ? g.title : pg.title} · ${s.subtitle}`,
                                   icon: s.icon, app: s.icon,
                                   card: g.collapsed ? (g.card || `${pid}|${g.title}`) : "" })
            //--- An app card's chips (api.py's app_card) sit outside its rows
            for (const g of pg.groups)
                for (const s of g.chipSettings || [])
                    if (s.title.toLowerCase().includes(q) || s.subtitle.toLowerCase().includes(q))
                        out.push({ kind: "page", tab: item.tab, page: pid, title: s.title,
                                   subtitle: `${g.chipTitle} · ${s.subtitle}`,
                                   icon: s.icon, app: s.icon, card: g.card || "" })
        }
        for (const e of info.dmsSearch)
            if (e.label.toLowerCase().includes(q) || e.keywords.includes(q))
                out.push({ kind: "dms", tab: e.tab, title: e.label, subtitle: `DankMaterialShell · ${e.page}`,
                           icon: ["preferences-desktop-theme"] })
        return out.slice(0, 60)
    }

    //--- Typing opens search; keys only get here when no field has focus
    Keys.onPressed: event => {
        const t = event.text
        if (t.length !== 1 || t <= " " || t === "\x7f" || !mainCol.visible
                || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            return
        picking = true
        search.text = t
        search.input.forceActiveFocus()
        search.input.cursorPosition = t.length
        event.accepted = true
    }

    Keys.onEscapePressed: {
        if (picking) picking = false
        else if (reviewing) reviewing = false
        else if (running) running = false
        else omni.closeRequested()
    }

    //--------------------------------------------------------------------//
    //-- Layout
    //--------------------------------------------------------------------//
    //--- The frame: the strip, the tab rail and the bottom bar share one raised surface,
    //--- and the pages sit in a darker well set into it, open to the left edge and
    //--- curving into the frame at its right-hand corners (round 4 design page)
    Rectangle {
        anchors.fill: parent
        radius: omni.frameRadius
        color: Theme.frame
    }
    // The bottom bar's state, washed across the frame's bottom arm from the left
    Rectangle {
        visible: mainCol.visible
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: bottomBar.height + 2 * omni.edge + omni.wellRadius
        bottomLeftRadius: omni.frameRadius
        bottomRightRadius: omni.frameRadius
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(bottomBar.stateTint, 0.32) }
            GradientStop { position: 0.55; color: Qt.alpha(bottomBar.stateTint, 0.08) }
            GradientStop { position: 0.85; color: "transparent" }
            GradientStop { position: 1; color: "transparent" }
        }
    }
    Rectangle {
        id: pageWell
        visible: mainCol.visible
        anchors.top: statusHeader.bottom
        anchors.topMargin: omni.edge
        anchors.left: parent.left
        anchors.right: tabRail.left
        anchors.rightMargin: omni.gap
        anchors.bottom: bottomBar.top
        anchors.bottomMargin: omni.edge
        topRightRadius: omni.wellRadius
        bottomRightRadius: omni.wellRadius
        color: Theme.well
        // The frame's shadow falling on the well's top, right and bottom edges
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 22
            topRightRadius: omni.wellRadius
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha("black", 0.45) }
                GradientStop { position: 1; color: "transparent" }
            }
        }
        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 20
            topRightRadius: omni.wellRadius
            bottomRightRadius: omni.wellRadius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 1; color: Qt.alpha("black", 0.4) }
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 16
            bottomRightRadius: omni.wellRadius
            gradient: Gradient {
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 1; color: Qt.alpha("black", 0.35) }
            }
        }
    }

    //--- One strip across the whole width
    StatusHeader {
        id: statusHeader
        view: omni
        visible: mainCol.visible || runSheet.visible
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: omni.edge
    }

    //--- The tabs down the right edge, on the frame, then search and Preferences below
    Item {
        id: tabRail
        visible: mainCol.visible
        anchors.top: statusHeader.bottom
        anchors.topMargin: omni.gap
        anchors.right: parent.right
        anchors.rightMargin: omni.edge
        anchors.bottom: bottomBar.top
        anchors.bottomMargin: omni.gap
        width: omni.railWidth

        Flickable {
            anchors.top: parent.top
            anchors.bottom: railFoot.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 5
            contentHeight: tabsCol.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: tabsCol
                width: parent.width
                spacing: 2
                Repeater {
                    model: omni.info ? omni.info.tabs : []
                    RailButton {
                        required property var modelData
                        required property int index
                        width: tabsCol.width
                        role: Prefs.accentSpread === "tabs" ? Theme.roleAt(index) : Theme.role
                        icon: Theme.glyph(modelData.icon)
                        tip: modelData.title
                        active: omni.tab === modelData.id
                        // Something waiting on one of the tab's pages
                        alert: !!omni.tabAlerts[modelData.id]
                        onClicked: omni.go(modelData.id)
                    }
                }
            }
        }
        Column {
            id: railFoot
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 5
            spacing: 2
            Item {
                width: parent.width
                height: 9
                Rectangle { anchors.centerIn: parent; width: 26; height: 1; color: Theme.rule }
            }
            RailButton {
                width: parent.width
                icon: "search"
                tip: "Search settings (or just start typing)"
                active: omni.picking
                onClicked: omni.openSearch(!omni.picking)
            }
            // The app's own look (PrefsSheet.qml); not a gear, as pages already use one
            RailButton {
                width: parent.width
                icon: "palette"
                tip: "Preferences"
                spin: true
                onClicked: omni.sheet = prefsSheet
            }
        }
        Component { id: prefsSheet; PrefsSheet { view: omni } }
    }

    ColumnLayout {
        id: mainCol
        // Inside the page well, clear of its curves
        anchors.top: pageWell.top
        anchors.topMargin: 10
        anchors.left: pageWell.left
        anchors.leftMargin: 12
        anchors.right: pageWell.right
        anchors.rightMargin: 12
        anchors.bottom: pageWell.bottom
        anchors.bottomMargin: 8
        spacing: 8
        visible: !omni.reviewing && !omni.running && omni.sheet === null

        Text {
            visible: !!omni.info && omni.info.banner !== ""
            text: omni.info ? omni.info.banner : ""
            color: Theme.caution
            font.pixelSize: 13
            wrapMode: Text.Wrap
            Layout.fillWidth: true
            Layout.leftMargin: 6
        }

        //--- The tab's name, then the section and page at the top of the view
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            spacing: 10
            Text {
                text: omni.tabTitle
                color: Theme.text
                font.pixelSize: 20
                font.weight: Font.Bold
            }
            Text {
                Layout.fillWidth: true
                text: omni.crumb
                color: Theme.dim
                font.pixelSize: 13
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
        }

        //--- The tab's pages as chips, a line between rail groups; the current one is
        //--- the page at the top of the view (spy), kept in sight (showChip)
        RowLayout {
            visible: omni.tabPages.length > 1
            Layout.fillWidth: true
            spacing: 6
            Flickable {
                id: chipsFlick
                Layout.fillWidth: true
                implicitHeight: 32
                contentWidth: chipsRow.width
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                // A wheel scrolls sideways here
                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => {
                        const d = event.angleDelta.y || event.angleDelta.x
                        chipsFlick.contentX = Math.max(0, Math.min(chipsFlick.contentWidth - chipsFlick.width,
                                                                   chipsFlick.contentX - d))
                    }
                }
                Row {
                    id: chipsRow
                    height: chipsFlick.height
                    spacing: 6
                    Repeater {
                        model: omni.tabPages
                        Row {
                            id: chipItem
                            required property var modelData
                            required property int index
                            readonly property var prev: index > 0 ? omni.tabPages[index - 1] : null
                            readonly property bool active: omni.page === modelData.id
                            onActiveChanged: if (active) omni.showChip(chipItem)
                            height: chipsRow.height
                            spacing: 6
                            Rectangle {
                                visible: !!chipItem.prev && chipItem.prev.group !== chipItem.modelData.group
                                anchors.verticalCenter: parent.verticalCenter
                                width: 1
                                height: 18
                                color: Theme.rule
                            }
                            Rectangle {
                                width: chipText.implicitWidth + 26
                                height: chipsRow.height
                                radius: height / 2
                                color: chipItem.active ? Qt.alpha(Theme.primary, 0.28)
                                    : chipHover.hovered ? Theme.hover : "transparent"
                                border.width: chipItem.active ? 0 : 1
                                border.color: Theme.rule
                                Behavior on color { ColorAnimation { duration: Theme.ms(150) } }
                                Text {
                                    id: chipText
                                    anchors.centerIn: parent
                                    text: chipItem.modelData.title
                                    color: chipItem.active ? Theme.primary : chipHover.hovered ? Theme.text : Theme.dim
                                    font.pixelSize: 13
                                    font.weight: chipItem.active ? Font.Bold : Font.Medium
                                }
                                // Something waiting on the page (pageAlerts)
                                Dot {
                                    visible: omni.pageAlerts(chipItem.modelData.id).length > 0
                                    x: parent.width - 10
                                    y: 2
                                }
                                HoverHandler { id: chipHover; cursorShape: Qt.PointingHandCursor }
                                TapHandler {
                                    gesturePolicy: TapHandler.ReleaseWithinBounds
                                    onTapped: omni.go(omni.tab, chipItem.modelData.id)
                                }
                            }
                        }
                    }
                }
            }
            //--- Closes every page in the tab while any is open, else opens them all
            Rectangle {
                id: allToggle
                implicitWidth: 32
                implicitHeight: 32
                radius: 16
                color: allHover.hovered ? Theme.hover : "transparent"
                border.width: 1
                border.color: Theme.rule
                Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
                Icon {
                    anchors.centerIn: parent
                    icon: omni.anyOpen ? "collapse_all" : "expand_all"
                    size: 18
                    color: allHover.hovered ? Theme.primary : Theme.dim
                }
                readonly property point cursor: allHover.point.scenePosition
                onCursorChanged: Tip.move(allToggle, cursor)
                HoverHandler {
                    id: allHover
                    cursorShape: Qt.PointingHandCursor
                    onHoveredChanged: hovered
                        ? Tip.request(allToggle, omni.anyOpen ? "Close every page" : "Open every page", point.scenePosition)
                        : Tip.cancel(allToggle)
                }
                TapHandler {
                    gesturePolicy: TapHandler.ReleaseWithinBounds
                    onTapped: omni.setAllOpen(!omni.anyOpen)
                }
            }
        }

        //--- Search, opened from the tab rail or by typing, pushing the dimmed page down
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: omni.picking ? Math.min(pickerCol.implicitHeight, omni.height * 0.72) : 0
            visible: Layout.preferredHeight > 0
            radius: 16
            color: Theme.card
            clip: true
            Behavior on Layout.preferredHeight { NumberAnimation { duration: Theme.ms(220); easing.type: Easing.OutCubic } }

            ColumnLayout {
                id: pickerCol
                anchors.fill: parent
                spacing: 0

                Field {
                    id: search
                    Layout.margins: 8
                    Layout.bottomMargin: search.text.trim() ? 4 : 8
                    icon: "search"
                    placeholder: "Search settings"
                    onEscaped: { text = ""; omni.picking = false; omni.forceActiveFocus() }
                    onAccepted: {
                        const r = omni.results[0]
                        if (r) list.pick(r)
                    }
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: 8
                    Layout.rightMargin: 8
                    Layout.bottomMargin: 8
                    implicitHeight: contentHeight
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    visible: count > 0
                    model: omni.results

                    function pick(r) {
                        if (r.kind === "dms") {
                            Quickshell.execDetached(["dms", "ipc", "call", "settings", "openWith", r.tab])
                        } else {
                            // A setting in a card or a collapsed page shows open
                            if (!omni.pageOpen(r.page))
                                omni.setPageOpen(r.page, true)
                            if (r.card && !omni.cardOpen(r.card))
                                omni.setCardOpen(r.card, true)
                            omni.go(r.tab, r.page)
                        }
                        omni.forceActiveFocus()
                    }

                    delegate: ColumnLayout {
                        required property var modelData
                        required property int index
                        width: list.width
                        spacing: 2
                        Section {
                            readonly property var prev: index > 0 ? list.model[index - 1] : null
                            visible: !!modelData.group && (!prev || prev.group !== modelData.group)
                            text: modelData.group || ""
                            Layout.leftMargin: 8
                        }
                        ListRow {
                            icon: Theme.glyph(modelData.icon)
                            app: modelData.app || []
                            title: modelData.title
                            subtitle: modelData.subtitle || ""
                            selected: modelData.kind === "page" && omni.page === modelData.page
                            trailing: modelData.kind === "dms" ? "open_in_new" : ""
                            tag: modelData.page === "git" ? omni.gitTag
                                 : modelData.page === "page:Services" && omni.servicesRunning > 0
                                 ? `${omni.servicesRunning} running`
                                 : modelData.page === "firmware" && omni.firmwareUpdates > 0
                                 ? `${omni.firmwareUpdates} update${omni.firmwareUpdates === 1 ? "" : "s"}` : ""
                            tagSuccess: modelData.page === "page:Services"
                            compact: true
                            onClicked: list.pick(modelData)
                        }
                    }
                }
            }
        }

        PackagesPage {
            id: packageSearch
            view: omni
            visible: omni.tab === "packages"
            z: 2  // its results hang over the page
            Layout.fillWidth: true
        }

        //--- Page body, inset in its frame (bodyFrame)
        Flickable {
            id: bodyFlick
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: body.implicitHeight + 16
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            interactive: !omni.picking && !packageSearch.open
            // A page that got shorter, or came back from a run, keeps no blank space
            onContentHeightChanged: omni.setY(contentY)
            onVisibleChanged: if (visible) omni.setY(contentY)
            onContentYChanged: {
                omni.spy()
                omni.updatePin()
            }
            opacity: omni.picking || packageSearch.open ? 0.35 : 1
            Behavior on opacity { NumberAnimation { duration: Theme.ms(150) } }

            //--- A tap on the dimmed page closes the picker or the package results
            MouseArea {
                z: 1
                parent: bodyFlick
                anchors.fill: parent
                enabled: omni.picking || packageSearch.open
                onClicked: {
                    omni.picking = false
                    search.text = ""
                    packageSearch.close()
                    omni.forceActiveFocus()
                }
            }

            //--- The page being read keeps its header pinned at the top (updatePin)
            PageHead {
                parent: bodyFlick
                z: 2
                width: bodyFlick.width
                visible: !!omni.pinned
                sec: omni.pinned
                pinnedCopy: true
            }

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 6
                opacity: omni.reveal
                transform: Translate { y: omni.rise }

                //--- The settings files don't evaluate
                Rectangle {
                    visible: omni.loadError !== ""
                    Layout.fillWidth: true
                    implicitHeight: failed.implicitHeight + 28
                    radius: 16
                    color: Theme.toneFill("error", Theme.card)
                    ColumnLayout {
                        id: failed
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10
                        readonly property var mine: omni.stale ? omni.stale.items.filter(i => i.mine) : []
                        function where(i) {
                            const file = `machines/${omni.stale.machine}/settings.nix`
                            return { user: `users/${i.user}/settings.nix`, machine: file,
                                     override: `${file}, ${i.user}'s block` }[i.where]
                        }
                        RowLayout {
                            spacing: 14
                            Badge { implicitWidth: 56; implicitHeight: 56; radius: 28; icon: "error"; tone: "error" }
                            Text {
                                text: "Couldn't read the settings"
                                color: Theme.text
                                font.pixelSize: 22
                                font.weight: Font.Bold
                                wrapMode: Text.Wrap
                                Layout.fillWidth: true
                            }
                        }
                        Text {
                            text: !omni.stale ? omni.loadError
                                : "These settings aren't in the templates any more, so the files can't be read:\n"
                                  + omni.stale.items.map(i => `• ${i.key}  (${failed.where(i)})`).join("\n")
                                  + (failed.mine.length < omni.stale.items.length
                                     ? "\n\nAn admin needs to remove the computer-wide ones." : "")
                            color: omni.stale ? Theme.text : Theme.error
                            font.pixelSize: 15
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 12
                            Pill { text: "Try Again"; quiet: true; onClicked: omni.reload() }
                            Pill {
                                visible: failed.mine.length > 0 && (omni.stale.direct || omni.stale.helper)
                                text: "Remove Them"
                                onClicked: omni.removeStale()
                            }
                        }
                    }
                }

                //--- What's New: template settings the user's files leave out
                Rectangle {
                    visible: !!omni.info && omni.info.whatsNew.length > 0 && omni.tab === "main"
                    Layout.fillWidth: true
                    implicitHeight: whatsNew.implicitHeight + 24
                    radius: 16
                    color: Theme.toneFill("", Theme.card)
                    ColumnLayout {
                        id: whatsNew
                        // Collapsing keeps the header; kept with the shut cards
                        readonly property bool open: omni.cardOpen("whatsnew")
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text {
                                readonly property int n: omni.info ? omni.info.whatsNew.length : 0
                                text: `${n} new setting${n === 1 ? "" : "s"} your files don't list yet`
                                color: Theme.text
                                font.weight: Font.DemiBold
                                wrapMode: Text.Wrap
                                Layout.fillWidth: true
                            }
                            Chevron { open: whatsNew.open; lit: whatsNewHover.hovered }
                            HoverHandler { id: whatsNewHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                gesturePolicy: TapHandler.ReleaseWithinBounds
                                onTapped: omni.setCardOpen("whatsnew", !whatsNew.open)
                            }
                        }
                        RowLayout {
                            visible: whatsNew.open
                            spacing: 8
                            Pill {
                                text: "Add Them"
                                onClicked: {
                                    const p = Object.assign({}, omni.pending)
                                    for (const n of omni.info.whatsNew)
                                        p[n.key] = n.value
                                    omni.pending = p
                                }
                            }
                        }
                    }
                }

                //--- The tab's pages, one after another
                Repeater {
                    id: sections
                    model: omni.info ? omni.tabPages : []
                    PageSection {}
                }
            }
        }

    }

    //--- Always along the bottom: a job running or done while its page is closed, the
    //--- changes waiting, else the running version and Rebuild (admins)
    Rectangle {
        id: bottomBar
        readonly property bool jobShown: !!Jobs.job && !omni.running
        readonly property bool failed: !!Jobs.job && Jobs.job.outcome === "failed"
        readonly property int waiting: omni.pendingCount
        readonly property int generation: statusHeader.status ? statusHeader.status.generation : 0
        visible: mainCol.visible
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: omni.edge
        height: 52
        // On the frame, whose bottom arm carries the state's wash: a job running or
        // failed, changes waiting, or up to date
        color: "transparent"
        readonly property color stateTint: jobShown
            ? (Jobs.running ? Theme.primary : failed ? Theme.error : Theme.success)
            : waiting ? Theme.caution : Theme.success

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 4
            spacing: 8
            Rectangle {
                implicitWidth: 32
                implicitHeight: 32
                radius: Theme.r(9)
                color: bottomBar.stateTint
                Behavior on color { ColorAnimation { duration: Theme.ms(250) } }
                Icon {
                    anchors.centerIn: parent
                    icon: bottomBar.jobShown
                        ? (Jobs.running ? "progress_activity" : bottomBar.failed ? "error" : "check_circle")
                        : bottomBar.waiting ? "pending" : "check_circle"
                    size: 19
                    fill: true
                    color: Theme.bg
                    RotationAnimator on rotation {
                        running: bottomBar.jobShown && Jobs.running
                        from: 0; to: 360
                        duration: 1000
                        loops: Animation.Infinite
                        onRunningChanged: if (!running) parent.rotation = 0
                    }
                }
            }
            Text {
                Layout.fillWidth: true
                Layout.leftMargin: 2
                text: bottomBar.jobShown
                    ? `${Jobs.job.title} · ${Jobs.running ? "running" : (Jobs.job.heading || Jobs.job.done)}`
                    : bottomBar.waiting ? `${bottomBar.waiting} change${bottomBar.waiting === 1 ? "" : "s"} waiting`
                    : bottomBar.generation > 0 ? `Generation ${bottomBar.generation}` : "Nothing waiting"
                color: !bottomBar.jobShown && bottomBar.waiting ? Theme.caution : Theme.text
                font.pixelSize: 15
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                TitleTip {
                    tip: !bottomBar.jobShown && !bottomBar.waiting && bottomBar.generation > 0
                        ? "The running system version" : ""
                }
            }
            Pill { visible: bottomBar.jobShown; quiet: true; icon: "terminal"; text: "Show"; onClicked: omni.running = true }
            Pill { visible: bottomBar.waiting > 0; quiet: true; icon: "undo"; text: "Discard"; onClicked: omni.discard() }
            Pill {
                visible: bottomBar.waiting > 0
                icon: "rate_review"
                text: "Review"
                enabled: !!omni.info && omni.info.canApply && !Jobs.running
                onClicked: omni.startReview()
            }
            Pill {
                visible: !bottomBar.waiting && !bottomBar.jobShown && !!omni.info && omni.info.admin
                         && omni.info.canApply
                quiet: true
                icon: "construction"
                text: "Rebuild"
                enabled: !Jobs.running
                onClicked: omni.rebuild()
            }
        }
    }

    ReviewSheet {
        id: review
        anchors.fill: parent
        anchors.margins: omni.edge
        visible: omni.reviewing
        view: omni
    }

    RunSheet {
        id: runSheet
        anchors.top: statusHeader.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: omni.edge
        anchors.topMargin: 10
        visible: omni.running && !!Jobs.job
        view: omni
    }

    Loader {
        anchors.fill: parent
        anchors.margins: omni.edge
        active: omni.sheet !== null
        sourceComponent: omni.sheet
        onLoaded: item.forceActiveFocus()
    }

    CategorySheet {
        id: categories
        anchors.fill: parent
        anchors.margins: omni.edge
        z: 1
        view: omni
    }

    ConfirmDialog { id: confirm; anchors.fill: parent; z: 2 }

    //--- Custom pages by id
    readonly property var custom: ({ overview: overviewPage, shell: shellPage, git: gitPage,
                                      flatpaks: flatpaksPage, backups: backupsPage,
                                      disabled: disabledPage,
                                      people: peoplePage,
                                      userpackages: userPackagesPage,
                                      proton: protonPage, protonversions: protonVersionsPage,
                                      games: gamesPage, mangohud: mangoHudPage,
                                      windowrules: windowRulesPage, keybinds: keybindsPage,
                                      siderail: sideRailPage,
                                      startup: startupPage, filetypes: fileTypesPage,
                                      firmware: firmwarePage, drives: drivesPage, battery: batteryPage, dgpu: dgpuPage,
                                      scheduler: schedulerPage,
                                      nettools: networkToolsPage, apparmor: appArmorPage,
                                      faceauth: faceAuthPage,
                                      localmodels: localModelsPage,
                                      qwen4: qwen4Page, glimmer: glimmerPage })
    Component { id: localModelsPage; LocalModelsPage { view: omni } }
    Component { id: qwen4Page; Qwen4Page { view: omni } }
    Component { id: glimmerPage; GlimmerPage { view: omni } }
    Component { id: networkToolsPage; NetworkToolsPage { view: omni } }
    Component { id: appArmorPage; AppArmorPage { view: omni } }
    Component { id: faceAuthPage; FaceAuthPage { view: omni } }
    Component { id: firmwarePage; FirmwarePage { view: omni } }
    Component { id: drivesPage; DrivesPage { view: omni } }
    Component { id: batteryPage; BatteryPage { view: omni } }
    Component { id: dgpuPage; DgpuPage { view: omni } }
    Component { id: schedulerPage; SchedulerPage { view: omni } }
    Component { id: windowRulesPage; WindowRulesPage { view: omni } }
    Component { id: sideRailPage; SideRailPage { view: omni } }
    Component { id: keybindsPage; KeybindsPage { view: omni } }
    Component { id: startupPage; StartupPage { view: omni } }
    Component { id: fileTypesPage; FileTypesPage { view: omni } }
    Component { id: protonPage; ProtonPage { view: omni } }
    Component { id: protonVersionsPage; ProtonVersionsPage { view: omni } }
    Component { id: gamesPage; GamesPage { view: omni } }
    Component { id: mangoHudPage; MangoHudPage { view: omni } }
    //--- A button on the tab rail: an icon, its name in a tip, tinted while current
    //--- A section divider's rule, fading out toward the panel's edge
    component FadeRule: Rectangle {
        id: fr
        property bool toRight: false
        Layout.fillWidth: true
        implicitHeight: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(Theme.dim, fr.toRight ? 0.45 : 0) }
            GradientStop { position: 1; color: Qt.alpha(Theme.dim, fr.toRight ? 0 : 0.45) }
        }
    }

    component RailButton: Rectangle {
        id: rb
        property string icon
        property string tip
        property bool active: false
        property bool alert: false
        property bool spin: false  // a quarter turn under the cursor
        signal clicked
        property string role: Theme.role  // a tab's own role under Accent spread "tabs"
        readonly property color tint: Theme.col(role)
        height: omni.railItem
        radius: Theme.r(12)
        color: active ? tint : rbHover.hovered ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.ms(150) } }
        // The current tab glows in its colour
        RectangularShadow {
            z: -1
            anchors.fill: parent
            visible: rb.active
            radius: rb.radius
            color: Qt.alpha(rb.tint, 0.55)
            blur: 14
            spread: 1
        }
        Icon {
            anchors.centerIn: parent
            icon: rb.icon
            size: 22
            fill: rb.active
            color: rb.active ? Theme.col("on_" + rb.role) : rbHover.hovered ? Theme.text
                : Prefs.accentSpread === "tabs" ? Qt.alpha(rb.tint, 0.8) : Theme.dim
            rotation: rb.spin && rbHover.hovered ? 90 : 0
            Behavior on rotation { NumberAnimation { duration: Theme.ms(320); easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
            Dot {
                visible: rb.alert
                x: parent.width - 5
                y: -1
                border.width: 1.5
                border.color: Theme.frame
            }
        }
        readonly property point cursor: rbHover.point.scenePosition
        onCursorChanged: Tip.move(rb, cursor)
        HoverHandler {
            id: rbHover
            cursorShape: Qt.PointingHandCursor
            onHoveredChanged: hovered ? Tip.request(rb, rb.tip, point.scenePosition) : Tip.cancel(rb)
        }
        TapHandler {
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: {
                Tip.cancel(rb)
                rb.clicked()
            }
        }
    }

    //--- A page's header: a banner in the page's colour with its name, its icon large
    //--- and faint at the right, its key facts while open and what waits while shut,
    //--- and the chevron; tapping it opens or shuts the page. The pinned copy also
    //--- scrolls back to it
    component PageHead: Rectangle {
        id: ph
        property var sec: null  // the PageSection it heads
        property bool pinnedCopy: false
        // Its own, so the pinned copy (outside the section) keeps the page's colour
        readonly property color pageTint: sec ? sec.pageTint : Theme.highlight
        readonly property bool open: !!sec && sec.open
        implicitHeight: 58
        radius: Theme.r(14)
        clip: true  // the large icon
        color: pinnedCopy ? Theme.well : "transparent"
        // The banner: the page's colour fading out to the right, stronger while open
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            opacity: ph.open ? 1 : 0.55
            Behavior on opacity { NumberAnimation { duration: Theme.ms(150) } }
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.alpha(ph.pageTint, Theme.effect * 1.9) }
                GradientStop { position: 1; color: "transparent" }
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: phHover.hovered ? Qt.alpha(ph.pageTint, 0.08) : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.ms(150) } }
        }
        Icon {
            anchors.right: parent.right
            anchors.rightMargin: 44
            anchors.verticalCenter: parent.verticalCenter
            icon: ph.sec ? Theme.glyph(ph.sec.modelData.icon, "description") : ""
            size: 56
            fill: true
            color: ph.pageTint
            opacity: ph.open ? 0.2 : 0.1
            Behavior on opacity { NumberAnimation { duration: Theme.ms(150) } }
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 10
            spacing: 12
            Text {
                id: phTitle
                Layout.fillWidth: true
                text: ph.sec ? ph.sec.modelData.title : ""
                color: Theme.text
                font.pixelSize: 19
                font.weight: Font.Bold
                elide: Text.ElideRight
                TextMetrics { id: phTitleWidth; font: phTitle.font; text: phTitle.text }
                // What it's for, then while shut what's inside
                TitleTip {
                    readonly property var sum: !ph.sec || ph.open ? null : ph.sec.summary
                    readonly property string about: !ph.sec ? ""
                        : ph.sec.modelData.subtitle || (ph.sec.model ? ph.sec.model.description : "")
                    tip: about + (sum ? (about ? "\n" : "") + (sum.alert ? `!!${sum.text}!!` : sum.text) : "")
                }
            }
            // Key facts while open, shown only while the title keeps its full width
            Row {
                spacing: 6
                visible: ph.open && !!ph.sec && ph.sec.facts.length > 0
                    && phTitleWidth.advanceWidth + implicitWidth + 110 < ph.width
                Repeater {
                    model: ph.sec ? ph.sec.facts : []
                    CountBadge {
                        required property var modelData
                        icon: modelData.icon
                        n: modelData.text
                        tip: modelData.tip || ""
                        tone: modelData.tone || ""
                    }
                }
            }
            Repeater {
                model: !ph.sec || ph.open ? [] : omni.pageAlerts(ph.sec.pid)
                CountBadge {
                    required property var modelData
                    icon: modelData.icon
                    n: modelData.n
                    tip: modelData.tip
                    tone: "caution"
                }
            }
            Chevron { open: ph.open; lit: phHover.hovered }
        }
        HoverHandler { id: phHover; cursorShape: Qt.PointingHandCursor }
        TapHandler {
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: {
                const s = ph.sec
                if (!s)
                    return
                s.toggle()
                if (ph.pinnedCopy)
                    omni.scrollTo(s.pid)
            }
        }
    }

    //--- One page in the tab's scroll: its section's divider when it starts one, then
    //--- its header and body. Pages start open; the ones shut are kept (closedPages)
    component PageSection: ColumnLayout {
        id: section
        required property var modelData
        required property int index
        readonly property string pid: modelData.id
        readonly property bool note: pid.startsWith("doc:")
        readonly property bool userPkgs: pid.startsWith("userpackages:")
        readonly property bool open: omni.pageOpen(pid)
        readonly property var model: omni.info.pages[pid] || null
        readonly property var comp: note ? notePage : userPkgs ? userPkgsPage
            : omni.custom[pid] || (model ? settingsPage : null)
        readonly property bool ready: !loader.item || loader.item.ready !== false
        readonly property var summary: omni.pageSummary(pid, model)
        // Each page in the tab takes the next role on, for its banner and everything in
        // it (Theme.accentOf); under Accent spread "tertiary" banners keep the highlight
        readonly property color pageTint: Prefs.accentSpread === "tertiary" ? Theme.highlight
            : Theme.col(Theme.pageRole(index))
        // Key facts for the open banner: the page's own `facts`, else pageFacts
        readonly property var facts: loader.item && loader.item.facts !== undefined
            ? loader.item.facts : omni.pageFacts(pid)
        // Where the header ends, in the scroll's coordinates (OmniView's updatePin)
        readonly property real headBottom: y + head.y + head.height
        onReadyChanged: {
            if (ready && loader.item && !omni.waiting)
                arrived.restart()
            omni.showPage()
        }
        onYChanged: omni.sectionMoved(section)
        function toggle() { omni.setPageOpen(pid, !open) }
        // The group this page starts; the untitled first group goes without, as the
        // title row over the chips already names the tab
        readonly property var prev: index > 0 ? omni.tabPages[index - 1] : null
        readonly property bool divided: !prev || prev.group !== modelData.group
        readonly property string sectionTitle: modelData.group
        // A section holding one page of its own name shows only the page's header
        readonly property bool soleNamed: omni.soleNamed(index)
        visible: !!comp
        Layout.fillWidth: true
        Layout.topMargin: index === 0 ? 0 : divided ? 14 : 6
        spacing: 4

        //--- The section's name centred between two rules that fade toward the edges
        RowLayout {
            visible: section.divided && section.sectionTitle !== "" && !section.soleNamed
            Layout.fillWidth: true
            Layout.bottomMargin: 4
            spacing: 12
            FadeRule {}
            Text {
                text: section.sectionTitle
                color: Prefs.accentSpread === "tertiary" ? Theme.highlight : Theme.dim
                font.pixelSize: 12
                font.weight: Font.Bold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 0.8
            }
            FadeRule { toRight: true }
        }

        PageHead { id: head; sec: section; Layout.fillWidth: true }

        // Height from the page itself, as a layout-set one would loop with wrapped
        // text; it slides open and shut (Reveal.qml does the same for smaller content)
        Item {
            id: body
            property bool armed: false
            Connections { target: section; function onOpenChanged() { body.armed = true } }
            Layout.fillWidth: true
            Layout.topMargin: section.open ? 4 : 0
            Layout.bottomMargin: section.open ? 6 : 0
            Layout.preferredHeight: loader.item && section.open ? loader.item.implicitHeight : 0
            clip: true
            opacity: section.open ? 1 : 0
            Behavior on Layout.preferredHeight {
                enabled: body.armed
                NumberAnimation { duration: Theme.ms(300); easing.type: Easing.OutCubic }
            }
            Behavior on opacity { enabled: body.armed; NumberAnimation { duration: Theme.ms(220); easing.type: Easing.OutQuad } }
            Loader {
                id: loader
                width: parent.width
                active: (section.open || body.height > 0) && !!section.comp
                sourceComponent: section.comp
                // Data that came after the tab showed eases in
                NumberAnimation on opacity { id: arrived; running: false; from: 0.3; to: 1; duration: Theme.ms(260) }
            }
        }

        Component { id: settingsPage; SettingsPage { model: section.model; view: omni } }
        Component { id: userPkgsPage; UserPackagesPage { view: omni; category: section.pid.slice(13) } }
        Component { id: notePage; DocPage { view: omni; key: section.pid; titled: false } }
    }

    Component { id: userPackagesPage; UserPackagesPage { view: omni } }
    Component { id: peoplePage; PeoplePage { view: omni } }
    Component { id: backupsPage; BackupsPage { view: omni } }
    Component { id: flatpaksPage; FlatpaksPage { view: omni } }
    Component { id: disabledPage; DisabledPackagesPage { view: omni } }
    Component { id: overviewPage; OverviewPage { view: omni } }
    Component { id: gitPage; GitPage { view: omni } }
    Component { id: shellPage; ShellPage { view: omni } }

    //--- Toast
    Rectangle {
        id: toastBox
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 80
        //--- Rises and fades in; the last text stays while it fades out
        readonly property bool up: omni.toast !== ""
        property string held: ""
        Connections {
            target: omni
            function onToastChanged() { if (omni.toast) toastBox.held = omni.toast }
        }
        visible: opacity > 0
        opacity: up ? 1 : 0
        transform: Translate { y: toastBox.up ? 0 : 14; Behavior on y { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutCubic } } }
        Behavior on opacity { NumberAnimation { duration: Theme.ms(200) } }
        readonly property real actionWidth: omni.toastAction ? toastButton.implicitWidth + 12 : 0
        width: Math.min(toastText.implicitWidth + actionWidth + 28, omni.width - 32)
        height: toastText.implicitHeight + 16
        radius: Theme.r(18)
        color: Theme.toast
        Row {
            anchors.centerIn: parent
            spacing: 12
            Text {
                id: toastText
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, omni.width - 60 - parent.parent.actionWidth)
                text: omni.toast || toastBox.held
                color: Theme.inkToast
                wrapMode: Text.Wrap
            }
            Text {
                id: toastButton
                visible: !!omni.toastAction
                anchors.verticalCenter: parent.verticalCenter
                text: omni.toastAction ? omni.toastAction.label : ""
                color: Theme.toast.hslLightness > 0.5 ? Theme.primaryContainer : Theme.primary
                font.weight: Font.Bold
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -8
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const run = omni.toastAction.run
                        omni.toast = ""
                        omni.toastAction = null
                        run()
                    }
                }
            }
        }
        // The toast stays while the cursor is on it
        HoverHandler { onHoveredChanged: hovered ? toastTimer.stop() : toastTimer.restart() }
    }

    //--- The tooltip a button or indicator asked for (Tip.qml), beside the cursor and
    //--- kept inside the view
    Rectangle {
        id: tipBox
        readonly property point at: omni.mapFromItem(null, Tip.at.x, Tip.at.y)
        z: 10
        visible: opacity > 0
        opacity: Tip.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.ms(120) } }
        width: Math.min(tipText.implicitWidth, 340) + 22
        height: tipText.implicitHeight + 14
        x: Math.max(4, Math.min(at.x + 14, omni.width - width - 4))
        y: at.y + 22 + height > omni.height - 4 ? at.y - height - 8 : at.y + 22
        radius: 10
        color: Theme.toast
        border.width: 1
        border.color: Qt.alpha(Theme.primary, 0.35)
        Text {
            id: tipText
            anchors.centerIn: parent
            width: Math.min(implicitWidth, 340)
            text: Tip.text
            textFormat: Tip.rich ? Text.StyledText : Text.PlainText
            color: Theme.inkToast
            font.pixelSize: 14
            lineHeight: 1.1
            wrapMode: Text.Wrap
        }
    }
}
