// Colours from DMS's matugen file, glyphs for the backend's icon names
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: theme

    property var c: ({})

    //--- Catppuccin Mocha Mauve, until DMS has written its colours
    readonly property var fallback: ({
        surface_container: "#1e1e2e", surface_container_high: "#313244",
        surface_container_highest: "#45475a", on_surface: "#cdd6f4",
        on_surface_variant: "#a6adc8", outline_variant: "#45475a",
        primary: "#cba6f7", on_primary: "#1e1e2e", primary_container: "#4f3d6b",
        on_primary_container: "#ead7ff", secondary: "#b4befe", on_secondary: "#1e1e2e",
        secondary_container: "#45475a", on_secondary_container: "#cdd6f4",
        tertiary: "#f9e2af", on_tertiary: "#1e1e2e", tertiary_container: "#5c5137",
        on_tertiary_container: "#fdf0d0", error: "#f38ba8", on_error: "#1e1e2e"
    })
    function col(name) { return c[name] || fallback[name] }

    //--- The matugen role Preferences picked as the accent; with Accent spread "tabs"
    //--- each tab steps on from it (tabIndex is set by Omni Settings' OmniView only)
    readonly property var roles: ["primary", "secondary", "tertiary"]
    readonly property string baseRole: roles.includes(Prefs.accent) ? Prefs.accent : "primary"
    property int tabIndex: -1
    function roleAt(i) { return roles[(roles.indexOf(baseRole) + Math.max(0, i)) % 3] }
    readonly property string role: Prefs.accentSpread === "tabs" && tabIndex >= 0 ? roleAt(tabIndex) : baseRole
    //--- Page banners, section labels and the status strip's name: tertiary under
    //--- Accent spread "tertiary", else the accent
    readonly property color highlight: Prefs.accentSpread === "tertiary" ? col("tertiary") : primary
    //--- How strong tints and gradients are (0.14 picked on the round 2 design page)
    readonly property real effect: 0.14

    //--- Preferences: animation length, corner radius and padding for a base value
    readonly property real motion: Prefs.motion === "off" ? 0 : Prefs.motion === "reduced" ? 0.5 : 1
    function ms(n) { return Math.round(n * motion) }
    readonly property real roundness: Prefs.corners === "sharp" ? 0.45 : Prefs.corners === "round" ? 1.35 : 1
    function r(n) { return Math.round(n * roundness) }
    readonly property bool compact: Prefs.density === "compact"
    function pad(n) { return compact ? Math.round(n * 0.75) : n }
    //--- A raised surface's fill and edge for the Cards preference; `base` is its
    //--- solid colour, `edge` the border it has when solid
    function cardFill(base) {
        return Prefs.cards === "translucent" ? Qt.alpha(base, 0.62)
            : Prefs.cards === "outlined" ? Qt.alpha(base, 0.22) : base
    }
    function cardEdge(edge) {
        return Prefs.cards === "outlined" ? Qt.alpha(primary, 0.32)
            : Prefs.cards === "translucent" ? rule : (edge || "transparent")
    }
    readonly property bool cardEdged: !!Prefs.cards && Prefs.cards !== "solid"
    //--- Rows, tiles and groups sitting straight on the panel (Omni Settings has no
    //--- page cards under them); inside one of these, a nested inset stays bg at 55%
    readonly property color inset: cardFill(card)

    readonly property color bg: col("surface_container")
    readonly property color card: col("surface_container_high")
    readonly property color cardHover: col("surface_container_highest")
    readonly property color text: col("on_surface")
    readonly property color dim: col("on_surface_variant")
    readonly property color line: col("outline_variant")
    // Rules and card edges: outline_variant can match the background in some schemes
    readonly property color rule: Qt.alpha(dim, 0.22)
    readonly property color primary: col(role)
    readonly property color inkPrimary: col("on_" + role)
    readonly property color primaryContainer: col(role + "_container")
    readonly property color inkContainer: col("on_" + role + "_container")
    // Tints of primary: DMS's schemes can make secondary_container the card colour
    // and outline_variant the background, so neither shows a hover or a choice
    readonly property color hover: Qt.tint(cardHover, Qt.alpha(primary, 0.16))
    readonly property color selected: Qt.tint(card, Qt.alpha(primary, 0.3))
    readonly property color inkSelected: text
    readonly property color error: col("error")
    readonly property color inkError: col("on_error")
    // Not inverse_surface: matugen makes it light in dark mode, and a tip's yellow
    // caution and primary app names vanish on it
    readonly property color toast: col("surface_container_highest")
    readonly property color inkToast: col("on_surface")
    // Matugen has no success or warning role, and tertiary needn't be yellow; DMS's
    // terminal green, yellow and blue (dank16 color2, color3, color4) follow the theme
    property string green: ""
    property string yellow: ""
    property string blue: ""
    readonly property color success: green || "#a6e3a1"
    readonly property color caution: yellow || "#f9e2af"
    readonly property color info: blue || "#89b4fa"

    //--- Each page in a tab steps one role on from the tab's (Omni Settings' PageSection,
    //--- round 3 design page); an item takes the `pageTint` of the page it sits in, and
    //--- primary outside one (Omni Server has none)
    function pageRole(i) { return roles[(roles.indexOf(role) + Math.max(0, i)) % 3] }
    function accentOf(item) {
        for (let p = item; p; p = p.parent)
            if (p.pageTint !== undefined)
                return p.pageTint
        return primary
    }
    //--- Ink on a solid fill of `c`: on_primary for primary, else the background
    function inkOn(c) { return Qt.colorEqual(c, primary) ? inkPrimary : bg }

    //--- Page content (groups, rows, numbers) is a coloured outline over the page well,
    //--- whatever the Cards preference (round 3 design page)
    function glassFill(tint) { return Qt.alpha(tint, 0.03) }
    function glassEdge(tint) { return Qt.alpha(tint, 0.42) }
    //--- The frame round the page well, a solid 6% of the accent, and the well under it
    //--- (round 4 design page)
    readonly property color frame: mix(bg, primary, 0.06)
    readonly property color well: Qt.darker(bg, 1.45)
    //--- A plain item inside a page (a key, a unit, a game): a light wash of the text
    //--- colour over the well or a glass card, a little stronger while `lit`
    function itemFill(lit) { return Qt.alpha(text, lit ? 0.09 : 0.045) }

    //--- `a` blended toward `b` by t (0 to 1)
    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1)
    }

    //--- Status tones for rows, badges and chips: "error", "success", "caution", "info",
    //--- or "" for none
    function toneColor(tone) {
        return tone === "error" ? error : tone === "success" ? success : tone === "caution" ? caution
            : tone === "info" ? info : primary
    }
    //--- A load from 0 to 1: primary under half, caution to 80%, error above
    function loadColor(v) { return v > 0.8 ? error : v >= 0.5 ? caution : primary }
    function toneFill(tone, base) { return Qt.tint(base, Qt.alpha(toneColor(tone), 0.2)) }

    //--- Rows: a wash of primary and a primary border, the same as the
    //--- collapsed group cards (SettingsPage.qml)
    function rowFill(accent, lit) { return Qt.alpha(accent, lit ? 0.13 : 0.07) }
    function rowBorder(accent, open) { return Qt.alpha(accent, open ? 0.35 : 0.2) }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/DankMaterialShell/dms-colors.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text())
                theme.c = d.colors[d.mode] || d.colors.dark || {}
                const g = (d.dank16 || {}).color2 || {}
                theme.green = g[d.mode] || g.default || ""
                const y = (d.dank16 || {}).color3 || {}
                theme.yellow = y[d.mode] || y.default || ""
                const b = (d.dank16 || {}).color4 || {}
                theme.blue = b[d.mode] || b.default || ""
            } catch (e) {
                theme.c = {}
                theme.green = ""
                theme.yellow = ""
                theme.blue = ""
            }
        }
    }

    //--- Material Symbols for the icon names api.py sends
    readonly property var glyphs: ({
        "accessories-dictionary": "menu_book", "accessories-text-editor": "edit_note",
        "application-x-addon": "extension", "application-x-executable": "terminal",
        "applications-engineering": "build", "applications-games": "sports_esports",
        "applications-graphics": "palette", "applications-multimedia": "movie",
        "applications-science": "science", "applications-system": "settings",
        "audio-speakers": "speaker", "audio-volume-high": "volume_up",
        "audio-x-generic": "music_note", "avatar-default": "person", "bluetooth": "devices",
        "computer": "computer", "dialog-information": "info", "draw-brush": "brush",
        "drive-harddisk": "backup",
        "edit-paste": "content_paste", "emblem-default": "check_circle",
        "face-smile-big": "mood", "flatpak": "widgets", "focus-windows": "select_window",
        "folder": "folder", "folder-download": "download", "go-home": "home", "help-browser": "lightbulb",
        "input-gaming": "sports_esports", "input-keyboard": "keyboard", "input-mouse": "mouse",
        "multimedia-player": "play_circle", "network-server": "dns",
        "network-vpn": "vpn_lock", "network-wired": "lan", "network-wireless": "wifi",
        "network-workgroup": "lan", "night-light": "nightlight",
        "package-x-generic": "package_2", "phone": "smartphone",
        "preferences-desktop-font": "font_download",
        "preferences-desktop-keyboard-shortcuts": "keyboard_command_key",
        "preferences-desktop-locale": "language", "preferences-desktop-theme": "palette",
        "preferences-desktop-wallpaper": "wallpaper",
        "preferences-system-firewall": "security", "preferences-system-privacy": "block",
        "preferences-system-notifications": "notifications",
        "preferences-system-time": "schedule", "preferences-system-windows": "view_quilt",
        "security-high": "shield", "security-medium": "verified_user", "speedometer": "speed", "system-lock-screen": "lock",
        "system-reboot": "restart_alt",
        "system-run": "rocket_launch", "system-search": "search",
        "system-shutdown": "power_settings_new", "system-software-install": "install_desktop",
        "system-users": "group", "text-x-generic": "description", "user-available": "chat",
        "utilities-system-monitor": "monitoring", "utilities-terminal": "terminal",
        "vcs-branch": "commit", "view-list": "checklist","video-display": "desktop_windows",
        "view-app-grid": "apps", "view-continuous": "view_agenda",
        "view-dual": "splitscreen_left", "view-fullscreen": "fullscreen",
        "view-grid": "view_quilt", "view-more-horizontal": "more_horiz",
        "view-paged": "view_carousel", "view-pin": "push_pin", "web-browser": "public",
        "window-new": "view_quilt", "x-office-document": "description"
    })

    //--- The first of `names` (a name or a list) with a glyph, else `fallback`
    function glyph(names, fallback) {
        for (const n of [].concat(names || [])) {
            const g = glyphs[String(n).replace(/-symbolic$/, "")]
            if (g)
                return g
        }
        return fallback || "settings"
    }

    //--- An app icon's path for the first of `names` an icon theme or .desktop file has,
    //--- "" for none, or undefined until `lookups` gets to it: a theme lookup takes up to
    //--- 100 ms and Qt doesn't keep it, so each runs once, a few a frame
    property var iconPaths: ({})
    property var iconQueue: []  // changed in place, so bindings don't wait on it
    function appIcon(names) {
        const list = [].concat(names || [])
        if (!list.length)
            return ""
        const key = list.join("\n")
        const path = iconPaths[key]
        if (path === undefined)
            queueIcons([list])
        return path
    }
    function queueIcons(lists) {
        for (const l of lists) {
            const key = [].concat(l || []).join("\n")
            if (key && iconPaths[key] === undefined && !iconQueue.includes(key))
                iconQueue.push(key)
        }
        if (iconQueue.length)
            lookups.start()
    }
    function lookUp(key) {
        for (const n of key.split("\n")) {
            if (n.startsWith("/"))  // an image file, as a side rail app's icon can be
                return "file://" + n
            const entry = DesktopEntries.byId(n.replace(/\.desktop$/, ""))
            const path = Quickshell.iconPath(entry ? entry.icon : n, true)
            if (path)
                return path
        }
        return ""
    }
    Timer {
        id: lookups
        interval: 16
        repeat: true
        onTriggered: {
            const until = Date.now() + 6
            while (theme.iconQueue.length && Date.now() < until) {
                const key = theme.iconQueue.shift()
                theme.iconPaths[key] = theme.lookUp(key)
            }
            theme.iconPathsChanged()
            if (!theme.iconQueue.length)
                stop()
        }
    }
    //--- .desktop files load after start-up and change on a rebuild: look again for
    //--- the icons not found
    Connections {
        target: DesktopEntries
        function onApplicationsChanged() {
            const missed = Object.keys(theme.iconPaths).filter(k => theme.iconPaths[k] === "")
            for (const k of missed)
                delete theme.iconPaths[k]
            theme.queueIcons(missed.map(k => k.split("\n")))
        }
    }

    //--- descriptions.json marks app names **like this** and cautions !!like this!!
    function rich(text) {
        const esc = String(text || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
        return esc.replace(/\*\*(.+?)\*\*/g, `<b><font color="${primary}">$1</font></b>`)
                  .replace(/!!(.+?)!!/g, `<b><font color="${caution}">$1</font></b>`)
                  .replace(/\n/g, "<br>")
    }
    //--- The same text without its marks, for a tooltip
    function plain(text) { return String(text || "").replace(/\*\*|!!/g, "") }
}
