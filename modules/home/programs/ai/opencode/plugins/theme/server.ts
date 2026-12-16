//=====================================================================#
// OPENCODE DANK THEME - MATUGEN THEME FILE READER (SERVER)
//=====================================================================#
// Matugen renders the desktop theme JSON on every DMS theme change. This
// server hands the current file and the chosen look layers to the desktop
// plugin over RPC and emits when either changes.
import {mkdir, readFile, stat, writeFile} from "node:fs/promises";
import {dirname, join} from "node:path";
import {Plugin} from "@opencode/plugin";
import {ThemeRpc} from "./rpc";

const THEME_PATH = "__THEME_PATH__";
const PREFS_PATH = join(dirname(THEME_PATH), "..", "dank-look.json");
const POLL_MS = 2000;

type Prefs = {
  aurora: boolean;
  accentChrome: boolean;
  accentIcons: boolean;
  composerGlow: boolean;
  chatCards: boolean;
  compactChat: boolean;
  paletteRoles: boolean;
  chatLabels: boolean;
  turnDividers: boolean;
};

const DEFAULTS: Prefs = {
  aurora: "__GUI_AURORA__" === "1",
  accentChrome: "__GUI_ACCENT_CHROME__" === "1",
  accentIcons: "__GUI_ACCENT_ICONS__" === "1",
  composerGlow: "__GUI_COMPOSER_GLOW__" === "1",
  chatCards: "__GUI_CHAT_CARDS__" === "1",
  compactChat: "__GUI_COMPACT_CHAT__" === "1",
  paletteRoles: "__GUI_PALETTE_ROLES__" === "1",
  chatLabels: "__GUI_CHAT_LABELS__" === "1",
  turnDividers: "__GUI_TURN_DIVIDERS__" === "1",
};

const PREF_KEYS = Object.keys(DEFAULTS) as (keyof Prefs)[];

const CSS_BASE = `
::selection { background: color-mix(in srgb, var(--color-v2-icon-icon-accent) 30%, transparent); }
* { scrollbar-color: var(--color-v2-border-border-strong) transparent; }
`;

const CSS_AURORA = `
html {
  background-color: var(--color-v2-background-bg-base) !important;
  background-image: radial-gradient(72% 48% at 14% 0%, color-mix(in srgb, var(--color-v2-icon-icon-accent) 18%, transparent), transparent 62%), radial-gradient(58% 48% at 100% 100%, color-mix(in srgb, var(--color-v2-state-fg-info) 12%, transparent), transparent 68%) !important;
  background-attachment: fixed !important;
}
html body, html #root { background-color: transparent !important; }
html [data-slot="session-chat-panel"], html [data-pane-row] { background-color: transparent !important; }
`;

const CSS_ACCENT_CHROME = `
[data-titlebar-tab][data-active="true"] {
  background: linear-gradient(180deg, color-mix(in srgb, var(--color-v2-icon-icon-accent) 24%, transparent), color-mix(in srgb, var(--color-v2-icon-icon-accent) 8%, transparent)), var(--color-v2-background-bg-layer-01) !important;
  box-shadow: inset 0 0 0 1px color-mix(in srgb, var(--color-v2-icon-icon-accent) 55%, transparent), 0 3px 10px rgba(0, 0, 0, .32) !important;
}
.session-header-layout {
  background: linear-gradient(90deg, color-mix(in srgb, var(--color-v2-icon-icon-accent) 11%, transparent), transparent 48%) !important;
  border-bottom: 1px solid color-mix(in srgb, var(--color-v2-icon-icon-accent) 28%, var(--color-v2-border-border-base)) !important;
}
[data-component="progress-circle"] [data-slot="progress-circle-progress"] { stroke: var(--color-v2-icon-icon-accent) !important; }
[data-component="progress-circle"] [data-slot="progress-circle-background"] { stroke: color-mix(in srgb, var(--color-v2-icon-icon-accent) 20%, var(--color-v2-background-bg-layer-02)) !important; }
`;

const CSS_ACCENT_ICONS = `
[data-slot="titlebar-v2"] [data-component="icon-button-v2"],
[data-slot="titlebar-v2"] [data-component="button-v2"],
.session-header-layout [data-component="icon-button-v2"],
.session-header-actions [data-component="icon-button-v2"],
.session-header-location [data-component="icon-button-v2"] {
  color: var(--color-v2-icon-icon-accent) !important;
}
[data-slot="titlebar-v2"] [data-slot="project-avatar-initial"],
[data-slot="titlebar-v2"] [data-slot="tab-icon-face"] { color: var(--color-v2-icon-icon-accent) !important; }
`;

const CSS_COMPOSER_GLOW = `
html body [data-component="composer"] {
  border: 1px solid color-mix(in srgb, var(--color-v2-icon-icon-accent) 42%, var(--color-v2-border-border-base)) !important;
  border-radius: 14px !important;
  background: radial-gradient(120% 130% at 0 0, color-mix(in srgb, var(--color-v2-icon-icon-accent) 15%, transparent), transparent 55%), color-mix(in srgb, var(--color-v2-background-bg-layer-01) 86%, transparent) !important;
  box-shadow: 0 0 0 1px color-mix(in srgb, var(--color-v2-icon-icon-accent) 10%, transparent), 0 0 16px color-mix(in srgb, var(--color-v2-icon-icon-accent) 12%, transparent) !important;
}
html body [data-component="composer"] [data-action="composer-submit"] {
  background-color: var(--color-v2-icon-icon-accent) !important;
  background-image: linear-gradient(180deg, color-mix(in srgb, white 14%, transparent), transparent) !important;
  border-color: transparent !important;
  color: var(--color-v2-text-text-inverse) !important;
  box-shadow: 0 0 12px color-mix(in srgb, var(--color-v2-icon-icon-accent) 55%, transparent) !important;
}
html body [data-component="composer"] [data-action="composer-submit"] svg,
html body [data-component="composer"] [data-action="composer-submit"] [data-slot="icon-svg"] {
  color: var(--color-v2-text-text-inverse) !important;
}
html body [data-component="composer"] [data-action="composer-submit"]:is(:hover, [data-state="hover"]):not(:disabled) {
  background-image: linear-gradient(180deg, color-mix(in srgb, white 20%, transparent), transparent) !important;
}
html body [data-component="composer"] [data-action="composer-submit"]:is(:active, [data-state="pressed"]):not(:disabled) {
  background-image: linear-gradient(180deg, color-mix(in srgb, black 10%, transparent), transparent) !important;
}
html body [data-component="composer"] [data-slot="composer-controls"] [data-component="button-v2"] {
  border-color: color-mix(in srgb, var(--color-v2-icon-icon-accent) 18%, var(--color-v2-border-border-muted));
  background-color: color-mix(in srgb, var(--color-v2-background-bg-layer-02) 70%, transparent);
}
`;

const CSS_CHAT_CARDS = `
html body [data-component="user-message"] [data-slot="user-message-text"] {
  border-radius: 10px !important;
  border: 1px solid var(--color-v2-border-border-muted) !important;
  background: var(--color-v2-background-bg-layer-01) !important;
  padding: 8px 12px !important;
}
html body [data-component="reasoning-part"] {
  border: 1px dashed var(--color-v2-border-border-strong) !important;
  border-radius: 7px !important;
  background: transparent !important;
  padding: 2px 9px 4px !important;
  margin-top: 0 !important;
  box-shadow: none !important;
}
[data-component="reasoning-part"] [data-component="collapsible"] {
  border: 0 !important;
  border-radius: 0 !important;
  background: transparent !important;
  padding: 0 !important;
}
[data-component="reasoning-part"] [data-component="markdown"] {
  font-family: var(--font-family-sans) !important;
  font-style: italic !important;
  color: var(--color-v2-text-text-muted) !important;
  margin-top: 0 !important;
}
[data-component="reasoning-part"] [data-component="markdown"] > :last-child { margin-bottom: 0 !important; }
html body [data-slot="session-turn-assistant-content"] > [data-component="tool-part-wrapper"] {
  border: 1px solid var(--color-v2-border-border-muted) !important;
  border-left-width: 2px !important;
  border-radius: 7px !important;
  background: var(--color-v2-background-bg-layer-01) !important;
  padding: 2px 8px !important;
}
[data-component="markdown"] [data-component="markdown-code"] {
  border: 1px solid var(--color-v2-border-border-muted) !important;
  border-radius: 7px !important;
  background: var(--color-v2-background-bg-layer-01) !important;
  padding: 7px 9px !important;
  margin-top: 12px !important;
  margin-bottom: 14px !important;
  overflow: hidden !important;
}
[data-component="markdown"] [data-component="markdown-code"] > pre,
[data-component="markdown"] [data-component="markdown-code"] > [data-slot="markdown-code-content"] {
  margin: 0 !important;
  padding: 0 !important;
  border: 0 !important;
  background: transparent !important;
}
`;

const CSS_COMPACT_CHAT = `
[data-component="text-part"] [data-component="markdown"] {
  font-size: 13px !important;
  line-height: 1.45 !important;
}
[data-component="text-part"] [data-component="markdown"] h1 { font-size: 16px !important; }
[data-component="text-part"] [data-component="markdown"] h2 { font-size: 14.5px !important; }
[data-component="text-part"] [data-component="markdown"] h3 { font-size: 13.5px !important; }
[data-component="text-part"] [data-component="markdown"] h4,
[data-component="text-part"] [data-component="markdown"] h5,
[data-component="text-part"] [data-component="markdown"] h6 { font-size: 13px !important; }
[data-component="text-part"] [data-component="markdown"] p { margin-bottom: 8px !important; }
[data-component="reasoning-part"] [data-component="markdown"] {
  font-size: 11px !important;
  line-height: 1.45 !important;
}
[data-component="reasoning-part"] [data-component="markdown"] p { margin-bottom: 6px !important; }
[data-component="markdown"] :not(pre) > code { font-size: 11.5px !important; }
[data-component="markdown"] [data-component="markdown-code"] pre,
[data-component="markdown"] [data-component="markdown-code"] code,
[data-component="markdown"] [data-slot="markdown-code-content"] {
  font-family: var(--font-family-mono) !important;
  font-size: 11.5px !important;
  line-height: 1.45 !important;
}
[data-component="tool-trigger"] [data-slot="basic-tool-tool-title"],
[data-component="tool-trigger"] [data-slot="basic-tool-tool-subtitle"],
[data-component="tool-trigger"] [data-slot="basic-tool-tool-arg"] {
  font-size: 11px !important;
  line-height: 1.35 !important;
}
[data-component="tool-trigger"] [data-slot="basic-tool-tool-info"] { font-size: 11px !important; }
[data-component="bash-output"] code,
[data-component="tool-output"] [data-component="markdown"] {
  font-size: 11.5px !important;
  line-height: 1.45 !important;
}
html body [data-component="user-message"] [data-slot="user-message-text"] {
  font-size: 13px !important;
  font-weight: 500 !important;
  line-height: 1.45 !important;
}
`;

const CSS_PALETTE_ROLES = `
html body [data-component="user-message"] [data-slot="user-message-text"] {
  border-color: color-mix(in srgb, var(--color-v2-state-fg-info) 40%, var(--color-v2-border-border-muted)) !important;
  background: linear-gradient(120deg, color-mix(in srgb, var(--color-v2-state-fg-info) 14%, transparent), transparent 64%), var(--color-v2-background-bg-layer-01) !important;
  color: var(--color-v2-text-text-base) !important;
}
html body [data-component="reasoning-part"] {
  border-color: color-mix(in srgb, var(--color-v2-icon-icon-accent) 42%, var(--color-v2-border-border-muted)) !important;
}
[data-component="reasoning-part"] [data-component="context-tool-group-trigger"] [data-slot="context-tool-group-title"],
[data-component="reasoning-part"] [data-component="context-tool-group-trigger"] [data-slot="context-tool-group-verb"],
[data-component="reasoning-part"] [data-slot="collapsible-trigger"] [data-slot="basic-tool-tool-title"] {
  color: var(--color-v2-state-fg-info) !important;
}
[data-component="reasoning-part"] [data-slot="collapsible-trigger"] [data-slot="basic-tool-tool-indicator"] {
  color: var(--color-v2-state-fg-info) !important;
}
html body [data-component="session-turn"] [data-slot="session-turn-thinking"] {
  color: var(--color-v2-state-fg-info) !important;
}
[data-component="markdown"] [data-component="markdown-code"] {
  border-color: color-mix(in srgb, var(--color-v2-state-fg-success) 26%, var(--color-v2-border-border-muted)) !important;
  background: linear-gradient(120deg, color-mix(in srgb, var(--color-v2-state-fg-success) 7%, transparent), transparent 55%), var(--color-v2-background-bg-layer-01) !important;
}
[data-component="markdown"] :not(pre) > code {
  color: var(--color-v2-state-fg-success) !important;
  background: color-mix(in srgb, var(--color-v2-state-fg-success) 12%, transparent) !important;
}
html body [data-slot="session-turn-assistant-content"] > [data-component="tool-part-wrapper"] {
  border-color: color-mix(in srgb, var(--color-v2-state-fg-success) 24%, var(--color-v2-border-border-muted)) !important;
  border-left-color: color-mix(in srgb, var(--color-v2-state-fg-success) 55%, transparent) !important;
}
[data-component="tool-trigger"] [data-slot="basic-tool-tool-title"] { color: var(--color-v2-state-fg-success) !important; }
[data-component="tool-trigger"] [data-slot="basic-tool-tool-indicator"] { color: var(--color-v2-state-fg-success) !important; }
`;

const CSS_CHAT_LABELS = `
[data-component="reasoning-part"] [data-component="context-tool-group-trigger"] [data-slot="context-tool-group-title"],
[data-component="reasoning-part"] [data-component="context-tool-group-trigger"] [data-slot="context-tool-group-verb"],
[data-component="reasoning-part"] [data-slot="collapsible-trigger"] [data-slot="basic-tool-tool-title"] {
  font-size: 11px !important;
  font-weight: 700 !important;
  letter-spacing: .08em !important;
  text-transform: uppercase !important;
}
html body [data-component="session-turn"] [data-slot="session-turn-thinking"] {
  font-size: 11px !important;
  letter-spacing: .06em !important;
  text-transform: uppercase !important;
}
[data-component="reasoning-part"] [data-slot="collapsible-trigger"] { height: 28px !important; }
`;

const CSS_TURN_DIVIDERS = `
html body [data-component="user-message"]::before {
  content: "";
  display: block;
  height: 1px;
  margin-bottom: 10px;
  background: linear-gradient(90deg, color-mix(in srgb, var(--color-v2-icon-icon-accent) 32%, transparent), transparent 70%);
}
`;

function cleanOverrides(value: unknown): Partial<Prefs> {
  const raw = value && typeof value === "object" ? (value as Record<string, unknown>) : {};
  const out: Partial<Prefs> = {};
  for (const key of PREF_KEYS) {
    if (typeof raw[key] === "boolean") out[key] = raw[key] as boolean;
  }
  return out;
}

function buildCss(prefs: Prefs) {
  return [
    CSS_BASE,
    prefs.aurora ? CSS_AURORA : "",
    prefs.accentChrome ? CSS_ACCENT_CHROME : "",
    prefs.accentIcons ? CSS_ACCENT_ICONS : "",
    prefs.composerGlow ? CSS_COMPOSER_GLOW : "",
    prefs.chatCards ? CSS_CHAT_CARDS : "",
    prefs.compactChat ? CSS_COMPACT_CHAT : "",
    prefs.paletteRoles ? CSS_PALETTE_ROLES : "",
    prefs.chatLabels ? CSS_CHAT_LABELS : "",
    prefs.turnDividers ? CSS_TURN_DIVIDERS : "",
  ]
    .filter(Boolean)
    .join("\n");
}

export default Plugin.define({
  id: "dank-theme",
  async setup(ctx) {
    let overrides: Partial<Prefs> = {};
    let theme: Record<string, unknown> = {};
    let themeKey = "";
    let prefsKey = "";
    let payload: {
      theme: Record<string, unknown>;
      css: string;
      updatedAt: number;
      prefs: Prefs;
    } = {theme: {}, css: buildCss({...DEFAULTS}), updatedAt: 0, prefs: {...DEFAULTS}};
    let registration: Awaited<ReturnType<typeof ctx.rpc.register>> | undefined;

    const effective = (): Prefs => ({...DEFAULTS, ...overrides});
    const refreshPayload = () => {
      payload = {theme, css: buildCss(effective()), updatedAt: Date.now(), prefs: effective()};
      return payload;
    };

    const loadPrefs = async () => {
      try {
        const info = await stat(PREFS_PATH);
        const key = `${info.mtimeMs}:${info.size}`;
        if (key === prefsKey) return false;
        const raw = JSON.parse(await readFile(PREFS_PATH, "utf8"));
        overrides = cleanOverrides(raw);
        prefsKey = key;
        return true;
      } catch {
        const had = prefsKey !== "" || Object.keys(overrides).length > 0;
        overrides = {};
        prefsKey = "";
        return had;
      }
    };

    const savePrefs = async () => {
      await mkdir(dirname(PREFS_PATH), {recursive: true});
      await writeFile(PREFS_PATH, `${JSON.stringify(overrides, null, 2)}\n`, "utf8");
      const info = await stat(PREFS_PATH);
      prefsKey = `${info.mtimeMs}:${info.size}`;
    };

    const loadTheme = async () => {
      try {
        const info = await stat(THEME_PATH);
        const key = `${info.mtimeMs}:${info.size}`;
        if (key === themeKey) return false;
        const raw = JSON.parse(await readFile(THEME_PATH, "utf8"));
        theme = raw && typeof raw === "object" ? (raw as Record<string, unknown>) : {};
        themeKey = key;
        return true;
      } catch {
        return false;
      }
    };

    const emit = async () => {
      if (!registration) return;
      try {
        await registration.events.emit("changed", payload);
      } catch {}
    };

    await loadPrefs();
    await loadTheme();
    refreshPayload();

    registration = await ctx.rpc.register(ThemeRpc, {
      read: async () => payload,
      update: async (raw) => {
        const input = raw && typeof raw === "object" ? (raw as Record<string, unknown>) : {};
        const next: Partial<Prefs> = {...overrides};
        let changed = false;
        for (const key of PREF_KEYS) {
          if (!(key in input)) continue;
          if (typeof input[key] !== "boolean") throw new Error(`invalid ${key}`);
          const value = input[key] as boolean;
          if (next[key] !== value) {
            next[key] = value;
            changed = true;
          }
        }
        if (changed) {
          overrides = next;
          await savePrefs();
          refreshPayload();
          await emit();
        }
        return payload;
      },
      reset: async () => {
        overrides = {};
        await savePrefs();
        refreshPayload();
        await emit();
        return payload;
      },
    });

    const timer = setInterval(() => {
      void (async () => {
        const prefs = await loadPrefs();
        const next = await loadTheme();
        if (prefs || next) {
          refreshPayload();
          await emit();
        }
      })();
    }, POLL_MS);

    return () => {
      clearInterval(timer);
      void registration?.dispose();
    };
  },
});
