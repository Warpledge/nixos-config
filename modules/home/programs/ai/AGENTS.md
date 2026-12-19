# AI tooling - opencode, local models and Claude

<!-- opencode and local agents read this when they work in this folder. -->

This folder splits the daily-driver opencode/DeepSeek setup and the local-model playground
from Claude:

- `opencode/` — opencode, its plugins, agents, commands, global instructions and `skills/`;
  the main area. See its `AGENTS.md` for opencode settings and details.
- `local/` — Pi (`pi.nix`), llama-swap (`llama-swap.nix`) and LM Studio (`lmstudio.nix`).
- `shared/` — `mcp.nix` (MCP servers and key files behind `ai.mcp.*`, shared by Claude,
  opencode and Pi), `screen_mcp.py` and `screen-mcp.nix` (the `screen` MCP server
  behind `ai.mcp.screen`: `shot`, `act`, `wait` text/change, and `burst`), and
  `skills/` (neutral skills used by both opencode and Claude).
- `claude/` — Claude Code, Claude Desktop, hooks, mods, plugins, Claude agents and
  Claude-only skills; its `CLAUDE.md` has the rest.

opencode gets enabled shared and opencode-only skills linked into `~/.agents/skills` by
`opencode/skills.nix` (controlled by `opencode.skills.<camelName> = "on"`/`"off"`). Claude
gets only the shared skills, built in `claude/claude.nix` with its Claude-only frontmatter
injected, plus any future Claude-only skill under `claude/skills/`. Shared skill files hold
neutral frontmatter (`name`, `description`) and work inline: never put `context: fork`,
`agent:`, `model:` or "In Claude Code" wording in a shared file. To add an opencode skill,
put it in `opencode/skills/<name>/` with `SKILL.md` (or `shared/skills/` if both need it),
add `opencode.skills.<camelName> = "on"` to `users/_template/settings.nix`, and add its row
to `schema.py`'s OpenCode Skills page and `descriptions.json`; a shared skill also needs
the `claude.skills`/`claude.skillModels` pair and the Claude Skills page. Claude-only
fork/model/argument metadata lives in `claude/claude.nix`'s `skillMeta` and `skillAppend`.
Impeccable (`shared/impeccable.nix`, behind `claude.impeccable` and `opencode.impeccable`)
is pinned from upstream rather than kept in the repo: its skill, opencode command, Claude
subagents and engine binary, which `IMPECCABLE_BIN` points the launcher at.

`shared/mcp.nix` creates the server definitions and token files in `~/.nixos-config-mcp/`
for all three clients; its `ai.mcp.*` toggles replace the old `claude.mcp.*` names
(`lib/settings.nix` still folds the old ones in). opencode and Pi skip GitHub because its
tool schemas fill a local context and `gh` does the job.

`local/llama-swap.nix` serves the models picked in `localAi` (`lib/local-ai.nix`) and
writes its `models.json`; `local/pi.nix` gives Pi llama-swap's first coding model, the
shared MCP servers and the matugen `pi` theme, merging `~/.pi/agent/{models,settings,mcp}.json`
with `mutable-merge.jq`; `local/lmstudio.nix` installs LM Studio.
