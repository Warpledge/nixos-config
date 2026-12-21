"""Omni Settings' backend as JSON, for the QML front end. Each command loads only
what it needs and answers once: `omni-settings-backend <cmd> ['<json args>']`
prints {"ok": true, "data": ...} or {"ok": false, "error": ...}. Settings are
keyed "<domain>:<dotted.path>". The job service imports it too."""

import dataclasses
import difflib
import grp
import json
import os
import platform
import pwd
import re
import selectors
import signal
import shlex
import shutil
import socket
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))

import backend  # noqa: E402
import backupstate  # noqa: E402
import changelog  # noqa: E402
import closure  # noqa: E402
import crashstate  # noqa: E402
import dms  # noqa: E402
import drivestate  # noqa: E402
import docstate  # noqa: E402
import flatpakstate  # noqa: E402
import gitstate  # noqa: E402
import hardwarestate  # noqa: E402
import keybindstate  # noqa: E402
import localmodelstate  # noqa: E402
import mimeapps  # noqa: E402
import netstate  # noqa: E402
import nixfile  # noqa: E402
import packagestate  # noqa: E402
import peoplestate  # noqa: E402
import resetstate  # noqa: E402
import facestate  # noqa: E402
import protonstate  # noqa: E402
import glimmerstate  # noqa: E402
import qwen4state  # noqa: E402
import upscalestate  # noqa: E402
import schema  # noqa: E402
import securitystate  # noqa: E402
import servicestate  # noqa: E402
import steamstate  # noqa: E402
import system  # noqa: E402
import updatestate  # noqa: E402
import windowrulestate as wr  # noqa: E402

#--- The root helper every rebuild goes through (nixos/system/user/omni-settings-helper.nix)
HELPER = "/run/current-system/sw/bin/omni-settings-apply"

#--- The master tabs across the top, each with its own page list
TABS = [("main", "Maintenance"), ("system", "System"), ("packages", "Packages"), ("niri", "Niri"),
        ("network", "Network"), ("security", "Security"), ("hardware", "Hardware"), ("gaming", "Gaming"),
        ("ai", "AI"), ("docs", "Docs")]
TAB_ICONS = {"main": ("applications-engineering-symbolic",),
             "system": ("applications-system-symbolic",),
             "packages": ("package-x-generic-symbolic", "system-software-install-symbolic"),
             "niri": ("view-grid-symbolic", "view-app-grid-symbolic"),
             "network": ("network-workgroup-symbolic", "network-wired-symbolic"),
             "security": ("security-high-symbolic", "channel-secure-symbolic"),
             "hardware": ("computer-symbolic", "drive-harddisk-symbolic"),
             "gaming": ("input-gaming-symbolic", "applications-games-symbolic"),
             "ai": ("applications-science-symbolic", "starred-symbolic"),
             "docs": ("accessories-dictionary-symbolic", "help-browser-symbolic")}

#--- Each tab's pages above its sections: key, title and icons to try.
#--- Shell shows only under niri, which also moves the Desktop section to Niri;
#--- Battery only with a battery, Run on dGPU only with nvidia-offload and
#--- AppArmor only with the profile list apparmor/default.nix writes.
TOP = {"main": [("overview", "Maintenance", ("computer-symbolic",)),
                ("git", "Git", ("vcs-branch-symbolic", "branch-symbolic", "folder-remote-symbolic")),
                ("flatpaks", "Flatpaks", ("flatpak-symbolic", "system-software-install-symbolic")),
                ("backups", "Backups", ("drive-harddisk-symbolic", "document-save-symbolic")),
                ("disabled", "Disabled Packages", ("action-unavailable-symbolic", "dialog-warning-symbolic"))],
       "system": [("people", "Users", ("system-users-symbolic", "avatar-default-symbolic"))],
       "packages": [("packages", "Search", ("system-search-symbolic", "edit-find-symbolic"))],
       "niri": [("shell", "Shell", ("view-app-grid-symbolic",)),
                ("windowrules", "Window Rules",
                 ("window-new-symbolic", "preferences-system-windows-symbolic")),
                ("siderail", "Side Rail", ("view-dual-symbolic", "sidebar-show-symbolic")),
                ("keybinds", "Keybinds", ("input-keyboard-symbolic", "preferences-desktop-keyboard-symbolic"))],
       "network": [("nettools", "Tools", ("network-workgroup-symbolic", "utilities-terminal-symbolic"))],
       "security": [("apparmor", "AppArmor", ("security-high-symbolic", "channel-secure-symbolic")),
                    ("faceauth", "Face Auth", ("camera-web-symbolic",))],
       "hardware": [("firmware", "Firmware", ("software-update-available-symbolic", "application-x-firmware")),
                    ("drives", "Drives", ("drive-harddisk-symbolic", "drive-removable-media-symbolic")),
                    ("battery", "Battery", ("battery-symbolic", "battery-full-symbolic")),
                    ("dgpu", "Run on dGPU", ("video-display-symbolic", "computer-symbolic")),
                    ("scheduler", "CPU Scheduler", ("utilities-system-monitor-symbolic", "cpu-symbolic"))],
       "gaming": [("games", "Games", ("input-gaming-symbolic", "applications-games-symbolic")),
                  ("proton", "Launch Options", ("input-gaming-symbolic",)),
                  ("protonversions", "Proton Versions",
                   ("system-software-install-symbolic", "input-gaming-symbolic")),
                  ("mangohud", "MangoHud", ("utilities-system-monitor-symbolic",))],
       "ai": [("qwen4", "Qwen4", ("applications-science-symbolic", "cpu-symbolic")),
              ("glimmer", "Glimmer", ("applications-science-symbolic", "cpu-symbolic"))],
       "docs": []}

#--- The line under each page in the page list that has no description of its own
NAV_SUBTITLES = {"overview": "Updates, pinned versions, freeing space, versions",
                 "git": "Changes, commits, pull requests",
                 "flatpaks": "Apps nixpkgs doesn't have: get them from Flathub, update them, clean "
                             "up, and switch each one on or off",
                 "backups": "Back up app data",
                 "disabled": "Packages switched off after an update broke them, and whether they "
                             "build again. Turning one back on waits for Apply.",
                 "people": "Who can log in to this computer. Each person picks their own apps by "
                           "opening Omni Settings on their own account.", "packages": "Find packages in nixpkgs",
                 "shell": "DankMaterialShell, the bar, launcher and lock screen niri runs with. "
                          "Each tile opens its settings on that page.",
                 "windowrules": "Pick a window and choose what niri should do with it, or change or "
                                "turn off the config's rules. Changes are yours alone and wait for "
                                "Apply, like any other setting.",
                 "siderail": "The apps on the Mod+A rail: turn one off, reorder them, set a width, "
                             "or add a web page or app of your own. Changes wait for Apply.",
                 "keybinds": "Change a key, turn a keybind off, or add your own. Changes are yours "
                             "alone and wait for Apply, like any other setting.",
                 "nettools": "Check the connection and its speed, and how DNS is resolved",
                 "apparmor": "Each app profile's mode and what it would have blocked since boot. "
                             "Enforcing one waits for Apply.",
                 "firmware": "Firmware for this computer's devices from fwupd, and updates waiting",
                 "drives": "Disks, free space and health. Mounting at startup waits for Apply.",
                 "battery": "Charge, health, and where charging stops",
                 "dgpu": "Apps whose launcher starts them on the NVIDIA GPU. Changes wait for Apply.",
                 "scheduler": "The sched_ext CPU scheduler running now. A switch here lasts until "
                              "the next restart.",
                 "startup": "Variables every program sees, and autostart",
                 "filetypes": "Which app opens one file type",
                 "userpackages": "Packages you added from Search, installed as they come with no "
                                 "settings of their own. Apps with settings made for them are under "
                                 "Default Packages.",
                 "games": "Your Steam games: build each one's launch options and pick its Proton "
                          "version. Changes wait for Apply, and reach Steam once it's closed.",
                 "proton": "Launch options for Steam, Heroic and Lutris. Click one to copy it, or "
                           "pick a game's window for its upscaling option.",
                 "mangohud": "The in-game overlay: what it shows and where. The test window shows "
                             "changes as you make them; games get them after Apply.",
                 "localmodels": "Tune how each local model loads on this computer's GPU, see "
                                "whether it fits, test it, and add models LM Studio downloaded. "
                                "Changes wait for Apply.",
                 "qwen4": "The Qwen4 35B A3B server: 256k or 1M context through EXL3 and TabbyAPI",
                 "glimmer": "The Muse Glimmer 1.5 30B server: EXL3, DFlash2 and vision through TabbyAPI",
                 "protonversions": "The Proton and Wine builds each launcher can run games with. Pick "
                                   "one per game in the launcher, or Steam's default under Settings, "
                                   "Compatibility."}

#--- DMS tabs shown as buttons on the Overview (Shell page under niri), in this order
QUICK = ["display_config", "keybinds", "mouse_touchpad", "theme", "wallpaper", "dankbar_settings",
         "notifications", "network_wifi", "audio"]
HISTORY = 8  # versions the Overview lists

#--- Each section's tab; one not listed goes on System
SECTION_TAB = {"computer": "system", "personal": "system", "opencode": "ai", "cloudai": "ai",
               "localai": "ai", "apps": "packages", "network": "network", "security": "security"}

USER_PACKAGES = ("user", ("userPackages",))
KEYBINDS = ("user", schema.KEYBINDS)
WINDOW_RULES = ("user", schema.WINDOW_RULES)
SIDE_RAIL = ("user", schema.SIDE_RAIL)

STATE_DIR = os.path.join(os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"),
                         "omni-settings")
#--- Which pages and cards are open, kept across launches
UI_STATE = os.path.join(STATE_DIR, "ui.json")
#--- The Apps section's pages, merged into one page of cards
APPS_PAGE = "page:Default Packages"


#--------------------------------------------------------------------#
#-- Shared Helpers
#--------------------------------------------------------------------#
def new_id(domain, path):
    return f"{domain}:{'.'.join(path)}"


def parse_id(key):
    domain, _, dotted = key.partition(":")
    if domain not in ("machine", "user") or not dotted:
        raise ValueError(f"bad setting key: {key}")
    return domain, tuple(dotted.split("."))


def read_ui():
    try:
        with open(UI_STATE) as f:
            data = json.load(f)
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


def shown(setting, value):
    if setting.kind == "bool":
        return "On" if value else "Off"
    if setting.kind == "keybinds":
        return f"{len(value)} keybind{'' if len(value) == 1 else 's'} changed" if value else "Not set"
    if setting.kind == "windowrules":
        return f"{len(value)} window rule{'' if len(value) == 1 else 's'} changed" if value else "Not set"
    if setting.kind == "siderail":
        return f"{len(value)} rail app{'' if len(value) == 1 else 's'} changed" if value else "Not set"
    if setting.kind == "steamgames":
        return f"{len(value)} game{'' if len(value) == 1 else 's'} set" if value else "Not set"
    if setting.kind == "mounts":
        return ", ".join(m["mountPoint"] for m in value) if value else "Not set"
    if setting.kind == "localmodels":
        return f"{len(value)} model{'' if len(value) == 1 else 's'} changed or added" if value else "Not set"
    if isinstance(value, dict):
        if not all(isinstance(v, list) for v in value.values()):
            n = len(value)
            return f"{n} entr{'y' if n == 1 else 'ies'}" if n else "Not set"
        n = sum(len(v) for v in value.values())
        return f"{n} in {len(value)} categor{'y' if len(value) == 1 else 'ies'}" if n else "Not set"
    if value is None and setting.kind == "choice" and "None" in setting.labels:
        return setting.labels["None"]
    if value is None or value == "" or value == []:
        return "Not set"
    if isinstance(value, list):
        return ", ".join(str(v) for v in value)
    return choice_label(setting, value) if setting.kind == "choice" else str(value)


def choice_label(setting, value):
    if str(value) in setting.labels:
        return setting.labels[str(value)]
    if value is None:
        return "None"
    if isinstance(value, int):
        return f"{value} px" if setting.path == ("cursorSize",) else str(value)
    return value[:1].upper() + value[1:]


def in_wheel():
    """From /etc/group, as the helper checks it, not the session's groups,
    which stay as they were at login."""
    try:
        me = pwd.getpwuid(os.getuid())
        return grp.getgrnam("wheel").gr_gid in os.getgrouplist(me.pw_name, me.pw_gid)
    except KeyError:
        return False


def helper():
    return os.path.realpath(HELPER) if os.path.exists(HELPER) else None


def access(cfg, state):
    """(admin, direct): admins write the files themselves when they can; for
    anyone else the root helper writes, and takes only their own app settings."""
    admin = bool(state.resolved["users"][cfg.user].get("admin")) and in_wheel()
    return admin, admin and backend.writable(cfg)


def changes_arg(args):
    """{(domain, path): value} from args' {"key": value} changes."""
    return {parse_id(k): v for k, v in (args.get("changes") or {}).items()}


def loaded(cfg):
    state = backend.load(cfg)
    if cfg.user not in state.resolved["users"]:
        raise backend.SettingsError(f"{cfg.user} isn't listed in machines/{cfg.machine}/settings.nix")
    return state


#--------------------------------------------------------------------#
#-- Commands
#--------------------------------------------------------------------#
def setting_json(cfg, state, s, multi, modules):
    value = state.value(cfg, s, cfg.machine)
    out = {"key": new_id(s.domain, s.path), "kind": s.kind, "title": s.title, "subtitle": s.subtitle,
           "note": s.note, "description": s.description, "icon": s.icon, "glyph": s.glyph,
           "nullable": s.nullable,
           "value": value, "default": s.default, "shown": shown(s, value),
           "defaultShown": shown(s, s.default)}
    if s.kind == "choice":
        out["choices"] = [{"value": c, "label": choice_label(s, c)} for c in s.choices]
        if s.path == ("localAi", "default"):
            # None, or a model turned on; the machine's added ones aren't in s.choices
            on = backend.dig(state.resolved["users"][cfg.user], ("localAi", "models")) or []
            out["choices"] = [{"value": None, "label": choice_label(s, None)}] \
                + [{"value": m, "label": choice_label(s, m) if m in s.choices else m} for m in on]
    if s.kind == "pick":
        out["data"] = s.data
    if s.kind == "list":
        out["options"] = s.options
        # Models this machine adds (localModels.models) can be picked here too
        if s.path == ("localAi", "models"):
            added = (state.resolved.get("localModels") or {}).get("models") or {}
            out["options"] = s.options + [m for m in added if m not in s.options]
        out["ports"] = s.ports
    if ".".join(s.path) in schema.SWITCH_LISTS:
        out["switchList"] = True
    if s.domain == "user" and multi:
        out["overridden"] = state.overridden(s)
        out["elsewhere"] = {m: state.value(cfg, s, m) for m in state.user_machines if m != cfg.machine}
    reset = s.domain == "user" and resetstate.available(s.path)
    if reset:
        out["resettable"] = {"app": reset[0], "file": os.path.basename(reset[1]), "extra": reset[4]}
    if s.path in modules:
        out["module"] = os.path.relpath(modules[s.path], cfg.flake)
    if s.pair:
        out["pair"] = setting_json(cfg, state, s.pair, multi, modules)
    return out


def shell_categories(shell):
    """The Shell page's categories, each and its links in dms.LINKS order."""
    rank = {link.tab: i for i, link in enumerate(dms.LINKS)}
    cats = [{"title": t, "links": sorted(ls, key=lambda j: rank.get(j["tab"], len(rank)))}
            for t, ls in shell.items()]
    return sorted(cats, key=lambda c: rank.get(c["links"][0]["tab"], len(rank)))


def app_card(page, pid, groups):
    """One Apps page as a card on the Default Packages page; its template groups
    become headings inside it (each setting's `sub`) when they all have a name,
    and a CHIPS group shows as chips under `chipTitle` instead of as rows."""
    chips = [g for g in groups if g["chips"]]
    rows = [g for g in groups if not g["chips"]]
    named = len(rows) > 1 and all(g["title"] for g in rows)
    settings = [dict(s, sub=g["title"] if named else "") for g in rows for s in g["settings"]]
    return {"title": page.title, "description": page.description, "collapsed": True,
            "locked": any(g["locked"] for g in groups), "icon": [page.icon, schema.FALLBACK_ICON],
            "card": pid, "settings": settings,
            "chipTitle": chips[0]["title"] if chips else "",
            "chipSettings": [s for g in chips for s in g["settings"]],
            "links": [l for g in groups for l in g["links"]]}


def shows(key, wm, cfg=None):
    """Whether a TOP page applies to this computer."""
    if key == "disabled":
        return bool(cfg and updatestate.disabled_names(cfg.flake))
    if key == "shell":
        return wm == "niri"
    if key == "battery":
        return bool(hardwarestate.batteries())
    if key == "dgpu":
        return hardwarestate.has_offload()
    if key == "mangohud":
        return bool(shutil.which("mangohud"))
    if key == "qwen4":
        return bool(shutil.which("qwen4"))
    if key == "glimmer":
        return bool(shutil.which("glimmer"))
    if key == "scheduler":
        return hardwarestate.scx_unit() is not None
    if key == "apparmor":
        return securitystate.profiles() is not None
    if key == "localmodels":
        return bool(os.environ.get("OMNI_SETTINGS_LLAMA_SERVER"))
    return True


def cmd_load(cfg, _args):
    """Everything the generated pages need, from one read of the settings."""
    state = loaded(cfg)
    admin, direct = access(cfg, state)
    wm = state.resolved.get("windowManager", "")
    multi = len(state.user_machines) > 1
    modules = backend.toggle_modules(cfg.flake)
    section_tab = dict(SECTION_TAB, **({"desktop": "niri"} if wm == "niri" else {}))

    nav = {tab: [] for tab, _ in TABS}
    for tab, _ in TABS:
        items = [{"id": key, "title": title, "icon": list(icons), "custom": True,
                  "subtitle": NAV_SUBTITLES.get(key, "")}
                 for key, title, icons in TOP[tab] if shows(key, wm, cfg)]
        if items:
            nav[tab].append({"id": "", "title": "", "items": items})
    pages, by_section = {}, {key: [] for key, _ in schema.SECTIONS}
    apps_groups = []
    # Under niri every DMS link moves to the Shell page, in categories (shellLinks),
    # except those on a page of a tab of its own (Network's Connections)
    shell_links = wm == "niri"
    shell = {}
    for page in state.pages:
        if page.section in ("userpkgs", "keybinds", "windowrules", "siderail", "startup", "filetypes",
                            "dgpu", "drives", "games", "localmodels", "backupsettings"):
            continue
        pid = schema.TOP_PAGES[page.title] if page.section == "top" else f"page:{page.title}"
        groups = []
        for g in page.groups:
            links = [{"tab": l.tab, "title": l.title, "subtitle": l.subtitle, "icon": l.icon} for l in g.links]
            if shell_links and page.section not in ("network", "security"):
                for l, j in zip(g.links, links):
                    shell.setdefault(l.group or l.page, []).append(j)
                if not g.settings:
                    continue
                links = []
            locked = not direct and any(s.domain == "machine" for s in g.settings)
            groups.append({"title": g.title, "description": g.description, "locked": locked,
                           "collapsed": (page.title, g.title) in schema.COLLAPSED,
                           "chips": (page.title, g.title) in schema.CHIPS,
                           "icon": schema.COLLAPSED.get((page.title, g.title), ""),
                           "settings": [setting_json(cfg, state, s, multi, modules) for s in g.settings],
                           "links": links})
        if not groups:
            continue
        if page.section == "apps" or page.section not in by_section and page.section != "top":
            apps_groups.append(app_card(page, pid, groups))
            continue
        has_user = any(s.domain == "user" for g in page.groups for s in g.settings)
        pages[pid] = {"id": pid, "title": page.title, "description": page.description,
                      "icon": [page.icon, schema.FALLBACK_ICON], "intro": schema.PAGE_INTROS.get(page.title, ""),
                      "changeFor": multi and has_user, "groups": groups}
        if page.section != "top":
            by_section.get(page.section, by_section["apps"]).append(
                {"id": pid, "title": page.title, "icon": [page.icon, schema.FALLBACK_ICON]})
    if apps_groups:
        pages[APPS_PAGE] = {"id": APPS_PAGE, "title": "Default Packages", "description": "",
                            "icon": ["package-x-generic-symbolic"], "intro": "",
                            "changeFor": multi, "groups": apps_groups}
        by_section["apps"].append({"id": APPS_PAGE, "title": "Default Packages",
                                   "icon": ["package-x-generic-symbolic"]})
    startup = [s for p in state.pages for g in p.groups for s in g.settings
               if (s.domain, s.path) in (("user", ("env",)), ("user", ("autostart",)))]
    mime_types = next((s for p in state.pages for g in p.groups for s in g.settings
                       if (s.domain, s.path) == ("user", ("mimeTypes",))), None)
    backup_settings = {s.path[1]: s for p in state.pages for g in p.groups for s in g.settings
                       if s.domain == "user" and s.path[0] == "backups"}
    steam_games = next((s for p in state.pages for g in p.groups for s in g.settings
                        if (s.domain, s.path) == ("user", schema.STEAM_GAMES)), None)
    drive_mounts = next((s for p in state.pages for g in p.groups for s in g.settings
                         if (s.domain, s.path) == ("machine", schema.DRIVE_MOUNTS)), None)
    gpu_offload = next((s for p in state.pages for g in p.groups for s in g.settings
                        if (s.domain, s.path) == ("user", ("gpuOffload",))), None)
    local_models = {s.path[-1]: setting_json(cfg, state, s, multi, modules) for s in schema.flat(state.pages)
                    if s.domain == "machine" and s.path[0] == "localModels"}
    if shows("localmodels", wm, cfg):
        # After the server page, before the models it serves
        items = by_section["localai"]
        server = next((i for i, item in enumerate(items) if item["id"] == "page:Server"), -1)
        items.insert(server + 1, {"id": "localmodels", "title": "Tuning",
                                  "icon": ["applications-engineering-symbolic", "cpu-symbolic"],
                                  "subtitle": NAV_SUBTITLES["localmodels"]})
    if startup:
        by_section["personal"].append({"id": "startup", "title": "Startup",
                                       "icon": ["system-run-symbolic"],
                                       "subtitle": NAV_SUBTITLES["startup"]})
    if mime_types:
        by_section["personal"].append({"id": "filetypes", "title": "File Types",
                                       "icon": ["text-x-generic-symbolic"],
                                       "subtitle": NAV_SUBTITLES["filetypes"]})
    for key, title in schema.SECTIONS:
        if by_section[key]:
            nav[section_tab.get(key, "system")].append({"id": key, "title": title, "items": by_section[key]})
    user_packages = next((s for p in state.pages for g in p.groups for s in g.settings
                          if (s.domain, s.path) == USER_PACKAGES), None)
    if user_packages:
        # First after Search, above Default Packages
        top = sum(1 for g in nav["packages"] if g["id"] == "")
        nav["packages"].insert(top, {"id": "userpkgs", "title": "User Packages",
                                "items": [{"id": "userpackages", "title": "All",
                                           "subtitle": NAV_SUBTITLES["userpackages"],
                                           "icon": ["package-x-generic-symbolic"], "custom": True}]})
    keybinds = next((s for p in state.pages for g in p.groups for s in g.settings
                     if (s.domain, s.path) == KEYBINDS), None)
    window_rules = next((s for p in state.pages for g in p.groups for s in g.settings
                         if (s.domain, s.path) == WINDOW_RULES), None)
    side_rail = next((s for p in state.pages for g in p.groups for s in g.settings
                      if (s.domain, s.path) == SIDE_RAIL), None)
    guides = [{"id": d.key, "title": d.title, "icon": ["help-browser-symbolic"], "custom": True}
              for d in docstate.guide_docs(cfg.flake)]
    if guides:
        nav["docs"].append({"id": "guides", "title": "Guides", "items": guides})
    game_docs = [{"id": d.key, "title": d.title, "icon": ["input-gaming-symbolic"], "custom": True}
                 for d in docstate.game_docs(cfg.flake)]
    if game_docs:
        nav["docs"].append({"id": "gaming", "title": "Gaming", "items": game_docs})

    new = [{"key": new_id(d, p), "value": v} for d, p, v in state.new
           if (d == "user" or direct)
           and any(s.domain == d and s.path == p for s in schema.flat(state.pages))]
    banner = ""
    if not helper():
        banner = "The Omni Settings helper isn't installed, so changes can't be applied"
    elif admin and not direct:
        banner = f"You can't edit the files in {cfg.flake}"
    return {"machine": cfg.machine, "user": cfg.user, "flake": cfg.flake, "wm": wm,
            "admin": admin, "direct": direct, "canApply": bool(helper()) and (direct or not admin),
            "banner": banner, "userMachines": state.user_machines,
            "tabs": [{"id": t, "title": title, "icon": list(TAB_ICONS[t])} for t, title in TABS],
            "nav": nav, "pages": pages, "whatsNew": new, "ui": read_ui(), "quick": QUICK,
            "shellLinks": shell_categories(shell),
            "userPackages": user_packages and setting_json(cfg, state, user_packages, multi, modules),
            "keybinds": keybinds and setting_json(cfg, state, keybinds, multi, modules),
            "windowRules": window_rules and setting_json(cfg, state, window_rules, multi, modules),
            "sideRail": side_rail and setting_json(cfg, state, side_rail, multi, modules),
            "env": next((setting_json(cfg, state, s, multi, modules) for s in startup
                         if s.path == ("env",)), None),
            "autostart": next((setting_json(cfg, state, s, multi, modules) for s in startup
                               if s.path == ("autostart",)), None),
            "mimeTypes": mime_types and setting_json(cfg, state, mime_types, multi, modules),
            "backupSettings": {name: setting_json(cfg, state, s, multi, modules)
                               for name, s in backup_settings.items()},
            "driveMounts": drive_mounts and setting_json(cfg, state, drive_mounts, multi, modules),
            "gpuOffload": gpu_offload and setting_json(cfg, state, gpu_offload, multi, modules),
            "steamGames": steam_games and setting_json(cfg, state, steam_games, multi, modules),
            "localModels": local_models or None,
            "starter": packagestate.STARTER,
            "dmsSearch": [{"label": e.label, "description": e.description, "keywords": e.keywords,
                           "tab": e.link.tab, "page": e.link.page} for e in state.dms_entries]}


def cmd_list(_cfg, args):
    """A data list for kind "pick" settings (DATA_CHOICES): timezones, locales…"""
    if args.get("name") not in set(schema.DATA_CHOICES.values()):
        raise ValueError("unknown list")
    return [{"value": v, "label": label} for v, label in backend.data_list(args["name"])]


def cmd_mime_apps(_cfg, _args):
    """The apps installed here, for the File Types page."""
    return mimeapps.apps()


#--------------------------------------------------------------------#
#-- Tuning
#--------------------------------------------------------------------#
def local_models_arg(cfg, args):
    """The page's localModels value, pending changes included, else this machine's."""
    value = args.get("localModels")
    if not isinstance(value, dict):
        value = loaded(cfg).resolved.get("localModels") or {}
    backend = value.get("backend") or (loaded(cfg).resolved.get("localModels") or {}).get("backend")
    localmodelstate.use_backend(backend)  # which GPU's memory the page reads
    return {"profile": value.get("profile"), "models": value.get("models") or {}, "backend": backend}


def local_model(cfg, args):
    """(local models setting, profiles, id, entry, file) for args.id."""
    lm = local_models_arg(cfg, args)
    profs = localmodelstate.profiles(cfg.flake)
    entry = localmodelstate.entries(cfg.flake, lm).get(args.get("id"))
    if not entry:
        raise ValueError(f"no model {args.get('id')}")
    path = localmodelstate.find_file(entry)
    if not path:
        raise ValueError(f"{entry.get('name', args.get('id'))} isn't downloaded: no "
                         f"{entry.get('match')} in ~/.lmstudio/models/{entry.get('dir')}")
    return lm, profs, args["id"], entry, path


def cmd_local_models(cfg, args):
    """The page: the GPU, the profiles, every model with its tuning, and the
    files LM Studio downloaded."""
    lm = local_models_arg(cfg, args)
    profs = localmodelstate.profiles(cfg.flake)
    card = localmodelstate.gpu(profs)
    entries = localmodelstate.entries(cfg.flake, lm)
    profile = lm["profile"]
    knows = localmodelstate.architectures(os.environ.get("OMNI_SETTINGS_LLAMA_SERVER"))
    models = []
    for mid, entry in entries.items():
        own = lm["models"].get(mid) or {}
        t = localmodelstate.effective(entry, profile, profs, own)
        path = localmodelstate.find_file(entry)
        arch = localmodelstate.arch_of(path) if path else ""
        models.append({"id": mid, "name": entry.get("name", mid),
                       "dir": entry.get("dir", ""), "match": entry.get("match", ""),
                       "added": mid in lm["models"] and "dir" in own, "own": own,
                       "measured": localmodelstate.measured(entry, profile, profs),
                       "effective": t, "context": entry.get("context", 32768),
                       "cache": entry.get("cache") or "q8_0",
                       "flags": localmodelstate.flags(t, profile, profs) + list(entry.get("args") or []),
                       "lastTest": localmodelstate.last_test(mid, t),
                       "arch": arch, "supported": knows(arch) if knows else True,
                       "mmproj": entry.get("mmproj") or "",
                       "visionFiles": localmodelstate.vision_files(entry),
                       "mtp": entry.get("mtp") or "",
                       "mtpFiles": localmodelstate.mtp_files(entry),
                       "file": path and os.path.basename(path),
                       "bytes": path and localmodelstate.size_of(path)})
    return {"gpu": card, "profile": profile,
            "profiles": [{"id": k, "name": v.get("name", k), "memory": v.get("memory"),
                          "note": v.get("note", "")} for k, v in profs.items()],
            "models": models,
            "files": localmodelstate.scan({**(localmodelstate.catalog(cfg.flake).get("edit") or {}),
                                           **entries}, knows),
            "canTest": bool(os.environ.get("OMNI_SETTINGS_LLAMA_SERVER"))}


def cmd_local_model_estimate(cfg, args):
    """How a model's tuning fits (args.id, args.localModels), and the presets."""
    lm, profs, mid, entry, path = local_model(cfg, args)
    profile = lm["profile"]
    card = localmodelstate.gpu(profs)
    t = localmodelstate.effective(entry, profile, profs, lm["models"].get(mid))
    vision = localmodelstate.find_vision(entry)
    mtp = localmodelstate.find_mtp(entry)
    sized = {**t, "_vision": localmodelstate.size_of(vision) if vision else 0,
             "_mtp": localmodelstate.size_of(mtp) if mtp else 0}
    try:
        out = localmodelstate.estimate(path, sized, card, profile, profs)
        out["presets"] = localmodelstate.presets(path, sized, card, profile, profs, entry)
        out["lastTest"] = localmodelstate.last_test(mid, t)
        out["quality"] = localmodelstate.last_quality(mid)
    except (OSError, ValueError, KeyError) as e:
        raise ValueError(f"Couldn't read {os.path.basename(path)}: {e}") from None
    return out


def cmd_local_model_test(cfg, args):
    """Loads the model with its tuning in llama-server, progress on stderr, and
    returns what it used and how fast it ran."""
    lm, profs, mid, entry, path = local_model(cfg, args)
    t = localmodelstate.effective(entry, lm["profile"], profs, lm["models"].get(mid))
    result = localmodelstate.test(os.environ.get("OMNI_SETTINGS_LLAMA_SERVER"), path, t, entry,
                                  lm["profile"], profs)
    localmodelstate.remember(mid, t, result)
    return result


def cmd_local_model_auto_tune(cfg, args):
    """Searches for the model's best tuning by loading it repeatedly (args.goal
    "speed" or "context", args.minRate for "context"); progress on stderr. Stop
    sends SIGTERM, which unwinds so llama-server is stopped too."""
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(143))
    lm, profs, mid, entry, path = local_model(cfg, args)
    profile = lm["profile"]
    server = os.environ.get("OMNI_SETTINGS_LLAMA_SERVER")
    base = localmodelstate.effective(entry, profile, profs, lm["models"].get(mid))
    card = localmodelstate.gpu(profs)
    localmodelstate.runnable(server, path)
    localmodelstate.unload_swap()
    caches = None
    #--- args.cache "quality": smaller context caches the quality check passes too,
    #--- running the check first when this model has none
    if args.get("cache") == "quality":
        checked = localmodelstate.last_quality(mid)
        if not checked:
            try:
                checked = localmodelstate.quality(server, path, base, cfg.flake)
            except localmodelstate.TooBig as e:
                raise ValueError(str(e)) from None
            localmodelstate.remember_quality(mid, checked)
        caches = localmodelstate.passing_caches(base.get("cache", "q8_0"), checked,
                                                float(args.get("kldLimit") or 0.01))
    try:
        out = localmodelstate.autotune(server, path, entry, base, args.get("goal") or "speed",
                                       float(args.get("minRate") or 20), card, profile, profs, caches)
    except localmodelstate.TooBig as e:
        raise ValueError(str(e)) from None
    localmodelstate.remember(mid, localmodelstate.effective(entry, profile, profs, out["best"]), out["result"])
    return out


def cmd_local_model_quality(cfg, args):
    """Scores the smaller context caches against full precision (llama-perplexity's
    KL divergence), progress on stderr; saved per model."""
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(143))
    lm, profs, mid, entry, path = local_model(cfg, args)
    t = localmodelstate.effective(entry, lm["profile"], profs, lm["models"].get(mid))
    server = os.environ.get("OMNI_SETTINGS_LLAMA_SERVER")
    localmodelstate.runnable(server, path)
    localmodelstate.unload_swap()
    try:
        out = localmodelstate.quality(server, path, t, cfg.flake)
    except localmodelstate.TooBig as e:
        raise ValueError(f"{e}\n\nLower Layers on the GPU or raise Experts in RAM, then check again.") from None
    localmodelstate.remember_quality(mid, out)
    return localmodelstate.last_quality(mid)


def cmd_firmware(_cfg, args):
    """The Firmware page: every device and the updates waiting."""
    try:
        return hardwarestate.firmware(fresh=bool(args.get("fresh")), refresh=bool(args.get("refresh")))
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e)) from e


def cmd_firmware_summary(_cfg, _args):
    """How many firmware updates wait, for the page list."""
    try:
        return len(hardwarestate.updates())
    except (RuntimeError, OSError, subprocess.TimeoutExpired):
        return 0


def cmd_drives(_cfg, _args):
    """The Drives page: disks, volumes and health."""
    try:
        return drivestate.drives()
    except (RuntimeError, OSError, ValueError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e)) from e


def cmd_drive_mount(_cfg, args):
    """Mounts ({mount: true}) or unmounts a volume by its device path."""
    return drivestate.act(args.get("path"), args.get("mount") is True)


def cmd_battery(_cfg, _args):
    return hardwarestate.battery()


def cmd_face_auth(_cfg, _args):
    return facestate.state()


def cmd_scheduler(_cfg, _args):
    return hardwarestate.scheduler()


def cmd_split_command(_cfg, args):
    """An autostart command line as niri's argv list, quoted words kept whole."""
    text = str(args.get("text") or "").strip()
    if not text:
        raise ValueError("type a command")
    try:
        return shlex.split(text)
    except ValueError as e:
        raise ValueError(f"Can't read that command: {e}") from None


def cmd_review(cfg, args):
    """Each change as before -> after, and the lines it changes in each file.
    args: changes, machine (the Change For pick; null for all computers)."""
    state = loaded(cfg)
    settings = {(s.domain, s.path): s for s in schema.flat(state.pages)}
    changes, machine = changes_arg(args), args.get("machine", cfg.machine)
    lines = []
    for key, value in changes.items():
        s = settings.get(key)
        if s is None:
            raise ValueError(f"unknown setting: {new_id(*key)}")
        lines.append({"key": new_id(*key), "title": s.title, "icon": s.icon,
                      "before": shown(s, state.value(cfg, s, machine or cfg.machine)),
                      "after": shown(s, value)})
    files = []
    try:
        edits = backend.render(cfg, changes, machine, state.user_machines)
    except (OSError, nixfile.NixError):
        edits = {}
    for path, (old, new) in edits.items():
        diff = list(difflib.unified_diff(old.splitlines(), new.splitlines(), lineterm="", n=1))[2:]
        files.append({"file": os.path.relpath(path, cfg.flake), "diff": diff,
                      "added": sum(1 for d in diff if d.startswith("+")),
                      "removed": sum(1 for d in diff if d.startswith("-"))})
    return {"changes": lines, "files": files}


def cmd_save(cfg, args):
    """Writes the changes without a rebuild, for an admin who can edit the files:
    another machine's block, which applies when that machine rebuilds. args as
    for review."""
    state = loaded(cfg)
    if not access(cfg, state)[1]:
        raise PermissionError("only an admin who can edit the files saves without a rebuild")
    backend.write(cfg, state, changes_arg(args), args.get("machine", cfg.machine), state.user_machines)
    return True


def cmd_saveUi(_cfg, args):
    """Keeps the pages and cards shut (args.closedPages, args.closed); both start open."""
    data = {k: sorted(set(args.get(k) or [])) for k in ("closedPages", "closed")}
    os.makedirs(STATE_DIR, exist_ok=True)
    with open(UI_STATE, "w") as f:
        json.dump(data, f)
    return data


def cmd_stale(cfg, _args):
    """Settings the templates dropped, which stop the files evaluating."""
    direct = in_wheel() and backend.writable(cfg)
    stale = backend.stale_settings(cfg, everyone=direct)
    return {"machine": cfg.machine, "direct": direct, "helper": bool(helper()),
            "items": [{"where": w, "user": u, "key": ".".join(p), "mine": direct or w != "machine"}
                      for w, u, p in stale]}


def cmd_remove_stale(cfg, _args):
    """Removes them all for an admin who can write the files; anyone else asks
    the helper ({"clean": true}), which is a job."""
    if not (in_wheel() and backend.writable(cfg)):
        raise PermissionError("only an admin who can edit the files removes these directly")
    backend.remove_stale(cfg, backend.stale_settings(cfg, everyone=True))
    return True


#--------------------------------------------------------------------#
#-- Overview
#--------------------------------------------------------------------#
def cmd_overview(cfg, _args):
    """What this computer runs, the versions it can switch to, the clean-up's
    plan and the last failed run."""
    import jobs  # jobs.py imports this module
    i = system.info(cfg.flake)
    running, booted, default = (os.path.realpath(p) for p in
                                (closure.CURRENT, closure.BOOTED, closure.SYSTEM_PROFILE))
    policy = system.clean_policy()
    doomed = sorted(g.number for g in system.to_delete(i.generations, policy))
    failed = jobs.last_failed()
    free, total = i.disk
    return {"hostname": i.hostname, "pretty": i.pretty, "kernel": i.kernel, "generation": i.generation,
            "pending": i.pending, "newKernel": i.new_kernel, "updated": i.updated,
            "diskFree": free, "diskTotal": total,
            "generations": [{"number": g.number, "when": g.when, "version": g.version, "kernel": g.kernel,
                             "path": g.path, "running": g.path == running, "booted": g.path == booted,
                             "next": g.path == default} for g in i.generations[:HISTORY]],
            "cleanUp": {"total": len(i.generations), "doomed": doomed, "keep": policy.keep,
                        "since": policy.since_text, "schedule": policy.schedule},
            "lastFailed": dict(zip(("title", "when", "heading", "reason"), failed[:4])) if failed else None}


def cmd_freed(_cfg, _args):
    """Bytes only the generations a clean-up deletes use; slow, so asked for apart."""
    gens = closure.generations()
    doomed = system.to_delete(gens, system.clean_policy())
    return system.freed_estimate(doomed, [g for g in gens if g not in doomed]) if doomed else 0


def cmd_status(_cfg, _args):
    """What the header shows: this computer, its NixOS release, kernel and running version,
    and whether Resources is installed for the CPU and RAM graphs to open."""
    running = os.path.realpath(closure.CURRENT)
    generation = next((g.number for g in closure.generations() if g.path == running), 0)
    return {"hostname": socket.gethostname(), "release": system.os_release().split(" (")[0],
            "kernel": platform.release(), "generation": generation,
            "monitor": shutil.which("resources") is not None}


def cmd_usage(_cfg, _args):
    """CPU time counters (the header works out the load between two calls), memory and
    the root disk, in bytes."""
    with open("/proc/stat") as f:
        ticks = [int(n) for n in f.readline().split()[1:9]]
    mem = {}
    with open("/proc/meminfo") as f:
        for line in f:
            key, value = line.split(":", 1)
            mem[key] = int(value.split()[0]) * 1024
    disk = shutil.disk_usage("/")
    with open("/proc/uptime") as f:
        uptime = float(f.read().split()[0])
    return {"cpuTotal": sum(ticks), "cpuIdle": ticks[3] + ticks[4],
            "memTotal": mem["MemTotal"], "memUsed": mem["MemTotal"] - mem["MemAvailable"],
            "diskTotal": disk.total, "diskUsed": disk.used, "diskFree": disk.free,
            "uptime": int(uptime)}


def cmd_check_updates(cfg, _args):
    """The newest version of each flake input, locked into a separate file the
    update job takes as args.lock; flake.lock stays as it is."""
    lock, changes = system.check_updates(cfg.flake)
    return {"lock": lock, "changes": [{"name": c.name, "old": c.old, "new": c.new, "link": c.link,
                                       "repo": c.repo, "before": c.before, "after": c.after}
                                      for c in changes]}


def cmd_changelog(cfg, args):
    """What one of those sources says changed between its two versions."""
    return changelog.notes(args.get("repo", ""), args.get("before", ""), args.get("after", ""),
                           args.get("old") or 0, args.get("new") or 0)


def cmd_compare(_cfg, args):
    """What switching from the running system to generation args.number changes."""
    gen = next((g for g in closure.generations() if g.number == args.get("number")), None)
    if gen is None:
        raise ValueError("no such version")
    return closure.diff(closure.CURRENT, gen.path).as_json()


def cmd_failed_log(_cfg, _args):
    import jobs
    failed = jobs.last_failed()
    return dict(zip(("title", "when", "heading", "reason", "log", "errors"), failed)) if failed else None


def cmd_forget_failed(_cfg, _args):
    import jobs
    for path in (jobs.FAILED_LOG, jobs.FAILED_ERRORS):
        try:
            os.remove(path)
        except FileNotFoundError:
            pass
    return True


#--------------------------------------------------------------------#
#-- Git
#--------------------------------------------------------------------#
def commit_json(c):
    short, full, subject, author, stamp = c
    return {"short": short, "hash": full, "subject": subject, "author": author, "when": int(stamp)}


def cmd_git(cfg, args):
    """Where the config repo stands; args.force for Refresh (gitstate.remote
    limits how often it fetches and calls GitHub), args.cached to skip any fetch."""
    repo = gitstate.github_repo(cfg.flake)
    fetch_err, prs, pr_err, limited = gitstate.remote(cfg.flake, repo, bool(args.get("force")),
                                                      bool(args.get("cached")))
    try:
        status, upstream, changed, outgoing, incoming, recent, fetched, total = gitstate.snapshot(cfg.flake)
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(f"Couldn't read the repo: {e}")
    files = [{"path": line[3:], "state": gitstate.STATES.get(line[:2].strip()[:1], line[:2].strip())}
             for line in changed[:gitstate.MAX_FILES]]
    return {"repo": repo, "branch": status.branch, "upstream": upstream, "fetched": fetched,
            "fetchErr": fetch_err, "changed": files, "moreChanged": max(0, len(changed) - gitstate.MAX_FILES),
            "total": total,
            "outgoing": [commit_json(c) for c in outgoing], "incoming": [commit_json(c) for c in incoming],
            "recent": [commit_json(c) for c in recent],
            "prs": None if prs is None else [
                {"number": p.get("number"), "title": p.get("title", ""), "url": p.get("html_url", ""),
                 "author": (p.get("user") or {}).get("login", "?"), "branch": (p.get("head") or {}).get("label", ""),
                 "updated": gitstate.iso_epoch(p.get("updated_at")), "draft": bool(p.get("draft"))}
                for p in prs],
            "prErr": pr_err, "limited": limited, "backup": gitstate.backup_url(cfg.flake)}


def cmd_set_backup(cfg, args):
    """Sets (or with an empty url, clears) the repo this clone backs up to."""
    if access(cfg, loaded(cfg)) != (True, True):
        raise ValueError("Only an admin can set where the config backs up to")
    try:
        return gitstate.set_backup(cfg.flake, cfg.machine, [f"machines/{cfg.machine}", f"users/{cfg.user}"],
                                   (args.get("url") or "").strip())
    except gitstate.PullError as e:
        raise ValueError(str(e))


def cmd_git_summary(cfg, _args):
    """The counts the page list shows beside Git."""
    try:
        return gitstate.summary(cfg.flake)
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e))


def cmd_summaries(cfg, _args):
    """What collapsed custom pages say under their title, from cached or quick reads only."""
    up = updatestate.run(cfg, cached_only=True)
    rows = updatestate.counted(cfg, up["rows"])
    state = loaded(cfg)
    user = state.resolved["users"][cfg.user]
    # Days old once past the machine's maintenance.updateReminderDays, else 0
    remind = (state.resolved.get("maintenance") or {}).get("updateReminderDays", 30)
    try:
        lock = system.lock_nodes(os.path.join(cfg.flake, "flake.lock"))
        age = int((time.time() - lock["nixpkgs"]["locked"]["lastModified"]) // 86400)
    except (OSError, KeyError, ValueError):
        age = 0
    base = os.path.join(backupstate.ROOT, socket.gethostname())
    backups = [{"title": k[1], "last": backupstate.newest(os.path.join(base, k[4]))}
               for k in backupstate.kinds(user)]
    return {"updates": None if up["checked"] is None else {
                "upstream": sum(r["status"] == "update" and r["kind"] != "disabled" for r in rows),
                "fixed": sum(r["status"] == "update" and r["kind"] == "disabled" for r in rows)},
            "backups": backups,
            "updateDue": age if remind and age >= remind else 0}


#--------------------------------------------------------------------#
#-- Flatpaks
#--------------------------------------------------------------------#
def ref_json(lst, ref):
    return dict(dataclasses.asdict(ref), key=ref.key, bundle=lst.bundle(ref))


def cmd_flatpaks(_cfg, _args):
    """The apps and runtimes installed and the apps switched off here."""
    if flatpakstate.binary() is None:
        return {"installed": False}
    lst = flatpakstate.listing()
    have = {r.ref for r in lst.runtimes}
    return {"installed": True, "flatseal": any(a.id == flatpakstate.FLATSEAL for a in lst.apps),
            "apps": [dict(ref_json(lst, a), missing=bool(a.runtime and a.runtime not in have)) for a in lst.apps],
            "off": [ref_json(lst, a) for a in lst.off],
            "runtimes": [ref_json(lst, r) for r in lst.runtimes],
            "runtimeBytes": sum(flatpakstate.size_bytes(r.size) for r in lst.runtimes)}


def cmd_flatpak_updates(_cfg, _args):
    """The names of the apps and runtimes with a newer version."""
    try:
        return flatpakstate.updates(flatpakstate.listing().installations())
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e))


def run_streamed(commands):
    """Runs `commands` in turn, each output line to stderr for the front end's
    progress; stops at the first that fails. Returns (ok, last lines)."""
    tail = []
    for command in commands:
        proc = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                stdin=subprocess.DEVNULL)
        buffer = b""
        while chunk := proc.stdout.read1(65536):
            *lines, buffer = (buffer + chunk).replace(b"\r", b"\n").split(b"\n")
            for raw in lines:
                line = flatpakstate.clean(raw.decode(errors="replace"))
                if line:
                    tail = (tail + [line])[-20:]
                    print(line, file=sys.stderr, flush=True)
        if proc.wait() != 0:
            return False, tail
    return True, tail


def cmd_flatpak_run(_cfg, args):
    """One Flatpak action, its progress on stderr: uninstall, install (an app
    switched off here), runtime (an app's missing runtime), update, unused,
    repair or flathub (args.id, from Flathub into the user's installation).
    args.key names the app as "<installation>:<id>"."""
    lst, action = flatpakstate.listing(), args.get("action")
    apps = {a.key: a for a in lst.apps}
    off = {a.key: a for a in lst.off}
    ref = apps.get(args.get("key")) or off.get(args.get("key"))
    if action == "flathub":
        app_id = args.get("id") or ""
        if not flatpakstate.APP_ID.match(app_id):
            raise ValueError("that isn't a Flatpak app ID")
        ok, tail = run_streamed(flatpakstate.install_flathub(app_id))
        if not ok:
            raise ValueError(f"Couldn't install {app_id}\n\n" + ("\n".join(tail[-6:]) or "Flatpak didn't say why."))
        flatpakstate.forget(f"user:{app_id}")
        return f"{args.get('name') or app_id} installed"
    if action in ("uninstall", "runtime") and args.get("key") not in apps:
        raise ValueError("that app isn't installed")
    if action == "install" and args.get("key") not in off:
        raise ValueError("that app isn't switched off here")
    if action == "uninstall":
        commands, failed = flatpakstate.uninstall(ref), f"Couldn't uninstall {ref.name}"
    elif action == "install":
        if lst.bundle(ref):
            raise ValueError(f"Install {ref.name} again from the file it came from")
        commands, failed = flatpakstate.reinstall(ref), f"Couldn't install {ref.name}"
    elif action == "runtime":
        remote = flatpakstate.runtime_source(lst, ref)
        if remote is None:
            raise ValueError(f"No source to install {ref.runtime} from")
        commands, failed = flatpakstate.install_runtime(ref, remote), "Couldn't install the runtime"
    elif action == "update":
        commands, failed = flatpakstate.update_all(lst), "Couldn't update"
    elif action == "unused":
        commands, failed = flatpakstate.remove_unused(lst), "Couldn't remove the unused runtimes"
    elif action == "repair":
        commands, failed = flatpakstate.repair(lst), "Couldn't finish the repair"
    else:
        raise ValueError(f"unknown action: {action}")
    ok, tail = run_streamed(commands)
    if not ok:
        raise ValueError(f"{failed}\n\n" + ("\n".join(tail[-6:]) or "Flatpak didn't say why."))
    if action == "uninstall":
        if not lst.bundle(ref):
            flatpakstate.mark_off(ref)
        return f"{ref.name} uninstalled"
    if action == "install":
        flatpakstate.forget(ref.key)
        return f"{ref.name} installed"
    if action == "unused":
        # Each installation with nothing to remove says so
        nothing = sum("Nothing unused" in line for line in tail) >= len(commands)
        return "Nothing unused to remove" if nothing else "Unused runtimes removed"
    if action == "runtime":
        return f"{ref.name} can start now"
    return {"update": "Flatpaks updated", "repair": "Repair finished"}[action]


def cmd_flatpak_search(_cfg, args):
    """Flathub apps matching args.text: the first 50 and how many in all, each
    marked when it's installed already."""
    text = (args.get("text") or "").strip()
    if len(text) < 2:
        return {"results": [], "count": 0}
    try:
        found = flatpakstate.search(text)
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e))
    have = {a.id for a in flatpakstate.listing().apps}
    q = text.lower()
    found.sort(key=lambda r: (r["name"].lower() != q, not r["name"].lower().startswith(q)))
    return {"results": [dict(r, installed=r["id"] in have) for r in found[:50]], "count": len(found)}


def cmd_flatpak_forget(_cfg, args):
    """Takes an app switched off here off the list."""
    flatpakstate.forget(args.get("key", ""))
    return True


def cmd_flatseal(_cfg, args):
    """Opens Flatseal, on one app's page with args.app (its `show` action takes
    an app id); starts it first when it isn't running."""
    call = ["busctl", "--user", "call", flatpakstate.FLATSEAL, "/com/github/tchx84/Flatseal",
            "org.gtk.Actions", "Activate", "sava{sv}", "show", "1", "s", args.get("app", ""), "0"]
    if args.get("app") and subprocess.run(call, capture_output=True, timeout=10).returncode == 0:
        return True
    subprocess.Popen(["flatpak", "run", flatpakstate.FLATSEAL], stdout=subprocess.DEVNULL,
                     stderr=subprocess.DEVNULL, start_new_session=True)
    if args.get("app"):
        # Its bus name shows up once it has started
        for _ in range(40):
            time.sleep(0.5)
            if subprocess.run(call, capture_output=True, timeout=10).returncode == 0:
                break
    return True


MANGOHUD_APPLIED = os.path.expanduser("~/.config/MangoHud/MangoHud.conf")


def mangohud_preview_path():
    return os.path.join(system.runtime_dir(), "mangohud-preview.conf")


def cmd_mangohud_preview(_cfg, args):
    """Writes the overlay as the page's values set it, pending changes too, to the
    file the test window reads; MangoHud reloads it when it changes. Keep in step
    with what gaming/default.nix writes."""
    hud, items = args.get("hud") or {}, args.get("items") or []
    show = hud.get("show") or []
    lines = ["fps_only"] if show == ["fps"] else [i if i in show else f"{i}=0" for i in items]
    def number(key, fallback):
        try:
            return int(hud.get(key))
        except (TypeError, ValueError):
            return fallback  # a half-typed value
    background = max(0, min(100, number("background", 0)))
    lines += [f"position={hud.get('position') or 'top-right'}",
              f"font_size={number('fontSize', 16)}",
              f"background_alpha={background / 100:.2f}",
              f"text_color={hud.get('textColor') or 'FFFFFF'}"]
    try:
        with open(MANGOHUD_APPLIED) as f:
            lines += [line.rstrip("\n") for line in f if line.startswith("font_file=")]
    except OSError:
        pass
    # Written in place, not replaced, so MangoHud's watch on the file sees it
    with open(mangohud_preview_path(), "w") as f:
        f.write("\n".join(lines) + "\n")
    return True


def cmd_mangohud_test(cfg, args):
    """Opens vkcube under MangoHud reading the preview file."""
    cmd_mangohud_preview(cfg, args)
    env = dict(os.environ, MANGOHUD_CONFIGFILE=mangohud_preview_path())
    subprocess.Popen(["mangohud", "vkcube"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                     start_new_session=True, env=env)
    return True


#--------------------------------------------------------------------#
#-- Upstream updates
#--------------------------------------------------------------------#
def cmd_upstream(cfg, args):
    """What upstream released past the hand-pinned versions; cached: the last check only."""
    return updatestate.run(cfg, force=bool(args.get("force")), cached_only=bool(args.get("cached")))


def cmd_disabled_packages(cfg, _args):
    """docs/nixpkgs/disabled-packages.md's rows, each with Pinned Versions' last
    check and, when the row names a switch this page may flip, that setting."""
    state = loaded(cfg)
    _, direct = access(cfg, state)
    modules = backend.toggle_modules(cfg.flake)
    multi = len(state.user_machines) > 1
    checked = {r["name"]: r for r in updatestate.run(cfg, cached_only=True)["rows"] if r["kind"] == "disabled"}
    settings = {(s.domain, s.path): s for s in schema.flat(state.pages)}
    rows = []
    for r in updatestate.disabled_rows(cfg.flake):
        t, setting, why = r["toggle"], None, ""
        if t:
            s = settings.get((t["domain"], tuple(t["path"])))
            if s is None or s.kind != "bool":
                why = "The app doesn't show this switch."
            elif t["domain"] == "user" and t["owner"] != cfg.user:
                why = f"It's {t['owner']}'s switch: they turn it back on from their own account."
            elif t["domain"] == "machine" and t["owner"] != cfg.machine:
                why = f"It's {t['owner']}'s switch: turn it back on from that computer."
            elif t["domain"] == "machine" and not direct:
                why = "Only an admin can turn a computer's switch back on."
            else:
                setting = setting_json(cfg, state, s, multi, modules)
        rows.append(dict(r, check=checked.get(r["name"]), setting=setting, why=why))
    return {"rows": rows, "doc": updatestate.DISABLED_DOC}


def cmd_disabled_check(cfg, args):
    """Checks one disabled package against nixos-unstable's head now."""
    name = args.get("name")
    if name not in updatestate.disabled_names(cfg.flake):
        raise ValueError(f"{name} isn't in {updatestate.DISABLED_DOC}")
    return updatestate.check_one(cfg, name)


#--------------------------------------------------------------------#
#-- Qwen4 (EXL3/TabbyAPI)
#--------------------------------------------------------------------#
def cmd_qwen4_status(_cfg, _args):
    return qwen4state.status()


def cmd_qwen4_act(_cfg, args):
    return qwen4state.act(args.get("action", ""))


def cmd_qwen4_logs(_cfg, _args):
    return qwen4state.logs()


#--------------------------------------------------------------------#
#-- Muse Glimmer 1.5 (EXL3/TabbyAPI)
#--------------------------------------------------------------------#
def cmd_glimmer_status(_cfg, _args):
    return glimmerstate.status()


def cmd_glimmer_act(_cfg, args):
    return glimmerstate.act(args.get("action", ""))


def cmd_glimmer_logs(_cfg, _args):
    return glimmerstate.logs()


#--------------------------------------------------------------------#
#-- Backups
#--------------------------------------------------------------------#
def cmd_backups(cfg, _args):
    """The backups that apply to the user, each with its folder and newest copy."""
    user = loaded(cfg).resolved["users"][cfg.user]
    host = socket.gethostname()
    base = os.path.join(backupstate.ROOT, host)
    kinds = []
    for command, title, what, _, folder, name, _ in backupstate.kinds(user):
        path = os.path.join(base, folder)
        kinds.append({"command": command, "title": title, "what": what, "folder": path, "name": name,
                      "exists": os.path.isdir(path), "last": backupstate.newest(path),
                      "runs": [dict(run, host=h) for h in backupstate.hosts(folder, host)
                               for run in backupstate.runs(os.path.join(backupstate.ROOT, h, folder))]})
    return {"base": base, "root": backupstate.ROOT, "home": os.path.expanduser("~"), "host": host,
            "defaultFolder": backupstate.DEFAULT_FOLDER, "kinds": kinds,
            "freetubeOpen": backupstate.freetube_open(), "nixm": bool(shutil.which("nixm")),
            "ludusavi": bool((user.get("gaming") or {}).get("ludusavi"))}


def cmd_backup_restore(_cfg, args):
    """Copies a listed backup file, or a whole run, to a new scratch folder. Names that
    aren't listed right now are refused, so no path can reach outside the backups."""
    kind = next((k for k in backupstate.KINDS if k[0] == args.get("command")), None)
    if kind is None:
        raise ValueError("unknown backup")
    return backupstate.restore(kind, args.get("host"), args.get("stamp"), args.get("file"))


def cmd_pick_folder(cfg, _args):
    """A folder picked in zenity's chooser for backups.folder, ~/-relative under home,
    or None when cancelled. Refuses the config repo, which may be public."""
    try:
        out = subprocess.run(["zenity", "--file-selection", "--directory",
                              "--title=Choose a backup folder"],
                             capture_output=True, text=True, timeout=600, check=False)
    except (OSError, subprocess.TimeoutExpired):
        raise ValueError("couldn't open the file chooser")
    path = out.stdout.strip()
    if out.returncode != 0 or not os.path.isdir(path):
        return None
    real = os.path.realpath(path) + os.sep
    if real.startswith(os.path.realpath(cfg.flake) + os.sep):
        raise ValueError("That folder is inside the config repo, which may be public")
    home = os.path.expanduser("~")
    return "~" + path[len(home):] if path.startswith(home + os.sep) else path


def cmd_backup(_cfg, args):
    """Runs one backup, or all of them for "backup"; answers what nixm printed."""
    command = args.get("command")
    if command != "backup" and command not in {k[0] for k in backupstate.KINDS}:
        raise ValueError(f"unknown backup: {command}")
    try:
        ok, output = backupstate.run(command)
    except subprocess.TimeoutExpired:
        ok, output = False, "nixm took longer than 10 minutes"
    return {"ok": ok, "output": output}


#--------------------------------------------------------------------#
#-- Users
#--------------------------------------------------------------------#
def cmd_people(cfg, _args):
    """Who can log in here; adding someone is the job service's `person` job."""
    state = loaded(cfg)
    users, main = state.resolved["users"], state.resolved.get("mainUser")
    return [{"name": name, "you": name == cfg.user, "owner": name == main and len(users) > 1,
             "admin": bool(users[name].get("admin"))} for name in users]


def cmd_check_person(cfg, args):
    """Whether args.name can be added: {problem, existing}, existing when
    users/<name>/ is already set up."""
    problem, existing = peoplestate.check(cfg, list(loaded(cfg).resolved["users"]),
                                          args.get("name", "").strip())
    return {"problem": problem, "existing": existing}


#--------------------------------------------------------------------#
#-- Services and ports the running system has
#--------------------------------------------------------------------#
def cmd_services(_cfg, _args):
    """Running Now: each service in servicestate.UNITS the running system has."""
    found = servicestate.states()
    return [{"name": name, "scope": scope, "unit": unit, "active": found[(scope, unit)][0],
             "sub": found[(scope, unit)][1], "since": found[(scope, unit)][2]}
            for name, scope, unit in servicestate.UNITS if (scope, unit) in found]


def service_arg(args):
    scope, unit = args.get("scope"), args.get("unit")
    if not any(s == scope and u == unit for _, s, u in servicestate.UNITS):
        raise ValueError(f"not a service Running Now lists: {unit}")
    return scope, unit


def cmd_service_log(_cfg, args):
    try:
        return servicestate.journal(*service_arg(args))
    except subprocess.TimeoutExpired:
        raise ValueError("journalctl took too long")


def cmd_service_restart(_cfg, args):
    try:
        ok, why = servicestate.restart(*service_arg(args))
    except subprocess.TimeoutExpired:
        ok, why = False, "it took longer than 2 minutes"
    if not ok:
        raise ValueError(why)
    return True


def cmd_ports(cfg, _args):
    """What the running firewall accepts: [{proto, port, who}]."""
    state = loaded(cfg)
    return [{"proto": proto, "port": port, "who": who} for proto, port, who in system.open_ports(state.resolved)]


#--------------------------------------------------------------------#
#-- Network
#--------------------------------------------------------------------#
def cmd_net_test(_cfg, args):
    """The Tools page's ping or speed test, each output line on stderr; the last lines."""
    commands = {"ping": netstate.PING, "speedtest": netstate.SPEEDTEST}
    command = commands.get(args.get("kind"))
    if command is None:
        raise ValueError(f"unknown test: {args.get('kind')}")
    ok, tail = run_streamed([command])
    if not ok:
        raise ValueError("\n".join(tail[-6:]) or "The test failed without saying why.")
    return tail


def cmd_dns_status(_cfg, _args):
    try:
        return netstate.dns()
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e))


def cmd_mullvad_status(_cfg, _args):
    try:
        return netstate.mullvad()
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e))


def cmd_block_lookup(cfg, args):
    """Which of this computer's blocklists hold args.domain."""
    allowed = (loaded(cfg).resolved.get("blocklist") or {}).get("allow") or []
    return netstate.lookup(args.get("domain", ""), allowed)


#--------------------------------------------------------------------#
#-- Security
#--------------------------------------------------------------------#
def cmd_apparmor(_cfg, _args):
    try:
        return securitystate.apparmor()
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e))


def cmd_apparmor_check(_cfg, args):
    """Compile-tests profile args.name before the page stages it to enforce."""
    try:
        return securitystate.compile_check(args.get("name", ""))
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e))


#--------------------------------------------------------------------#
#-- MCP Keys
#--------------------------------------------------------------------#
#--- The MCP servers that read a key from ~/.nixos-config-mcp (ai/shared/mcp.nix)
MCP_KEYS = {"context7": "Context7", "github": "GitHub"}
MCP_DIR = os.path.expanduser("~/.nixos-config-mcp")


def cmd_mcp_keys(cfg, _args):
    """Each keyed server the user has on and whether its file holds a key; never the key."""
    mcp = (loaded(cfg).resolved["users"][cfg.user].get("claude") or {}).get("mcp") or {}
    out = []
    for server, title in MCP_KEYS.items():
        if not mcp.get(server):
            continue
        try:
            st = os.lstat(os.path.join(MCP_DIR, server))
            is_set = st.st_size > 0 and not os.path.islink(os.path.join(MCP_DIR, server))
        except OSError:
            is_set = False
        out.append({"server": server, "title": title, "set": is_set})
    return out


def cmd_set_mcp_key(_cfg, args):
    """Writes args.key as the owner-only file for args.server; an empty key clears it.
    Called only through --serve's stdin (Backend.callPrivate), so the key is never in argv."""
    server, key = args.get("server", ""), args.get("key", "")
    if server not in MCP_KEYS:
        raise ValueError("Unknown MCP server.")
    if key and sys.argv[1:] != ["--serve"]:
        raise ValueError("A key goes through the --serve backend, never the command line.")
    if not isinstance(key, str) or "\n" in key.strip() or len(key) > 4096:
        raise ValueError("Paste the key on one line.")
    os.makedirs(MCP_DIR, mode=0o700, exist_ok=True)
    os.chmod(MCP_DIR, 0o700)
    fd = os.open(os.path.join(MCP_DIR, server), os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW, 0o600)
    with os.fdopen(fd, "w") as f:
        os.fchmod(fd, 0o600)
        f.write(key.strip())
    return {"set": bool(key.strip())}


def cmd_ssh_keys(_cfg, _args):
    return securitystate.ssh_keys()


def cmd_ssh_github(cfg, args):
    """Adds the public key args.file to the gh user's GitHub account."""
    try:
        return securitystate.github_add(args.get("file", ""), f"{cfg.user}@{socket.gethostname()}")
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        raise ValueError(str(e))


def cmd_ssh_generate(cfg, _args):
    """Opens a terminal running ssh-keygen for a new ed25519 key, which asks for its passphrase."""
    os.makedirs(securitystate.ssh_dir(), mode=0o700, exist_ok=True)
    command = securitystate.generate_command(f"{cfg.user}@{socket.gethostname()}")
    subprocess.Popen(command, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                     stderr=subprocess.DEVNULL, start_new_session=True)
    return True


def package_names():
    try:
        return packagestate.cached_names()
    except subprocess.CalledProcessError as e:
        detail = (e.stderr or "").strip()
        raise OSError(detail.splitlines()[-1] if detail else str(e)) from e


def cmd_package_names(_cfg, _args):
    """How many nixpkgs names Search matches on, or {missing} without nix-search-tv."""
    if not shutil.which(packagestate.TOOL):
        return {"missing": f"{packagestate.TOOL} isn't installed"}
    return {"count": len(package_names())}


def cmd_package_search(_cfg, args):
    """The first SHOWN names matching args.query, best first, and how many match."""
    query = str(args.get("query", ""))
    hits = packagestate.search(package_names(), query)
    return {"query": query, "total": len(hits), "names": hits[:packagestate.SHOWN]}


def cmd_package_previews(_cfg, args):
    """Each of args.attrs' details as a JSON line on stderr, in order, as it's read."""
    if shutil.which(packagestate.TOOL):
        for attr in args.get("attrs") or []:
            print(json.dumps(dict(packagestate.preview(attr), attr=attr)), file=sys.stderr, flush=True)
    return {}


def cmd_reset_app(_cfg, args):
    """Resets the app of user setting args.key (an app switch) to the config's values."""
    domain, path = parse_id(args.get("key", ""))
    if domain != "user" or not resetstate.available(path):
        raise ValueError("that switch has no reset")
    resetstate.reset(path)
    return resetstate.APPS[path][0]


def cmd_doc(cfg, args):
    """One note's page (args.key, a nav id), its Markdown as blocks of Qt rich text."""
    return docstate.doc_json(cfg.flake, args.get("key", ""))


def cmd_doc_link(cfg, args):
    """Where a relative link (args.href) in note args.key leads."""
    return docstate.link(cfg.flake, args.get("key", ""), args.get("href", ""), cfg.user, cfg.machine)


def cmd_launch_options(_cfg, _args):
    return protonstate.launch_options()


def cmd_steam_pending(_cfg, _args):
    """Whether Steam is open and the games whose launch options wait for it to restart."""
    return steamstate.pending()


def cmd_steam_shut_down(_cfg, _args):
    """Quits Steam and waits for it; the Games page starts it again."""
    steamstate.shut_down()
    return True


def cmd_upscale_pick(_cfg, _args):
    """A game window picked in niri and its nix-vn or nix-rpgm launch option; None when cancelled."""
    return upscalestate.pick()


def cmd_proton_versions(_cfg, _args):
    return protonstate.versions()


def cmd_steam_games(_cfg, _args):
    return steamstate.page()


def cmd_crashes(_cfg, args):
    return crashstate.crashes(app=args.get("app") or None)


def cmd_crash_report(_cfg, args):
    return crashstate.report(args.get("pid", ""), args.get("app", ""), args.get("launch", ""))


#--------------------------------------------------------------------#
#-- Window Rules (niri)
#--------------------------------------------------------------------#
def rules_path(cfg):
    return os.path.join(cfg.flake, wr.SHARED_FILE)


def match_json(match):
    return {"name": wr.window_name(match), "pattern": wr.match_pattern(match),
            "app": wr.plain(match.get("app-id", ""))}


def rule_json(rule, index, rule_id=None, off=False, custom=False, now=None, saved=None):
    """One rule for the page; `rule_id` is None for the rules Nix sets, and
    `now`/`saved` are the windowRules setting with and without pending changes."""
    matches = rule.get("matches") or []
    one_app = len(matches) == 1 and "app-id" in matches[0]
    now, saved = now or {}, saved or {}
    return {"index": index, "id": rule_id, "off": off, "custom": custom,
            "change": now.get(rule_id), "changed": rule_id in now,
            "pending": now.get(rule_id) != saved.get(rule_id),
            "title": wr.rule_title(rule), "note": rule.get("note", ""),
            "category": rule.get("category", ""),
            "app": wr.plain(matches[0]["app-id"]) if one_app else "",
            "tags": [{"text": wr.tag_text(p, v), "kind": wr.tag_kind(p), "group": wr.tag_group(p)}
                     for p, v in wr.properties(rule)],
            "matches": [match_json(m) for m in matches],
            "excludes": [match_json(m) for m in rule.get("excludes") or []],
            "raw": rule if index is not None else None,
            "props": [{"prop": p, "value": v, "text": wr.tag_text(p, v)} for p, v in wr.properties(rule)]}


def window_json(w):
    app_id, title = w.get("app_id") or "", w.get("title") or ""
    return {"appId": app_id, "title": title, "name": wr.app_name(app_id) or app_id or title,
            "size": (w.get("layout") or {}).get("window_size") or []}


def cmd_window_rules(cfg, args):
    """The shared rules with the windowRules setting (args.now, with pending
    changes; args.saved, without) by group, the ones Nix sets, and the form's choices."""
    now, saved = wr.changes_of(args.get("now")), wr.changes_of(args.get("saved"))
    rules, from_nix, waiting = wr.listing(rules_path(cfg), now, saved)
    grouped = {g[0]: [] for g in wr.GROUPS}
    for i, (rule_id, r, off, custom) in enumerate(rules):
        grouped[wr.group_of(r)].append(rule_json(r, i, rule_id, off, custom, now, saved))
    workspaces, outputs = wr.places()
    categories = sorted({r["category"] for _, r, _, _ in rules
                         if isinstance(r.get("category"), str) and r["category"]}, key=str.lower)
    return {"editable": True, "waiting": waiting, "categories": categories,
            "groups": [{"title": t, "description": d, "icon": icon, "kind": k, "rules": grouped[t]}
                       for t, d, icon, k in wr.GROUPS if grouped[t]],
            "fromNix": [rule_json(r, None) for r in from_nix],
            "kinds": [{"prop": p, "title": t, "control": c, "choices": [{"label": lb, "value": v} for lb, v in ch]}
                      for p, t, _, c, ch in wr.KINDS],
            "sizes": [{"label": lb, "value": v} for lb, v in wr.SIZES],
            "workspaces": workspaces, "outputs": outputs}


def own_window(w):
    return w.get("app_id") == "dev.nixosconfig.Settings" or (
        w.get("app_id") == "org.quickshell" and w.get("title") == "Omni Settings")


def cmd_niri_windows(_cfg, _args):
    """The windows open now, but this app's own."""
    windows = [w for w in wr.niri(["windows"], 5) or [] if not own_window(w)]
    windows.sort(key=lambda w: ((w.get("app_id") or "").lower(), w.get("title") or ""))
    return [window_json(w) for w in windows]


def cmd_pick_window(_cfg, _args):
    """The window clicked next (`niri msg pick-window`), or None when cancelled."""
    w = wr.niri(["pick-window"])
    return window_json(w) if isinstance(w, dict) else None


def cmd_keybinds(_cfg, _args):
    """The binds the last build gave niri, niri's actions, the keybind changes that
    build applied, and the keys DMS's shortcut editor sets on top."""
    return {"applied": keybindstate.load_applied(), "dmsKeys": keybindstate.dms_keys()}


def cmd_side_rail(_cfg, _args):
    """{geometry, shared, changes} as the last build wrote them
    (dms/plugins/side-rail/apps.nix), or None before one did."""
    path = os.path.join(keybindstate.CONFIG, "omni-settings", "side-rail.json")
    try:
        with open(path) as f:
            data = json.load(f)
    except (OSError, ValueError):
        return None
    return data if isinstance(data, dict) and isinstance(data.get("shared"), list) else None


def cmd_app_icon(_cfg, args):
    """The icon name a window's app gives in its .desktop file, or ""."""
    return keybindstate.app_icon(str(args.get("appId") or ""))


def cmd_pick_icon_file(_cfg, _args):
    """An image file picked in zenity's file chooser, or None when cancelled."""
    try:
        out = subprocess.run(["zenity", "--file-selection", "--title=Choose an icon",
                              "--file-filter=Images | *.png *.svg *.jpg *.jpeg *.webp *.ico"],
                             capture_output=True, text=True, timeout=600, check=False)
    except (OSError, subprocess.TimeoutExpired):
        raise ValueError("couldn't open the file chooser")
    path = out.stdout.strip()
    return path if out.returncode == 0 and os.path.isfile(path) else None


def cmd_site_icon(_cfg, args):
    """A web page's own icon saved under ~/.local/share/omni-settings/side-rail-icons,
    as its path: the page's apple-touch-icon or largest icon link, else /favicon.ico."""
    import html.parser
    import urllib.parse
    import urllib.request

    url = str(args.get("url") or "")
    if not re.match(r"^https?://\S+$", url):
        raise ValueError("type the page's address first")

    def fetch(u, limit):
        req = urllib.request.Request(u, headers={"User-Agent": "omni-settings (side rail icon)"})
        with urllib.request.urlopen(req, timeout=10) as r:
            return r.read(limit), r.headers.get_content_type(), r.geturl()

    class Links(html.parser.HTMLParser):
        def __init__(self):
            super().__init__()
            self.found = []

        def handle_starttag(self, tag, attrs):
            a = dict(attrs)
            rel = (a.get("rel") or "").lower()
            if tag == "link" and "icon" in rel and a.get("href"):
                size = max((int(n) for n in re.findall(r"(\d+)x\d+", a.get("sizes") or "")), default=0)
                self.found.append(("apple-touch" in rel, size, a["href"]))

    candidates = []
    try:
        page, _, final = fetch(url, 2_000_000)
        links = Links()
        links.feed(page.decode("utf-8", "replace"))
        candidates = [urllib.parse.urljoin(final, h) for _, _, h in sorted(links.found, reverse=True)]
    except (OSError, ValueError):
        final = url
    candidates.append(urllib.parse.urljoin(final, "/favicon.ico"))
    exts = {"image/png": ".png", "image/svg+xml": ".svg", "image/x-icon": ".ico",
            "image/vnd.microsoft.icon": ".ico", "image/jpeg": ".jpg", "image/webp": ".webp"}
    for c in candidates:
        try:
            body, kind, _ = fetch(c, 5_000_000)
        except (OSError, ValueError):
            continue
        ext = exts.get(kind) or os.path.splitext(urllib.parse.urlparse(c).path)[1].lower()
        if not body or ext not in exts.values():
            continue
        folder = os.path.join(os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share"),
                              "omni-settings", "side-rail-icons")
        os.makedirs(folder, exist_ok=True)
        host = re.sub(r"[^A-Za-z0-9.-]", "_", urllib.parse.urlparse(final).netloc) or "site"
        path = os.path.join(folder, host + ext)
        with open(path, "wb") as f:
            f.write(body)
        return path
    raise ValueError("the site didn't hand over an icon (some refuse anything but a browser); "
                     "pick one below or choose a file")


def cmd_launch_command(_cfg, args):
    """The command a picked window's app launches with, from its .desktop file."""
    return keybindstate.launch_command(str(args.get("appId") or ""))


def cmd_add_window_rule(cfg, args):
    """The windowRules setting args.now with args.prop set to args.value for the
    window args.appId and args.title match; the page stages it as a pending change."""
    prop, value = args.get("prop"), args.get("value")
    if prop not in wr.KIND or value is None or value == "":
        raise ValueError("pick what the rule does")
    match = {k: args[a].strip() for k, a in (("app-id", "appId"), ("title", "title")) if (args.get(a) or "").strip()}
    if not match:
        raise ValueError("pick a window, or type an app ID or title")
    name = (args.get("name") or "").strip() or match.get("app-id") or match["title"]
    changes, _ = wr.add_rule(rules_path(cfg), wr.changes_of(args.get("now")), match, name, prop, value,
                             (args.get("category") or "").strip()[:40])
    return {"value": changes, "text": f"{wr.property_text(prop, value)} added for {name}"}


def cmd_save_window_rule(cfg, args):
    """The windowRules setting args.now with rule args.id replaced by args.rule,
    if it is still args.original."""
    rule = args.get("rule")
    if not isinstance(rule, dict) or not isinstance(rule.get("matches"), list) or not wr.properties(rule):
        raise ValueError("give the rule something to do, or turn it off")
    original = args.get("original") if isinstance(args.get("original"), dict) else {}
    changes, new = wr.save_rule(rules_path(cfg), wr.changes_of(args.get("now")), str(args.get("id") or ""),
                                original, rule)
    return {"value": changes, "text": f"Changed {wr.rule_title(new)}"}


COMMANDS = {"load": cmd_load, "list": cmd_list, "review": cmd_review, "save": cmd_save,
            "localModels": cmd_local_models, "localModelEstimate": cmd_local_model_estimate,
            "localModelTest": cmd_local_model_test, "localModelAutoTune": cmd_local_model_auto_tune,
            "localModelQuality": cmd_local_model_quality,
            "qwen4Status": cmd_qwen4_status, "qwen4Act": cmd_qwen4_act, "qwen4Logs": cmd_qwen4_logs,
            "glimmerStatus": cmd_glimmer_status, "glimmerAct": cmd_glimmer_act,
            "glimmerLogs": cmd_glimmer_logs,
            "saveUi": cmd_saveUi,
            "stale": cmd_stale, "removeStale": cmd_remove_stale,
            "overview": cmd_overview, "freed": cmd_freed,
            "status": cmd_status, "usage": cmd_usage,
            "checkUpdates": cmd_check_updates, "changelog": cmd_changelog,
            "compare": cmd_compare, "failedLog": cmd_failed_log, "forgetFailed": cmd_forget_failed,
            "git": cmd_git, "gitSummary": cmd_git_summary, "summaries": cmd_summaries, "setBackup": cmd_set_backup,
            "flatpaks": cmd_flatpaks, "flatpakUpdates": cmd_flatpak_updates, "flatpakRun": cmd_flatpak_run,
            "flatpakForget": cmd_flatpak_forget, "flatseal": cmd_flatseal, "flatpakSearch": cmd_flatpak_search,
            "backups": cmd_backups, "backup": cmd_backup, "backupRestore": cmd_backup_restore,
            "pickFolder": cmd_pick_folder, "upstream": cmd_upstream,
            "disabledPackages": cmd_disabled_packages, "disabledCheck": cmd_disabled_check,
            "people": cmd_people, "checkPerson": cmd_check_person,
            "services": cmd_services, "serviceLog": cmd_service_log, "serviceRestart": cmd_service_restart,
            "ports": cmd_ports,
            "netTest": cmd_net_test, "dnsStatus": cmd_dns_status, "mullvadStatus": cmd_mullvad_status,
            "blockLookup": cmd_block_lookup,
            "apparmor": cmd_apparmor, "apparmorCheck": cmd_apparmor_check,
            "sshKeys": cmd_ssh_keys, "sshGithub": cmd_ssh_github, "sshGenerate": cmd_ssh_generate,
            "mcpKeys": cmd_mcp_keys, "setMcpKey": cmd_set_mcp_key,
            "packageNames": cmd_package_names, "packageSearch": cmd_package_search,
            "packagePreviews": cmd_package_previews,
            "resetApp": cmd_reset_app, "doc": cmd_doc, "docLink": cmd_doc_link, "launchOptions": cmd_launch_options, "upscalePick": cmd_upscale_pick, "protonVersions": cmd_proton_versions, "steamGames": cmd_steam_games, "steamPending": cmd_steam_pending, "steamShutDown": cmd_steam_shut_down,
            "crashes": cmd_crashes, "crashReport": cmd_crash_report,
            "windowRules": cmd_window_rules, "niriWindows": cmd_niri_windows, "pickWindow": cmd_pick_window,
            "addWindowRule": cmd_add_window_rule, "saveWindowRule": cmd_save_window_rule,
            "keybinds": cmd_keybinds, "launchCommand": cmd_launch_command, "sideRail": cmd_side_rail,
            "appIcon": cmd_app_icon, "pickIconFile": cmd_pick_icon_file, "siteIcon": cmd_site_icon,
            "mimeApps": cmd_mime_apps, "splitCommand": cmd_split_command,
            "firmware": cmd_firmware, "firmwareSummary": cmd_firmware_summary, "drives": cmd_drives,
            "driveMount": cmd_drive_mount, "battery": cmd_battery,
            "mangohudTest": cmd_mangohud_test, "mangohudPreview": cmd_mangohud_preview, "scheduler": cmd_scheduler,
            "faceAuth": cmd_face_auth}


def run(cfg, cmd, args):
    """One command's reply as a dict."""
    fn = COMMANDS.get(cmd)
    if fn is None:
        return {"ok": False, "error": f"unknown command: {cmd}"}
    try:
        return {"ok": True, "data": fn(cfg, args if isinstance(args, dict) else {})}
    except backend.SettingsError as e:
        return {"ok": False, "error": str(e), "settings": True}
    except (OSError, ValueError, PermissionError, nixfile.NixError, system.UpdateError) as e:
        return {"ok": False, "error": str(e)}
    except Exception as e:  # noqa: BLE001 - the front end always gets a reply
        return {"ok": False, "error": f"{type(e).__name__}: {e}"}


def serve():
    """`--serve`: Backend.qml's requests as JSON lines on stdin, {"id", "cmd", "args"},
    each run in a forked child, so it starts as a fresh call would minus the imports;
    the replies go to stdout as {"id", "reply"} lines, in the order they finish."""
    sel = selectors.DefaultSelector()
    sel.register(0, selectors.EVENT_READ)
    pending = b""
    children = {}  # read end -> [request id, pid, reply bytes]
    while True:
        for key, _ in sel.select():
            fd = key.fd
            if fd == 0:
                chunk = os.read(0, 65536)
                if not chunk:
                    return
                *lines, pending = (pending + chunk).split(b"\n")
                for line in lines:
                    if line.strip():
                        r, pid, rid = fork_request(line)
                        children[r] = [rid, pid, b""]
                        sel.register(r, selectors.EVENT_READ)
                continue
            chunk = os.read(fd, 65536)
            if chunk:
                children[fd][2] += chunk
                continue
            rid, pid, data = children.pop(fd)
            sel.unregister(fd)
            os.close(fd)
            os.waitpid(pid, 0)
            if not data:
                data = json.dumps({"ok": False, "error": "omni-settings-backend gave no answer"}).encode()
            sys.stdout.buffer.write(b'{"id": %s, "reply": %s}\n' % (json.dumps(rid).encode(), data))
            sys.stdout.buffer.flush()


def fork_request(line):
    """A child running one serve() request; its read end, pid and the request's id."""
    try:
        req = json.loads(line)
        rid, cmd, args = req.get("id"), req.get("cmd", ""), req.get("args") or {}
    except (ValueError, AttributeError):
        rid, cmd, args = None, "", {}
    r, w = os.pipe()
    pid = os.fork()
    if pid:
        os.close(w)
        return r, pid, rid
    try:
        os.close(r)
        # Nothing a command runs may read the requests or write into the replies
        null = os.open(os.devnull, os.O_RDWR)
        os.dup2(null, 0)
        os.dup2(null, 1)
        data = json.dumps(run(backend.Config.from_env(), cmd, args)).encode()
        while data:
            data = data[os.write(w, data):]
    finally:
        os._exit(0)


def main():
    if sys.argv[1:] == ["--serve"]:
        serve()
        return
    if len(sys.argv) < 2:
        sys.exit(f"usage: omni-settings-backend <{'|'.join(COMMANDS)}> ['<json args>']")
    try:
        args = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
    except ValueError:
        print(json.dumps({"ok": False, "error": "args aren't JSON"}))
        sys.exit(1)
    reply = run(backend.Config.from_env(), sys.argv[1], args)
    print(json.dumps(reply))
    sys.exit(0 if reply["ok"] else 1)


if __name__ == "__main__":
    main()
