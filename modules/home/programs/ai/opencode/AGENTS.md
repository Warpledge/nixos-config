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

`plugins/session-rail/` is a second local OpenCode V2 plugin (server and desktop parts, no
TUI). Its server part measures each model request in the `context` hook: system parts,
instruction sources, tool schemas and messages, at about four characters per token, served
to the panel over RPC. The desktop part is a `Panel` tab in the session's side region, a
`session.panel` menu item and a palette command; it reads the project and branch, context,
MCP servers and integrations, changes and background tasks from the app's data stores, so
only the split needs the server. `opencode.nix` adds the plugin path to `settings.plugins`
when `opencode.plugins.sessionRail` is on. The split appears after the session's next turn
and is labelled as an estimate; the used total is the app's own last-step figure.

`agents/` holds opencode's V2 copies of the four repo subagents; the Claude frontmatter
versions live in `../claude/agents/`. Edit both when a shared prompt changes. `commands/`
holds global slash commands for the skills and subagents (`commit`, `handoff`,
`flake-update`, `review`, `drift`, `prose`); `global-instructions.md` is installed as
`~/.config/opencode/AGENTS.md` and loaded before every project's `AGENTS.md`.
`settings.policies` denies the read and edit tools on token and state paths
(`~/.nixos-config-mcp`, `~/.ssh`, `~/.config/gh`, `~/.local/share/opencode`,
`~/.config/opencode/service.json`); shell is not sandboxed because skills such as
`moku-bump` read their own tokens through it. `settings.references.nixos-config` exposes
`machine.flakePath` as a reference from other projects. The zsh completion is built from
`opencode --completions zsh` and loaded after Carapace so it replaces Carapace's spec.
