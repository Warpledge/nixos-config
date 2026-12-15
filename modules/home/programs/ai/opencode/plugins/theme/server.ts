//=====================================================================#
// OPENCODE DANK THEME - MATUGEN THEME FILE READER (SERVER)
//=====================================================================#
// Matugen renders the desktop theme JSON on every DMS theme change. This
// server hands the current file to the desktop plugin over RPC and emits
// when it changes.
import {readFile, stat} from "node:fs/promises";
import {Plugin} from "@opencode/plugin";
import {ThemeRpc} from "./rpc";

const THEME_PATH = "__THEME_PATH__";
const POLL_MS = 2000;
const CSS = [
  "::selection { background: color-mix(in srgb, var(--color-v2-icon-icon-accent) 30%, transparent); }",
  "* { scrollbar-color: var(--color-v2-border-border-strong) transparent; }",
].join("\n");

export default Plugin.define({
  id: "dank-theme",
  async setup(ctx) {
    let lastKey = "";
    let payload = {theme: {} as Record<string, unknown>, css: CSS, updatedAt: 0};
    let registration: Awaited<ReturnType<typeof ctx.rpc.register>> | undefined;

    const load = async () => {
      try {
        const info = await stat(THEME_PATH);
        const key = `${info.mtimeMs}:${info.size}`;
        if (key === lastKey) return false;
        const raw = await readFile(THEME_PATH, "utf8");
        const theme = JSON.parse(raw);
        lastKey = key;
        payload = {theme, css: CSS, updatedAt: Date.now()};
        return true;
      } catch {
        return false;
      }
    };

    registration = await ctx.rpc.register(ThemeRpc, {
      read: async () => payload,
    });

    const changed = await load();
    if (changed && registration) {
      try {
        await registration.events.emit("changed", payload);
      } catch {}
    }

    const timer = setInterval(() => {
      void (async () => {
        if (await load()) {
          try {
            await registration?.events.emit("changed", payload);
          } catch {}
        }
      })();
    }, POLL_MS);

    return () => {
      clearInterval(timer);
      void registration?.dispose();
    };
  },
});
