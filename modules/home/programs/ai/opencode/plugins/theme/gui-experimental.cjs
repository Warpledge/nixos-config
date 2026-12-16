"use strict";
//=====================================================================#
// OPENCODE DANK THEME - DESKTOP THEME AND LOOK SETTINGS
//=====================================================================#
// Reads the matugen-rendered theme and look prefs from the server part,
// contributes the Dank theme plus injected styles, and exposes a Dank Look
// settings page with live switches.
const {Plugin, SettingsPage, Style, Theme} = require("@opencode/plugin/gui");

const ACCENT = "var(--color-v2-icon-icon-accent)";
const WARNING = "var(--color-v2-state-fg-warning)";
const MUTED = "var(--color-v2-text-text-muted)";
const BORDER = "var(--color-v2-border-border-muted)";
const TEXT = "var(--color-v2-text-text-base)";

const FLAGS = {
  aurora: {type: "boolean"},
  accentChrome: {type: "boolean"},
  accentIcons: {type: "boolean"},
  composerGlow: {type: "boolean"},
  chatCards: {type: "boolean"},
  compactChat: {type: "boolean"},
  paletteRoles: {type: "boolean"},
  chatLabels: {type: "boolean"},
  turnDividers: {type: "boolean"},
};

const LOOK = [
  {key: "aurora", title: "Background aurora", desc: "Soft matugen violet and blue washes behind the panes."},
  {key: "accentChrome", title: "Accent chrome", desc: "Tinted active tab, session header rule and context ring."},
  {key: "accentIcons", title: "Accent icons", desc: "Tint titlebar and header icons with the accent."},
  {key: "composerGlow", title: "Composer glow", desc: "Glow-glass composer with an accent send button."},
  {key: "chatCards", title: "Chat cards", desc: "Soft cards for prompts, thoughts, code and tools."},
  {key: "compactChat", title: "Compact chat type", desc: "13px replies, 11px metadata and 11.5px code."},
  {key: "paletteRoles", title: "Chat colour roles", desc: "Blue user prompt, violet thought, green code and tools."},
  {key: "chatLabels", title: "Chat labels", desc: "Uppercase Thought label and compact tool labels."},
  {key: "turnDividers", title: "Turn dividers", desc: "Thin accent hairline before each user turn."},
];

// Matches rpc.ts. The desktop only reads ids, method names and events.
const ThemeRpc = {
  id: "dank-theme",
  methods: {
    read: {
      input: {type: "object", properties: {}, additionalProperties: false},
      output: {type: "object", properties: {}, additionalProperties: true},
    },
    update: {
      input: {type: "object", properties: FLAGS, additionalProperties: false},
      output: {type: "object", properties: {}, additionalProperties: true},
    },
    reset: {
      input: {type: "object", properties: {}, additionalProperties: false},
      output: {type: "object", properties: {}, additionalProperties: true},
    },
  },
  events: {
    changed: {schema: {type: "object", properties: {}, additionalProperties: true}},
  },
};

function node(tag, style, text) {
  const el = document.createElement(tag);
  if (style) el.style.cssText = style;
  if (text !== undefined) el.textContent = text;
  return el;
}

function button(label, style = "") {
  const el = node(
    "button",
    `font:12px system-ui,sans-serif;padding:4px 10px;border-radius:6px;border:1px solid ${BORDER};background:transparent;color:${TEXT};cursor:pointer;${style}`,
    label,
  );
  el.type = "button";
  return el;
}

module.exports = Plugin.define({
  setup(ctx) {
    const rpc = ctx.client.rpc(ThemeRpc);
    let themeDispose;
    let styleDispose;
    let stopped = false;
    let lastThemeKey = "";
    let lastCssKey = "";
    let prefs = null;
    const painters = new Set();

    const paint = () => {
      for (const painter of [...painters]) {
        if (!painter.root.isConnected) {
          painters.delete(painter);
          continue;
        }
        painter.sync();
      }
    };

    const apply = (payload) => {
      if (stopped || !payload || typeof payload !== "object") return;
      if (payload.prefs && typeof payload.prefs === "object") {
        prefs = payload.prefs;
        paint();
      }
      const theme = payload.theme;
      if (!theme || typeof theme !== "object" || !theme.name || !theme.id || !theme.dark) return;
      const themeKey = JSON.stringify(theme);
      if (themeKey !== lastThemeKey) {
        lastThemeKey = themeKey;
        try {
          if (themeDispose) themeDispose();
        } catch {}
        try {
          themeDispose = ctx.add(Theme, theme);
        } catch (error) {
          console.error("dank-theme: " + String(error));
        }
      }
      const css = String(payload.css ?? "");
      if (css !== lastCssKey) {
        lastCssKey = css;
        try {
          if (styleDispose) styleDispose();
        } catch {}
        styleDispose = undefined;
        if (css) {
          try {
            styleDispose = ctx.add(Style, css);
          } catch (error) {
            console.error("dank-theme css: " + String(error));
          }
        }
      }
    };

    const refresh = async () => {
      try {
        const value = await rpc.read({});
        apply(value);
      } catch {}
    };

    const update = async (partial) => {
      try {
        const value = await rpc.update(partial);
        apply(value);
        return true;
      } catch (error) {
        ctx.toast.show({variant: "error", title: "Look setting failed", description: String(error)});
        return false;
      }
    };

    const reset = async () => {
      try {
        const value = await rpc.reset({});
        apply(value);
        return true;
      } catch (error) {
        ctx.toast.show({variant: "error", title: "Could not reset look", description: String(error)});
        return false;
      }
    };

    ctx.add(SettingsPage, {
      id: "dank-look",
      title: "Dank Look",
      entries: LOOK.map((item) => ({
        id: "dank-" + item.key,
        title: item.title,
        description: item.desc,
        keywords: "theme look " + item.key,
      })),
      render: () => {
        const root = node("div", "display:flex;flex-direction:column;gap:4px;padding:4px 0;font:13px system-ui,sans-serif;");
        const note = node(
          "div",
          `font-size:12px;line-height:1.5;color:${MUTED};padding-bottom:6px;`,
          "Visual layers for OpenCode Desktop. Changes apply immediately; Reset returns to Omni Settings defaults.",
        );
        root.append(note);
        const rows = new Map();
        for (const item of LOOK) {
          const row = node(
            "div",
            "display:flex;align-items:center;gap:12px;padding:9px 0;border-top:1px solid var(--color-v2-border-border-muted);",
          );
          row.id = "dank-" + item.key;
          const text = node("div", "display:flex;flex-direction:column;gap:2px;min-width:0;flex:1;");
          const title = node("div", `font-weight:600;color:${TEXT};`, item.title);
          const desc = node("div", `font-size:12px;line-height:1.45;color:${MUTED};`, item.desc);
          text.append(title, desc);
          const toggle = button("On", "min-width:48px;font-weight:600;");
          toggle.setAttribute("aria-label", item.title);
          toggle.onclick = async () => {
            if (!prefs) return;
            toggle.disabled = true;
            await update({[item.key]: !Boolean(prefs[item.key])});
            toggle.disabled = false;
            sync();
          };
          row.append(text, toggle);
          root.append(row);
          rows.set(item.key, {toggle});
        }
        const footer = node(
          "div",
          "display:flex;align-items:center;gap:8px;padding-top:10px;border-top:1px solid var(--color-v2-border-border-muted);",
        );
        const status = node("div", `font-size:12px;line-height:1.45;color:${MUTED};`);
        const resetButton = button("Reset to Nix defaults");
        resetButton.onclick = async () => {
          resetButton.disabled = true;
          await reset();
          resetButton.disabled = false;
          sync();
        };
        footer.append(resetButton, status);
        root.append(footer);

        const sync = () => {
          const value = prefs;
          if (!value) {
            status.textContent = "Theme server is not responding.";
            status.style.color = WARNING;
            resetButton.disabled = true;
            for (const item of rows.values()) item.toggle.disabled = true;
            return;
          }
          resetButton.disabled = false;
          status.style.color = MUTED;
          status.textContent = "";
          for (const [key, item] of rows) {
            const on = Boolean(value[key]);
            item.toggle.disabled = false;
            item.toggle.textContent = on ? "On" : "Off";
            item.toggle.setAttribute("aria-pressed", String(on));
            item.toggle.style.borderColor = on ? ACCENT : BORDER;
            item.toggle.style.color = on ? ACCENT : MUTED;
            item.toggle.style.background = on ? `color-mix(in srgb, ${ACCENT} 16%, transparent)` : "transparent";
          }
        };
        sync();
        painters.add({root, sync});
        return root;
      },
    });

    void refresh();
    let unsubscribe = () => {};
    try {
      unsubscribe = rpc.events.on("changed", (event) => apply(event.data));
    } catch {}
    const timer = setInterval(() => void refresh(), 30000);

    return () => {
      stopped = true;
      clearInterval(timer);
      unsubscribe();
      try {
        if (themeDispose) themeDispose();
        if (styleDispose) styleDispose();
      } catch {}
    };
  },
});
