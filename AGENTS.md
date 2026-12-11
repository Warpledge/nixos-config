# AGENTS.md

Rules for opencode, Zed's agent and Pi, including the local models they run. Claude
Code reads `CLAUDE.md`; opencode, Zed's agent, Pi and their local models read this
file, which carries the rules and the daily workflow in full. `CLAUDE.md` has the
long-form reference.

Every folder with a `CLAUDE.md` also has an `AGENTS.md` symlink to it. opencode
loads that folder's rules when you read a file there, so the full spec arrives with
the file you are about to change. Edit the `CLAUDE.md`, never the symlink.

NixOS flake by warpledge for their machines **eclipse** (desktop) and **legion**
(laptop), and for anyone else who installs it with `setup.sh`. Nixpkgs unstable,
home-manager, Niri WM, Dux Shell (formerly DankMaterialShell, still called DMS in
the code), colours from DMS's matugen (default Catppuccin Mocha), fonts and cursor
from Stylix.

## Hard stops

Check each command against this list before you run it. If one applies, stop and
hand the step to the user with the exact command.

- No `nixm rebuild`, `nixm boot`, `nixm rollback`, `nixos-rebuild`, `nh os`,
  `./setup.sh` or `sudo`.
- No `git push`, `git commit --amend`, `git rebase`, `git add -A` or `git add .`.
- No `kill`, `pkill`, `killall`, `systemctl stop` or `tmux kill-*` on a process you
  didn't start this session: a game, a Minecraft server or another agent.
- No `rm` with a `$VAR`, a glob or a chain; one literal absolute path per command.
- No secrets, tokens or passwords in any file.
- Below 95% sure what to build? Ask, then end your turn. Don't guess and continue.
- Work touching three or more files: write the plan, end your turn, and wait.
  "Go ahead" said before you've shown a plan doesn't approve it.

## Whose computer

Before anything touching a machine, a person or their apps:

1. Run `hostname` and `whoami`. The machine is the folder whose `settings.nix` sets
   `hostName = "<hostname>"`, else `machines/<hostname>/`; the person is
   `users/<whoami>/`.
2. Read `machines/<machine>/CLAUDE.md` and `users/<whoami>/CLAUDE.md`: that
   computer's hardware and that person's setup.
3. No machine folder: the person runs `./setup.sh`. No user folder: `./setup.sh
   add-user`. A folder without a `CLAUDE.md`: load the `onboard` skill.

Unless it's `eclipse` or `legion` as `warpledge`, use only that person's files. Never
apply `machines/eclipse/`, `machines/legion/`, `users/warpledge/` or `docs/personal/`
to their hardware or apps.

## Applied Learning

When something fails repeatedly, when the user has to re-explain, or when a workaround is found for a platform/tool limitation, add a one-line bullet here. Keep each bullet under 15 words. No explanations. Only add things that will save time in future sessions.

- Scratch QML check files: don't name them `shell.qml`; the Bash hook blocks it.
- Desktop app chat: markdown links in table cells show raw; link outside tables.
- Any `$`, `|`, `;` or `&&` in a command containing `rm` is blocked; run `rm` alone.
- Mod builds in `~/Projects`: run `./gradlew --stop` when done; daemons linger.
- Folder `AGENTS.md` is a symlink to `CLAUDE.md`: edit that, never the link.
- A plugin RPC needs `input` and `events`; V2 fails at load without them.
- The Console API is `console.opencode.ai`; `opencode.ai/api` serves the app.
- Usage divides by each model's monthly limit, not the plan's cap.
- 1.7.10 mods: API from memory is modern Minecraft; grep `build/rfg/minecraft-src/java`.
- Jabel is syntax only; 1.7.10 has no `List.of`, `Map.of` or records.
- Omni Crafter/Omni Utilities: `./gradlew clean` deletes the decompiled sources.

## Rules

Numbered as in CLAUDE.md, so a skill's "CLAUDE.md rule N" is rule N here.

1. **Never run `nixm rebuild`, `nixm boot`, `nixos-rebuild` or `./setup.sh`.** Hand
   back the rebuild: the user runs it from Omni Settings, or with
   `! nixm rebuild 2>&1 | grep -E "error|Error|failed|Failed" || echo "✓"` when they
   want you to see the errors. After a `.nix` edit run `alejandra <file>` on that
   file; `alejandra .` only when the task already rewrites many Nix files (a flake
   update or bump). Then `nix flake check 2>&1 | tail -n 30`. JSON, Markdown and
   comment-only edits need neither. A machine build is for when you can't tell
   whether a change breaks evaluation or the build, always with `--no-link`.
2. **`git add <path>` new files before `nix flake check`**: the flake can't see
   untracked files. Stage by path, never `git add -A` or `git add .`.
3. **Edit in place.** Never rewrite a whole file unless asked. Never delete what
   the task didn't ask you to remove, including comments, commented-out code and
   disabled options. Changing code under a comment? Update the comment, keep it.
4. **Public repo.** No passwords, API keys, tokens or secrets.
5. **DMS's matugen owns colours; Stylix owns fonts and cursor.** Never set colours,
   fonts, font sizes, theme presets or wallpaper in a module, including an app's
   own settings (`theme = "purple"`, `fontWeight`). An app's colours come from a
   matugen template: an entry under `matugen.templates` (option in
   `modules/theme/matugen.nix`; the entry sits there or in the app's module), with
   the template in `modules/theme/matugen/` or beside the module. The app's config
   includes the rendered file, which must stay a plain file, never a home-manager
   link. Fonts come from `config.stylix.fonts`. Name a CSS template `.css.matugen`:
   its `{{ }}` placeholders run Zed's biome out of memory. Asked for a specific
   colour? Say matugen sets it from the DMS theme, so it changes with the theme.
6. **Commits** use Conventional Commits, `type(scope): subject` plus a bullet body,
   through the `commit` skill (forked: pass what changed and why), authored by the
   person at the keyboard (`user.git.name`/`user.git.email` in
   `users/<name>/settings.nix`), never `--author` or `-c user.name`, never
   warpledge's identity on someone else's account. Commit one coherent unit of
   work, normally one commit per task or feature: its fixes, tweaks and docs go in
   it. Split only for unrelated changes or a fix that stands alone. Don't commit
   each edit or each file, and don't batch unrelated work into one commit. Since
   you can't amend, commit when the unit is finished and checked, and don't end a
   task with a checked change uncommitted. Run the skill's steps, `scan.sh`
   included. Commit shared `modules/` changes apart from changes to
   `users/<name>/` or `machines/<name>/`. Never push, amend or rebase. Changed
   `machines/*/settings.nix` and `users/*/settings.nix` ride along in the commit
   being made, unmentioned (or a `chore(<machine>): save settings from Omni
   Settings` one alone when nothing else changed); never leave them uncommitted.
7. **Docs follow the change.** Update existing docs, indexes and comments the change
   makes wrong, including a short comment where the code would otherwise be unclear,
   without asking. Ask before a new `.md` file or a new section in an existing doc,
   saying what it covers and where. Always propose docs for critical infrastructure
   someone must understand to change it safely.
8. **Memory:** save a note when the user asks you to remember something, and ask
   before saving one they didn't. Private or sensitive notes go to local memory;
   anything publishable that helps the config goes in CLAUDE.md, a skill or `docs/`.
9. **`rm` takes literal absolute paths**, one deletion per command, never `$VAR`.
10. **Do not make any changes until you have 95% confidence in what you need to build.** Ask me follow-up questions until you reach that confidence. For work across several files or modules, write out the plan and get it approved before editing. End every plan with a **TL;DR**: two or three plain lines on what changes, where, and anything risky.

## Starting a task

Any task with more than two steps, a read-only audit included, starts with a todo
list made with the `todowrite` tool (or a file in `/tmp` without it), one item per
step, not per file. Set an item in progress as you start it and completed as
soon as it's done, in the same step as your next tool call; never mark them all at
the end. After a compaction, it's where you pick up. Read the files a step needs together, several `read` calls in one turn.
The first read in a folder loads its `AGENTS.md`, so open the file you mean to
change before editing it.

## Finishing a task

A task that changed files isn't done until these are done. Put them on your todo
list at the start, and don't write your summary before step 4.

1. `alejandra <file>` on each `.nix` file you changed.
2. `nix flake check 2>&1 | tail -n 30` (skip for JSON, Markdown or comment-only
   changes). Its `stranger` check builds a machine on template defaults, so a
   shared module that needs `machines/` or `users/warpledge/` fails there.
3. Load the `commit` skill and run every step, `scan.sh` included. Shared
   `modules/` changes and a person's `users/` or `machines/` changes are separate
   commits.
4. A QML, plugin or app change: run it and look. Build its package and start it
   the way the folder's `CLAUDE.md` says. A build proves it packages, not that the
   page renders or the button fires once.
5. Reply with what changed and the commit hash.

Keep sessions short to save usage: after a commit, suggest a new chat for the next
unrelated request. When this one has grown large and the rest fits in a handoff
note, suggest writing one (steps in
`modules/home/programs/ai/skills/handoff/SKILL.md`). Never switch mid-task without
asking.

## Working habits

**Tool calls**

- When a step needs a command or an edit, call the tool. Don't write the command
  in your reply as if it ran, and never say a command passed without its output.
- Copy an edit's old text from a read made this turn, whitespace included. If an
  edit fails, read those lines again; don't resend the same text.
- One change per edit call, in file order. After three edits to one file, read it
  again before the next.

**Read before you write**

- Never assume a path, option, function, attribute or setting exists. `ls`,
  `grep -rn` or read it first, and name the file and line that shows it.
- Before saying a setting is on or off, check the person's `settings.nix` and the
  machine's `users.<name>` block, which overrides it.
- Before editing a `.nix` file, read it and one sibling that does the same thing,
  and copy that pattern.

**Scope**

- Make the smallest change that does what was asked. No extra options, helpers,
  refactors, renames or new files the task didn't ask for.
- Touch only the files the task needs. Something else looks wrong? Say so in your
  reply; don't fix it.
- When a rule or skill says ask or wait, end your turn with the question.
- Don't restructure existing code to fit a change. If the change needs that, ask
  first.
- If something an approved option assumed turns out false, say so and ask again
  before acting.
- Any visual or design choice (a UI, HUD, menu, layout, theme, desktop look,
  in-game effect; in this repo, a mod or any other project): make an
  interactive HTML picks page instead of asking in prose. A live preview in the
  subject's own colours redraws on every pick, and you can use it (hover,
  click, toggle). Each option is a radio (clicking its mockup picks it), extras
  are checkboxes, the person's earlier picks are the defaults, and a Copy picks
  button gives one line to paste back. Remake it with each round of picks.

**Long tasks**

- After every five or so tool calls, reread your todo list and the user's request,
  and check you are still doing what they asked.
- If a fix fails twice, change approach. After three, stop and report what you
  tried and the exact error, then wait.
- Don't re-run an unchanged command or re-read an unchanged file.
- Read each file once, only what the task touches; two or three sibling modules are
  enough to learn a pattern.
- Trim output at the source: `| tail -n 30`, `| grep`. Never print a store listing,
  a derivation, a full build log or a whole game log.
- After a compaction, read the todo list and run
  `git status --short && git diff --stat && git log --oneline -3`; re-read only
  what you'll quote.
- While exploring, read several files in one step: one `shell` call with several
  `cat`s, or several tool calls together. A step with a single small read wastes a
  round-trip. Finish one file's edits before starting the next.
- When asked "where are we?", give a short status (done, blocked, next) and wait.

## Commands

```bash
nix flake check                    # Evaluate every output, no build
nix build .#nixosConfigurations.$(hostname).config.system.build.toplevel --no-link
alejandra <file>                   # One file; `alejandra .` only for a multi-file task
nix fmt .                          # Same formatter; a bare `nix fmt` waits on stdin
nixm lint                          # deadnix --no-lambda-arg + statix check, non-blocking
nix flake update <name>            # Bump one input; all of them are /flake-update
run <pkg> [args]                   # zsh: nix run nixpkgs#<pkg>, nothing installed
nixm                               # fzf menu of every subcommand; alias `n`
```

- `nixm boot` instead of `nixm rebuild` when an update bumps glibc, systemd, niri or
  xwayland-satellite: a live switch froze the desktop (2026-10). `nixm rollback` is
  the user's too.
- `nixm upgrade` is `nixm rebuild --update`; `nixm flake-update` bumps every input.

## Verify what fails silently

Evaluation passing proves very little: unknown keys in `nixpkgs.config`, an app's
JSON settings or a plugin's settings are accepted silently. Check the facts that
fail silently, and act on a reasonable assumption for the rest.

- **Check the facts that fail silently.** A package attribute
  (`nix eval --raw nixpkgs#<attr>.name`), an option's name, default or scope when
  it's new to you (the `nixos` MCP tool), an app's setting names and units in its
  source, and the file:line that proves an interface before you write against it.
  A value change in an option already used nearby doesn't need a fresh read.
- **Homepages and descriptions come from `nix eval`**, not memory. An option name
  you've used in this repo can be reused.
- **Curl a new endpoint before coding against it**: check the status, the content
  type and the first bytes.
- **Think through runtime behaviour**, not only whether it builds: a shared module
  reaches every machine; a terminal app spawned without a terminal opens nothing.
- **Report the command you ran and its result.** Say "unverified" when you didn't
  run it.
- **Don't blame upstream in a comment** ("nixpkgs bug") unless you read the upstream
  code and it shows the bug.

## Looking things up

| Need | Use |
| --- | --- |
| Package metadata | `nix eval --raw nixpkgs#<pkg>.meta.homepage` |
| nixpkgs packages, NixOS and home-manager options | the `nixos` MCP tool |
| Library, SDK or API docs | `context7` |
| Upstream releases, tags, issues, files | `gh` read-only: `gh release list -R <owner>/<repo>` |
| How an upstream repo works (DMS, niri-flake, stylix, Tsunagu) | `deepwiki` |
| How other public flakes configure something | the `grep` MCP tool (grep.app) |
| 1.7.10 or GTNH API behaviour | `deepwiki` on `GTNewHorizons/GT5-Unofficial` or `NotEnoughItems` |
| Real GTNH addon usage of an API | `gh search code --owner GTNewHorizons '<symbol>'` |
| A 1.7.10 class or method | `rg` in `~/Projects/<mod>/build/rfg/minecraft-src/java` |
| An app's own config syntax | `nix-shell -p <pkg> --run 'man <name>'` |
| A plugin's RPC methods, events or config fields | the installed `.d.ts` under `node_modules/@opencode-ai/sdk/` |
| What an endpoint actually returns | `curl -sI <url>`, then `curl -s <url> \| head -c 300` |
| A folder's own rules | the `AGENTS.md` there, which loads when you read in it |

- **Stop once you have the answer.** A package's man page settles its config
  syntax; skip the derivation. Don't guess doc URLs: after two failed fetches, read
  a local source.
- **Dump once, grep after** when you need several parts of one document.

## Troubleshooting

- `infinite recursion` → a circular import, a self-referencing conditional, or a
  router reading `user` from module args in `imports` instead of taking it as its
  first argument.
- A message naming `machines/<name>/settings.nix` or `users/<name>/settings.nix`
  → `lib/settings.nix` rejected that setting; it lists each one it accepts.
- `attribute missing` → a module reads a setting the `_template` files don't define.
- Slow or hung → `df -h`, then `nix build --offline`.
- Rollback is the user's: `nixm rollback`, or a generation from the bootloader.

## Where things go

`flake.nix` → `lib/settings.nix` (reads the settings files) →
`machines/<name>/default.nix` → `modules/default.nix` → `modules/{nixos,home}/`
and the active WM's `modules/wm/<wm>/`.

| Change | Path |
| --- | --- |
| Shared system config | `modules/nixos/` |
| Shared user config | `modules/home/` |
| A user app toggle | `users/_template/settings.nix` (off), then `users/<name>/settings.nix` |
| A machine toggle (service, kernel, WM) | `machines/_template/settings.nix` (off), then `machines/<name>/settings.nix` |
| One user's change on one machine | `users.<name>` block in `machines/<machine>/settings.nix` |
| Monitors, bars, GPU env for one machine | `machines/<name>/wm/<wm>.nix`, never a shared module |
| WM behaviour for everyone | `modules/wm/<wm>/home/` |
| matugen templates, DMS theme, GTK/Qt, Stylix | `modules/theme/` |
| Something only one machine will want | `machines/<name>/`, never `modules/` |
| Something only one person will want | `users/<name>/home.nix` (a home-manager module) |

- `modules/` is shared by everyone who installs the repo. One computer's hardware
  goes in its folder, home-manager modules through
  `home-manager.users.<name>.imports` there. One person's own setup goes in
  `users/<name>/home.nix`. A feature anyone could turn on goes in `modules/` behind
  a toggle off in the template, committed apart from the person's own folders.
- Both `system.stateVersion` and every user's `home.stateVersion` come from the
  machine's `stateVersion` (`25.11` on eclipse, `26.05` on legion). DO NOT CHANGE
  either.
- Never a hostname or username check in `modules/`: it's shared by everyone who
  installs the repo.
- A system service also needs its import in `modules/nixos/default.nix` and a
  name in `setup.sh`'s `services` list.
- Modules are loaded by `lib.optionals user.<cat>.<app> [./path.nix]` in a router
  (`modules/home/programs/default.nix`; `gaming.*` in `programs/gaming/default.nix`).
  Don't also wrap the new module's body in `lib.mkIf`. NixOS modules get `machine`
  and `anyUser`; home modules get `machine` and `user`. Every setting exists after
  `lib/settings.nix`, so read `user.media.mpv`, no `or false`. Settings files stay
  plain data: no `let`, functions or interpolation.
- **Forks**: other people run the repo from a fork of `Warpledge/nixos-config`. The
  `upstream` skill merges upstream's changes in and prepares pull requests back. Keep
  warpledge's folders in a fork untouched; the person pushes and opens the PR.

## Playbooks

Each one names the files that must change together. A missed step is silent: the
build passes and the setting or page does nothing.

**A new setting**

1. `users/_template/settings.nix` (or `machines/_template/`), default off, with a
   one-line comment.
2. `lib/settings.nix` when it is a choice or a list with known values.
3. The machine's or person's `settings.nix`.
4. Omni Settings: `src/schema.py` (`PAGES`, or `HIDDEN` when it stays on its
   template page), `src/descriptions.json` (`title`, `summary`, `text`),
   `setup.sh`'s `apps`/`services` list, and the README row for a package.
5. `nix flake check`; its `stranger` check proves the template default works alone.

**An Omni Settings page**

1. Read the folder's `CLAUDE.md`, `src/CLAUDE.md` and `qml/CLAUDE.md` first.
2. `src/api.py`: `TABS`, `TOP`, `SECTION_TAB`, `shows`, then the nav entry.
3. `src/schema.py`: `PAGES`, `PAGE_TITLES`, `MOVES`, `PAIRS`, `HIDDEN`.
4. The page `.qml` and its entry in `OmniView.qml`; `NAV_SUBTITLES` and
   `PAGE_INTROS`.
5. `src/descriptions.json` for every row.
6. Build the package and start `bin/omni-settings` without a rebuild, then look.
7. Update `src/CLAUDE.md` in the same commit.

**A plugin or RPC change**

1. Read the SDK's `types.gen.d.ts` for `input`, `output` and `events`; V2 fails
   at load without `input` and `events`.
2. Query `console.opencode.ai`, and `curl` it before wiring the code.
3. Load the plugin in a session, not only `nix build`, then try the button.
4. Update `programs/ai/CLAUDE.md` in the same commit.

**A NixOS module**

1. Read `modules/nixos/CLAUDE.md`.
2. Place it per **Where things go**; hardware stays in `machines/<name>/`.
3. Import it with `lib.optionals machine.<name>.enable [./path.nix]` in the
   router; do not also wrap the body in `lib.mkIf`.
4. `alejandra <file>`, then `nix flake check`.
5. A system service also needs `setup.sh`'s `services` list.

## Outside the repo

Game files, logs and launcher data live outside the repo, so opencode asks before
each read there; batch the reads you need. On `eclipse` or `legion` as `warpledge`,
the notes are in `docs/personal/gaming/`; on anyone else's machine, find the paths
with `ls` and use none of warpledge's.

- **Before editing a world, a save, a mod list or a game config**, copy it beside
  itself with a dated suffix (`cp -r <dir> "<dir>.bak-$(date +%F)"`), and edit with
  the game and its server stopped: they can rewrite their files on exit.
- **Logs are read, never printed whole.** `grep -n -i -E 'error|exception|caused by'
  <log> | head -n 40`, then read around the first hit with `sed -n`.
- **A running server or game is the user's.** Read a tmux session with
  `tmux capture-pane -p -t <session> | tail -n 40`; never `send-keys`, stop or
  restart it. Ask the user to.
- **Mod versions and changelogs come from the mod's own GitHub, Modrinth or
  CurseForge page**, never memory; quote the version and date you read.
- **After a change, update that game's note** in the same commit (rule 7).

**Minecraft** (PrismLauncher)

- Instance: `~/.local/share/PrismLauncher/instances/<instance>/.minecraft/`, with
  `logs/latest.log`, `crash-reports/`, `mods/` and `config/`.
- warpledge's servers run in tmux from `~/Documents/Minecraft_Servers/`, set up by
  `machines/legion/minecraft-servers/`.
- GTNH: `docs/personal/gaming/minecraft_servers/GTNH/<version>/`. A mod added or
  removed by hand also changes that version's `mod-sources.json`; updates go
  through the `gtnh-mod-updates` skill.
- GregTech Odyssey (`docs/personal/gaming/minecraft_servers/GregTech-Odyssey/`):
  hand-added jars go in `tools/overlay.json` and `mods.md`
  together. Its recipe JSON is generated by `tools/gregify.py`: change the swap
  tables and rerun it, never edit the JSON. `tools/quarkblocks/build.py` then
  `tools/libgate.py` regenerate the Create bans, the Quark block jar and the
  Integrated structure pack after those mods update (`0.6.0/updating.md`).
  `tools/pbrpack.py` generates the GT PBR resource pack from the jars; tune its
  tables and rerun it, never edit the maps (`0.6.0/shaders.md`).
- `docs/CLAUDE.md` lists each pack's files and what to update when.

**Minecraft mods** (warpledge's)

- Sources: `~/Projects/ezminer-balanced` (Omni Utilities, private
  `Warpledge/omni-hand`) and `~/Projects/omnicrafter` (Omni Crafter, ex Craft
  Chain, private `Warpledge/omnicrafter`). Each has its own `AGENTS.md`; read it
  before editing. Its NeoForge 1.21.1 port is `~/Projects/omnicrafter-modern`
  (`docs/todo/omni-crafter-modern.md`).
- Stack: Minecraft 1.7.10, Forge 10.13.4.1614, GTNH 2.9.x, MCP stable_12, Jabel
  (Java 17 syntax, Java 8 runtime). Exact GT5U and NEI pins are in each
  `dependencies.gradle`.
- The decompiled game source is the spec:
  `rg <symbol> ~/Projects/<project>/build/rfg/minecraft-src/java`. Dependency
  signatures: `javap -classpath <dev jar> <FQCN>`. Behaviour: `deepwiki` on
  `GTNewHorizons/GT5-Unofficial` or `NotEnoughItems`. Usage in addons:
  `gh search code --owner GTNewHorizons '<symbol>'`.
- Build before claiming: `./gradlew build` (Omni Utilities also Spotless,
  Checkstyle and tests). Omni Crafter's live loop is `tools/deploy.sh` plus
  `tools/hotswap.sh`; read `tools/CLAUDE.md`.
- Never `./gradlew clean` (it deletes the decompiled sources), never bump
  `dependencies.gradle` or the buildscript unasked, never edit `build/`, `run/`
  or a deployed jar. In-game behaviour is the user's test.
- The pack notes are under `docs/personal/gaming/minecraft_servers/GTNH/`; the
  active PrismLauncher instance is GTNH 2.9.2.

**tModLoader**

- Game and logs: `~/.local/share/Steam/steamapps/common/tModLoader/`, logs in
  `tModLoader-Logs/` (`client.log` first, then `Launch.log`).
- Saves, mods and configs: `~/.local/share/Terraria/tModLoader/` (`Mods/enabled.json`,
  `ModConfigs/`); `ls` it first, since it isn't on every machine.
  `docs/personal/gaming/tmodloader-debugging.md` has the rest.

**Other games**

- A crash, freeze or launch failure: the `game-troubleshooting` skill first. It
  says which log to collect and how; don't change launch options before reading it.
- A VN or RPG Maker game: `vn-setup` or `rpgm-setup`.
- Launch options and why each is set: `docs/gaming/launch-parameters.md`.

## Gotchas

- **A GUI app's settings must stay writable.** `home.file`/`xdg.configFile` and
  most upstream `settings` options make read-only store links, so the app can't
  save. Use `lib/mutable-merge.jq` through an activation script, as
  `modules/home/programs/file-browsers/dux-files.nix` and `editors/zed.nix` do.
- A package an update broke: the `disable-package` skill. Remove it from the
  package list; nixpkgs has no setting that disables a package.
- Don't add `inputs.nixpkgs.follows` to `claude-code`, `affinity-nix` or
  `cachyos-kernel`.
- **After renaming or removing something, `grep -rn` the old name** across the
  repo (`--exclude=flake.lock`) and fix every hit, docs and README included.
  Deleting a doc means removing its entry in `docs/CLAUDE.md` too.

## Folder rules

Each folder's `CLAUDE.md` is the spec and wins on a conflict. It loads in full as
that folder's `AGENTS.md` when you read a file there; this table says where to look
first.

| About to edit | The folder's rules are in |
| --- | --- |
| Omni Settings page or backend | `modules/home/programs/system/omni-settings/CLAUDE.md`, `src/CLAUDE.md`, `qml/CLAUDE.md` |
| Omni Server, or an Omni Settings QML file it shares | `modules/home/programs/gaming/omni-server/CLAUDE.md` |
| A skill, subagent, MCP entry or opencode setting | `modules/home/programs/ai/CLAUDE.md` |
| A NixOS module | `modules/nixos/CLAUDE.md` |
| A home-manager module | `modules/home/CLAUDE.md` |
| `lib/`: settings, default apps, mutable-merge | `lib/CLAUDE.md` |
| App colours, matugen templates, Stylix | `modules/theme/CLAUDE.md` |
| Niri, DMS, portals, keybinds | `modules/wm/CLAUDE.md` |
| FreeTube settings or blocklist | `modules/home/programs/media/freetube/CLAUDE.md` |
| A note under `docs/` | `docs/CLAUDE.md` |

## Skills

Load the matching skill with the `skill` tool **before** starting, and follow its
steps.

The loaded skill descriptions say when to use each one. Two aren't loaded here:
`handoff`, for wrapping up with a note in `.claude/handoffs/`, and `flake-update`,
only when the user runs `/flake-update`.

- `<skill-dir>` is `modules/home/programs/ai/skills/<name>`.
- `commit`, `freetube-sync` and `apparmor-check` run forked: they can't see this
  chat, so pass what changed and why as the argument, and expect questions back.
- opencode has the four subagents (`opencode-agents/`); start one with its name
  where a skill calls for it. Where your tool can't start a subagent, its step is
  yours to do: for
  `public-repo-auditor` (only when the user asks), read `git diff --cached` for
  personal data, private paths, hostnames and tokens; for `prose-reviewer`, cut
  words from what you wrote; for `docs-drift-auditor`, grep the docs for the paths
  and names you changed; for `build-triager`, run
  `nix build .#nixosConfigurations.$(hostname).config.system.build.toplevel --no-link 2>&1 | tail -n 40`.

## Formatting

Every module opens with a banner; copy it byte for byte from a neighbour:

```nix
#=====================================================================#
# VIDEO TRIMMER
#=====================================================================#
{pkgs, ...}: {
  home.packages = [pkgs.video-trimmer];
}
```

- Sections: `#-- Name` between two `#----...----#` rules; items: `#--- text`.
- Take only the arguments you use; `deadnix --no-lambda-arg <file>` finds the rest.
- Comment only what the code doesn't make obvious; most lines need none.
- Comments are short and say *why*: no narration ("we"), no restating the code,
  no alternatives. Lines within 89 columns: `awk 'length>89' <file>`.
- Comments and user-facing text (Omni Settings descriptions, template comments,
  README) are plain, short and easy to read. Keep NixOS terms (rebuild,
  generation, flake input, garbage collection) and explain them briefly.

## Writing style

For replies, `README.md`, `docs/` and commit messages.

- Lead with the answer. No praise, no exclamation marks, no restating the request.
- Chat replies: number multi-step tasks, bold the one line not to miss, end
  with the single next step. Group lists over five items under headings; cut
  nothing.
- Full sentences of varied length. Not "it's not X, it's Y"; no lists padded to
  three; don't rate what you describe.
- Avoid: delve, robust, seamless, leverage, crucial, ensure, comprehensive,
  streamline, utilize, enhance.
- No em dashes in `README.md` or `docs/` prose. Never add a `---` line to
  `README.md`: Zed's preview pairs them like front-matter. Check with
  `nix run nixpkgs#pulldown-cmark -- < README.md`.
- Date a fact taken from a web page, and say where it came from.
- A reply naming packages or upstream projects ends with **Sources** links.

## Keeping this file current

CLAUDE.md is the source. When it changes a rule, a path or a gotcha listed here,
this file changes in the same commit. Don't add anything here that contradicts it.
A folder's `AGENTS.md` is a symlink to its `CLAUDE.md`: never replace one with a
copy, and never edit the link.
