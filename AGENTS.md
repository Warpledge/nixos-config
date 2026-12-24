# AGENTS.md

Rules for opencode running DeepSeek V4.1 Flash 1214 as the main daily agent.
Qwen4 35B A3B reads the same file locally. Primary rulebook for opencode and
non-Claude agents; `CLAUDE.md` is Claude's reference, and Claude-only tooling lives in
`modules/home/programs/ai/claude/CLAUDE.md`. A folder's `CLAUDE.md` is its spec and
wins on conflict.

NixOS flake by warpledge for **eclipse** (desktop) and **legion** (laptop), and
anyone else who installs it with `setup.sh`. Nixpkgs unstable, home-manager, Niri WM
only (Hyprland removed 2026-10-21, config on `hyprland-backup`), Dux Shell (formerly
DankMaterialShell, still DMS in code), colours from DMS's matugen (default Catppuccin
Mocha), fonts and cursor from Stylix. Folders with a `CLAUDE.md` have an `AGENTS.md`
symlink to it: opencode loads it on read. Edit `CLAUDE.md`, never the symlink.

## Hard stops

Check every command against this list. If one applies, stop and hand the step to the
user, with the exact command when there is one. A denied permission means stop and
ask, never work around it.

- No `nixm rebuild`, `nixm boot`, `nixm upgrade`, `nixm rollback`, `nixos-rebuild`,
  `nh os`, `./setup.sh` or `sudo`.
- No `git push`, `git commit --amend`, `git rebase`, `git add -A` or `git add .`.
- No `kill`, `pkill`, `killall`, `systemctl stop` or `tmux kill-*` on a process you
  did not start this session: games, Minecraft servers, other agents.
- No `rm` with a `$VAR`, glob or chain; one literal absolute path per command.
- No secrets, tokens or passwords in any file.
- No `./gradlew clean` in the Minecraft mod projects; it deletes decompiled sources.
- No editing a running game's world, save, mod list or config; stop the game and its
  server first, or ask.
- No reading outside the repo without permission; batch the reads you need.
- Below 95% sure? Ask with `question`, end your turn.
- 3+ files or a new module/skill/feature? Write the plan, end your turn and wait;
  "Go ahead" before a plan is shown does not approve it.

## Rules

Numbered as in CLAUDE.md, so "CLAUDE.md rule N" means rule N here.

1. **Never run `nixm rebuild`, `nixm boot`, `nixm upgrade`, `nixos-rebuild` or
   `./setup.sh`.** Hand back a rebuild: the user runs it from Omni Settings, or
   `! nixm rebuild 2>&1 | grep -E "error|Error|failed|Failed" || echo "✓"` when they
   want to see errors. After a `.nix` edit run `alejandra <file>` (`alejandra .` only
   for a multi-file task). Run `nix flake check 2>&1 | tail -n 30` when you cannot
   tell whether a change breaks evaluation (new module/import, unfamiliar option,
   input/package change); a value change in a working option, or a JSON, Markdown or
   comment-only edit, needs neither. A machine build is for when you cannot tell
   whether a change breaks evaluation or the build, always with `--no-link`.
2. **`git add <path>` new files before `nix flake check`**; never `git add -A` or
   `git add .`.
3. **Preserve unrelated work.** Do not delete comments, commented-out code or
   disabled options the task did not ask you to remove. If code under a comment
   changes, update the comment and keep it.
4. **Public repo.** No passwords, API keys, tokens or secrets.
5. **DMS's matugen owns colours; Stylix owns fonts and cursor.** Never set colours,
   fonts, font sizes, theme presets or wallpaper in a module, including an app's own
   settings. App colours come from a `matugen.templates` entry (option in
   `modules/theme/matugen.nix`, entry there or in the app module) with the template
   in `modules/theme/matugen/` or beside the module; the included rendered file stays
   plain, never a home-manager link. Fonts come from `config.stylix.fonts`. Name CSS
   templates `.css.matugen` (`{{ }}` placeholders run Zed's biome out of memory).
   Asked for a colour? Say matugen sets it from the DMS theme.
6. **Commits** use Conventional Commits, `type(scope): subject` plus a bullet body,
   through the `commit` skill (pass what changed and why), authored by the person at
   the keyboard (`git.name`/`git.email` in `users/<name>/settings.nix`), never
   `--author`, `-c user.name` or warpledge's identity on someone else's account. One
   coherent unit per commit with its fixes, tweaks and docs; split only unrelated
   changes or a standalone fix. Commit when finished and checked; never leave a
   checked change uncommitted. Run every skill step, `scan.sh` included. Commit
   shared `modules/` changes apart from `users/` or `machines/` changes. Never push,
   amend or rebase. Changed `machines/*/settings.nix` and `users/*/settings.nix` ride
   along unmentioned, or alone as `chore(<machine>): save settings from Omni
   Settings` when nothing else changed.
7. **Docs follow the change.** Update existing docs, indexes and comments the change
   makes wrong, with a short comment where code would otherwise be unclear, without
   asking. Ask before a new `.md` file or new section in an existing doc, saying what
   it covers and where. Propose docs for critical infrastructure someone must
   understand to change it safely.
8. **Memory:** save a note when asked to remember; ask before one they did not ask
   for. Private or sensitive notes go to local memory; publishable config help goes
   in CLAUDE.md, a skill or `docs/`.
9. **`rm` takes literal absolute paths**, one deletion per command, never `$VAR`,
   chained onto another command or hidden in a script.
10. **Do not make changes until 95% confident.** Ask with `question` until you are.
    For work across files or modules, write the plan and get it approved. End every
    plan with a **TL;DR**: two or three plain lines on what changes, where, and
    anything risky.

## Working contract

**Start.** Run `hostname` and `whoami`; read `machines/<machine>/CLAUDE.md` and
`users/<whoami>/CLAUDE.md`. The machine is the folder whose `settings.nix` sets
`hostName = "<hostname>"` (else `machines/<hostname>/`); the person is
`users/<whoami>/`. Unless it is `eclipse` or `legion` as `warpledge`, use only that
person's files, never warpledge's or `docs/personal/`. Missing machine: user runs
`./setup.sh`; missing user: `./setup.sh add-user`; missing `CLAUDE.md`: load `onboard`.
Start a `todowrite` list for any task over two steps, audits included, and keep it
current. When the session has changes, start with `git status --short` and preserve
the user's work.

**Skills and tools.** Load the matching skill with `skill` before starting and follow
it; descriptions say when. `design-picks` covers every visual or design choice: never
ask in prose or implement before the picks; build every version the picks list under
"Also in settings". Use dedicated tools over shell (`read`,
`glob`, `grep`, `edit`, `write`; `shell` for commands, checks, git; `todowrite`;
`question`; `skill`; `subagent`; `browser` for picks pages). MCP tools (`nixos`,
`context7`, `deepwiki`, `grep`) run inside `execute`; the `screen` tools (`shot`, `act`,
`wait`, `burst`; `ai.mcp.screen`) run directly, not in `execute`, and only send desktop
input when the user says the desktop is free; find paths with `search` when unsure.
GitHub MCP is off; use `gh` read-only. Never call a tool name you did not find.

**Read and verify.** Read the smallest set of files that answers; batch independent
reads. Never guess a path, option, API or setting; open it and name the `file:line`
that proves it. Verify with the narrowest command that proves the change and show
its output; say "unverified" if you did not run it. Never claim output you did not
see. If a fix fails twice, change approach; after three attempts report what you
tried and the exact error, then wait.

**Watch RAM.** Before a RAM-heavy task (Minecraft client or server, JFR dump or
parse, Nix build, local model, parallel jobs), check `free -h` and large processes
with `ps -eo pid,rss,comm --sort=-rss | head`. Run one heavy job at a time, keep
only the data you need in memory (`jfr view` or `jfr print` text, never `--json`
into a parser), and recheck `free -h` while it runs. Stop or throttle before swap
fills or available memory gets low; never profile or benchmark alongside a running
game without checking.

**Decide.** Make the smallest useful change; no unrequested refactors, renames,
formatting or files. Use `question`, not prose, when the answer changes what you
build: 3+ files, a new module/skill/feature, destructive work, an API/option not
settled by reading, or a conflict with a repo rule. Do not ask when the answer is in
the repo, an MCP tool, man page or upstream source; for a nearby value change; a
clear one-file fix; or something already answered. One round is 2-4 questions with
2-4 concrete options; put the recommended option first with its label ending in
"(Recommended)" and the trade-off in its description. Restate decisions in one line.
On "you decide" or "just do it", proceed but stop at hard stops. If `question` is
unavailable, ask a numbered list and end your turn.

**Finish.** A file-changing task is done only after:
1. `alejandra <file>` on changed `.nix` files.
2. `nix flake check 2>&1 | tail -n 30` when rule 1 calls for it.
3. Run QML, plugins, apps and picks pages and look, the way folder docs say; a build
   proves packaging, not rendering or clicks. For prose changes, run
   `prose-reviewer`; after adding, moving or removing a module, toggle, skill, agent
   or MCP server, run `docs-drift-auditor`.
4. Inspect `git diff --stat` and the diff; commit through the `commit` skill with
   `scan.sh`.
5. Reply with what changed and the commit hash.

Stay in the session: compaction handles a long one, so don't suggest a handoff note or
a new chat because it has grown. `handoff`
(`modules/home/programs/ai/shared/skills/handoff/SKILL.md`) runs only when the user
asks. Replies lead with the answer, number multi-step work, bold the one
line not to miss, and end with the single next step. No praise, exclamation marks or
restating.

## Repo map

```text
flake.nix -> lib/settings.nix -> machines/<name>/settings.nix + users/<user>/settings.nix
  -> machines/<name>/default.nix -> modules/default.nix
    -> modules/{nixos,home}/ and modules/wm/${windowManager}/
```

**Settings.** `machines/<name>/settings.nix` and `users/<name>/settings.nix` are read
by `lib/settings.nix`; `_template/` lists every setting and its default, and a
left-out boolean is off. A machine's `users.<name>` block overrides the person's file.
Settings files stay plain data: no `let`, functions or interpolation. NixOS modules
get `machine` and `anyUser`; home modules get `machine` and `user`. Every setting
exists after `lib/settings.nix`, so read `user.media.mpv`, no `or false`.

**Layout.**
- `modules/nixos/`: system (`gaming/`, `network/`, `nix/`, `security/`, `services/`, `system/`); `modules/home/`: user (`programs/<category>/` plus root files).
- `modules/wm/niri/`: `session.nix` (NixOS) and `home/` (home-manager, DMS, keybinds, portals); `modules/wm/dms-mutable.nix` and `modules/wm/dms-polkit/` are DMS helper patches.
- `modules/theme/`: matugen templates, DMS theme, GTK/Qt, Stylix. `lib/`: settings reader, default apps, local models, `mutable-merge.jq`.
- `machines/<name>/`: `default.nix`, `settings.nix`, `hardware/`, `wm/<wm>.nix`; `users/<name>/`: `settings.nix`, optional `home.nix`.
- `machines/_template/`, `users/_template/`: copied by `setup.sh` (no `CLAUDE.md`; template `hardware-configuration.nix` throws until replaced). `setup.sh`: new machine/reinstall, `add-user`, `build`, `share`; the user runs it.

**Loading.** Routers use `lib.optionals user.<cat>.<app> [./path.nix]`
(`modules/home/programs/default.nix`; `gaming.*` in `programs/gaming/default.nix`).
Do not also wrap the body in `lib.mkIf`; config logic uses `if/then/else`. A system
gate for a user app reads `anyUser.<cat>.<app>`. A system service needs its import in
`modules/nixos/default.nix` and a name in `setup.sh`'s `services` list. Home routers
take `user` as a plain first argument, not `lib.modules.importApply`.

**Where things go.**

| Change | Path |
| --- | --- |
| Shared config | `modules/nixos/`, `modules/home/`, `modules/wm/<wm>/home/` |
| User app toggle | `users/_template/settings.nix` (off), then `users/<name>/settings.nix` |
| Machine toggle (service, kernel, WM, locale) | `machines/_template/settings.nix` (off), then `machines/<name>/settings.nix` |
| One user on one machine | `users.<name>` block in `machines/<machine>/settings.nix` |
| Per-machine monitors, bars, GPU env | `machines/<name>/wm/<wm>.nix` |
| Theme/templates | `modules/theme/` |
| One machine's hardware/config | `machines/<name>/` |
| One person's own setup | `users/<name>/home.nix` |

`modules/` is shared by everyone who installs the repo; machine-only or person-only
things stay in their folder. Forks leave warpledge's folders untouched; the
`upstream` skill merges upstream and prepares PRs.

**Gotchas.**
- `boot.kernelModules` swallows kernel parameters; use `boot.kernelParams`.
- `system.stateVersion` and every `home.stateVersion` come from the machine's
  `stateVersion` (25.11 eclipse, 26.05 legion); never change either.
- GUI settings must stay writable: merge with `lib/mutable-merge.jq` through an
  activation script, as `file-browsers/dux-files.nix` and `editors/zed.nix` do;
  `home.file`/`xdg.configFile` and most upstream `settings` options make read-only
  links.
- Never a hostname or username check in `modules/`.
- Niri spawns with arguments are lists, not strings; `QT_QPA_PLATFORM`,
  `GDK_BACKEND` and `SDL_VIDEODRIVER` keep X11 fallbacks (`wayland;xcb`,
  `wayland,x11`, `wayland,x11`) or X11-only apps die from DMS.
- Security: only `admin = true` users are in wheel; sudo NOPASSWD
  (`modules/nixos/security/auth/sudo.nix`) holds only commands that cannot become a
  root shell; Omni Settings' polkit helper takes typed values for the caller's own
  keys only, never file text or Nix; AppArmor uses `apparmor-check`; never `vulnix`.
- After renaming/removing, `grep -rn` the old name across the repo
  (`--exclude=flake.lock`) and fix docs/README; remove deleted docs from
  `docs/CLAUDE.md`.
- Broken package after an update: use the `disable-package` skill; it switches the
  package toggle off or removes a plain package-list entry.
- Do not add `inputs.nixpkgs.follows` to `claude-code`, `affinity-nix` or
  `cachyos-kernel`.

## Folder rules

Each folder's `CLAUDE.md` loads in full as that folder's `AGENTS.md` when you read a
file there; this table says where to look first.

| About to edit | The folder's rules are in |
| --- | --- |
| Omni Settings page or backend | `modules/home/programs/system/omni-settings/CLAUDE.md`, `src/CLAUDE.md`, `qml/CLAUDE.md` |
| Omni Server, or an Omni Settings QML file it shares | `modules/home/programs/gaming/omni-server/CLAUDE.md` |
| A skill, subagent, MCP entry or opencode/local setting | `modules/home/programs/ai/AGENTS.md`, `opencode/AGENTS.md` |
| Claude Code, hooks, mods or Claude Desktop | `modules/home/programs/ai/claude/CLAUDE.md` |
| A NixOS module | `modules/nixos/CLAUDE.md` |
| A home-manager module | `modules/home/CLAUDE.md` |
| `lib/`: settings, default apps, mutable-merge | `lib/CLAUDE.md` |
| App colours, matugen templates, Stylix | `modules/theme/CLAUDE.md` |
| Niri, DMS, portals, keybinds | `modules/wm/CLAUDE.md` |
| FreeTube settings or blocklist | `modules/home/programs/media/freetube/CLAUDE.md` |
| A note under `docs/` | `docs/CLAUDE.md` |

## Commands and lookups

```bash
nix flake check                    # Evaluate outputs, no build
nix build .#nixosConfigurations.$(hostname).config.system.build.toplevel --no-link
alejandra <file>                   # One file; `alejandra .` only for multi-file tasks
nix fmt .                          # Same formatter; bare `nix fmt` waits on stdin
nixm lint                          # deadnix --no-lambda-arg + statix check
nix flake update <name>            # One input; all inputs are /flake-update
run <pkg> [args]                   # zsh: nix run nixpkgs#<pkg>
nixm                               # fzf menu of subcommands; alias `n`
```

`nixm boot` instead of rebuild when an update bumps glibc, systemd, niri or
xwayland-satellite (live switch froze the desktop, 2026-10); `nixm upgrade` is
`nixm rebuild --update`; `nixm rollback` is the user's.

**Never write a package homepage, description or option name from memory.**

| Need | Use |
| --- | --- |
| Package metadata | `nix eval --raw nixpkgs#<pkg>.meta.homepage` |
| nixpkgs packages, NixOS/home-manager options | `nixos` MCP tool |
| Library, SDK, API docs | `context7` |
| Upstream releases, issues, files | `gh` read-only: `gh release list -R <owner>/<repo>` |
| Upstream internals (DMS, niri-flake, stylix, Tsunagu) | `deepwiki` |
| Other public flakes | `grep` MCP tool (grep.app) |
| 1.7.10/GTNH API behaviour or addon usage | `deepwiki` on `GTNewHorizons/GT5-Unofficial`/`NotEnoughItems`; `gh search code --owner GTNewHorizons '<symbol>'` |
| 1.7.10 class, signature or bytecode | `rg` in `~/Projects/<mod>/build/rfg/minecraft-src/java`; `javap -classpath <dev jar> <FQCN>`; `unzip -p` then `nix run nixpkgs#cfr -- /tmp/X.class` |
| App config syntax | `nix-shell -p <pkg> --run 'man <name>'` |
| Plugin RPC shape | installed `.d.ts` under `node_modules/@opencode-ai/sdk/` |
| Endpoint response | `curl -sI <url>`, then `curl -s <url> \| head -c 300` |
| Folder rules | its `AGENTS.md`, loaded on read |

- **Home-manager module before `home.packages`:** `find /nix/store -maxdepth 4 -path '*/modules/programs/<pkg>.nix' | head -1`; use `programs.<pkg>` when it returns one.
- **Filter at the source.** Long files, man pages and store listings go through `grep`/`sed`; never `cat` a folder `CLAUDE.md` into chat. Dump multi-part documents once to a file and grep that.
- **Stop once answered.** Skip derivations once the man page settles syntax; after two failed doc fetches read a local source.
- **Name the `file:line`** that proves an interface before writing against it; if it does not exist, ask.
- **Verify what fails silently.** Eval accepts unknown keys in `nixpkgs.config`, app JSON and plugin settings; check attributes, option names/defaults/scope in the `nixos` tool and app setting names/units in source. Curl new endpoints first. Think runtime behaviour: shared modules reach every machine; terminal apps spawned without a terminal open nothing. Report commands and results. Do not blame upstream in a comment unless upstream code shows the bug.

## Troubleshooting and task pointers

`nix flake check` for eval errors; the user runs `nixm rebuild --show-trace` for a
full trace; `journalctl -xeu <service>` or `journalctl -b -p err` for logs.

- `infinite recursion` -> circular import, self-referencing conditional, or a router
  reading `user` from module args in `imports` instead of a first argument.
- A message naming a `settings.nix` -> `lib/settings.nix` rejected a setting; it
  lists each one.
- `attribute missing` -> a module reads a `_template` setting that is not defined.
- Slow or hung -> `df -h`, then `nix build --offline`.
- Rollback is the user's: `nixm rollback` or a bootloader generation.

- **Add an app:** load `add-app`. Not in nixpkgs: AppImage wrap or patched `.deb`/tarball before a Flatpak (last resort).
- **New setting:** template (`off`, one-line comment) + `lib/settings.nix` for choices/lists + user/machine settings + Omni Settings `src/schema.py` (`PAGES`/`HIDDEN`), `src/descriptions.json`, `setup.sh` app/service list, README row; `nix flake check` (`stranger` proves the template default).
- **Omni Settings page:** read its folder docs; `src/api.py` (`TABS`, `TOP`, `SECTION_TAB`, `shows`, nav), `src/schema.py` (`PAGES`, `PAGE_TITLES`, `MOVES`, `PAIRS`, `HIDDEN`), page `.qml` and `OmniView.qml` (`NAV_SUBTITLES`, `PAGE_INTROS`), `src/descriptions.json`; build/start `bin/omni-settings` without rebuild and look; update `src/CLAUDE.md` same commit.
- **Plugin/RPC:** read SDK `types.gen.d.ts` for `input`/`output`/`events` (V2 fails without `input`/`events`); `curl` `console.opencode.ai` before wiring; load in a session and try it; update `programs/ai/opencode/AGENTS.md` same commit.
- **NixOS module:** read `modules/nixos/CLAUDE.md`; place per table; import with `lib.optionals machine.<name>.enable [./path.nix]`, no `lib.mkIf` body; `alejandra`, `nix flake check`; system service adds `setup.sh` service name.
- **Skill/subagent:** read `modules/home/programs/ai/AGENTS.md`; opencode skill in `opencode/skills/<name>/SKILL.md` (or `shared/skills/` if Claude needs it too) with template `opencode.skills.<camelName> = "on"` and schema/descriptions; shared adds Claude pairs and `claude/agents`/`opencode/agents` copies; `nix flake check`, then load in a session to test.
- **Other:** flake inputs use `/flake-update [input...]` (user runs it); new machine/person uses `./setup.sh`/`add-user` (user runs it); Hyprland back restores `hyprland-backup`, re-adds `"hyprland"` to `windowManager` in `lib/settings.nix`, and sets it in the machine settings.

## Skills and subagents

Load the matching skill with `skill` before starting and follow it; descriptions say
when. `design-picks` (shared with Claude) needs the conversation, browser and user's
picks. Skill dirs: `modules/home/programs/ai/opencode/skills/` and
`modules/home/programs/ai/shared/skills/`. `handoff` writes `.claude/handoffs/`;
`flake-update` runs only when the user runs `/flake-update`.

Forked skills cannot see the chat: pass what changed and why, expect questions back;
inline skills use the conversation.

Subagents in `opencode/agents/`: `build-triager`, `docs-drift-auditor`,
`prose-reviewer` and `public-repo-auditor` (only when the user asks). Start with
`subagent`; `explore` for broad read-only search, `general` for isolated multi-step
work. Without subagent support, do the step yourself: `public-repo-auditor` reads
`git diff --cached` for personal data/private paths/hostnames/tokens;
prose-reviewer cuts words; docs-drift-auditor greps changed paths/names;
build-triager runs
`nix build .#nixosConfigurations.$(hostname).config.system.build.toplevel --no-link 2>&1 | tail -n 40`.

## Formatting

Modules open with a banner copied byte for byte from a neighbour:

```nix
#=====================================================================#
# VIDEO TRIMMER
#=====================================================================#
{pkgs, ...}: {
  home.packages = [pkgs.video-trimmer];
}
```

- Sections `#-- Name` between `#----...----#` rules; items `#--- text`; blank line before headers, none after L1 or between L3 items, one after closing braces; `default.nix` keeps `imports` in a final `#-- Imports` L2 section.
- Take only arguments you use (`deadnix --no-lambda-arg <file>`); format with `alejandra`.
- Comment why, not what, in one or two lines; no session narrative, restated code, standard Nix/upstream explanation, alternatives or long justification. Put a shared gotcha in CLAUDE/AGENTS once with a one-line module pointer. Comments and user-facing text stay plain and short; keep NixOS terms. Lines within 89 columns including trailing comments (`awk 'length>89' <file>`).
- Reformatting never deletes content, including commented-out code and disabled options.

## Writing style

For replies, `README.md`, `docs/` and commit messages; `prose-reviewer` holds the
full rules and does the cut-only pass. Code blocks, output, quotes and table cells
are exempt.

- Lead with the answer. No praise, exclamation marks, upbeat filler or restating.
- Chat: number multi-step work, bold the key line, end with the single next step; group lists over five items under headings without cutting any.
- Full sentences of varied length, plain words and contractions. Avoid "it's not X, it's Y", fragments, short-sentence stacks, rule-of-three lists, rigid parallel bullets, puffery, empty summaries, rating what you describe, and: delve, robust, seamless, leverage, crucial, ensure, comprehensive, streamline, utilize, enhance.
- No em dashes in `README.md`/`docs/` prose (a `path/` — description list dash and README's `**Label:** text` bullets stay). Never add a `---` line to `README.md`; check with `nix run nixpkgs#pulldown-cmark -- < README.md`.
- Date web facts and say where from; `docs/` notes pin time-bound facts to a date or version.
- A reply naming packages or upstream projects ends with **Sources** links.

## Outside the repo

Game files, logs and launcher data live outside the repo; opencode asks before reads
there, so batch them. On `eclipse`/`legion` as `warpledge`, notes are in
`docs/personal/gaming/`; on anyone else's machine, find paths with `ls` and use none
of warpledge's.

**Before touching a world, save or config:** copy beside itself with a dated suffix
(`cp -r <dir> "<dir>.bak-$(date +%F)"`) and edit with the game and its server
stopped; they can rewrite files on exit. Logs: grep `error|exception|caused by`
(`grep -n -i -E 'error|exception|caused by' <log> | head -n 40`), then `sed -n`
around the first hit, never whole. A running server or game is the user's: read tmux
with `tmux capture-pane -p -t <session> | tail -n 40`; never `send-keys`, stop or
restart it. Mod versions and changelogs come from the mod's GitHub, Modrinth or
CurseForge page, never memory; quote version and date. Update that game's note in
the same commit (rule 7).

**Minecraft mod projects:** `~/Projects/ezminer-balanced` (GTNH Omni Utilities,
private `Warpledge/omniutilities-GTNH`), `~/Projects/omnicrafter` (GTNH Omni Crafter,
private `Warpledge/omnicrafter-GTNH`, shared with votex09), and the modern versions, each
with a private repo of the folder's name: `~/Projects/omnicrafter-modern` (NeoForge
1.21.1, with its Forge 1.20.1 branch in `~/Projects/omnicrafter-1201`),
`~/Projects/omniutilities-modern` and `~/Projects/omnienhancements` (Forge 1.20.1). Read a
project's `AGENTS.md` or `CLAUDE.md` before editing. The two GTNH ones share a stack: Minecraft 1.7.10, Forge 10.13.4.1614, GTNH 2.9.x, MCP
stable_12, Jabel (Java 17 syntax, Java 8 runtime); exact GT5U/NEI pins are in each
`dependencies.gradle`, never bump unasked. 1.7.10 dialect: `cpw.mods.fml.*` and
`net.minecraftforge.*`, no `net.neoforged.*`, Fabric or JEI; NEI means NotEnoughItems
2.8.x; Jabel is syntax only (no `List.of`, `Map.of`, `Stream.toList`,
`Optional.isEmpty`, `String.isBlank` or records). Build before claiming:
`./gradlew build`; Omni Utilities also `./gradlew spotlessApply build`; Omni Crafter
hot-reload `tools/deploy.sh` plus `tools/hotswap.sh` (read `tools/CLAUDE.md`); Modern
dev client `./tools/run-client.sh`. Never edit `build/`, `run/` or a deployed jar;
run `./gradlew --stop` when done. A build proves compilation, not behaviour: test a
change with the `minecraft-test` skill (a script inside the game, not the `screen`
tools), and say "in-game untested" for what it didn't cover until the user sees it.
UI/layout uses `design-picks`.
Project specifics are in each project's `AGENTS.md` (remotes, post-commit push, UI
rules, test pack, crash logs: `logs/latest.log` and `crash-reports/`, grep
`Mixin apply failed`, `NoClassDefFoundError`, `AbstractMethodError` first).

**Minecraft modpacks:** read `docs/CLAUDE.md` before a pack change; it lists each
pack's files and generators. GTNH default client since 2026-12-18 is the Omni
instance `GT_New_Horizons_2.9.3_Omni` (2.9.2 Omni and plain 2.9.2 kept for rollback);
notes in `docs/personal/gaming/minecraft_servers/GTNH/` (`2.9.3-omni/` Omni changes,
`2.9.0/` base); hand-added/removed mods also change `mod-sources.json`; updates use
`gtnh-mod-updates`. GregTech Odyssey notes in
`docs/personal/gaming/minecraft_servers/GregTech-Odyssey/`: generated recipe JSON
and maps come from `tools/*.py` (change tables and rerun, never edit generated
output); hand-added jars go in `tools/overlay.json` and `mods.md` together.
TerraFirmaGreg-Modern notes under
`docs/personal/gaming/minecraft_servers/TerraFirmaGreg-Modern/`. warpledge's servers
run on legion from `~/Documents/Minecraft_Servers/` through Omni Server, never tmux or a
plain shell; `machines/legion/CLAUDE.md` has how to reach them.

**tModLoader:** game/logs at
`~/.local/share/Steam/steamapps/common/tModLoader/` with `tModLoader-Logs/`
(`client.log` first, then `Launch.log`); saves/mods/configs at
`~/.local/share/Terraria/tModLoader/` (`Mods/enabled.json`, `ModConfigs/`); `ls`
first since not on every machine;
`docs/personal/gaming/tmodloader-debugging.md` has the rest.

**Other games:** crash/freeze/launch failure uses `game-troubleshooting` first (do
not change launch options before reading it); VN or RPG Maker uses `vn-setup` or
`rpgm-setup`; launch options are in `docs/gaming/launch-parameters.md`.

## Applied learning

Add one-line bullets under 15 words when something fails repeatedly or needs a
workaround. No explanations.

- Scratch QML check files: do not name them `shell.qml`; the Bash hook blocks it.
- Desktop app chat: markdown links in table cells show raw; link outside tables.
- The Console API is `console.opencode.ai`; `opencode.ai/api` serves the app.
- Usage divides by each model's monthly limit, not the plan's cap.
- Picks pages: copy `design-picks/TEMPLATE.html` and serve it with its `serve.py`; never a blank page or a form.
- claude.ai artifact links may not open here; use local `design/` picks pages.
- Picks pages stay out of the repo; serve `/tmp` pages over localhost.
- Embedded browser blocks clipboard writes; use the textarea execCommand fallback.

## Keeping this file current

Shared repo rules, checklists, commands and gotchas stay in step with `CLAUDE.md` in
the same commit and never contradict it. opencode and DeepSeek details live here and
in `modules/home/programs/ai/opencode/AGENTS.md`. A folder's `AGENTS.md` is a
symlink to its `CLAUDE.md`: never replace one with a copy.
