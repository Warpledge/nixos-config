# Claude Code tooling

<!-- Claude Code loads this file when it reads a file in this folder. -->

This folder is Claude Code, Claude Desktop and their hooks, mods and plugins. opencode,
Pi and the local models live in `../opencode/` and `../local/`, with `../shared/` for MCP
servers and neutral skills; `../AGENTS.md` points to them. Skills and subagents are
registered in `claude.nix` from the names in `claude.skills` and `claude.agents`
(camelCase there, kebab-case on disk). Shared repo skills come from
`../shared/skills/<name>/` and Claude-only skills from `skills/<name>/`; Claude-only
frontmatter (`context: fork`, `agent:`, `model:`, `disable-model-invocation`) is injected
from `skillMeta`, and `claude.skillModels`/`agentModels` rewrites `model:` at build time. A
Claude skill or subagent also needs its line in `users/_template/settings.nix`, Omni
Settings' Claude Skills page and `descriptions.json`; opencode-only skills live in
`../opencode/skills/`. Plugins (`claude.plugins.*`) are store-managed; Impeccable's skill
and subagents (not its hooks) come from `../shared/impeccable.nix`; MCP servers come
from `../shared/mcp.nix` behind `ai.mcp.*`, shared with opencode and Pi. Claude Desktop's
Code tab loads them from `~/.claude/` like the CLI, and Chat gets none. Claude Code mods
(hooks modules, the `plugin-authoring` skill) are fetched pinned (Skins, File Tree, Savvy
Progress, and Blast Radius and Replay Theater from one `claude-code-playground` fetch),
each linked whole into `~/.claude/skills/` with `home.file` behind `claude.mods.<name>`;
`mods/` holds patches (Skins': the `matugen` skin read from `~/.config/claude-skins/matugen.json`,
rendered by `theme/matugen/claude-skins.json`, and no update check) and the repo's own
`usage-band` and `voice` mods (`programs.claude-code.plugins` links file by file, and
Claude Code refuses a hooks module that resolves outside the plugin folder). `mods/voice/`
is a client of the shared Kokoro daemon (`../AGENTS.md`, Shared voice): `claude.nix` fills
`__VOICE_SOCKET__` and `__SPEAK_INSTRUCTION__`, and its command is `/speech`, since
`/voice` is Claude Code's own. Its `AssistantMessage` render hook draws a reply's closing
🔊 line in an outlined box (italic, accent colour) with a ▶ that speaks that line again;
the stored reply is unchanged. The 🔊 pulses while the daemon speaks that line, which the
mod polls like the band does. `hooks/spoken.ts` copies the daemon's `MARKER` regex.

`mods/usage-band/` replaces Ribbon, whose drawings and layout it keeps (MIT, `LICENSE`),
and draws in the terminal and the desktop app's Code tab: 5-hour and 7-day percent used
from `$.session.usage()`, each bar with a tick at how far through its window you are
(fill past the tick is ahead of an even pace), and on the row below the prompt cache's
warm or cold state. With `claude.mods.voice` on, a voice row sits under the bars: the
daemon's status (the dot pulses while speaking), the spoken line cut to one row, replay,
stop and mute buttons, voice, speed and volume dropdowns and a Try sample. It polls
`/state` every 10 seconds, each second while speaking or for 20 seconds after a reply or
press; an empty `__VOICE_SOCKET__` (voice mod off) hides it. Its colours come from `~/.config/claude-usage-band/matugen.json`
(`theme/matugen/claude-usage-band.json`), re-read every 30 seconds; until DMS's matugen
has rendered it, the band uses theme keys and drops the art, so no colour lives in the
mod. Its per-model cache prices sit in `mods/usage-band/hooks/cache-art.ts`. It shows no
peak hours: Anthropic removed Claude Code's peak-hour limit cut for Pro and Max on
2026-05-06 (anthropic.com/news/higher-limits-spacex). `claude.mods.rebuildPrompt` adds
buttons reading the same facts as the opencode badge (`../opencode/plugins/usage-bar/`):
Rebuild runs `dms ipc call omniSettings rebuild`, which only opens the Rebuild dialog,
and Restart DMS shows, with one toast per build, when `dms.service` runs a store path
other than the one on PATH. `claude.nix` fills `__FLAKE_PATH__`, `__REBUILD_PROMPT__`
and `__VOICE_SOCKET__` in the store copy, so to check the mod, fill them in a copy first. The engine refuses `$`
passed into a function from another file, though `claude plugin test` can let it through,
so helpers in `hooks/` take plain values or callbacks. Everything else (built-in plugins,
`skillOverrides`, blocked claude.ai connectors in `deniedMcpServers`, plus Claude Desktop's
`ccd_turn` plan-checklist server when `claude.desktopPlanList` is off, model, effort,
output style, the `claude.statusLine` script) goes into `declared` in `claude.nix`, merged
into `~/.claude/settings.json` with `lib/mutable-merge.jq` like Zed's settings, so changes
made in Claude Code stay until the same setting changes in the repo; the Claude Code
switch's reset in Omni Settings puts `~/.claude/declarative-settings.json` back. Check a
mod with `claude plugin validate` and `claude plugin test` on its folder. The subagents
run without CLAUDE.md (`omitClaudeMd`), so each one's file holds everything it needs:
`public-repo-auditor` on Sonnet at medium effort, `prose-reviewer` on Sonnet at low,
`docs-drift-auditor` and `build-triager` on Haiku. The shared `commit` and
`apparmor-check` skills run forked in Claude on Sonnet and Haiku (`context: fork`):
`commit` takes the caller's note as `$ARGUMENTS`; `flake-update` is user-invoked only.
They can't see the chat, so they return questions instead of asking.

`claudeDesktop.matugen` patches Claude Desktop at build time: `claude-desktop.nix` adds
`claude-desktop/matugen-theme.js` to `app.asar` and loads it right after the `"use strict";`
that starts `.vite/build/index.pre.js`, failing the build if that line changes. The script
inserts `~/.config/claude-desktop/matugen.css` into every window and re-inserts it when
matugen rewrites it. The template (`claude-desktop/matugen.css.matugen`) only overrides
the app's colour variables: the chat's HSL triples (`--bg-*`, `--text-*`, `--border-*`,
`--accent-*`, `--brand-*`, status) and the Code tab's `--cds-*` tokens. When an update
leaves part of the app stock, extract the new `resources/app.asar` and `ion-dist` CSS and
look for renamed variables before touching selectors.

Only `.claude/settings.json` is tracked (public); the rest of `.claude/` is gitignored,
including `settings.local.json`, where "always allow" approvals land and can capture a
secret. **Maintenance check:** before committing a `settings.json` change, and in any
CLAUDE.md audit, read both files for tokens, keys, credentialed URLs or private paths;
nothing secret goes in `settings.json`, and stale or sensitive local approvals get pruned.
Bash allow rules stay read-only, since in auto mode a matching allow rule skips the safety
classifier (`autoMode.classifyAllShell` is off by default). `alejandra` is the one writer
(the edit hook runs it anyway). `deadnix --no-lambda-arg` (with or without ` .`) and
`nix flake check`/`show`/`metadata` are exact rules, because a prefix rule would also let
risky flags through (deadnix's `--edit`). `nix build`/`nix eval`/`nix log` stay off:
`--impure --expr` reads and sends out any file, and `--option` can enable `builtins.exec`.
Deny rules enforce rule 1 (rebuild, activation, boot, upgrade and rollback commands). The
`PostToolUse` hook, `modules/home/programs/ai/claude/hooks/post-edit.sh`, runs `alejandra`
on each edited `.nix` file and flags seven things: a new `---` line in `README.md`, a
color literal outside `theme/` (rule 5), the name of any folder in `machines/` or
`users/` (so a fork's own names too) or a `/mnt/` path in a `.nix` file under `modules/` or
`lib/`, a new comment line over 89 columns in a `.nix` file, pyflakes and syntax errors
(`ruff --select F,E9`) in an edited `.py` file, after a `settings.nix` edit under
`machines/` or `users/` any setting `lib/settings.nix` rejects, and after a
`users/_template/settings.nix` edit a reminder to add the toggle to `setup.sh`'s `apps`
list. The hook matches `Write|Edit` only, so a file changed through Bash (`sed`, a
heredoc) skips the formatting and the checks; the `PreToolUse` hook,
`modules/home/programs/ai/claude/hooks/pre-bash.sh`, denies a Bash command that writes a
tracked file in place (`sed -i`, `perl -i`, `>`, `>>`, `tee`) and an `rm` that uses a
variable or is chained (rule 9). The `SessionStart` hook,
`modules/home/programs/ai/claude/hooks/session-start.sh`, prints one line naming any
waiting note in `.claude/handoffs/` (the `handoff` skill, used instead of `/compact`) on
startup and after `/clear`.
