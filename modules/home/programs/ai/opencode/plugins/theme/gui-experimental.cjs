"use strict";
//=====================================================================#
// OPENCODE DANK THEME - DESKTOP THEME CONTRIBUTION
//=====================================================================#
// Reads the matugen-rendered theme from the server part and adds it to
// Settings > Appearance > Theme plus a few scoped styles.
const {Plugin, Style, Theme} = require("@opencode/plugin/gui");

// Matches rpc.ts.
const ThemeRpc = {
  id: "dank-theme",
  methods: {
    read: {
      input: {type: "object", properties: {}, additionalProperties: false},
      output: {type: "object", properties: {}, additionalProperties: true},
    },
  },
  events: {
    changed: {schema: {type: "object", properties: {}, additionalProperties: true}},
  },
};

module.exports = Plugin.define({
  setup(ctx) {
    const rpc = ctx.client.rpc(ThemeRpc);
    let themeDispose;
    let styleDispose;
    let stopped = false;
    let lastKey = "";

    const apply = (payload) => {
      if (stopped || !payload || typeof payload !== "object") return;
      const theme = payload.theme;
      if (!theme || typeof theme !== "object" || !theme.name || !theme.id || !theme.dark) return;
      const key = JSON.stringify(theme) + "\n" + String(payload.css ?? "");
      if (key === lastKey) return;
      lastKey = key;
      try {
        if (themeDispose) themeDispose();
      } catch {}
      try {
        themeDispose = ctx.add(Theme, theme);
      } catch (error) {
        console.error("dank-theme: " + String(error));
      }
      if (payload.css) {
        try {
          if (styleDispose) styleDispose();
        } catch {}
        try {
          styleDispose = ctx.add(Style, String(payload.css));
        } catch (error) {
          console.error("dank-theme css: " + String(error));
        }
      }
    };

    const refresh = async () => {
      try {
        const value = await rpc.read({});
        apply(value);
      } catch {}
    };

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
