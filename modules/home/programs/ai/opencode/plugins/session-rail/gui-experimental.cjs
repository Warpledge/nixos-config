"use strict";
//=====================================================================#
// SESSION COCKPIT - DESKTOP PANEL AND PILLS
//=====================================================================#
// A visible Cockpit tab in the side panel plus compact composer pills for
// branch, context and PR/CI. The pills stay above the composer while Review
// or the browser owns the side panel.
const {Command, ComposerPill, MenuItem, Panel, Plugin, Slot, Style} = require("@opencode/plugin/gui");
const {Changes} = require("@opencode/plugin/gui/review");
const {lastAssistantWithUsage} = require("@opencode/client/solid");
const {createSignal} = require("solid-js");

const ID = "session-rail";
const TAB = "main";
const KEY = `${ID}:${TAB}`;
const REFRESH_MS = 2000;
const PR_REFRESH_MS = 15_000;
const CHILDREN_MS = 20_000;
const FINISHED = 5;
const REPLIES_TTL_MS = 4000;
const REPLIES_PAGE = 200;
const REPLIES_MAX_PAGES = 100;
const REPLY_FLASH_MS = 1800;
const REPLY_SNIPPET_MAX = 160;
const REPLY_JUMP_BUDGET_MS = 6000;
const REPLY_SEARCH_PROBES = 24;
const REPLY_SCAN_STEPS = 140;
const REPLY_SETTLE_MS = 30;
const REPLY_SETTLE_FRAMES = 10;

// Matches rpc.ts. The client only reads ids, method names and events.
const Rail = {
  id: "session-rail",
  methods: {
    context: {
      input: {
        type: "object",
        properties: {sessionID: {type: "string"}},
        required: ["sessionID"],
        additionalProperties: false,
      },
      output: {type: "object", properties: {}, additionalProperties: true},
    },
    pr: {
      input: {
        type: "object",
        properties: {directory: {type: "string"}},
        required: ["directory"],
        additionalProperties: false,
      },
      output: {type: "object", properties: {}, additionalProperties: true},
    },
  },
  events: {
    changed: {schema: {type: "object", properties: {}, additionalProperties: true}},
  },
};

// Matches voice/rpc.ts; the cockpit voice card talks to the voice plugin.
const Voice = {
  id: "voice",
  methods: {
    state: {
      input: {type: "object", properties: {}, additionalProperties: false},
      output: {type: "object", properties: {}, additionalProperties: true},
    },
    update: {
      input: {type: "object", properties: {}, additionalProperties: true},
      output: {type: "object", properties: {}, additionalProperties: true},
    },
    stop: {
      input: {type: "object", properties: {}, additionalProperties: false},
      output: {type: "object", properties: {}, additionalProperties: true},
    },
    replay: {
      input: {type: "object", properties: {}, additionalProperties: false},
      output: {type: "object", properties: {}, additionalProperties: true},
    },
  },
  events: {
    changed: {schema: {type: "object", properties: {}, additionalProperties: true}},
  },
};

const GROUPS = [
  ["messages", "Messages"],
  ["tools", "Tools"],
  ["mcpTools", "MCP tools"],
  ["system", "System prompt"],
  ["memory", "Memory files"],
  ["skills", "Skills"],
  ["mcpInstructions", "MCP instructions"],
  ["agents", "Custom agents"],
  ["instructions", "Instructions"],
];

const GROUP_COLOR = {
  messages: "var(--color-v2-icon-icon-accent)",
  tools: "var(--color-v2-state-fg-info)",
  mcpTools: "var(--color-v2-text-text-code-accent)",
  system: "var(--color-v2-state-fg-warning)",
  memory: "var(--color-v2-state-fg-success)",
  skills: "var(--color-v2-state-fg-danger)",
  mcpInstructions: "var(--color-v2-text-text-muted)",
  agents: "var(--color-v2-text-text-code-accent)",
  instructions: "var(--color-v2-border-border-strong)",
};

const STATUS = {
  connected: "connected",
  pending: "starting",
  disabled: "off",
  needs_auth: "sign in",
  failed: "failed",
  unknown: "?",
};

const ICONS = {
  voice:
    '<path d="M2.5 6.2h2.3L8 3.6v8.8L4.8 9.8H2.5z"/><path d="M10.5 5.8a3.2 3.2 0 0 1 0 4.4"/><path d="M12.6 3.8a6 6 0 0 1 0 8.4"/>',
  chart:
    '<path d="M2.5 13.5h11"/><path d="M4 13V9.5M8 13V5.5M12 13V7.5"/>',
  layers:
    '<path d="M8 2.5 13.5 5.5 8 8.5 2.5 5.5z"/><path d="M2.5 8.5 8 11.5l5.5-3"/><path d="M2.5 11.3 8 14.3l5.5-3"/>',
  todo:
    '<path d="M3 4.2l1 1 2-2M3 8.2l1 1 2-2M3 12.2l1 1 2-2"/><path d="M8 4h5M8 8h5M8 12h5"/>',
  activity:
    '<path d="M1.8 8h2.6L6 3.8l3 8.4L10.6 8h3.6"/>',
  diff:
    '<path d="M3.5 2.2h5.2l3 3v8.6h-8.2z"/><path d="M8.7 2.2v3h3"/><path d="M5.6 8h4.8M8 5.6v4.8"/>',
  pr:
    '<circle cx="3.8" cy="3.6" r="1.5"/><circle cx="3.8" cy="12.4" r="1.5"/><path d="M3.8 5.1v5.8"/><circle cx="11.8" cy="12.4" r="1.5"/><path d="M11.8 10.9V6.8a3 3 0 0 0-3-3H7.2"/><path d="M8.5 2.4 7 3.8l1.5 1.4"/>',
  link:
    '<path d="M6.7 9.3a3.3 3.3 0 0 0 4.7 0l2-2a3.3 3.3 0 0 0-4.7-4.7l-1.1 1.1"/><path d="M9.3 6.7a3.3 3.3 0 0 0-4.7 0l-2 2a3.3 3.3 0 0 0 4.7 4.7l1.1-1.1"/>',
  branch:
    '<circle cx="3.8" cy="3.6" r="1.5"/><circle cx="3.8" cy="12.4" r="1.5"/><circle cx="11.8" cy="4.4" r="1.5"/><path d="M3.8 5.1v5.8"/><path d="M11.8 5.9v1.8a3 3 0 0 1-3 3H3.8"/>',
};

function iconNode(name, cls = "sr-ico") {
  const el = node("span", cls);
  el.innerHTML = `<svg viewBox="0 0 16 16" aria-hidden="true" focusable="false">${ICONS[name] ?? ""}</svg>`;
  return el;
}

const CSS = `
.sr-panel {display:flex;flex-direction:column;gap:8px;min-height:0;padding:2px 12px 14px;overflow-y:auto;color:var(--color-v2-text-text-base);font-size:12px;line-height:1.4;}
.sr-hero {display:flex;flex-direction:column;gap:3px;padding:2px 2px 4px;}
.sr-hero-title {font-size:14px;font-weight:700;display:flex;align-items:center;gap:6px;}
.sr-hero-sub {display:flex;align-items:center;justify-content:space-between;gap:8px;color:var(--color-v2-text-text-muted);font-size:11px;}
.sr-hero-path {overflow:hidden;text-overflow:ellipsis;white-space:nowrap;min-width:0;}
.sr-hero-branch {flex:none;display:inline-flex;align-items:center;gap:4px;font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:10.5px;color:var(--color-v2-text-text-base);}
.sr-ico {display:inline-flex;flex:none;width:12px;height:12px;}
.sr-ico svg {width:100%;height:100%;display:block;stroke:currentColor;fill:none;stroke-width:1.6;stroke-linecap:round;stroke-linejoin:round;}
.sr-sec-icon {color:color-mix(in srgb,var(--sr-accent,var(--color-v2-text-text-muted)) 78%,var(--color-v2-text-text-muted));}
.sr-hero-branch .sr-ico {width:11px;height:11px;color:var(--color-v2-text-text-muted);}
.sr-btn .sr-ico {width:11px;height:11px;}
.sr-sec {position:relative;border:1px solid color-mix(in srgb,var(--sr-accent,var(--color-v2-border-border-muted)) 26%,var(--color-v2-border-border-muted));border-radius:9px;padding:8px 10px 9px;background:radial-gradient(120% 90% at 0 0,color-mix(in srgb,var(--sr-accent,transparent) 10%,transparent),transparent 56%),color-mix(in srgb,var(--color-v2-background-bg-layer-01) 85%,transparent);overflow:hidden;}
.sr-sec.ctx {--sr-accent:var(--color-v2-state-fg-info);}
.sr-sec.pr {--sr-accent:var(--color-v2-state-fg-success);}
.sr-sec.chg {--sr-accent:var(--color-v2-state-fg-warning);}
.sr-sec.todo {--sr-accent:var(--color-v2-text-text-code-accent);}
.sr-sec.task {--sr-accent:var(--color-v2-text-text-muted);}
.sr-sec.cost {--sr-accent:var(--color-v2-state-fg-success);}
.sr-sec.voice {--sr-accent:var(--color-v2-icon-icon-accent);}
.sr-sec.conn {--sr-accent:var(--color-v2-text-text-muted);}
.sr-sec-head {display:flex;align-items:center;gap:6px;margin-bottom:5px;cursor:pointer;user-select:none;}
.sr-sec-head:hover .sr-sec-title {filter:brightness(1.15);}
.sr-sec-title {margin-right:auto;font-size:10px;font-weight:700;letter-spacing:.09em;text-transform:uppercase;color:color-mix(in srgb,var(--sr-accent,var(--color-v2-text-text-muted)) 82%,var(--color-v2-text-text-muted));}
.sr-sec-meta {font-size:10px;color:var(--color-v2-text-text-muted);}
.sr-sec-body {display:flex;flex-direction:column;gap:4px;}
.sr-sec-summary {display:none;font-size:11px;line-height:1.35;color:var(--color-v2-text-text-muted);margin-top:3px;overflow-wrap:anywhere;}
.sr-sec.collapsed .sr-sec-head {margin-bottom:0;}
.sr-sec.collapsed .sr-sec-body {display:none;}
.sr-sec.collapsed .sr-sec-meta, .sr-sec.collapsed .sr-sec-action {display:none;}
.sr-sec.collapsed .sr-sec-summary {display:block;}
.sr-chevron {flex:none;display:inline-flex;align-items:center;justify-content:center;font:inherit;font-size:10px;line-height:1;color:var(--color-v2-text-text-muted);background:none;border:0;padding:2px 1px;cursor:pointer;transition:transform .12s;}
.sr-chevron:hover {color:var(--color-v2-text-text-base);}
.sr-sec.collapsed .sr-chevron {transform:rotate(-90deg);}
.sr-voice-box {border:1px solid var(--color-v2-border-border-muted);border-radius:7px;padding:6px 8px;background:color-mix(in srgb,var(--color-v2-icon-icon-accent) 5%,transparent);}
.sr-voice-box.speaking {border-color:color-mix(in srgb,var(--color-v2-state-fg-success) 36%,transparent);background:color-mix(in srgb,var(--color-v2-state-fg-success) 6%,transparent);}
.sr-voice-label {font-size:9px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:color-mix(in srgb,var(--color-v2-icon-icon-accent) 85%,var(--color-v2-text-text-muted));margin-bottom:3px;}
.sr-voice-box.speaking .sr-voice-label {color:var(--color-v2-state-fg-success);}
.sr-voice-text {font-size:13px;line-height:1.45;color:var(--color-v2-text-text-base);overflow-wrap:anywhere;display:-webkit-box;-webkit-line-clamp:5;-webkit-box-orient:vertical;overflow:hidden;}
.sr-row {display:flex;align-items:center;gap:6px;min-width:0;}
.sr-between {display:flex;align-items:center;justify-content:space-between;gap:8px;}
.sr-muted {color:var(--color-v2-text-text-muted);}
.sr-faint {color:var(--color-v2-text-text-faint);}
.sr-num {font-variant-numeric:tabular-nums;}
.sr-trunc {overflow:hidden;text-overflow:ellipsis;white-space:nowrap;min-width:0;}
.sr-mono {font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:10.5px;}
.sr-dot {display:inline-block;flex:none;width:7px;height:7px;border-radius:50%;background:var(--color-v2-text-text-muted);}
.sr-dot.ok {background:var(--color-v2-state-fg-success);}
.sr-dot.warn {background:var(--color-v2-state-fg-warning);}
.sr-dot.bad {background:var(--color-v2-state-fg-danger);}
.sr-dot.info {background:var(--color-v2-state-fg-info);}
.sr-dot.accent {background:var(--color-v2-icon-icon-accent);}
@keyframes sr-dot-pulse {50% {opacity:.35;transform:scale(.7);}}
@media (prefers-reduced-motion: no-preference) {.sr-dot.sr-pulse {animation:sr-dot-pulse 1.2s ease-in-out infinite;}}
.sr-badge {display:inline-flex;align-items:center;gap:4px;padding:1px 7px;border-radius:999px;font-size:10px;font-weight:600;border:1px solid var(--color-v2-border-border-muted);color:var(--color-v2-text-text-base);background:color-mix(in srgb,var(--color-v2-background-bg-layer-02) 65%,transparent);}
.sr-badge.ok {color:var(--color-v2-state-fg-success);border-color:color-mix(in srgb,var(--color-v2-state-fg-success) 45%,transparent);background:color-mix(in srgb,var(--color-v2-state-fg-success) 12%,transparent);}
.sr-badge.warn {color:var(--color-v2-state-fg-warning);border-color:color-mix(in srgb,var(--color-v2-state-fg-warning) 45%,transparent);background:color-mix(in srgb,var(--color-v2-state-fg-warning) 12%,transparent);}
.sr-badge.bad {color:var(--color-v2-state-fg-danger);border-color:color-mix(in srgb,var(--color-v2-state-fg-danger) 45%,transparent);background:color-mix(in srgb,var(--color-v2-state-fg-danger) 12%,transparent);}
.sr-badge.info {color:var(--color-v2-state-fg-info);border-color:color-mix(in srgb,var(--color-v2-state-fg-info) 45%,transparent);background:color-mix(in srgb,var(--color-v2-state-fg-info) 12%,transparent);}
.sr-bar {display:flex;height:7px;border-radius:4px;overflow:hidden;background:var(--color-v2-background-bg-layer-02);}
.sr-bar > i {display:block;height:100%;}
.sr-btn {display:inline-flex;align-items:center;gap:4px;font:inherit;font-size:11px;font-weight:600;padding:3px 9px;border-radius:6px;border:1px solid var(--color-v2-border-border-muted);background:color-mix(in srgb,var(--color-v2-background-bg-layer-02) 70%,transparent);color:var(--color-v2-text-text-base);cursor:pointer;}
.sr-btn:hover {border-color:var(--color-v2-border-border-strong);background:var(--color-v2-background-bg-layer-02);}
.sr-btn.accent {color:var(--color-v2-icon-icon-accent);border-color:color-mix(in srgb,var(--color-v2-icon-icon-accent) 45%,transparent);}
.sr-btn:disabled {opacity:.45;cursor:default;}
.sr-btn-row {display:flex;gap:6px;flex-wrap:wrap;}
.sr-clickable {cursor:pointer;}
.sr-clickable:hover {color:var(--color-v2-text-text-base);text-decoration:underline;}
.sr-file {display:flex;align-items:center;gap:6px;font-size:11px;}
.sr-add {color:var(--color-v2-state-fg-success);font-weight:600;}
.sr-del {color:var(--color-v2-state-fg-danger);font-weight:600;}
.sr-list {display:flex;flex-direction:column;gap:3px;}
.sr-check {display:grid;grid-template-columns:7px minmax(0,1fr);align-items:center;gap:6px;font-size:11px;}
.sr-check-3 {grid-template-columns:7px minmax(0,1fr) auto;}
.sr-check-ctx {grid-template-columns:7px minmax(0,1fr) 46px 38px;}
.sr-check-conn {grid-template-columns:7px minmax(0,1fr) 64px 58px;}
.sr-check-task {grid-template-columns:7px minmax(0,1fr) 44px 48px;}
.sr-check-3 > :last-child, .sr-check-ctx > :nth-child(n+3), .sr-check-conn > :nth-child(n+3), .sr-check-task > :nth-child(n+3) {text-align:right;}
.sr-pr-title {font-weight:600;font-size:12px;}
.sr-pr-meta {display:flex;align-items:center;gap:6px;flex-wrap:wrap;font-size:11px;color:var(--color-v2-text-text-muted);}
.sr-warn {color:var(--color-v2-state-fg-warning);}
.sr-bad {color:var(--color-v2-state-fg-danger);}
.sr-ok {color:var(--color-v2-state-fg-success);}
.sr-accent {color:var(--color-v2-icon-icon-accent);}
.sr-meta-text {font-size:10.5px;color:var(--color-v2-text-text-muted);}
.sr-btn-row .sr-btn {flex:none;}
.sr-replies {display:flex;flex-direction:column;gap:7px;min-width:0;padding:5px 4px 4px;color:var(--color-v2-text-text-base);font-size:12px;line-height:1.4;}
.sr-replies-head {display:flex;align-items:center;justify-content:space-between;gap:8px;padding:0 2px;}
.sr-replies-title {font-size:10px;font-weight:700;letter-spacing:.09em;text-transform:uppercase;color:var(--color-v2-text-text-muted);}
.sr-replies-count {font-size:10px;color:var(--color-v2-text-text-muted);}
.sr-replies-search {width:100%;box-sizing:border-box;font:inherit;font-size:12px;color:var(--color-v2-text-text-base);background:color-mix(in srgb,var(--color-v2-background-bg-layer-02) 70%,transparent);border:1px solid var(--color-v2-border-border-muted);border-radius:7px;padding:5px 8px;outline:none;}
.sr-replies-search::placeholder {color:var(--color-v2-text-text-faint);}
.sr-replies-search:focus {border-color:color-mix(in srgb,var(--color-v2-icon-icon-accent) 55%,var(--color-v2-border-border-muted));}
.sr-replies-list {display:flex;flex-direction:column;gap:2px;min-height:0;max-height:300px;overflow-y:auto;padding-right:1px;scrollbar-width:thin;scrollbar-color:var(--color-v2-border-border-muted) transparent;}
.sr-replies-item {display:grid;grid-template-columns:24px minmax(0,1fr) auto;align-items:start;gap:7px;width:100%;box-sizing:border-box;text-align:left;font:inherit;color:var(--color-v2-text-text-base);background:transparent;border:1px solid transparent;border-radius:7px;padding:5px 7px;cursor:pointer;appearance:none;}
.sr-replies-item:hover, .sr-replies-item:focus-visible {border-color:color-mix(in srgb,var(--color-v2-icon-icon-accent) 32%,var(--color-v2-border-border-muted));background:color-mix(in srgb,var(--color-v2-icon-icon-accent) 10%,transparent);outline:none;}
.sr-replies-item:active {background:color-mix(in srgb,var(--color-v2-icon-icon-accent) 16%,transparent);}
.sr-replies-idx {font-size:10.5px;font-weight:700;line-height:1.45;color:color-mix(in srgb,var(--color-v2-icon-icon-accent) 70%,var(--color-v2-text-text-muted));font-variant-numeric:tabular-nums;}
.sr-replies-snippet {display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;font-size:12px;line-height:1.35;color:var(--color-v2-text-text-base);overflow-wrap:anywhere;}
.sr-replies-time {font-size:10px;line-height:1.5;color:var(--color-v2-text-text-muted);font-variant-numeric:tabular-nums;white-space:nowrap;}
.sr-replies-state {padding:10px 6px;text-align:center;font-size:11px;color:var(--color-v2-text-text-muted);}
.sr-replies-state.error {color:var(--color-v2-state-fg-danger);}
.sr-reply-flash {border-radius:6px;animation:sr-reply-flash 1.8s ease-out;}
@keyframes sr-reply-flash {0% {background-color:color-mix(in srgb,var(--color-v2-icon-icon-accent) 18%,transparent);box-shadow:0 0 0 2px color-mix(in srgb,var(--color-v2-icon-icon-accent) 75%,transparent);} 60% {background-color:color-mix(in srgb,var(--color-v2-icon-icon-accent) 10%,transparent);box-shadow:0 0 0 2px color-mix(in srgb,var(--color-v2-icon-icon-accent) 45%,transparent);} 100% {background-color:transparent;box-shadow:0 0 0 2px transparent;}}
@media (prefers-reduced-motion: reduce) {.sr-reply-flash {animation:none;background-color:color-mix(in srgb,var(--color-v2-icon-icon-accent) 12%,transparent);box-shadow:0 0 0 2px color-mix(in srgb,var(--color-v2-icon-icon-accent) 55%,transparent);}}
`;

function node(tag, cls, text) {
  const el = document.createElement(tag);
  if (cls) el.className = cls;
  if (text !== undefined) el.textContent = text;
  return el;
}

function sumTokens(tokens) {
  if (!tokens) return 0;
  return (
    (tokens.input ?? 0) +
    (tokens.output ?? 0) +
    (tokens.reasoning ?? 0) +
    (tokens.cache?.read ?? 0) +
    (tokens.cache?.write ?? 0)
  );
}

function formatTokens(value) {
  const n = Math.max(0, Math.round(value));
  if (n >= 1e6) return `${(n / 1e6).toFixed(1).replace(/\.0$/, "")}M`;
  if (n >= 1e3) return `${(n / 1e3).toFixed(1).replace(/\.0$/, "")}k`;
  return String(n);
}

function formatPercent(value) {
  if (!Number.isFinite(value) || value <= 0) return "0%";
  return value < 10 ? `${value.toFixed(1)}%` : `${Math.round(value)}%`;
}

function formatDuration(ms) {
  const seconds = Math.max(0, Math.round(ms / 1000));
  if (seconds < 60) return `${seconds}s`;
  const minutes = Math.floor(seconds / 60);
  if (minutes < 60) return `${minutes}m ${seconds % 60}s`;
  return `${Math.floor(minutes / 60)}h ${minutes % 60}m`;
}

function relative(at) {
  if (!at) return "not measured yet";
  const ms = Date.now() - at;
  if (ms < 30_000) return "just now";
  if (ms < 3_600_000) return `${Math.max(1, Math.round(ms / 60_000))}m ago`;
  if (ms < 86_400_000) return `${Math.round(ms / 3_600_000)}h ago`;
  return `${Math.round(ms / 86_400_000)}d ago`;
}

function shortPath(directory) {
  return String(directory ?? "").replace(/^\/home\/[^/]+/, "~");
}

function baseName(directory) {
  return String(directory ?? "").split("/").filter(Boolean).pop() ?? String(directory ?? "");
}

function rpcLocation(session) {
  return session?.directory ? {location: {directory: session.directory}} : undefined;
}

function sessionKey(session) {
  let server = "";
  try {
    server = String(session?.server?.id ?? "");
  } catch {}
  return `${server}\n${String(session?.id ?? "")}`;
}

function isSubagentSession(session) {
  try {
    return Boolean(session?.parentID ?? session?.data?.parentID);
  } catch {
    return false;
  }
}

// Markdown and code are noisy in one-line snippets; keep the prose
function cleanReplyText(raw) {
  return String(raw ?? "")
    .replace(/```[\s\S]*?```/g, " ")
    .replace(/~~~[\s\S]*?~~~/g, " ")
    .replace(/`([^`]+)`/g, "$1")
    .replace(/!\[([^\]]*)\]\([^)]+\)/g, "$1")
    .replace(/\[([^\]]+)\]\([^)]+\)/g, "$1")
    .replace(/^\s{0,3}(#{1,6}|>|[-*+]|\d+\.)\s+/gm, "")
    .replace(/[*_~|]/g, " ")
    .replace(/<\/?[^>]+>/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

function replySnippet(text) {
  if (text.length <= REPLY_SNIPPET_MAX) return text;
  return `${text.slice(0, REPLY_SNIPPET_MAX - 1).trimEnd()}…`;
}

function replyFromMessage(message, promptID) {
  if (!message || message.type !== "assistant" || !message.id) return null;
  const content = Array.isArray(message.content) ? message.content : [];
  let ordinal = 0;
  let partID = "";
  const texts = [];
  for (const part of content) {
    if (!part || part.type !== "text") continue;
    const current = ordinal;
    ordinal += 1;
    const raw =
      typeof part.text === "string" ? part.text : typeof part.content === "string" ? part.content : "";
    if (!raw.trim()) continue;
    if (!partID) partID = `${message.id}:text:${current}`;
    texts.push(raw);
  }
  if (!partID) return null;
  const cleaned = cleanReplyText(texts.join(" "));
  const createdRaw = message.time?.created ?? message.time?.completed ?? message.time?.updated ?? 0;
  const created = Number(createdRaw);
  return {
    id: String(message.id),
    partID,
    promptID: promptID ? String(promptID) : String(message.id),
    text: cleaned,
    snippet: replySnippet(cleaned) || "(code block)",
    search: (cleaned || "(code block)").toLowerCase(),
    time: Number.isFinite(created) && created > 0 ? relative(created) : "",
    index: 0,
    number: "",
  };
}

function buildReplies(messages) {
  const list = Array.isArray(messages) ? messages : [];
  const replies = [];
  let promptID = "";
  for (const message of list) {
    if (!message) continue;
    if (message.type === "user") {
      if (message.id) promptID = String(message.id);
      continue;
    }
    if (message.type !== "assistant") continue;
    const reply = replyFromMessage(message, promptID);
    if (reply) replies.push(reply);
  }
  replies.forEach((reply, index) => {
    reply.index = index + 1;
    reply.number = String(index + 1).padStart(2, "0");
  });
  return replies;
}

async function fetchRawMessages(session) {
  const api = session?.server?.client?.message;
  if (!api || typeof api.list !== "function") throw new Error("message list unavailable");
  const collected = [];
  const seenIDs = new Set();
  const seenCursors = new Set();
  let cursor;
  for (let page = 0; page < REPLIES_MAX_PAGES; page += 1) {
    const args = {sessionID: session.id, limit: REPLIES_PAGE};
    if (cursor !== undefined && cursor !== null && cursor !== "") args.cursor = cursor;
    else args.order = "desc";
    const response = await api.list(args);
    const batch = Array.isArray(response)
      ? response
      : Array.isArray(response?.data)
        ? response.data
        : Array.isArray(response?.messages)
          ? response.messages
          : null;
    if (!batch) throw new Error("unexpected message list response");
    for (const message of batch) {
      const id = message?.id;
      if (id) {
        const key = String(id);
        if (seenIDs.has(key)) continue;
        seenIDs.add(key);
      }
      collected.push(message);
    }
    const next = response?.cursor?.next ?? response?.next;
    if (!next || batch.length === 0) break;
    let token;
    try {
      token = typeof next === "string" ? next : JSON.stringify(next);
    } catch {
      token = String(next);
    }
    if (seenCursors.has(token)) break;
    seenCursors.add(token);
    cursor = next;
  }
  return collected.reverse();
}

function loadedSessionMessages(session) {
  try {
    const list = session?.server?.data?.session?.message?.list?.(session.id);
    return Array.isArray(list) ? list : null;
  } catch {
    return null;
  }
}

// Tracks new store messages or a new reply text part without counting streamed chunks.
function loadedReplySignature(session) {
  const list = loadedSessionMessages(session);
  if (!list || list.length === 0) return "";
  const last = list[list.length - 1];
  if (!last) return "";
  const content = Array.isArray(last.content) ? last.content : [];
  let texts = 0;
  for (const part of content) {
    if (!part || part.type !== "text") continue;
    const raw =
      typeof part.text === "string" ? part.text : typeof part.content === "string" ? part.content : "";
    if (raw.trim()) texts += 1;
  }
  return `${String(last.id ?? "")}:${texts}`;
}

async function fetchSessionReplies(session) {
  let messages = null;
  let failure = null;
  try {
    messages = await fetchRawMessages(session);
  } catch (err) {
    failure = err;
  }
  if (messages === null) {
    messages = loadedSessionMessages(session);
    if (messages === null) throw failure ?? new Error("could not load messages");
  }
  return buildReplies(messages);
}

const replyFlashTimers = new WeakMap();

function escapeSelector(value) {
  try {
    if (typeof CSS !== "undefined" && typeof CSS.escape === "function") return CSS.escape(String(value));
  } catch {}
  return String(value).replace(/["\\]/g, "\\$&");
}

function findReplyElement(partID, scope, messageID) {
  if (!partID) return null;
  try {
    if (typeof document === "undefined") return null;
    const root = scope && typeof scope.querySelectorAll === "function" ? scope : document;
    const escaped = escapeSelector(partID);
    let direct = null;
    try {
      direct = root.querySelector(`[data-timeline-part-id="${escaped}"]`);
    } catch {}
    if (direct) return direct;
    const prefix = messageID ? `${messageID}:text:` : "";
    if (prefix) {
      const parts = root.querySelectorAll("[data-timeline-part-id]");
      for (const part of parts) {
        const id = part.getAttribute("data-timeline-part-id") ?? "";
        if (id.startsWith(prefix)) return part;
      }
    }
    const grouped = root.querySelectorAll("[data-timeline-part-ids]");
    for (const candidate of grouped) {
      const ids = candidate.getAttribute("data-timeline-part-ids") ?? "";
      const tokens = ids.split(",");
      if (tokens.some((token) => token.trim() === partID)) return candidate;
      if (prefix && tokens.some((token) => token.trim().startsWith(prefix))) return candidate;
    }
  } catch {}
  return null;
}

function flashReplyElement(el) {
  if (!el) return;
  try {
    const previous = replyFlashTimers.get(el);
    if (previous) clearTimeout(previous);
    el.classList.remove("sr-reply-flash");
    try {
      void el.offsetWidth;
    } catch {}
    el.classList.add("sr-reply-flash");
    const timer = setTimeout(() => {
      replyFlashTimers.delete(el);
      try {
        el.classList.remove("sr-reply-flash");
      } catch {}
    }, REPLY_FLASH_MS);
    replyFlashTimers.set(el, timer);
  } catch {}
}

function timelineRowFor(el) {
  try {
    return el?.closest?.("[data-timeline-row]") ?? null;
  } catch {
    return null;
  }
}

// Desktop routes use a memory router, so jump by driving the virtualized timeline DOM.
function timelineViewport() {
  try {
    if (typeof document === "undefined") return null;
    const timelines = document.querySelectorAll('[data-slot="session-timeline-scroll"]');
    let fallback = null;
    for (const timeline of timelines) {
      let viewport = null;
      try {
        viewport = timeline.querySelector(":scope > .scroll-view__viewport");
      } catch {}
      if (!viewport) {
        try {
          viewport = timeline.querySelector(".scroll-view__viewport");
        } catch {}
      }
      viewport = viewport ?? timeline;
      if (!fallback) fallback = viewport;
      try {
        const rect = viewport.getBoundingClientRect();
        if (rect.width > 0 && rect.height > 0) return viewport;
      } catch {}
    }
    return fallback;
  } catch {
    return null;
  }
}

let replyJumpSequence = 0;
let replyJumpAbort = null;

function cancelReplyJump() {
  if (!replyJumpAbort) return;
  try {
    replyJumpAbort.abort();
  } catch {}
  replyJumpAbort = null;
}

function beginReplyJump() {
  replyJumpSequence += 1;
  cancelReplyJump();
  try {
    if (typeof AbortController === "function") replyJumpAbort = new AbortController();
  } catch {}
  return {token: replyJumpSequence, signal: replyJumpAbort?.signal};
}

function replyJumpActive(token, isCurrent) {
  if (token !== replyJumpSequence) return false;
  try {
    return typeof isCurrent !== "function" || isCurrent();
  } catch {
    return false;
  }
}

function nextPaint() {
  return new Promise((resolve) => {
    let done = false;
    let timer = null;
    const finish = () => {
      if (done) return;
      done = true;
      if (timer !== null) clearTimeout(timer);
      resolve();
    };
    try {
      if (typeof requestAnimationFrame === "function") {
        requestAnimationFrame(finish);
        timer = setTimeout(finish, 100);
        return;
      }
    } catch {}
    timer = setTimeout(finish, 16);
  });
}

async function waitFrames(count = 2) {
  for (let index = 0; index < count; index += 1) await nextPaint();
}

function loadedMessageOrder(session) {
  const order = new Map();
  const list = loadedSessionMessages(session);
  if (!list) return order;
  for (let index = 0; index < list.length; index += 1) {
    const id = list[index]?.id;
    if (id) order.set(String(id), index);
  }
  return order;
}

async function ensureReplyLoaded(reply, session, signal, active) {
  const messages = session?.server?.data?.session?.message;
  if (!messages || typeof messages.get !== "function" || typeof messages.loadMore !== "function") return false;
  const loaded = () => {
    try {
      return (
        Boolean(messages.get(session.id, reply.id)) &&
        (reply.promptID === reply.id || Boolean(messages.get(session.id, reply.promptID)))
      );
    } catch {
      return false;
    }
  };
  for (let page = 0; page < REPLIES_MAX_PAGES; page += 1) {
    if (!active()) return false;
    if (loaded()) return true;
    if (typeof messages.more === "function") {
      let more = true;
      try {
        more = Boolean(messages.more(session.id));
      } catch {}
      if (!more) break;
    }
    try {
      await messages.loadMore(session.id, signal ? {signal} : undefined);
    } catch {
      return false;
    }
    if (!active()) return false;
  }
  return loaded();
}

function releaseTimelineFollow(viewport) {
  try {
    if (!viewport || typeof viewport.dispatchEvent !== "function") return;
    if (typeof WheelEvent === "function") {
      viewport.dispatchEvent(new WheelEvent("wheel", {deltaY: -1, bubbles: false, cancelable: false}));
      return;
    }
    const event = new Event("wheel");
    try {
      Object.defineProperty(event, "deltaY", {value: -1});
    } catch {}
    viewport.dispatchEvent(event);
  } catch {}
}

function scrollTimelineTo(viewport, top) {
  try {
    if (!viewport) return 0;
    const max = Math.max(0, viewport.scrollHeight - viewport.clientHeight);
    const next = Math.max(0, Math.min(max, Math.round(top)));
    if (typeof viewport.scrollTo === "function") viewport.scrollTo({top: next, behavior: "auto"});
    else viewport.scrollTop = next;
    if (Math.abs(Number(viewport.scrollTop) - next) > 1) viewport.scrollTop = next;
    return Number(viewport.scrollTop) || 0;
  } catch {
    return 0;
  }
}

function mountedTimelineRows(viewport) {
  try {
    if (!viewport || typeof viewport.querySelectorAll !== "function") return [];
    return Array.from(viewport.querySelectorAll("[data-timeline-row][data-message-id]"));
  } catch {
    return [];
  }
}

function rowMessageID(row) {
  try {
    return String(row?.getAttribute?.("data-message-id") ?? "");
  } catch {
    return "";
  }
}

function hasTurnRow(viewport, promptID) {
  for (const row of mountedTimelineRows(viewport)) {
    if (rowMessageID(row) === promptID) return true;
  }
  return false;
}

function readCenterRow(viewport) {
  let box = null;
  try {
    box = viewport.getBoundingClientRect();
  } catch {}
  if (!box || !(box.height > 0)) return null;
  const center = box.top + box.height / 2;
  let best = null;
  let bestDistance = Infinity;
  for (const row of mountedTimelineRows(viewport)) {
    let rect = null;
    try {
      rect = row.getBoundingClientRect();
    } catch {}
    if (!rect || !(rect.bottom > rect.top)) continue;
    const distance = Math.abs((rect.top + rect.bottom) / 2 - center);
    if (distance >= bestDistance) continue;
    bestDistance = distance;
    best = {id: rowMessageID(row), row};
  }
  return best;
}

function rowAssistantOrder(row, order) {
  try {
    const holder = row.closest?.("[data-timeline-key]") ?? row;
    const key = holder?.getAttribute?.("data-timeline-key") ?? "";
    if (!key.startsWith("assistant-part:")) return undefined;
    const parts = key.split(":");
    if (parts.length < 4) return undefined;
    return order.get(parts[3]);
  } catch {
    return undefined;
  }
}

// The virtualizer only renders an overscan around the viewport; wait until rows cover its center.
function timelineCenterCovered(viewport) {
  try {
    const box = viewport.getBoundingClientRect();
    if (!box || !(box.height > 0)) return false;
    const middle = box.top + box.height / 2;
    let top = Infinity;
    let bottom = -Infinity;
    for (const row of mountedTimelineRows(viewport)) {
      const rect = row.getBoundingClientRect();
      if (!rect || !(rect.height > 0)) continue;
      if (rect.top < top) top = rect.top;
      if (rect.bottom > bottom) bottom = rect.bottom;
    }
    return top <= middle && bottom >= middle;
  } catch {
    return false;
  }
}

async function settleTimeline(viewport, token, isCurrent) {
  let previousTop = Number(viewport.scrollTop) || 0;
  await waitFrames(2);
  await new Promise((resolve) => setTimeout(resolve, REPLY_SETTLE_MS));
  if (token !== undefined && !replyJumpActive(token, isCurrent)) return false;
  for (let attempt = 0; attempt < REPLY_SETTLE_FRAMES; attempt += 1) {
    const top = Number(viewport.scrollTop) || 0;
    if (top === previousTop && timelineCenterCovered(viewport)) return true;
    previousTop = top;
    await waitFrames(1);
    if (token !== undefined && !replyJumpActive(token, isCurrent)) return false;
  }
  return true;
}

function centerReplyElement(viewport, el) {
  try {
    const row = timelineRowFor(el) ?? el;
    const box = viewport.getBoundingClientRect();
    const rect = row.getBoundingClientRect();
    if (!box || !rect) return;
    let topInset = 0;
    let bottomInset = 0;
    try {
      const sticky = typeof viewport.querySelector === "function" ? viewport.querySelector("[data-session-title]") : null;
      topInset = Math.max(0, Number(sticky?.offsetHeight) || 0);
    } catch {}
    try {
      if (typeof getComputedStyle === "function") {
        const value = parseFloat(getComputedStyle(viewport).getPropertyValue("--session-timeline-inset") || "");
        if (Number.isFinite(value) && value > 0) bottomInset = value;
      }
    } catch {}
    const available = Math.max(0, box.height - topInset - bottomInset);
    const desired = box.top + topInset + Math.max(0, (available - rect.height) / 2);
    scrollTimelineTo(viewport, (Number(viewport.scrollTop) || 0) + rect.top - desired);
  } catch {}
}

function replyRowVisible(viewport, el) {
  try {
    const row = timelineRowFor(el) ?? el;
    const box = viewport.getBoundingClientRect();
    const rect = row.getBoundingClientRect();
    if (!box || !rect) return true;
    const overlap = Math.min(rect.bottom, box.bottom) - Math.max(rect.top, box.top);
    return overlap > 0 && overlap >= Math.min(rect.height, box.height) * 0.5;
  } catch {
    return true;
  }
}

async function finishReplyJump(viewport, reply, initial, token, isCurrent) {
  let current = initial;
  for (let attempt = 0; attempt < 5; attempt += 1) {
    if (!replyJumpActive(token, isCurrent)) return;
    if (!current) current = findReplyElement(reply.partID, viewport, reply.id);
    if (!current) return;
    centerReplyElement(viewport, current);
    if (!(await settleTimeline(viewport, token, isCurrent))) return;
    const landed = findReplyElement(reply.partID, viewport, reply.id);
    if (!landed) {
      current = null;
      continue;
    }
    if (replyRowVisible(viewport, landed)) {
      flashReplyElement(landed);
      return;
    }
    current = landed;
  }
  if (replyJumpActive(token, isCurrent) && current) flashReplyElement(current);
}

async function scanTurnForReply(viewport, reply, promptID, origin, direction, token, isCurrent, deadline) {
  const step = Math.max(180, Math.round((viewport.clientHeight || 400) * 0.72));
  for (let index = 1; index <= REPLY_SCAN_STEPS && Date.now() < deadline; index += 1) {
    if (!replyJumpActive(token, isCurrent)) return null;
    const top = scrollTimelineTo(viewport, origin + direction * step * index);
    if (!(await settleTimeline(viewport, token, isCurrent))) return null;
    const part = findReplyElement(reply.partID, viewport, reply.id);
    if (part) return part;
    if (!hasTurnRow(viewport, promptID)) return null;
    const max = Math.max(0, viewport.scrollHeight - viewport.clientHeight);
    if (direction > 0 && top >= max - 1) return null;
    if (direction < 0 && top <= 1) return null;
  }
  return null;
}

async function scrollRepliesToPart(reply, session, viewport, token, isCurrent, deadline) {
  const promptID = String(reply.promptID ?? "");
  const order = loadedMessageOrder(session);
  const targetOrder = order.get(String(reply.id));
  let maxScroll = Math.max(0, viewport.scrollHeight - viewport.clientHeight);
  let low = 0;
  let high = maxScroll;
  let lastDirection = 0;
  for (let probe = 0; probe < REPLY_SEARCH_PROBES && Date.now() < deadline; probe += 1) {
    if (!replyJumpActive(token, isCurrent)) return null;
    let part = findReplyElement(reply.partID, viewport, reply.id);
    if (part) return part;
    if (hasTurnRow(viewport, promptID)) break;
    const top = probe === 0 ? viewport.scrollTop : Math.round((low + high) / 2);
    scrollTimelineTo(viewport, top);
    if (!(await settleTimeline(viewport, token, isCurrent))) return null;
    part = findReplyElement(reply.partID, viewport, reply.id);
    if (part) return part;
    if (hasTurnRow(viewport, promptID)) break;
    maxScroll = Math.max(0, viewport.scrollHeight - viewport.clientHeight);
    const now = viewport.scrollTop;
    const center = readCenterRow(viewport);
    if (!center) break;
    const centerOrder = order.get(center.id);
    const below =
      centerOrder !== undefined && targetOrder !== undefined ? targetOrder > centerOrder : promptID > center.id;
    lastDirection = below ? 1 : -1;
    if (below) {
      low = Math.max(low, now + 1);
      high = Math.max(high, maxScroll);
      if (now >= maxScroll - 1) break;
    } else {
      high = Math.min(high, now - 1);
      if (now <= 1) break;
    }
    if (high < low) {
      if (below) high = Math.max(low, maxScroll);
      else low = 0;
      if (high < low) break;
    }
    if (high - low <= 1) break;
  }
  if (!replyJumpActive(token, isCurrent)) return null;
  if (!hasTurnRow(viewport, promptID)) {
    const max = Math.max(0, viewport.scrollHeight - viewport.clientHeight);
    const origin = viewport.scrollTop;
    const center = readCenterRow(viewport);
    let direction = lastDirection || 1;
    if (center) {
      const centerOrder = order.get(center.id);
      if (centerOrder !== undefined && targetOrder !== undefined) direction = targetOrder > centerOrder ? 1 : -1;
      else direction = promptID > center.id ? 1 : -1;
    }
    const step = Math.max(180, Math.round((viewport.clientHeight || 400) * 0.72));
    for (let index = 1; index <= 12 && Date.now() < deadline; index += 1) {
      if (!replyJumpActive(token, isCurrent)) return null;
      const top = scrollTimelineTo(viewport, origin + direction * step * index);
      if (!(await settleTimeline(viewport, token, isCurrent))) return null;
      const part = findReplyElement(reply.partID, viewport, reply.id);
      if (part) return part;
      if (hasTurnRow(viewport, promptID)) break;
      if (direction > 0 && top >= max - 1) break;
      if (direction < 0 && top <= 1) break;
    }
  }
  if (!replyJumpActive(token, isCurrent)) return null;
  if (!hasTurnRow(viewport, promptID)) return null;
  const direct = findReplyElement(reply.partID, viewport, reply.id);
  if (direct) return direct;
  let minOrder = Infinity;
  let maxOrder = -Infinity;
  for (const row of mountedTimelineRows(viewport)) {
    if (rowMessageID(row) !== promptID) continue;
    const rowOrder = rowAssistantOrder(row, order);
    if (rowOrder === undefined) continue;
    minOrder = Math.min(minOrder, rowOrder);
    maxOrder = Math.max(maxOrder, rowOrder);
  }
  let direction = 0;
  if (targetOrder !== undefined && maxOrder !== -Infinity) {
    if (targetOrder < minOrder) direction = -1;
    else if (targetOrder > maxOrder) direction = 1;
  }
  const origin = viewport.scrollTop;
  if (direction === 0) {
    const down = await scanTurnForReply(viewport, reply, promptID, origin, 1, token, isCurrent, deadline);
    if (down) return down;
    if (!replyJumpActive(token, isCurrent)) return null;
    return await scanTurnForReply(viewport, reply, promptID, origin, -1, token, isCurrent, deadline);
  }
  const found = await scanTurnForReply(viewport, reply, promptID, origin, direction, token, isCurrent, deadline);
  if (found) return found;
  if (!replyJumpActive(token, isCurrent)) return null;
  return await scanTurnForReply(viewport, reply, promptID, origin, -direction, token, isCurrent, deadline);
}

async function jumpToReply(reply, session, isCurrent) {
  if (!reply?.partID) return;
  const {token, signal} = beginReplyJump();
  const active = () => replyJumpActive(token, isCurrent);
  const deadline = Date.now() + REPLY_JUMP_BUDGET_MS;
  try {
    if (!active()) return;
    let viewport = timelineViewport();
    let mounted = viewport
      ? findReplyElement(reply.partID, viewport, reply.id)
      : findReplyElement(reply.partID, undefined, reply.id);
    if (mounted && viewport) {
      await finishReplyJump(viewport, reply, mounted, token, isCurrent);
      return;
    }
    if (!session?.id) return;
    const loaded = await ensureReplyLoaded(reply, session, signal, active);
    if (!active()) return;
    await waitFrames(2);
    if (!active()) return;
    viewport = timelineViewport();
    if (!viewport) return;
    mounted = findReplyElement(reply.partID, viewport, reply.id);
    if (mounted) {
      await finishReplyJump(viewport, reply, mounted, token, isCurrent);
      return;
    }
    if (!loaded) return;
    releaseTimelineFollow(viewport);
    const found = await scrollRepliesToPart(reply, session, viewport, token, isCurrent, deadline);
    if (!found || !active()) return;
    await finishReplyJump(viewport, reply, found, token, isCurrent);
  } catch {}
}

function emptyReading() {
  return {updatedAt: 0, limit: 0, system: 0, tools: 0, mcp: 0, messages: 0, residual: 0, sources: []};
}

function groups(reading) {
  const mapped = new Map();
  for (const source of reading.sources ?? []) {
    const key = String(source.key ?? "").toLowerCase();
    const core = key.startsWith("core/");
    const id = core
      ? key.includes("skill")
        ? "skills"
        : key.includes("agent")
          ? "agents"
          : "system"
      : key.includes("skill")
        ? "skills"
        : key.includes("mcp")
          ? "mcpInstructions"
          : key.includes("agents.md") || key.includes("claude") || key.includes("memory")
            ? "memory"
            : key.includes("agent")
              ? "agents"
              : "instructions";
    mapped.set(id, (mapped.get(id) ?? 0) + (source.tokens ?? 0));
  }
  if (reading.residual > 0) mapped.set("instructions", (mapped.get("instructions") ?? 0) + reading.residual);
  const values = {
    messages: reading.messages ?? 0,
    tools: Math.max(0, (reading.tools ?? 0) - (reading.mcp ?? 0)),
    mcpTools: reading.mcp ?? 0,
    system: (reading.system ?? 0) + (mapped.get("system") ?? 0),
    memory: mapped.get("memory") ?? 0,
    skills: mapped.get("skills") ?? 0,
    mcpInstructions: mapped.get("mcpInstructions") ?? 0,
    agents: mapped.get("agents") ?? 0,
    instructions: mapped.get("instructions") ?? 0,
  };
  return GROUPS.map(([id, label]) => ({id, label, tokens: values[id]})).filter((group) => group.tokens > 0);
}

function section(title, cls, key, icon) {
  const root = node("section", `sr-sec ${cls ?? ""}`.trim());
  const head = node("div", "sr-sec-head");
  const titleEl = node("span", "sr-sec-title", title);
  const meta = node("span", "sr-sec-meta");
  const summary = node("div", "sr-sec-summary");
  const body = node("div", "sr-sec-body");
  const chevron = node("button", "sr-chevron", "▾");
  chevron.type = "button";
  chevron.setAttribute("aria-expanded", "true");
  chevron.setAttribute("aria-label", `Toggle ${title}`);
  head.append(iconNode(icon, "sr-ico sr-sec-icon"), titleEl, meta, chevron);
  root.append(head, summary, body);
  return {root, head, body, meta, summary, chevron, key: key ?? cls ?? title.toLowerCase()};
}

function button(label, className = "", icon = "") {
  const el = node("button", `sr-btn ${className}`.trim(), label);
  el.type = "button";
  if (icon) el.prepend(iconNode(icon));
  return el;
}

function latestTodos(messages) {
  for (let index = messages.length - 1; index >= 0; index--) {
    const message = messages[index];
    if (!message || !Array.isArray(message.content)) continue;
    for (let partIndex = message.content.length - 1; partIndex >= 0; partIndex--) {
      const part = message.content[partIndex];
      if (!part || part.type !== "tool") continue;
      const input = part.state?.input ?? part.input;
      if (!input || typeof input !== "object") continue;
      const name = String(part.name ?? part.tool ?? "").toLowerCase();
      const todos = input.todos ?? input.items;
      if (Array.isArray(todos) && (name.includes("todo") || todos.some((item) => item && typeof item === "object" && "content" in item))) {
        const list = todos
          .filter((item) => item && typeof item === "object")
          .map((item) => ({
            content: String(item.content ?? item.title ?? item.text ?? ""),
            status: String(item.status ?? item.state ?? "pending"),
          }))
          .filter((item) => item.content);
        if (list.length > 0) return list;
      }
    }
  }
  return [];
}

function dot(className) {
  return node("i", `sr-dot ${className ?? ""}`.trim());
}

function ctxPercent(session) {
  try {
    const data = session?.server?.data;
    if (!data) return 0;
    const info = data.session?.get?.(session.id);
    const messages = data.session?.message?.list?.(session.id) ?? [];
    const step = lastAssistantWithUsage(messages, info?.revert?.messageID);
    const used = step?.tokens ? sumTokens(step.tokens) : 0;
    const ref = step?.model ?? info?.model;
    const models = data.location?.model?.list?.(session.location) ?? [];
    const model = ref
      ? models.find((item) => item.providerID === ref.providerID && (item.id === ref.id || item.modelID === ref.id))
      : undefined;
    const limit = model?.limit?.context ?? 0;
    return limit > 0 ? (used / limit) * 100 : 0;
  } catch {
    return 0;
  }
}

function branchName(session) {
  try {
    return session?.server?.data?.location?.vcs?.info?.(session.location)?.branch?.current ?? "";
  } catch {
    return "";
  }
}

function panel(ctx, props, changes) {
  const root = node("div", "sr-panel");

  const FOLD_STORAGE = "opencode.session-rail.folded";
  let foldedKeys = new Set();
  try {
    const saved = JSON.parse(localStorage.getItem(FOLD_STORAGE) || "[]");
    if (Array.isArray(saved)) foldedKeys = new Set(saved.filter((item) => typeof item === "string"));
  } catch {}
  const saveFolded = () => {
    try {
      localStorage.setItem(FOLD_STORAGE, JSON.stringify([...foldedKeys]));
    } catch {}
  };

  const hero = node("div", "sr-hero");
  const heroTitle = node("div", "sr-hero-title");
  const project = node("span", "", "Session");
  const kind = node("span", "sr-muted", "");
  const directory = node("div", "sr-hero-sub");
  const directoryPath = node("span", "sr-hero-path");
  const branchValue = node("span", "sr-hero-branch");
  const branchText = node("span", "", "—");
  branchValue.append(iconNode("branch"), branchText);
  directory.append(directoryPath, branchValue);
  heroTitle.append(project, kind);
  hero.append(heroTitle, directory);

  //--------------------------------------------------------------------#
  //-- Voice
  //--------------------------------------------------------------------#
  const voiceSection = section("Voice", "voice", "voice", "voice");
  const voiceBody = node("div", "sr-list");
  voiceSection.body.append(voiceBody);
  const voiceSettingsButton = button("Settings");
  voiceSettingsButton.classList.add("sr-sec-action");
  voiceSettingsButton.style.fontSize = "10px";
  voiceSettingsButton.style.padding = "1px 6px";
  voiceSettingsButton.onclick = () => ctx.layout.settings("voice");
  voiceSection.head.insertBefore(voiceSettingsButton, voiceSection.chevron);

  //--------------------------------------------------------------------#
  //-- Session tokens and speed
  //--------------------------------------------------------------------#
  const cost = section("Session", "cost", "cost", "chart");
  const costLine = node("div", "sr-between");
  cost.body.append(costLine);

  //--------------------------------------------------------------------#
  //-- Context
  //--------------------------------------------------------------------#
  const context = section("Context", "ctx", "ctx", "layers");
  const contextHead = node("div", "sr-between");
  const contextPercent = node("div", "sr-num", "—");
  contextPercent.style.fontSize = "20px";
  contextPercent.style.fontWeight = "700";
  const contextTotal = node("div", "sr-muted sr-num", "");
  contextHead.append(contextPercent, contextTotal);
  const contextBar = node("div", "sr-bar");
  const contextRows = node("div", "sr-list");
  const contextUpdated = node("div", "sr-meta-text");
  context.body.append(contextHead, contextBar, contextRows, contextUpdated);

  //--------------------------------------------------------------------#
  //-- Todo and background tasks
  //--------------------------------------------------------------------#
  const todos = section("Todo", "todo", "todo", "todo");
  const todoList = node("div", "sr-list");
  todos.body.append(todoList);

  const tasks = section("Background tasks", "task", "tasks", "activity");
  const taskList = node("div", "sr-list");
  tasks.body.append(taskList);

  //--------------------------------------------------------------------#
  //-- Changes
  //--------------------------------------------------------------------#
  const changesSection = section("Changes", "chg", "chg", "diff");
  const changesHead = node("div", "sr-row");
  const additions = node("span", "sr-add sr-num");
  const deletions = node("span", "sr-del sr-num");
  const changedFiles = node("span", "sr-muted");
  const review = button("Review", "", "diff");
  review.style.marginLeft = "auto";
  const changesNote = node("div", "sr-meta-text");
  changesHead.append(additions, deletions, changedFiles, review);
  changesSection.body.append(changesHead, changesNote);

  //--------------------------------------------------------------------#
  //-- Pull request and CI
  //--------------------------------------------------------------------#
  const prSection = section("Pull request and CI", "pr", "pr", "pr");
  const prBody = prSection.body;

  //--------------------------------------------------------------------#
  //-- Connectors
  //--------------------------------------------------------------------#
  const connectors = section("Connectors", "conn", "conn", "link");
  const connectorList = node("div", "sr-list");
  connectors.body.append(connectorList);

  root.append(
    hero,
    voiceSection.root,
    cost.root,
    context.root,
    todos.root,
    tasks.root,
    changesSection.root,
    prSection.root,
    connectors.root,
  );

  const foldable = [voiceSection, cost, context, todos, tasks, changesSection, prSection, connectors];
  const setFolded = (item, collapsed, remember = true) => {
    item.root.classList.toggle("collapsed", collapsed);
    item.chevron.setAttribute("aria-expanded", String(!collapsed));
    item.chevron.setAttribute("aria-label", `${collapsed ? "Expand" : "Collapse"} ${item.key}`);
    item.chevron.title = collapsed ? "Expand section" : "Collapse section";
    if (remember) {
      if (collapsed) foldedKeys.add(item.key);
      else foldedKeys.delete(item.key);
    }
  };
  for (const item of foldable) {
    item.head.onclick = (event) => {
      const control = event.target.closest?.("button");
      if (control && !control.classList.contains("sr-chevron")) return;
      setFolded(item, !item.root.classList.contains("collapsed"));
      saveFolded();
    };
    item.head.title = "Click to fold or expand";
    setFolded(item, foldedKeys.has(item.key), false);
  }

  let reading = emptyReading();
  let prInfo = null;
  let voiceState = null;
  let sessionID = "";
  let children = {at: 0, session: "", data: []};
  let prFetchedAt = 0;
  let voiceFetchedAt = 0;
  let watch;
  let watched = false;
  let busy = false;
  let stopped = false;
  let connected = false;
  let timer;
  let voiceTimer;
  let currentSession = null;

  const store = () => {
    try {
      return props.session?.server?.data;
    } catch {
      return undefined;
    }
  };

  const messageList = () => {
    try {
      const list = store()?.session?.message?.list?.(props.session.id);
      return Array.isArray(list) ? list : [];
    } catch {
      return [];
    }
  };

  const load = async () => {
    const session = props.session;
    if (!session) return;
    if (session.id !== sessionID) {
      sessionID = session.id;
      reading = emptyReading();
      prInfo = null;
      voiceState = null;
      prFetchedAt = 0;
      voiceFetchedAt = 0;
      children = {at: 0, session: "", data: []};
      watched = false;
    }
    currentSession = session;
    if (busy) return;
    busy = true;
    const where = rpcLocation(session);
    try {
      const value = await ctx.client.rpc(Rail).context({sessionID: session.id}, where);
      if (value && session.id === sessionID) reading = value;
    } catch {}
    try {
      if (session.id === sessionID && Date.now() - prFetchedAt > PR_REFRESH_MS) {
        prFetchedAt = Date.now();
        const value = await ctx.client.rpc(Rail).pr({directory: session.directory}, where);
        if (value && session.id === sessionID) prInfo = value;
      }
    } catch {}
    try {
      if (session.id === sessionID && Date.now() - voiceFetchedAt > 4000) {
        voiceFetchedAt = Date.now();
        const value = await ctx.client.rpc(Voice).state({}, where);
        if (value && session.id === sessionID) voiceState = value;
      }
    } catch {
      if (session.id === sessionID) voiceState = null;
    }
    try {
      if (children.session !== session.id || Date.now() - children.at > CHILDREN_MS) {
        const page = await ctx.client.session.list({parentID: session.id, limit: 50});
        children = {at: Date.now(), session: session.id, data: Array.isArray(page?.data) ? page.data : []};
      }
    } catch {}
    busy = false;
  };

  const paintContext = (used, limit, value, compactedAt) => {
    const stale = compactedAt > 0 && (!value.updatedAt || value.updatedAt < compactedAt);
    const split = stale ? emptyReading() : value;
    contextBar.replaceChildren();
    const usedFraction = limit > 0 ? Math.min(1, Math.max(0, used / limit)) : 0;
    if (usedFraction <= 0) {
      contextBar.append(node("div", "sr-faint", ""));
    } else {
      const list = groups(split);
      const estimate = list.reduce((total, group) => total + group.tokens, 0);
      if (estimate <= 0) {
        const part = node("i");
        part.style.width = `${usedFraction * 100}%`;
        part.style.background = "var(--color-v2-icon-icon-accent)";
        contextBar.append(part);
      } else {
        for (const group of list) {
          const share = (group.tokens / estimate) * usedFraction * 100;
          if (share <= 0) continue;
          const part = node("i");
          part.style.width = `${share}%`;
          part.style.background = GROUP_COLOR[group.id] ?? "var(--color-v2-text-text-muted)";
          part.title = `${group.label}: about ${formatTokens(group.tokens)} tokens`;
          contextBar.append(part);
        }
      }
    }

    contextRows.replaceChildren();
    const list = groups(split);
    for (const group of list) {
      const line = node("div", "sr-check sr-check-ctx");
      const swatch = node("i", "sr-dot");
      swatch.style.background = GROUP_COLOR[group.id] ?? "var(--color-v2-text-text-muted)";
      line.append(
        swatch,
        node("span", "sr-muted sr-trunc", group.label),
        node("span", "sr-num", formatTokens(group.tokens)),
        node("span", "sr-muted sr-num", limit > 0 ? formatPercent((group.tokens / limit) * 100) : ""),
      );
      contextRows.append(line);
    }
    const free = limit > 0 ? Math.max(0, limit - used) : 0;
    if (free > 0) {
      const line = node("div", "sr-check sr-check-ctx");
      const swatch = node("i", "sr-dot");
      swatch.style.background = "var(--color-v2-background-bg-layer-02)";
      line.append(
        swatch,
        node("span", "sr-muted sr-trunc", "Free space"),
        node("span", "sr-muted sr-num", formatTokens(free)),
        node("span", "sr-muted sr-num", formatPercent((free / limit) * 100)),
      );
      contextRows.append(line);
    }
    contextUpdated.textContent = stale
      ? "Context was compacted. The split appears after this session's next turn."
      : value.updatedAt
        ? `Estimated split from the last request, ${relative(value.updatedAt)}. The total is exact.`
        : "The split appears after this session's next turn.";
  };

  const paintPr = () => {
    prBody.replaceChildren();
    if (!prInfo) {
      prSection.summary.textContent = "Reading pull request…";
      prBody.append(node("div", "sr-meta-text", "Reading pull request…"));
      return;
    }
    if (!prInfo.available) {
      const error = String(prInfo.error ?? "");
      const quiet = /no pull requests found/i.test(error);
      const text = quiet ? "No pull request for this branch." : error || "No pull request.";
      prSection.summary.textContent = quiet ? "No pull request for this branch" : text;
      prBody.append(node("div", quiet ? "sr-meta-text" : "sr-meta-text sr-warn", text));
      return;
    }
    const checks = prInfo.checks ?? {total: 0, passing: 0, failing: 0, pending: 0, skipped: 0, items: []};
    const state = String(prInfo.state ?? "OPEN").toLowerCase();
    const badgeClass =
      prInfo.draft || state === "draft"
        ? "warn"
        : state === "merged"
          ? "info"
          : state === "closed"
            ? "bad"
            : checks.failing > 0
              ? "bad"
              : checks.pending > 0
                ? "warn"
                : checks.total > 0
                  ? "ok"
                  : "info";
    const label = prInfo.draft ? "Draft" : state ? state[0].toUpperCase() + state.slice(1) : "Open";
    const ciSummary = checks.total > 0
      ? checks.failing > 0
        ? `${checks.failing} failing`
        : checks.pending > 0
          ? `${checks.pending} pending`
          : `CI ${checks.passing}/${checks.total}`
      : "";
    prSection.summary.textContent = `${label}${prInfo.number !== undefined ? ` #${prInfo.number}` : ""}${ciSummary ? ` · ${ciSummary}` : ""}`;
    const titleRow = node("div", "sr-row");
    titleRow.append(node("span", "sr-badge " + badgeClass, label));
    if (prInfo.number !== undefined) {
      const link = node("span", "sr-pr-title sr-clickable sr-trunc", `#${prInfo.number} ${prInfo.title ?? ""}`);
      if (prInfo.url) link.onclick = () => ctx.system.openExternal(prInfo.url);
      titleRow.append(link);
    } else {
      titleRow.append(node("span", "sr-pr-title sr-trunc", prInfo.title ?? "Pull request"));
    }
    prBody.append(titleRow);

    const meta = node("div", "sr-pr-meta");
    if (checks.total > 0) {
      const summary = checks.failing > 0
        ? `${checks.failing} failing`
        : checks.pending > 0
          ? `${checks.pending} pending`
          : `${checks.passing}/${checks.total} checks`;
      const tone = checks.failing > 0 ? "bad" : checks.pending > 0 ? "warn" : "ok";
      meta.append(node("span", `sr-badge ${tone}`, `CI ${summary}`));
    }
    if (prInfo.reviewDecision) {
      const decision = String(prInfo.reviewDecision).toLowerCase();
      const tone = decision.includes("approve") ? "ok" : decision.includes("change") ? "bad" : "warn";
      meta.append(node("span", `sr-badge ${tone}`, prInfo.reviewDecision));
    }
    if (prInfo.mergeState && prInfo.mergeState !== "CLEAN") {
      meta.append(node("span", "sr-badge", prInfo.mergeState.replace(/_/g, " ")));
    }
    if (prInfo.headRefName && prInfo.baseRefName) {
      meta.append(node("span", "sr-mono sr-muted", `${prInfo.headRefName} → ${prInfo.baseRefName}`));
    }
    if (meta.childNodes.length > 0) prBody.append(meta);
    if (Array.isArray(checks.items) && checks.items.length > 0) {
      const list = node("div", "sr-list");
      for (const item of checks.items.slice(0, 8)) {
        const line = node("div", "sr-check sr-check-3");
        const swatch = dot(item.bucket === "fail" ? "bad" : item.bucket === "pending" ? "warn" : item.bucket === "pass" ? "ok" : "info");
        const name = node("span", "sr-trunc", item.name);
        if (item.link) {
          name.classList.add("sr-clickable");
          name.onclick = () => ctx.system.openExternal(item.link);
        }
        const stateText = node("span", "sr-muted", item.bucket === "pass" ? "pass" : item.bucket === "fail" ? "fail" : item.bucket === "pending" ? "pending" : item.bucket);
        line.append(swatch, name, stateText);
        list.append(line);
      }
      if (checks.items.length > 8) list.append(node("div", "sr-meta-text", `+${checks.items.length - 8} more checks`));
      prBody.append(list);
    } else if (checks.total === 0) {
      prBody.append(node("div", "sr-meta-text", "No checks reported yet."));
    }
  };

  const paintVoice = () => {
    voiceBody.replaceChildren();
    if (!voiceState) {
      voiceSection.summary.textContent = "Voice plugin off or not responding";
      voiceBody.append(node("div", "sr-meta-text", "Voice plugin off or not responding."));
      return;
    }
    const status = node("div", "sr-between");
    const left = node("div", "sr-row");
    const tone = voiceState.muted ? "" : voiceState.speaking ? "ok sr-pulse" : "accent";
    left.append(dot(tone));
    left.append(
      node(
        "span",
        "",
        voiceState.muted ? "Muted" : voiceState.speaking ? "Speaking" : `On · ${voiceState.voice}`,
      ),
    );
    status.append(left);
    const meta = node("span", "sr-muted sr-mono", `${voiceState.mode} · ${voiceState.speed}×`);
    status.append(meta);
    voiceBody.append(status);

    const textBox = node("div", voiceState.speaking ? "sr-voice-box speaking" : "sr-voice-box");
    const spoken = String(voiceState.speaking ? voiceState.current ?? "" : voiceState.last ?? "").trim();
    if (spoken) {
      textBox.append(
        node("div", "sr-voice-label", voiceState.speaking ? "Speaking now" : "Last spoken"),
        node("div", "sr-voice-text", spoken),
      );
      textBox.title = spoken;
    } else {
      textBox.append(
        node("div", "sr-voice-label", "Voice"),
        node("div", "sr-voice-text sr-muted", "Nothing spoken yet."),
      );
    }
    voiceBody.append(textBox);

    const row = node("div", "sr-btn-row");
    const where = rpcLocation(props.session);
    const mute = button(voiceState.muted ? "Unmute" : "Mute", voiceState.muted ? "accent" : "", "voice");
    mute.onclick = async () => {
      try {
        voiceState = await ctx.client.rpc(Voice).update({muted: !voiceState.muted}, where);
        voiceFetchedAt = Date.now();
        paintVoice();
      } catch {}
    };
    const replay = button("Replay");
    replay.onclick = () => void ctx.client.rpc(Voice).replay({}, where).catch(() => {});
    const stop = button("Stop");
    stop.onclick = () => void ctx.client.rpc(Voice).stop({}, where).catch(() => {});
    row.append(mute, replay, stop);
    voiceBody.append(row);
    if (Array.isArray(voiceState.queued) || voiceState.queued) {
      voiceBody.append(node("div", "sr-meta-text", `${voiceState.queued} sentence(s) queued`));
    }
    const stateLabel = voiceState.muted ? "Muted" : voiceState.speaking ? "Speaking" : `On · ${voiceState.voice}`;
    const voiceLabel = voiceState.muted ? ` · ${voiceState.voice}` : "";
    voiceSection.summary.textContent = `${stateLabel}${voiceLabel} · ${voiceState.mode} · ${voiceState.speed}×`;
  };

  const paintConnectors = (data) => {
    const session = props.session;
    let mcp = [];
    let integrations = [];
    try {
      const list = data?.location?.mcp?.server?.list?.(session.location);
      mcp = Array.isArray(list) ? list : [];
    } catch {}
    try {
      const list = data?.location?.integration?.list?.(session.location);
      integrations = Array.isArray(list) ? list : [];
    } catch {}
    const list = [
      ...mcp
        .filter((server) => server.status?.status !== "disabled")
        .map((server) => ({
          id: `mcp:${server.name}`,
          name: server.title || server.name,
          kind: "MCP",
          state: server.status?.status ?? "unknown",
        })),
      ...integrations
        .filter((integration) => (integration.connections ?? []).length > 0)
        .map((integration) => {
          const connections = integration.connections ?? [];
          const broken = connections.some((connection) => connection?.status?.status === "needs_auth");
          return {
            id: `integration:${integration.id}`,
            name: integration.name,
            kind: "Integration",
            state: broken ? "needs_auth" : "connected",
          };
        }),
    ];
    const connected = list.filter((item) => item.state === "connected").length;
    connectors.meta.textContent = connected > 0 ? `${connected} connected` : "";
    connectors.summary.textContent =
      list.length === 0 ? "Nothing connected" : connected > 0 ? `${connected} connected` : `${list.length} listed`;
    connectorList.replaceChildren();
    for (const item of list) {
      const tone =
        item.state === "connected" ? "ok" : item.state === "failed" ? "bad" : item.state === "pending" || item.state === "needs_auth" ? "warn" : "";
      const line = node("div", "sr-check sr-check-conn");
      const swatch = dot(tone);
      line.append(
        swatch,
        node("span", "sr-trunc", item.name),
        node("span", "sr-meta-text", item.kind),
        node("span", "sr-meta-text", STATUS[item.state] ?? item.state),
      );
      connectorList.append(line);
    }
    if (list.length === 0) connectorList.append(node("div", "sr-meta-text", "Nothing connected."));
  };

  const paintChanges = (session) => {
    const live = changes();
    let diffs = [];
    if (live.status === "active") {
      try {
        const list = live.value.diffs(session);
        diffs = Array.isArray(list) ? list : [];
      } catch {}
    }
    const add = diffs.reduce((total, diff) => total + (diff.additions ?? 0), 0);
    const del = diffs.reduce((total, diff) => total + (diff.deletions ?? 0), 0);
    additions.textContent = `+${add.toLocaleString()}`;
    deletions.textContent = `−${del.toLocaleString()}`;
    changedFiles.textContent = diffs.length > 0 ? `${diffs.length} file${diffs.length === 1 ? "" : "s"}` : "";
    changesNote.textContent =
      live.status !== "active" ? "Change data unavailable." : diffs.length > 0 ? "" : "No changes in the review.";
    changesSection.summary.textContent =
      live.status !== "active"
        ? "Change data unavailable"
        : `+${add.toLocaleString()} −${del.toLocaleString()}${diffs.length > 0 ? ` · ${diffs.length} file${diffs.length === 1 ? "" : "s"}` : ""}`;
    review.disabled = live.status !== "active";
    review.onclick = () => {
      if (live.status === "active") live.value.open(session);
    };
    if (!watched && live.status === "active") {
      try {
        watch = live.value.watch(props.screen, "tree");
        watched = true;
      } catch {}
    }
  };

  const finishedTasks = (session) => {
    const known = new Map();
    for (const child of children.data) if (child?.id) known.set(child.id, child);
    try {
      for (const id of store()?.session?.family?.(session.id) ?? []) {
        const child = store()?.session?.get?.(id);
        if (child?.id) known.set(child.id, child);
      }
    } catch {}
    const subagents = [...known.values()]
      .filter((child) => child.parentID === session.id && child.outcome)
      .map((child) => ({
        id: `subagent:${child.id}`,
        label: child.title ?? child.agent ?? "Subagent",
        state: child.outcome,
        duration: Math.max(0, (child.time?.updated ?? 0) - (child.time?.created ?? 0)),
        open: () => ctx.tabs.open({server: session.server.id, id: child.id}, {focus: true}),
      }));
    return {all: subagents.sort((a, b) => b.duration - a.duration), count: subagents.length};
  };

  const taskLine = (task, running) => {
    const tone =
      running || task.state === "succeeded" || task.state === "exited" ? (running ? "accent" : "ok") : ["failed", "error", "timeout", "killed"].includes(task.state) ? "bad" : "";
    const label = running || ["succeeded", "exited"].includes(task.state) ? (running ? "running" : "done") : STATUS[task.state] ?? String(task.state ?? "");
    const line = node("div", "sr-check sr-check-task");
    line.append(
      dot(tone),
      node("span", "sr-trunc", task.label),
      node("span", "sr-meta-text", label),
      node("span", "sr-meta-text sr-num", task.duration !== undefined ? formatDuration(task.duration) : ""),
    );
    if (task.open) {
      line.classList.add("sr-clickable");
      line.onclick = task.open;
      line.title = "Open this subagent's session";
    }
    return line;
  };

  const paintTasks = (session) => {
    const running = Array.isArray(session.background) ? session.background : [];
    const finished = finishedTasks(session);
    tasks.meta.textContent = finished.count > 0 ? `${finished.count} finished` : "";
    tasks.summary.textContent =
      finished.count > 0
        ? `${finished.count} finished${running.length > 0 ? ` · ${running.length} running` : ""}`
        : running.length > 0
          ? `${running.length} running`
          : "No background tasks";
    taskList.replaceChildren();
    for (const task of running) taskList.append(taskLine({label: task.label ?? task.agent ?? task.type, state: "running"}, true));
    for (const task of finished.all.slice(0, FINISHED)) taskList.append(taskLine(task, false));
    if (running.length === 0 && finished.all.length === 0) taskList.append(node("div", "sr-meta-text", "No background tasks."));
  };

  const paintTodos = (messages) => {
    const list = latestTodos(messages);
    const done = list.filter((item) => item.status === "completed" || item.status === "done").length;
    todos.meta.textContent = list.length > 0 ? `${list.length} items` : "";
    todos.summary.textContent = list.length > 0 ? `${list.length} items${done > 0 ? ` · ${done} done` : ""}` : "No todo list yet";
    todoList.replaceChildren();
    if (list.length === 0) {
      todoList.append(node("div", "sr-meta-text", "No todo list yet."));
      return;
    }
    for (const item of list.slice(0, 8)) {
      const done = item.status === "completed" || item.status === "done";
      const active = item.status === "in_progress" || item.status === "active";
      const line = node("div", "sr-check");
      line.append(
        dot(done ? "ok" : active ? "warn" : "info"),
        node("span", done ? "sr-muted" : "", item.content),
      );
      if (done) line.style.opacity = "0.72";
      todoList.append(line);
    }
    if (list.length > 8) todoList.append(node("div", "sr-meta-text", `+${list.length - 8} more`));
  };

  const paintCost = (messages, info) => {
    const step = lastAssistantWithUsage(messages, info?.revert?.messageID);
    const tokens = info?.tokens ? sumTokens(info.tokens) : step?.tokens ? sumTokens(step.tokens) : 0;
    let tps = "";
    const assistant = [...messages].reverse().find((message) => message?.type === "assistant" && message.tokens && message.time?.completed);
    if (assistant) {
      const start = assistant.time.firstToken ?? assistant.time.created;
      const duration = ((assistant.time.completed ?? 0) - (start ?? 0)) / 1000;
      if (duration > 0.2 && assistant.tokens?.output) tps = `${Math.round(assistant.tokens.output / duration)} t/s`;
    }
    costLine.replaceChildren(
      node("span", "sr-num", `${formatTokens(tokens)} tokens`),
      node("span", "sr-muted sr-num", tps || "— t/s"),
    );
    cost.summary.textContent = `${formatTokens(tokens)} tokens · ${tps || "— t/s"}`;
  };

  const paint = () => {
    const session = props.session;
    if (!session) return;
    const data = store();
    let info;
    try {
      info = data?.session?.get?.(session.id);
    } catch {}
    const messages = messageList();
    let compactedAt = 0;
    for (const message of messages) {
      if (message?.type === "compaction" && message.status === "completed") compactedAt = message.time?.created ?? compactedAt;
    }
    const step = lastAssistantWithUsage(messages, info?.revert?.messageID);
    const used = step?.tokens ? sumTokens(step.tokens) : 0;
    const ref = step?.model ?? info?.model;
    let models = [];
    try {
      const list = data?.location?.model?.list?.(session.location);
      models = Array.isArray(list) ? list : [];
    } catch {}
    const model = ref
      ? models.find((item) => item.providerID === ref.providerID && (item.id === ref.id || item.modelID === ref.id))
      : undefined;
    const limit = model?.limit?.context ?? reading.limit ?? 0;

    project.textContent = session.listedProject?.name ?? session.project?.name ?? baseName(session.directory);
    directoryPath.textContent = shortPath(session.directory);
    kind.textContent = session.local ? "Project root" : "Worktree";
    branchText.textContent = branchName(session) || "—";
    branchValue.title = branchText.textContent;

    const percent = limit > 0 ? (used / limit) * 100 : 0;
    const percentText = limit > 0 ? formatPercent(percent) : "—";
    contextPercent.textContent = percentText;
    contextTotal.textContent = limit > 0 ? `${formatTokens(used)} / ${formatTokens(limit)}` : `${formatTokens(used)} tokens`;
    context.summary.textContent =
      limit > 0 ? `${percentText} · ${formatTokens(used)} / ${formatTokens(limit)}` : `${formatTokens(used)} tokens`;
    paintContext(used, limit, reading, compactedAt);
    paintPr();
    paintVoice();
    paintConnectors(data);
    paintChanges(session);
    paintTodos(messages);
    paintTasks(session);
    paintCost(messages, info);
  };

  const stop = () => {
    if (stopped) return;
    stopped = true;
    clearInterval(timer);
    clearInterval(voiceTimer);
    unsubscribe();
    voiceUnsubscribe();
    try {
      watch?.();
    } catch {}
  };

  const tick = async () => {
    if (stopped) return;
    if (root.isConnected) connected = true;
    else if (connected) {
      stop();
      return;
    }
    await load();
    paint();
  };

  let unsubscribe = () => {};
  let voiceUnsubscribe = () => {};
  const keepLocation = (event) => {
    const directory = props.session?.directory;
    const at = event?.location?.directory;
    return !directory || !at || at === directory;
  };
  try {
    unsubscribe = ctx.client.rpc(Rail).events.on("changed", (event) => {
      if (event?.data?.sessionID === props.session?.id && keepLocation(event)) void tick();
    });
  } catch {}
  try {
    voiceUnsubscribe = ctx.client.rpc(Voice).events.on("changed", (event) => {
      if (!event?.data || typeof event.data !== "object" || !keepLocation(event)) return;
      voiceState = event.data;
      voiceFetchedAt = Date.now();
      paintVoice();
    });
  } catch {}

  timer = setInterval(() => void tick(), REFRESH_MS);
  voiceTimer = setInterval(() => {
    if (stopped) return;
    voiceFetchedAt = 0;
    void tick();
  }, 4000);
  void tick();
  return root;
}

module.exports = Plugin.define({
  setup(ctx) {
    const changes = ctx.use(Changes);
    const rail = ctx.client.rpc(Rail);
    const [pill, setPill] = createSignal({key: "", branch: "", context: 0, pr: null, error: ""});
    let stopped = false;

    if (Style) ctx.add(Style, CSS);

    const refreshPills = async () => {
      const session = ctx.sessions.current();
      if (!session) return;
      let pr = null;
      let error = "";
      try {
        pr = await rail.pr({directory: session.directory}, rpcLocation(session));
      } catch (err) {
        error = String(err);
      }
      if (stopped) return;
      setPill({
        key: session.server.id + "\n" + session.id,
        branch: branchName(session),
        context: ctxPercent(session),
        pr,
        error,
      });
    };
    void refreshPills();
    const pillTimer = setInterval(() => void refreshPills(), 5000);

    //--------------------------------------------------------------------#
    //-- Replies pill and searchable popover
    //--------------------------------------------------------------------#
    const replyCache = new Map();
    const replyListeners = new Map();
    const [replyVersion, setReplyVersion] = createSignal(0);

    const notifyReplies = (key) => {
      if (stopped) return;
      try {
        setReplyVersion((value) => value + 1);
      } catch {}
      const listeners = replyListeners.get(key);
      if (!listeners) return;
      for (const listener of [...listeners]) {
        try {
          listener();
        } catch {}
      }
    };

    const subscribeReplies = (key, listener) => {
      let listeners = replyListeners.get(key);
      if (!listeners) {
        listeners = new Set();
        replyListeners.set(key, listeners);
      }
      listeners.add(listener);
      return () => {
        const set = replyListeners.get(key);
        if (!set) return;
        set.delete(listener);
        if (set.size === 0) replyListeners.delete(key);
      };
    };

    const replyEntry = (key) => {
      let entry = replyCache.get(key);
      if (!entry) {
        entry = {
          replies: [],
          loadedAt: 0,
          checkedAt: 0,
          loading: false,
          promise: null,
          error: "",
          storeSig: "",
        };
        replyCache.set(key, entry);
      }
      return entry;
    };

    const ensureReplies = (session, refresh = false) => {
      if (!session?.id) return Promise.resolve();
      const key = sessionKey(session);
      const entry = replyEntry(key);
      if (entry.promise) return entry.promise;
      const now = Date.now();
      if (!refresh && entry.checkedAt > 0 && now - entry.checkedAt < REPLIES_TTL_MS) return Promise.resolve();
      entry.loading = true;
      entry.promise = (async () => {
        try {
          const replies = await fetchSessionReplies(session);
          entry.replies = replies;
          entry.loadedAt = Date.now();
          entry.error = "";
        } catch (err) {
          entry.error = err instanceof Error ? err.message : String(err ?? "failed");
          if (entry.loadedAt === 0) entry.replies = [];
        } finally {
          entry.checkedAt = Date.now();
          entry.loading = false;
          entry.promise = null;
          notifyReplies(key);
        }
      })();
      return entry.promise;
    };

    const buildRepliesMenu = (view) => {
      const session = view?.session ?? ctx.sessions.current();
      const close = typeof view?.close === "function" ? view.close : () => {};
      const isCurrent = () => {
        try {
          const active = ctx.sessions.current();
          return Boolean(active && active.id === session?.id && active.server?.id === session?.server?.id);
        } catch {
          return false;
        }
      };
      const key = sessionKey(session);
      const root = node("div", "sr-replies");
      const head = node("div", "sr-replies-head");
      const title = node("span", "sr-replies-title", "Replies");
      const count = node("span", "sr-replies-count sr-num");
      head.append(title, count);
      const search = node("input", "sr-replies-search");
      search.type = "search";
      search.placeholder = "Search replies";
      search.setAttribute("aria-label", "Search replies");
      search.autocomplete = "off";
      search.spellcheck = false;
      const list = node("div", "sr-replies-list");
      root.append(head, search, list);

      let disposed = false;
      let sawConnected = false;
      let unsubscribe = () => {};

      const paint = () => {
        if (disposed) return;
        const entry = replyEntry(key);
        const loaded = entry.loadedAt > 0;
        const total = entry.replies.length;
        count.textContent = loaded ? `${total} repl${total === 1 ? "y" : "ies"}` : entry.loading ? "…" : "";
        const query = String(search.value ?? "").trim().toLowerCase();
        list.replaceChildren();
        if (!loaded && entry.error && !entry.loading) {
          list.append(node("div", "sr-replies-state error", "Could not load replies."));
          return;
        }
        if (!loaded) {
          list.append(node("div", "sr-replies-state", "Loading replies…"));
          return;
        }
        if (total === 0) {
          list.append(node("div", "sr-replies-state", "No replies yet"));
          return;
        }
        const visible = [];
        for (let index = entry.replies.length - 1; index >= 0; index -= 1) {
          const reply = entry.replies[index];
          if (!query || reply.search.includes(query)) visible.push(reply);
        }
        if (visible.length === 0) {
          list.append(node("div", "sr-replies-state", "No matching replies"));
          return;
        }
        for (const reply of visible) {
          const row = node("button", "sr-replies-item");
          row.type = "button";
          row.title = reply.text || reply.snippet;
          row.append(
            node("span", "sr-replies-idx", reply.number),
            node("span", "sr-replies-snippet", reply.snippet),
            node("span", "sr-replies-time", reply.time),
          );
          row.onclick = () => {
            try {
              void jumpToReply(reply, session, isCurrent);
            } catch {}
            try {
              close();
            } catch {}
          };
          list.append(row);
        }
      };

      search.oninput = () => paint();
      search.onkeydown = (event) => {
        if ((event.key === "Escape" || event.key === "Esc") && search.value !== "") {
          event.preventDefault();
          event.stopPropagation();
          search.value = "";
          paint();
        }
      };

      const onUpdate = () => {
        if (disposed) return;
        if (root.isConnected) sawConnected = true;
        else if (sawConnected) {
          disposed = true;
          unsubscribe();
          return;
        }
        paint();
      };
      unsubscribe = subscribeReplies(key, onUpdate);
      if (!session?.id) {
        disposed = true;
        unsubscribe();
        list.replaceChildren(node("div", "sr-replies-state error", "Could not load replies."));
        return root;
      }
      const pending = ensureReplies(session, true);
      paint();
      void pending.finally(() => {
        try {
          if (!disposed) paint();
        } catch {}
      });
      return root;
    };

    const open = () => {
      const session = ctx.sessions.current();
      if (session) ctx.layout.open(KEY, session, {tab: "select"});
    };

    const openChanges = () => {
      const session = ctx.sessions.current();
      if (!session) return;
      const live = changes();
      if (live.status === "active") live.value.open(session);
    };

    const tab = {
      id: TAB,
      get title() {
        return "Cockpit";
      },
      closable: "hover",
    };

    ctx.add(Panel, {
      id: TAB,
      region: "side",
      mobile: {
        get title() {
          return "Cockpit";
        },
        order: 40,
        kind: "menu",
        icon: "window-analytics",
      },
      list: (input) => (input.open.includes(TAB) ? [tab] : []),
      render: (props) => panel(ctx, props, changes),
    });

    ctx.add(Slot, {
      at: "session.header",
      order: 6,
      render: (input) => railButton(ctx, input),
    });

    ctx.add(ComposerPill, {
      id: "cockpit-status",
      order: 20,
      show: () => {
        const value = pill();
        if (!value.key) return undefined;
        const percent = formatPercent(value.context);
        const label = `${value.branch || "no branch"} · ctx ${percent}`;
        return {
          icon: "folder",
          label,
          title: `${value.branch || "No branch"} · context ${percent}`,
          rows: [
            {id: "cockpit", label: "Open Cockpit", run: open},
            {id: "review", label: "Review changes", run: openChanges},
            {
              id: "copy",
              label: "Copy branch",
              run: () => {
                if (!value.branch) return;
                void ctx.system.copy(value.branch);
                ctx.toast.show({variant: "default", title: `Copied ${value.branch}`});
              },
            },
          ],
          run: open,
        };
      },
    });

    ctx.add(ComposerPill, {
      id: "cockpit-pr",
      order: 21,
      show: () => {
        const value = pill();
        const pr = value.pr;
        if (!pr?.available) return undefined;
        const checks = pr.checks ?? {total: 0, passing: 0, failing: 0, pending: 0, skipped: 0, items: []};
        const label = checks.total > 0
          ? `PR #${pr.number} · ${checks.failing > 0 ? `${checks.failing} failing` : checks.pending > 0 ? `${checks.pending} pending` : `CI ${checks.passing}/${checks.total}`}`
          : `PR #${pr.number} ${pr.draft ? "draft" : String(pr.state ?? "open").toLowerCase()}`;
        const tone = checks.failing > 0 ? "danger" : checks.pending > 0 ? "warning" : checks.total > 0 ? "success" : undefined;
        const failing = (checks.items ?? []).filter((item) => item.bucket === "fail" || item.bucket === "pending").slice(0, 4);
        const rows = [];
        if (pr.url) {
          rows.push({id: "open", label: `Open PR #${pr.number}`, icon: "github", run: () => ctx.system.openExternal(pr.url)});
        }
        for (const item of failing) {
          rows.push({
            id: "check:" + item.name,
            label: `${item.bucket === "fail" ? "Failing" : "Pending"}: ${item.name}`,
            icon: "circle-x",
            tone: item.bucket === "fail" ? "danger" : "warning",
            run: item.link ? () => ctx.system.openExternal(item.link) : undefined,
          });
        }
        rows.push({id: "cockpit", label: "Open Cockpit", run: open});
        const title = pr.title ? `#${pr.number} ${pr.title}` : `Pull request #${pr.number}`;
        return {
          icon: "github",
          label,
          tone,
          title,
          rows,
          run: pr.url ? () => ctx.system.openExternal(pr.url) : open,
        };
      },
    });

    ctx.add(ComposerPill, {
      id: "cockpit-replies",
      order: 22,
      show: (input) => {
        const session = input?.session;
        if (!session?.id || isSubagentSession(session)) return undefined;
        const key = sessionKey(session);
        const entry = replyEntry(key);
        const sig = loadedReplySignature(session);
        const changed = entry.storeSig !== sig;
        const started = entry.loadedAt > 0 || entry.loading || Boolean(entry.promise);
        if (changed) entry.storeSig = sig;
        void ensureReplies(session, changed && started);
        replyVersion();
        const loaded = (entry?.loadedAt ?? 0) > 0;
        const count = entry?.replies?.length ?? 0;
        const label = loaded ? `replies · ${count}` : "replies";
        const title = loaded
          ? `${count} repl${count === 1 ? "y" : "ies"} · search and jump`
          : entry?.error && !entry?.loading
            ? "Replies unavailable"
            : "Replies";
        return {label, title};
      },
      menu: (input) => buildRepliesMenu(input),
    });

    ctx.add(MenuItem, () => {
      const session = ctx.sessions.current();
      if (!session) return undefined;
      return {
        menu: "session.panel",
        id: "open",
        title: "Cockpit",
        icon: "window-analytics",
        description: "Context, PR and CI, changes, todos and tasks",
        opened: ctx.layout.state(KEY, session) !== "closed",
        run: open,
      };
    });

    ctx.add(Command, () => ({
      id: "open",
      title: "Open Session Cockpit",
      keywords: "context connectors changes tasks background pr ci cockpit",
      section: "navigation",
      run: open,
    }));

    return () => {
      stopped = true;
      clearInterval(pillTimer);
      replyJumpSequence += 1;
      cancelReplyJump();
      replyCache.clear();
      replyListeners.clear();
    };
  },
});

// The header toggle outside the side panel, so a closed or otherwise hidden
// Cockpit tab can always be opened.
function railButton(ctx, input) {
  const button = node(
    "button",
    "sr-btn",
  );
  button.style.width = "24px";
  button.style.height = "24px";
  button.style.padding = "0";
  button.style.border = "0";
  button.style.background = "transparent";
  button.style.display = "inline-flex";
  button.style.alignItems = "center";
  button.style.justifyContent = "center";
  button.style.color = "var(--color-v2-text-text-muted)";
  button.style.flex = "none";
  button.type = "button";
  button.title = "Session Cockpit";
  button.setAttribute("aria-label", "Toggle Session Cockpit");
  button.innerHTML =
    '<svg viewBox="0 0 24 24" width="16" height="16" fill="currentColor" aria-hidden="true"><path d="M19 3H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2zM9 17H7v-5h2v5zm4 0h-2V7h2v10zm4 0h-2v-3h2v3z"/></svg>';

  const paint = () => {
    const session = input.session;
    if (!session) return;
    const active = ctx.layout.state(KEY, session) === "visible";
    button.style.color = active
      ? "var(--color-v2-icon-icon-accent)"
      : "var(--color-v2-text-text-muted)";
    button.style.background = active
      ? "color-mix(in srgb, var(--color-v2-icon-icon-accent) 16%, transparent)"
      : "transparent";
    button.setAttribute("aria-pressed", String(active));
  };

  button.onmouseenter = () => {
    if (button.getAttribute("aria-pressed") !== "true")
      button.style.background = "var(--color-v2-background-bg-layer-02)";
  };
  button.onmouseleave = () => {
    paint();
  };
  button.onclick = () => {
    const session = input.session;
    if (session) ctx.layout.toggle(KEY, session);
    paint();
  };

  paint();
  const timer = setInterval(() => {
    if (!button.isConnected) {
      clearInterval(timer);
      return;
    }
    paint();
  }, 1000);
  return button;
}
