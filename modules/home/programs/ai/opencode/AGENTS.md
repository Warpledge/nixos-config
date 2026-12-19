# opencode tooling

<!-- opencode loads this file when it reads a file in this folder. -->

`opencode.nix` enables opencode and owns the settings that matter most for the daily
DeepSeek sessions: permissions and secret-path policies, the alejandra formatter,
compaction (24k kept tokens), the todo and background-compaction experiments, the MCP
overrides (Context7 on `ai.mcp.context7`; GitHub always off because every tool schema
loads up front and `gh` does the job), the repo agents in `agents/`, the slash commands
in `commands/` and the local V2 plugins under `plugins/`. `OPENCODE_DISABLE_CLAUDE_CODE_SKILLS`
is set so it only reads skills from `~/.agents/skills` (linked by `skills.nix` from
`../shared/skills/` and `skills/`; `opencode.skills.<camelName>` controls each one) and
never lists Claude's copies twice. `opencode-desktop.nix` installs the desktop app.

`plugins/usage-bar/` is a local OpenCode V2 plugin (server, TUI and desktop parts over RPC)
that shows the Go plan's Console spend for the last 5 hours and the UTC week: bars in the
terminal's prompt and home footers and a coloured bar in the desktop app's `window.bottom`
strip, plus DeepSeek's peak hours. Its server part reads the `opencode` OAuth credential
that `/connect` stored, so a footer or bar stuck on `usage ?` means that session expired;
signing in again fixes it. Percentages are each model's Console cost divided by that
model's Go monthly limit, the same figure the Console's Go page shows; `limits.ts` holds
the Go, Go Plus and Go Teams tables, selected on the plugin's settings page. The Console
exposes no plan-block endpoint to a member, so the 5-hour figure is spend over the last 5
hours, not the plan's own block. The desktop bar's PEAK/OFF-PEAK note shows only with
DeepSeek usage in the last 5 hours, since the desktop plugin API has no current model to
read. The same server part watches `machine.flakePath`, whatever project the session is
in, and `/nix/var/nix/profiles/system`: after a turn it emits an RPC event, and the desktop
part shows a green `session.header` badge with Omni Settings' sync glyph while commits or
files are newer than the running build. Clicking the badge or the titlebar item runs
`dms ipc call omniSettings rebuild`, which opens the panel on its own Rebuild dialog
(`OmniPanel.qml`, `rebuildWanted` in `OmniView.qml`), so the mode choice and `canStart()`
stay in one place. A "DMS restart needed" toast with a Restart button appears once per
stale build when `dms.service` runs a store path other than the one on PATH. The desktop
part is a hand-written `gui-experimental.cjs`: the GUI bundle otherwise needs a Vite
build, and the bar is DOM built in that file, coloured with the app's `--color-v2-*`
variables. Each part is a switch under Omni Settings' AI, OpenCode: `opencode.nix` fills
`__TUI__`, `__DESKTOP_BAR__`, `__REBUILD_BADGE__` and `__FLAKE_PATH__` in the plugin's
store copy, which the TUI, the bar, the badge and the server part read.

`plugins/session-rail/` is the Session Cockpit plugin (server and desktop parts, no TUI).
Its server part measures each model request in the `context` hook, as an estimate at about
four characters per token, and answers `pr` through the cached `gh pr view` fields for the
running branch. The desktop part is a Cockpit tab in the side region, a header
toggle, `session.panel` menu item and palette command; it never opens itself or takes over
Review or the browser. Three `ComposerPill` contributions stay above the composer: branch
and context, PR/CI, and replies. The first two have rows for opening the Cockpit,
reviewing or copying the branch and opening failing checks. The replies pill opens a
popover with search over all assistant replies in a fixed-height scroll area, newest
first with two-digit numbers from oldest 01 to newest and relative times on the right;
clicking a reply jumps to it, closes the popover and briefly flashes the target. No
public plugin API exposes a jump, so it scrolls the virtualized timeline: loads older
pages with the session store's `loadMore`, detaches follow with an upward wheel, finds
the owning prompt's `data-message-id` turn, scans its `data-timeline-part-id` row to
center and flash. Subagent sessions stay hidden. The panel shows the branch in its
header and orders the cards Voice, Session, Context, Todo, Background tasks, Changes,
Pull request and CI, Connectors, each with an icon, soft accent border and corner glow.
Every card header folds it with a chevron or click, remembers folded keys in
localStorage, and shows a summary line when folded. The Voice card shows the current or
last spoken text with a dot that pulses while speaking, and Session shows tokens and speed without a price. The Cockpit and
pill RPC calls pass the session directory location, so they reach the right
location's plugin instance.
`opencode.plugins.sessionRail` adds it to `settings.plugins`.

`plugins/voice/` is the voice plugin (server, TUI and desktop parts), a client of the shared
Kokoro daemon (`../shared/voice/`, see `../AGENTS.md`). Its server part subscribes to text,
tool failure and execution events for its own `ctx.location` only, so open projects don't
echo each other's speech, and posts each finished reply to the daemon, which speaks its
closing `🔊` line, which the instruction puts in a final Markdown blockquote. The desktop
part draws that enclosing text part's final blockquote as an accent box in the theme's
primary colour with a click-to-replay `▶` badge. It exposes the `speak` tool and `/voice`
command. Voice, speed,
volume and mute live in the daemon (shared with Claude Code; defaults from `ai.voice.*`);
`opencode.voice.mode` (`summary` or `on-demand`) and `opencode.voice.status` (finish and
failure lines, off by default) stay in the plugin. The desktop Settings page and `/voice`
change them live; the Cockpit Voice card has mute, replay, stop and a Settings link, and
the composer pill has mute, replay and a Settings row. `opencode.plugins.voice` adds the
plugin, fills its socket and defaults, and appends the speak-line instruction to the global
instructions.

`plugins/theme/` reads the matugen-rendered `~/.config/opencode/themes/dank-desktop.json`
over RPC and contributes it as the Dank desktop theme plus the Dank Look styles and its
Settings page. `opencode.gui.*` sets the default layers: aurora, accent chrome, accent
icons, composer glow, chat cards, compact chat type, palette colour roles, chat labels and
turn dividers. The page changes them live, stores overrides in
`~/.config/opencode/dank-look.json`, and Reset clears them. `opencode.plugins.desktopTheme`
adds it. The terminal theme is still `modules/theme/matugen/opencode.json` rendered to
`dank.json`, now in the OpenCode V2 theme format; both templates use the matugen palette
and `dank16` values.

`agents/` holds opencode's V2 copies of the four repo subagents; the Claude frontmatter
versions live in `../claude/agents/`. Edit both when a shared prompt changes. The three
mechanical agents (`build-triager`, `docs-drift-auditor`, `prose-reviewer`) pin
`opencode-go/deepseek-v4.1-flash#low`; `public-repo-auditor` pins `#high` so the leak
check keeps more reasoning than the others without inheriting the parent's `max`.
`commands/` holds global slash commands for the skills and subagents (`commit`, `handoff`,
`flake-update`, `review`, `drift`, `prose`); `global-instructions.md` is installed as
`~/.config/opencode/AGENTS.md` and loaded before every project's `AGENTS.md`.
`settings.policies` denies the read and edit tools on token and state paths
(`~/.nixos-config-mcp`, `~/.ssh`, `~/.config/gh`, `~/.local/share/opencode`,
`~/.config/opencode/service.json`); shell is not sandboxed because skills such as
`moku-bump` read their own tokens through it. `settings.mcp.servers.screen` adds the
shared `screen_mcp.py` server as direct tools (`protocol = "legacy"`, `codemode = false`)
behind `ai.mcp.screen`, default off in the template: `shot`, `act`, `wait`, `burst` and
`run`, returning PNG images for GUI testing on Niri/Wayland. It uses `grim`, `ydotool` and
`tesseract` from `screen-mcp.nix`. Captures default to the main output at logical `0,0`
(`SCREEN_MCP_OUTPUT` overrides it; `output="all"` captures every monitor). `act`, `burst`
and `run` take `window` as a title substring and focus the matching Niri window first when
another window has focus, refusing if none or several match. `run` plays up to 60 steps
(clicks with held modifiers, named keys, key holds, drags, waits, OCR checks) in one call
and returns a text log plus images only for `shot` steps and the failed step; it stops if
focus leaves the target window.
`settings.references.nixos-config` exposes
`machine.flakePath` as a reference from other projects. The zsh completion is built from
`opencode --completions zsh` and loaded after Carapace so it replaces Carapace's spec.
Design picks for the 2026-12-15 cockpit, theme and voice round: Q1A Q2A Q3B Q4A; extras
prci, actions, voicecard, todos, cost. Section design picks: Q1B Q2A Q3C | notes: Q2
header clicks fold | extras: alltoggle (Fold all later removed); Environment moved into
the header path line. Quick actions were later removed and the card colours toned down. Look picks: Q1A Q2A Q3A Q4A | extras: sendglow, accenticons; Q1C
Q2C Q3A | notes: Q1 inline text + dashed outline, B-style Thought label, no left bar |
extras: labels, turnrules. Replies navigator picks: Q1C Q2B Q3A | notes: composer pill
popover, fixed-height scroll area with search on top, click jumps and flashes; newest
first, numbers oldest to newest, relative times on right | extras: times, idx; no copy
button.
