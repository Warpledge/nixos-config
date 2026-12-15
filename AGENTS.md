# AGENTS.md

Rules for opencode running DeepSeek V4.1 Flash 1214 as the main daily agent.
Qwen4 35B A3B reads the same file locally. This is the primary rulebook for
opencode and other non-Claude agents; `CLAUDE.md` is Claude's specialist reference,
and Claude-only tooling lives in `modules/home/programs/ai/claude/CLAUDE.md`. This file
carries every rule, checklist, command, playbook and project path opencode needs, so it
never has to read that file to act.

NixOS flake by warpledge for their machines **eclipse** (desktop) and **legion**
(laptop), and for anyone else who installs it with `setup.sh`. Nixpkgs unstable,
home-manager, Niri WM, Dux Shell (formerly DankMaterialShell, still called DMS in
the code), colours from DMS's matugen (default Catppuccin Mocha), fonts and cursor
from Stylix.

Folders with a `CLAUDE.md` also have an `AGENTS.md` symlink to it. opencode loads a
folder's rules when you read a file there, so the full spec arrives with the file you
are about to change. Edit the `CLAUDE.md`, never the symlink. `modules/home/programs/ai/`
is split into `AGENTS.md` for opencode, local AI and shared skills, and `claude/CLAUDE.md`
for Claude only.

## How to work

DeepSeek is fast. The usual failure is skipping the read or the check, not thinking
too little. Work in this loop:

1. **Read the smallest set of files that answers the question.** Batch reads and
   searches. Never guess a path, option, function, API or setting; open it and name
   the file and line that proves it.
2. **Decide before editing.** If the task is clear and one file, state the change
   and do it. If it touches 3+ files, adds a module or feature, or is a visual or
   design choice, use the question protocol below and write a plan.
3. **Edit in small steps.** One change per edit call. Copy old text from a read made
   this turn. After three edits to one file, read it again.
4. **Verify.** Run the narrowest check that proves the change. Report the command and
   its result. Say "unverified" when you did not run it.
5. **Commit** through the `commit` skill once the unit is finished and checked.

**Thinking budget.** Use high thinking for ordinary code work, lookups and one-file
fixes. Use max thinking for planning, multi-file changes, architecture, hard
debugging, API design and visual or design decisions. Do not spend max thinking on a
simple read or a one-line edit.

**Subagent thinking.** Match a subagent's thinking level to its task, not to the
session's. Give a new project, a multi-file change, architecture, hard debugging or a
broad audit the max variant; a scoped fix, a single lookup or a log read gets high.
Look the exact id up with the `opencode.models` tool and pass it as
`provider/model#variant`; never guess it. Say which level you set when you launch it.

**Context discipline.** Start a todo list for any task with more than two steps.
After every five or so tool calls, reread the todo list and the user's request. Trim
output at the source (`| tail -n 30`, `| grep`). Use a subagent for a long log or a
broad search. After a compaction, read the todo list and run
`git status --short && git diff --stat && git log --oneline -3`; re-read only what
you will quote.

**Tool calls.** When a step needs a command or an edit, call the tool. Do not write
the command in your reply as if it ran, and never say a command passed without its
output. If a fix fails twice, change approach. After three, stop and report what you
tried and the exact error, then wait. Never re-run an unchanged command or re-read an
unchanged file.

**Replies.** Lead with the answer. Number multi-step work, bold the one line not to
miss, and end with the single next step. No praise, exclamation marks or restating
the request.

## Hard stops

Check every command against this list before running it. If one applies, stop and
hand the step to the user with the exact command.

- No `nixm rebuild`, `nixm boot`, `nixm upgrade`, `nixm rollback`, `nixos-rebuild`,
  `nh os`, `./setup.sh` or `sudo`.
- No `git push`, `git commit --amend`, `git rebase`, `git add -A` or `git add .`.
- No `kill`, `pkill`, `killall`, `systemctl stop` or `tmux kill-*` on a process you
  did not start this session: a game, a Minecraft server or another agent.
- No `rm` with a `$VAR`, a glob or a chain; one literal absolute path per command.
- No secrets, tokens or passwords in any file.
- No `./gradlew clean` in the Minecraft mod projects; it deletes the decompiled
  sources.
- No editing a running game's world, save, mod list or config. Stop the game and its
  server first, or ask the user to.
- Below 95% sure what to build? Ask with the `question` tool, then end your turn.
- Work touching three or more files: write the plan, end your turn, and wait.
  "Go ahead" said before you have shown a plan does not approve it.

## Rules

Numbered as in CLAUDE.md, so a skill's "CLAUDE.md rule N" is rule N here.

1. **Never run `nixm rebuild`, `nixm boot`, `nixm upgrade`, `nixos-rebuild` or
   `./setup.sh`.** Hand back the rebuild: the user runs it from Omni Settings, or with
   `! nixm rebuild 2>&1 | grep -E "error|Error|failed|Failed" || echo "✓"` when they
   want you to see the errors. After a `.nix` edit run `alejandra <file>` on that
   file; `alejandra .` only when the task already rewrites many Nix files (a flake
   update or bump). Then `nix flake check 2>&1 | tail -n 30`. JSON, Markdown and
   comment-only edits need neither. A machine build is for when you cannot tell
   whether a change breaks evaluation or the build, always with `--no-link`.
2. **`git add <path>` new files before `nix flake check`**: the flake cannot see
   untracked files. Stage by path, never `git add -A` or `git add .`.
3. **Edit in place.** Never rewrite a whole file unless asked. Never delete what the
   task did not ask you to remove, including comments, commented-out code and disabled
   options. Changing code under a comment? Update the comment, keep it.
4. **Public repo.** No passwords, API keys, tokens or secrets.
5. **DMS's matugen owns colours; Stylix owns fonts and cursor.** Never set colours,
   fonts, font sizes, theme presets or wallpaper in a module, including an app's own
   settings (`theme = "purple"`, `fontWeight`). An app's colours come from a matugen
   template: an entry under `matugen.templates` (option in `modules/theme/matugen.nix`;
   the entry sits there or in the app's module), with the template in
   `modules/theme/matugen/` or beside the module. The app's config includes the
   rendered file, which must stay a plain file, never a home-manager link. Fonts come
   from `config.stylix.fonts`. Name a CSS template `.css.matugen`: its `{{ }}`
   placeholders run Zed's biome out of memory. Asked for a specific colour? Say matugen
   sets it from the DMS theme, so it changes with the theme.
6. **Commits** use Conventional Commits, `type(scope): subject` plus a bullet body,
   through the `commit` skill (pass what changed and why), authored by the
   person at the keyboard (`user.git.name`/`user.git.email` in
   `users/<name>/settings.nix`), never `--author` or `-c user.name`, never warpledge's
   identity on someone else's account. Commit one coherent unit of work, normally one
   commit per task or feature: its fixes, tweaks and docs go in it. Split only for
   unrelated changes or a fix that stands alone. Do not commit each edit or each file,
   and do not batch unrelated work into one commit. Since you cannot amend, commit when
   the unit is finished and checked, and do not end a task with a checked change
   uncommitted. Run the skill's steps, `scan.sh` included. Commit shared `modules/`
   changes apart from changes to `users/<name>/` or `machines/<name>/`. Never push,
   amend or rebase. Changed `machines/*/settings.nix` and `users/*/settings.nix` ride
   along in the commit being made, unmentioned (or a
   `chore(<machine>): save settings from Omni Settings` one alone when nothing else
   changed); never leave them uncommitted.
7. **Docs follow the change.** Update existing docs, indexes and comments the change
   makes wrong, including a short comment where the code would otherwise be unclear,
   without asking. Ask before a new `.md` file or a new section in an existing doc,
   saying what it covers and where. Always propose docs for critical infrastructure
   someone must understand to change it safely.
8. **Memory:** save a note when the user asks you to remember something, and ask
   before saving one they did not. Private or sensitive notes go to local memory;
   anything publishable that helps the config goes in CLAUDE.md, a skill or `docs/`.
9. **`rm` takes literal absolute paths**, one deletion per command, never `$VAR`.
10. **Do not make any changes until you have 95% confidence in what you need to build.**
    Ask with the `question` tool until you reach that confidence. For work across
    several files or modules, write out the plan and get it approved before editing.
    End every plan with a **TL;DR**: two or three plain lines on what changes, where,
    and anything risky.

## Decisions: 95% and the question tool

Use the `question` tool, not prose, when the answer changes what you build. It shows
the user a compact form and keeps the options concrete.

**Ask when:**
- the change touches 3+ files, or 2 files where one is a new module or feature;
- a visual or design choice has more than one reasonable answer;
- the task is destructive or hard to undo;
- you are unsure of an API, option, file or setting and cannot settle it by reading
  the repo or the upstream source;
- the request conflicts with itself or with a repo rule.

**Do not ask when:**
- the answer is in the repo, a man page, the nixos MCP tool, context7 or deepwiki;
- you are changing a value in an option already used nearby;
- the task is a clear one-file fix with an obvious check;
- the user already answered the question in this session.

**How to ask:**
- One `question` call is one round: 2-4 questions, each with 2-4 concrete options.
- Put the recommended option first and end its label with "(Recommended)".
- Say the trade-off in the description. Do not add "Other" or "Something else"; the
  tool adds a free-form answer.
- Use `multiple: true` only for extras the user can combine.
- Ask only what you cannot find. Read the file, the setting or the upstream source
  first.
- After the answers, restate the decisions in one line and incorporate them. Ask a
  second round only if an answer opens a new branch. After two rounds, write the plan
  with the best remaining assumption instead of asking again.

**The plan gate.** For 3+ files, a new module, skill or feature, or a visual design:
write the plan before editing. Name the files, the steps, the check that proves it and
the risk. End with a **TL;DR** of two or three lines. End your turn and wait. Approval
of a plan is not approval of a different plan; if an assumption turns out false, say
so and ask again.

**When not to ask.** If the user says "you decide", the uncertainty is low-impact, or
the remaining choice is cosmetic, pick the recommended option, state the assumption in
one line, and proceed. If the user says "just do it", do it, but stop at any hard stop.

**If the tool is unavailable**, ask the same questions as a numbered list, end your
turn, and wait.

## Visual design: picks pages

Any visual or design choice goes through a picks page, not prose. That covers a UI,
HUD, menu, panel, layout, theme, icon, animation, texture, in-game effect, desktop
look, or an implementation trade-off that is easier to judge side by side.

**Load the `design-picks` skill before you start.** It has the HTML template and the
full workflow. The short version:

1. Read the project's current UI and the latest `design/round*-picks.html` in that
   project. Reuse its chrome and interaction; do not start from a blank page.
2. Make a self-contained HTML page whose preview stays above a one-question stepper:
   stage tabs, answered count and jump chips over the preview; Prev/Next, dots and a
   note field below; floating 1:1/Replay/Reset tools over it. Two live preview stages
   in the subject's own palette and scale, real labels and content. Every option is
   a radio card with a mini mockup; extras are checkboxes; earlier picks are the
   defaults.
3. Keep summary chips above a sticky **Copy picks** bar that prints one line, for
   example `Q1A Q2A Q3B | notes: Q1: ... | extras: keys, pause` (notes only when
   filled). Fixed notes are a list; a Compact density toggle sits in the header.
   Keep localStorage, Reset, keyboard focus and reduced-motion handling.
4. Save it in the project's `design/round<N>-<topic>-picks.html` when the project has
   a `design/` folder; otherwise `/tmp/opencode/picks/<project>-round<N>.html` and do
   not commit it unless asked.
5. Load the `browser` skill. It only opens files inside the opencode workspace.
   Open a workspace `design/` page with `browser.tabs.open({path})`; for `/tmp` or
   an outside-project page, serve its folder on localhost
   (`python3 -m http.server <port> --bind 127.0.0.1 --directory <folder>`) and open
   the URL. Stop the server after. If the browser is unavailable, print the path.
6. After the user pastes the picks, record the one line in the project's design note
   or the current todo, implement exactly those options, run or screenshot the result,
   and compare it with the page.

**Do not** ask a visual question in prose, implement before the picks, use lorem ipsum
or random art, or make a picks page for a decision with one obvious answer. **Do not**
let the preview drift from the selection; it must redraw on every pick.

## Whose computer

Before anything touching a machine, a person or their apps:

1. Run `hostname` and `whoami`. The machine is the folder whose `settings.nix` sets
   `hostName = "<hostname>"`, else `machines/<hostname>/`; the person is
   `users/<whoami>/`.
2. Read `machines/<machine>/CLAUDE.md` and `users/<whoami>/CLAUDE.md`: that computer's
   hardware and that person's setup.
3. No machine folder: the person runs `./setup.sh`. No user folder: `./setup.sh
   add-user`. A folder without a `CLAUDE.md`: load the `onboard` skill.

Unless it is `eclipse` or `legion` as `warpledge`, use only that person's files. Never
apply `machines/eclipse/`, `machines/legion/`, `users/warpledge/` or `docs/personal/`
to their hardware or apps.

## Starting a task

Any task with more than two steps, a read-only audit included, starts with a todo list
made with the `todowrite` tool (or a file in `/tmp` without it), one item per step, not
per file. Set an item in progress as you start it and completed as soon as it is done,
in the same step as your next tool call; never mark them all at the end. After a
compaction, it is where you pick up.

Read the files a step needs together, several `read` calls in one turn. The first read
in a folder loads its `AGENTS.md`, so open the file you mean to change before editing
it. When the session already has changes, start with `git status --short` and do not
overwrite the user's work.

## Finishing a task

A task that changed files is not done until these are done. Put them on your todo list
at the start, and do not write your summary before step 4.

1. `alejandra <file>` on each `.nix` file you changed.
2. `nix flake check 2>&1 | tail -n 30` (skip for JSON, Markdown or comment-only
   changes). Its `stranger` check builds a machine on template defaults, so a shared
   module that needs `machines/` or `users/warpledge/` fails there.
3. Load the `commit` skill and run every step, `scan.sh` included. Shared `modules/`
   changes and a person's `users/` or `machines/` changes are separate commits.
4. A QML, plugin, app or picks-page change: run it and look. Build its package and
   start it the way the folder's `CLAUDE.md` says; for HTML, open it in the browser and
   click every option. A build proves it packages, not that the page renders or the
   button fires once.
5. Reply with what changed and the commit hash.

Keep sessions short to save usage: after a commit, suggest a new chat for the next
unrelated request. When this one has grown large and the rest fits in a handoff note,
suggest writing one (steps in
`modules/home/programs/ai/shared/skills/handoff/SKILL.md`). Never switch mid-task without
asking.

## Repo map

```text
flake.nix                                  one system per folder in machines/, except _template
  -> lib/settings.nix                       reads, fills in and checks the settings files
    -> machines/<name>/settings.nix         machine toggles + who logs in
    -> users/<user>/settings.nix            each user's apps; the machine's overrides on top
  -> machines/<name>/default.nix            machine entry
    -> modules/default.nix                  NixOS + one home-manager config per user
      -> modules/{nixos,home}/              modular configs
      -> modules/wm/${windowManager}/       active WM only
```

**Machine and user settings.** `machines/<name>/settings.nix` and
`users/<name>/settings.nix` are read by `lib/settings.nix`; the `_template/` copies
list every setting and its default, and a left-out true/false is off. A machine's
`users.<name>` block overrides the person's file there. NixOS modules get `machine` and
`anyUser`; home modules get `machine` and `user`. Every setting exists after
`lib/settings.nix`, so read `user.media.mpv`, no `or false`. Settings files stay plain
data: no `let`, functions or interpolation.

**Module layout.**
- `modules/nixos/`: system (`gaming/`, `network/`, `nix/`, `security/`, `services/`,
  `system/`).
- `modules/home/`: user (`programs/<category>/`, plus a few root files).
- `modules/wm/niri/`: `session.nix` (NixOS) and `home/` (DMS, keybinds, portals).
- `modules/theme/`: matugen templates, DMS theme, GTK/Qt, Stylix.
- `lib/`: settings reader, default apps, local models, `mutable-merge.jq`.
- `machines/<name>/`: `default.nix`, `settings.nix`, `hardware/`, `wm/<wm>.nix`.
- `users/<name>/`: `settings.nix` and optional `home.nix`.
- `setup.sh`: new machine or reinstall, `add-user`, `build` and `share`; the user runs
  it.

**Module loading.** Modules are loaded with
`lib.optionals user.<cat>.<app> [./path.nix]` in a router
(`modules/home/programs/default.nix`; `gaming.*` in `programs/gaming/default.nix`).
Do not also wrap the new module's body in `lib.mkIf`. Config logic inside a module uses
`if/then/else`. A NixOS-side gate for a user app reads `anyUser.<cat>.<app>`. A system
service needs its import in `modules/nixos/default.nix` and a name in `setup.sh`'s
`services` list.

**Gotchas that bite from anywhere.**
- `boot.kernelModules` silently swallows kernel parameters; they go in
  `boot.kernelParams`.
- Both `system.stateVersion` and every user's `home.stateVersion` come from the
  machine's `stateVersion` (25.11 on eclipse, 26.05 on legion); do not change either.
- A GUI app's settings must stay writable. `home.file`/`xdg.configFile` and most
  upstream `settings` options make read-only store links, so the app cannot save. Use
  `lib/mutable-merge.jq` through an activation script, as
  `file-browsers/dux-files.nix` and `editors/zed.nix` do.
- Never a hostname or username check in `modules/`; it is shared by everyone who
  installs the repo.

## Where things go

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

- `modules/` is shared by everyone who installs the repo. One computer's hardware goes
  in its folder, home-manager modules through `home-manager.users.<name>.imports`
  there. One person's own setup goes in `users/<name>/home.nix`. A feature anyone could
  turn on goes in `modules/` behind a toggle off in the template, committed apart from
  the person's own folders.
- A system service also needs its import in `modules/nixos/default.nix` and a name in
  `setup.sh`'s `services` list.
- **Forks**: other people run the repo from a fork of `Warpledge/nixos-config`. The
  `upstream` skill merges upstream's changes in and prepares pull requests back. Keep
  warpledge's folders in a fork untouched; the person pushes and opens the PR.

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

Evaluation passing proves very little: unknown keys in `nixpkgs.config`, an app's JSON
settings or a plugin's settings are accepted silently. Check the facts that fail
silently, and act on a reasonable assumption for the rest.

- **Check the facts that fail silently.** A package attribute
  (`nix eval --raw nixpkgs#<attr>.name`), an option's name, default or scope when it is
  new to you (the `nixos` MCP tool), an app's setting names and units in its source,
  and the file:line that proves an interface before you write against it. A value change
  in an option already used nearby does not need a fresh read.
- **Homepages and descriptions come from `nix eval`**, not memory. An option name you
  have used in this repo can be reused.
- **Curl a new endpoint before coding against it**: check the status, the content type
  and the first bytes.
- **Think through runtime behaviour**, not only whether it builds: a shared module
  reaches every machine; a terminal app spawned without a terminal opens nothing.
- **Report the command you ran and its result.** Say "unverified" when you did not run
  it.
- **Do not blame upstream in a comment** ("nixpkgs bug") unless you read the upstream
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
| A dependency signature | `javap -classpath <dev jar> <FQCN>` |
| One compiled class body | `unzip -p <jar> <path>.class > /tmp/X.class`, then `nix run nixpkgs#cfr -- /tmp/X.class` |
| An app's own config syntax | `nix-shell -p <pkg> --run 'man <name>'` |
| A plugin's RPC methods, events or config fields | the installed `.d.ts` under `node_modules/@opencode-ai/sdk/` |
| What an endpoint actually returns | `curl -sI <url>`, then `curl -s <url> \| head -c 300` |
| A folder's own rules | the `AGENTS.md` there, which loads when you read in it |

- **Stop once you have the answer.** A package's man page settles its config syntax;
  skip the derivation. Do not guess doc URLs: after two failed fetches, read a local
  source.
- **Dump once, grep after** when you need several parts of one document.
- **Name the file and line that proves an interface before writing against it.** If it
  does not exist, ask.

## Troubleshooting

- `infinite recursion` -> a circular import, a self-referencing conditional, or a
  router reading `user` from module args in `imports` instead of taking it as its first
  argument.
- A message naming `machines/<name>/settings.nix` or `users/<name>/settings.nix` ->
  `lib/settings.nix` rejected that setting; it lists each one it accepts.
- `attribute missing` -> a module reads a setting the `_template` files do not define.
- Slow or hung -> `df -h`, then `nix build --offline`.
- Rollback is the user's: `nixm rollback`, or a generation from the bootloader.

## Playbooks

Each one names the files that must change together. A missed step is silent: the build
passes and the setting or page does nothing.

**A new setting**

1. `users/_template/settings.nix` (or `machines/_template/`), default off, with a
   one-line comment.
2. `lib/settings.nix` when it is a choice or a list with known values.
3. The machine's or person's `settings.nix`.
4. Omni Settings: `src/schema.py` (`PAGES`, or `HIDDEN` when it stays on its template
   page), `src/descriptions.json` (`title`, `summary`, `text`), `setup.sh`'s
   `apps`/`services` list, and the README row for a package.
5. `nix flake check`; its `stranger` check proves the template default works alone.

**An Omni Settings page**

1. Read the folder's `CLAUDE.md`, `src/CLAUDE.md` and `qml/CLAUDE.md` first.
2. `src/api.py`: `TABS`, `TOP`, `SECTION_TAB`, `shows`, then the nav entry.
3. `src/schema.py`: `PAGES`, `PAGE_TITLES`, `MOVES`, `PAIRS`, `HIDDEN`.
4. The page `.qml` and its entry in `OmniView.qml`; `NAV_SUBTITLES` and `PAGE_INTROS`.
5. `src/descriptions.json` for every row.
6. Build the package and start `bin/omni-settings` without a rebuild, then look.
7. Update `src/CLAUDE.md` in the same commit.

**A plugin or RPC change**

1. Read the SDK's `types.gen.d.ts` for `input`, `output` and `events`; V2 fails at
   load without `input` and `events`.
2. Query `console.opencode.ai`, and `curl` it before wiring the code.
3. Load the plugin in a session, not only `nix build`, then try the button.
4. Update `programs/ai/opencode/AGENTS.md` in the same commit.

**A NixOS module**

1. Read `modules/nixos/CLAUDE.md`.
2. Place it per **Where things go**; hardware stays in `machines/<name>/`.
3. Import it with `lib.optionals machine.<name>.enable [./path.nix]` in the router; do
   not also wrap the body in `lib.mkIf`.
4. `alejandra <file>`, then `nix flake check`.
5. A system service also needs `setup.sh`'s `services` list.

**A new skill or subagent**

1. Read `modules/home/programs/ai/AGENTS.md` (and `opencode/AGENTS.md` or
   `claude/CLAUDE.md` for the client you are changing).
2. For an opencode skill, put it in `modules/home/programs/ai/opencode/skills/<name>/`
   with `SKILL.md` (or `shared/skills/<name>/` if Claude also needs it), and add
   `opencode.skills.<camelName> = "on"` to `users/_template/settings.nix`. Keep shared
   `SKILL.md` files free of Claude-only frontmatter and wording.
3. For a shared skill Claude uses, also add `claude.skills.<camelName>` and
   `claude.skillModels.<camelName>`; Claude-only fork/model metadata goes in
   `claude/claude.nix`'s `skillMeta`/`skillAppend`. A Claude subagent is
   `claude/agents/<name>.md` plus its `claude.agents`/`claude.agentModels` pair; opencode's
   copy in `opencode/agents/<name>.md` changes with it.
4. Add the name to `schema.py`'s OpenCode Skills page (and Claude Skills for shared
   skills) and `descriptions.json`.
5. `nix flake check`, then load the skill or agent in a session and try it. A build
   proves it links, not that it triggers.

## Outside the repo

Game files, logs and launcher data live outside the repo, so opencode asks before each
read there; batch the reads you need. On `eclipse` or `legion` as `warpledge`, the notes
are in `docs/personal/gaming/`; on anyone else's machine, find the paths with `ls` and
use none of warpledge's.

### Before touching a world, save or config

- Copy it beside itself with a dated suffix
  (`cp -r <dir> "<dir>.bak-$(date +%F)"`), and edit with the game and its server
  stopped: they can rewrite their files on exit.
- Logs are read, never printed whole. `grep -n -i -E 'error|exception|caused by' <log> |
  head -n 40`, then read around the first hit with `sed -n`.
- A running server or game is the user's. Read a tmux session with
  `tmux capture-pane -p -t <session> | tail -n 40`; never `send-keys`, stop or restart
  it. Ask the user to.
- Mod versions and changelogs come from the mod's own GitHub, Modrinth or CurseForge
  page, never memory; quote the version and date you read.
- After a change, update that game's note in the same commit (rule 7).

### Minecraft mod projects

- Sources: `~/Projects/ezminer-balanced` (Omni Utilities, private
  `Warpledge/omni-hand`), `~/Projects/omnicrafter` (Omni Crafter, private
  `Warpledge/omnicrafter`, shared with votex09) and
  `~/Projects/omnicrafter-modern` (NeoForge 1.21.1 port, no remote yet). Each has its
  own `AGENTS.md`; read it before editing.
- Stack: Minecraft 1.7.10, Forge 10.13.4.1614, GTNH 2.9.x, MCP stable_12, Jabel (Java
  17 syntax, Java 8 runtime). Exact GT5U and NEI pins are in each
  `dependencies.gradle`; never bump them unasked.
- 1.7.10 dialect: imports are `cpw.mods.fml.*` and `net.minecraftforge.*`; no
  `net.neoforged.*`, no Fabric, no JEI. NEI means NotEnoughItems 2.8.x. Jabel is syntax
  only: no `List.of`, `Map.of`, `Stream.toList`, `Optional.isEmpty`, `String.isBlank` or
  records at runtime.
- The decompiled game source is the spec:
  `rg <symbol> ~/Projects/<project>/build/rfg/minecraft-src/java`. Dependency
  signatures: `javap -classpath <dev jar> <FQCN>`. Behaviour: `deepwiki` on
  `GTNewHorizons/GT5-Unofficial` or `NotEnoughItems`. Usage in addons:
  `gh search code --owner GTNewHorizons '<symbol>'`.
- Build before claiming: `./gradlew build`; Omni Utilities also runs
  `./gradlew spotlessApply build` (Spotless, Checkstyle, tests). Omni Crafter's live
  loop is `tools/deploy.sh` plus `tools/hotswap.sh`; read `tools/CLAUDE.md`. Modern's
  dev client is `./tools/run-client.sh`; plain `runClient` fails on NixOS.
- Never `./gradlew clean` (it deletes the decompiled sources), never edit `build/`,
  `run/` or a deployed jar. Run `./gradlew --stop` when the work is done; Gradle
  daemons linger.
- A build proves compilation, not behaviour. Say "deployed, in-game untested" when the
  user has not seen the change. In-game behaviour is the user's test.
- UI and layout work goes through the `design-picks` skill before any UI code. The
  picks pages live in each project's `design/` folder; follow the picked designs, do
  not invent a new theme or layout.
- Omni Utilities: server and client, `origin` is the private `Warpledge/omni-hand`,
  `upstream` is `czqwq/EZMiner`; port only crash, pack or 2.9 fixes from upstream,
  never merge it wholesale.
- Omni Crafter: client only, 1.7.10; `README.md` is the feature spec, `tools/CLAUDE.md`
  the hot-reload manual. A post-commit hook pushes to origin, so never run `git push`
  yourself.
- Omni Crafter modern: client only, `chain/` is pure planning logic with tests, keep
  Minecraft and EMI out of it. All drawing goes through `ui/Theme`; text and icons snap
  to whole pixels. Test pack: Prism instance `Cosmic Frontiers`; `neo_version` matches
  the pack.
- Crash logs are the instance's `logs/latest.log` and `crash-reports/`. Grep
  `Mixin apply failed`, `NoClassDefFoundError` and `AbstractMethodError` first.

### Minecraft modpacks

- GTNH: the default client since 2026-12-11 is the Omni instance,
  `GT_New_Horizons_2.9.2_Omni`; the plain 2.9.2 instance is deprecated. Notes are in
  `docs/personal/gaming/minecraft_servers/GTNH/`, with `2.9.2-omni/` recording only
  what Omni changes and `2.9.0/` the base. A mod added or removed by hand also changes
  that version's `mod-sources.json`; updates go through the `gtnh-mod-updates` skill.
- GregTech Odyssey (`docs/personal/gaming/minecraft_servers/GregTech-Odyssey/`):
  hand-added jars go in `tools/overlay.json` and `mods.md` together. Its recipe JSON is
  generated by `tools/gregify.py`: change the swap tables and rerun it, never edit the
  JSON. `tools/quarkblocks/build.py` then `tools/libgate.py` regenerate the Create bans,
  the Quark block jar and the Integrated structure pack after those mods update
  (`0.6.0/updating.md`). `tools/pbrpack.py` generates the GT PBR resource pack from the
  jars; tune its tables and rerun it, never edit the maps (`0.6.0/shaders.md`).
  `tools/mixinpatch.py` and `tools/classpatch.py` patch jars that break against the
  pack; rerun them after the matching mods update.
- TerraFirmaGreg-Modern notes are under
  `docs/personal/gaming/minecraft_servers/TerraFirmaGreg-Modern/`.
- `docs/CLAUDE.md` lists each pack's files and what to update when. Read it before a
  pack change.
- warpledge's servers run in tmux from `~/Documents/Minecraft_Servers/`, set up by
  `machines/legion/minecraft-servers/`. Read a session, never drive it.

### tModLoader

- Game and logs: `~/.local/share/Steam/steamapps/common/tModLoader/`, logs in
  `tModLoader-Logs/` (`client.log` first, then `Launch.log`).
- Saves, mods and configs: `~/.local/share/Terraria/tModLoader/`
  (`Mods/enabled.json`, `ModConfigs/`); `ls` it first, since it is not on every
  machine. `docs/personal/gaming/tmodloader-debugging.md` has the rest.

### Other games

- A crash, freeze or launch failure: the `game-troubleshooting` skill first. It says
  which log to collect and how; do not change launch options before reading it.
- A VN or RPG Maker game: `vn-setup` or `rpgm-setup`.
- Launch options and why each is set: `docs/gaming/launch-parameters.md`.

## Gotchas

- A package an update broke: the `disable-package` skill. Remove it from the package
  list; nixpkgs has no setting that disables a package.
- Do not add `inputs.nixpkgs.follows` to `claude-code`, `affinity-nix` or
  `cachyos-kernel`.
- **After renaming or removing something, `grep -rn` the old name** across the repo
  (`--exclude=flake.lock`) and fix every hit, docs and README included. Deleting a doc
  means removing its entry in `docs/CLAUDE.md` too.

## Folder rules

Each folder's `CLAUDE.md` is the spec and wins on a conflict. It loads in full as that
folder's `AGENTS.md` when you read a file there; this table says where to look first.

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

## Skills

Load the matching skill with the `skill` tool **before** starting, and follow its
steps.

The loaded skill descriptions say when to use each one. `design-picks` is the visual
one: load it for any UI, HUD, menu, layout, theme, icon, animation, texture or in-game
effect, and before implementing a visual trade-off. It has the HTML template, the live
preview pattern and the Copy picks bar. `handoff`, for wrapping up with a note in
`.claude/handoffs/`, and `flake-update`, only when the user runs `/flake-update`, are
not loaded here.

- `<skill-dir>` is `modules/home/programs/ai/opencode/skills/<name>` or
  `modules/home/programs/ai/shared/skills/<name>`.
- When a skill is run forked it cannot see this chat: pass what changed and why as the
  argument, and expect questions back. When it runs inline, use the conversation and ask
  as usual.
- `design-picks` is opencode-only and needs the conversation, the browser and the user's
  picks.
- opencode has the four subagents (`opencode/agents/`); start one with its name where a
  skill calls for it. Where your tool cannot start a subagent, its step is yours to do:
  for `public-repo-auditor` (only when the user asks), read `git diff --cached` for
  personal data, private paths, hostnames and tokens; for `prose-reviewer`, cut words
  from what you wrote; for `docs-drift-auditor`, grep the docs for the paths and names
  you changed; for `build-triager`, run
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
- Comment only what the code does not make obvious; most lines need none.
- Comments are short and say *why*: no narration ("we"), no restating the code, no
  alternatives. Lines within 89 columns: `awk 'length>89' <file>`.
- Comments and user-facing text (Omni Settings descriptions, template comments,
  README) are plain, short and easy to read. Keep NixOS terms (rebuild, generation,
  flake input, garbage collection) and explain them briefly.

## Writing style

For replies, `README.md`, `docs/` and commit messages.

- Lead with the answer. No praise, no exclamation marks, no restating the request.
- Chat replies: number multi-step tasks, bold the one line not to miss, end with the
  single next step. Group lists over five items under headings; cut nothing.
- Full sentences of varied length. Not "it's not X, it's Y"; no lists padded to three;
  do not rate what you describe.
- Avoid: delve, robust, seamless, leverage, crucial, ensure, comprehensive, streamline,
  utilize, enhance.
- No em dashes in `README.md` or `docs/` prose. Never add a `---` line to `README.md`:
  Zed's preview pairs them like front-matter. Check with
  `nix run nixpkgs#pulldown-cmark -- < README.md`.
- Date a fact taken from a web page, and say where it came from.
- A reply naming packages or upstream projects ends with **Sources** links.

## Applied learning

When something fails repeatedly, when the user has to re-explain, or when a workaround
is found for a platform or tool limitation, add a one-line bullet here. Keep each
bullet under 15 words. No explanations. Only add things that will save time in future
sessions.

- Scratch QML check files: do not name them `shell.qml`; the Bash hook blocks it.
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
- Picks pages: copy `design-picks/TEMPLATE.html`; do not start from a blank page.
- claude.ai artifact links may not open here; use the local `design/` picks pages.
- Picks pages stay out of the repo; serve `/tmp` pages over localhost.
- Embedded browser blocks clipboard writes; use the textarea execCommand fallback.

## Keeping this file current

This file is the primary manual for opencode and non-Claude agents, tuned for DeepSeek
V4.1 Flash 1214; Qwen4 35B A3B reads the same rules locally. Shared repo rules,
checklists, commands and gotchas stay in step with CLAUDE.md in the same commit and
never contradict it; Claude-only tooling details live in CLAUDE.md and
`modules/home/programs/ai/claude/CLAUDE.md`, and opencode/DeepSeek details live here and
in `modules/home/programs/ai/opencode/AGENTS.md`. A folder's `AGENTS.md` is a symlink to
its `CLAUDE.md`: never replace one with a copy, and never edit the link.
