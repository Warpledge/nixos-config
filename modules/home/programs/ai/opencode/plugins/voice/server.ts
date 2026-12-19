//=====================================================================#
// OPENCODE VOICE - SHARED KOKORO SPEECH (SERVER)
//=====================================================================#
// Sends each finished reply to the shared Kokoro daemon (ai/shared/voice/),
// which speaks the agent's closing 🔊 line. The daemon owns voice,
// speed, volume, mute and the queue; this keeps mode and status lines.
import {request} from "node:http";
import {Plugin} from "@opencode/plugin";
import {VoiceRpc} from "./rpc";

// Nix fills these in from users/<name>/settings.nix and voice.nix
const SOCKET = "__VOICE_SOCKET__";
const DEFAULTS = {
  mode: "__VOICE_MODE__",
  status: "__VOICE_STATUS__" === "1",
};

type Mode = "summary" | "on-demand";
type Local = {mode: Mode; status: boolean};
type Daemon = {
  voice: string;
  speed: number;
  volume: number;
  muted: boolean;
  speaking: boolean;
  pending: number;
  last: string;
};
type SpeechEvent = {
  id?: string;
  type: string;
  data?: any;
  location?: {directory?: unknown; workspaceID?: unknown};
};
type SessionInfo = {
  parentID?: unknown;
  directory?: unknown;
  data?: {parentID?: unknown; directory?: unknown};
};

const MODES: readonly Mode[] = ["summary", "on-demand"];
const STATUS_GAP_MS = 3500;
const OFFLINE: Daemon = {voice: "", speed: 1, volume: 1, muted: false, speaking: false, pending: 0, last: ""};

function validLocal(value: unknown, base: Local): Local {
  const raw = (value && typeof value === "object" ? value : {}) as Record<string, unknown>;
  const mode = typeof raw.mode === "string" && MODES.includes(raw.mode as Mode) ? (raw.mode as Mode) : base.mode;
  const status = typeof raw.status === "boolean" ? raw.status : base.status;
  return {mode, status};
}

// One JSON request to the daemon; offline resolves undefined, never throws
function daemon(path: string, body?: Record<string, unknown>) {
  return new Promise<(Daemon & {queued?: boolean}) | undefined>((resolve) => {
    const data = body ? JSON.stringify(body) : "";
    const req = request(
      {
        socketPath: SOCKET,
        path,
        method: body ? "POST" : "GET",
        headers: {"Content-Type": "application/json", "Content-Length": Buffer.byteLength(data)},
        timeout: 4000,
      },
      (res) => {
        let text = "";
        res.on("data", (chunk: Buffer) => (text += chunk.toString()));
        res.on("end", () => {
          try {
            resolve(JSON.parse(text));
          } catch {
            resolve(undefined);
          }
        });
      },
    );
    req.on("error", () => resolve(undefined));
    req.on("timeout", () => req.destroy());
    req.end(data);
  });
}

export default Plugin.define({
  id: "voice",
  async setup(ctx) {
    const defaults = validLocal(DEFAULTS, {mode: "summary", status: false});
    let local: Local = validLocal(await ctx.storage.get("settings"), defaults);
    let registration: Awaited<ReturnType<typeof ctx.rpc.register>> | undefined;
    let alive = true;
    let lastStatusAt = 0;
    const replies = new Map<string, string>();
    const seenEvents = new Set<string>();
    const seenOrder: string[] = [];
    const sessionCache = new Map<string, {child: boolean; directory: string}>();
    const here = (ctx as {location?: {directory?: unknown; workspaceID?: unknown}}).location;

    // The RPC shape the TUI, Settings page and Cockpit card already read
    const state = async () => {
      const d = (await daemon("/state")) ?? OFFLINE;
      return {
        mode: local.mode,
        voice: d.voice,
        speed: d.speed,
        volume: d.volume,
        status: local.status,
        muted: d.muted,
        speaking: d.speaking,
        current: d.speaking ? d.last : "",
        queued: d.pending,
        last: d.last,
      };
    };

    const emit = async () => {
      if (!registration || !alive) return;
      try {
        await registration.events.emit("changed", await state());
      } catch {}
    };

    const speak = async (text: string, kind: "reply" | "status" | "manual", force = false) => {
      const result = await daemon("/speak", {text, kind, force});
      void emit();
      return Boolean(result?.queued);
    };

    const statusLine = (text: string) => {
      if (!local.status || local.mode === "on-demand") return;
      const now = Date.now();
      if (now - lastStatusAt < STATUS_GAP_MS) return;
      lastStatusAt = now;
      void speak(text, "status");
    };

    const applyLocal = async (partial: Partial<Local>) => {
      local = validLocal({...local, ...partial}, local);
      await ctx.storage.set("settings", local);
    };

    // Voice, speed, volume and mute live in the daemon, shared with Claude Code
    const applySettings = async (input: Record<string, unknown>) => {
      const {mode, status, ...shared} = input;
      await applyLocal({mode, status} as Partial<Local>);
      if (Object.keys(shared).length) await daemon("/settings", shared);
      void emit();
    };

    const runCommand = async (raw: unknown) => {
      const input = (raw && typeof raw === "object" ? raw : {}) as Record<string, unknown>;
      const prompt = (input.prompt && typeof input.prompt === "object" ? input.prompt : {}) as {text?: unknown};
      const text = String(prompt.text ?? input.text ?? "").trim();
      const args = text.split(/\s+/).filter(Boolean);
      const current = (await daemon("/state")) ?? OFFLINE;
      const action = (args.shift() ?? "").toLowerCase() || (current.muted ? "on" : "off");
      const value = (args[0] ?? "").toLowerCase();
      if (action === "on" || action === "unmute") {
        await applySettings({muted: false});
        await speak("Voice on.", "status", true);
      } else if (action === "off" || action === "mute") {
        await applySettings({muted: true});
      } else if (action === "status") {
        if (value && value !== "on" && value !== "off") throw new Error("usage: /voice status on|off");
        await applySettings({status: value === "on"});
      } else if (action === "mode") {
        if (!MODES.includes(value as Mode)) throw new Error(`voice mode must be one of ${MODES.join(", ")}`);
        await applySettings({mode: value});
      } else if (action === "voice") {
        await applySettings({voice: value});
      } else if (action === "speed" || action === "volume") {
        await applySettings({[action]: Number(value)});
      } else if (action === "speak") {
        const line = text.replace(/^speak\s+/i, "");
        if (!line) throw new Error("usage: /voice speak <text>");
        await speak(line, "manual");
      } else if (action === "stop") {
        await daemon("/stop", {});
      } else if (action === "replay") {
        const result = await daemon("/replay", {});
        if (!result?.queued) throw new Error("nothing to replay, or the voice daemon is not running");
      } else if (action !== "help") {
        throw new Error(
          "usage: /voice [on|off|mode <summary|on-demand>|voice <name>|speed <0.8-1.5>|volume <0.5-1>|status <on|off>|speak <text>|stop|replay]",
        );
      }
      void emit();
    };

    const sessionMeta = async (sessionID: string) => {
      if (!sessionID) return {child: false, directory: ""};
      const cached = sessionCache.get(sessionID);
      if (cached) return cached;
      try {
        const result = (await ctx.session.get({sessionID})) as SessionInfo | undefined;
        const parent = result?.parentID ?? result?.data?.parentID;
        const directory =
          typeof result?.directory === "string"
            ? result.directory
            : typeof result?.data?.directory === "string"
              ? result.data.directory
              : "";
        const meta = {child: Boolean(parent), directory};
        sessionCache.set(sessionID, meta);
        if (sessionCache.size > 200) {
          const first = sessionCache.keys().next().value;
          if (typeof first === "string") sessionCache.delete(first);
        }
        return meta;
      } catch {
        const meta = {child: false, directory: ""};
        sessionCache.set(sessionID, meta);
        return meta;
      }
    };

    const handleEvent = async (event: SpeechEvent) => {
      const id = typeof event?.id === "string" ? event.id : "";
      if (id) {
        if (seenEvents.has(id)) return;
        seenEvents.add(id);
        seenOrder.push(id);
        if (seenOrder.length > 400) {
          const old = seenOrder.shift();
          if (old) seenEvents.delete(old);
        }
      }
      const data = (event?.data ?? {}) as any;
      const sessionID = typeof data.sessionID === "string" ? data.sessionID : "";
      if (!sessionID) return;
      const meta = await sessionMeta(sessionID);
      if (meta.child) return;
      const eventDirectory =
        typeof event.location?.directory === "string" && event.location.directory
          ? event.location.directory
          : meta.directory;
      const hereDirectory = typeof here?.directory === "string" ? here.directory : "";
      if (hereDirectory && eventDirectory && eventDirectory !== hereDirectory) return;

      if (event.type === "session.execution.started") {
        replies.set(sessionID, "");
      } else if (event.type === "session.text.delta") {
        const delta = typeof data.delta === "string" ? data.delta : "";
        if (delta) replies.set(sessionID, (replies.get(sessionID) ?? "") + delta);
      } else if (event.type === "session.text.ended") {
        // The last text part of a turn carries the speak line
        if (typeof data.text === "string" && data.text.trim()) replies.set(sessionID, data.text);
      } else if (event.type === "session.tool.failed") {
        statusLine("A tool failed.");
      } else if (event.type === "session.execution.succeeded") {
        const text = replies.get(sessionID) ?? "";
        replies.delete(sessionID);
        if (local.mode === "summary" && text.trim()) await speak(text, "reply");
        else statusLine("Done.");
      } else if (event.type === "session.execution.failed") {
        replies.delete(sessionID);
        statusLine("The task failed.");
      } else if (event.type === "session.execution.interrupted") {
        replies.delete(sessionID);
        await daemon("/stop", {});
      }
      if (replies.size > 30) {
        const first = replies.keys().next().value;
        if (typeof first === "string") replies.delete(first);
      }
    };

    registration = await ctx.rpc.register(VoiceRpc, {
      state: async () => state(),
      update: async (raw) => {
        const input = (raw && typeof raw === "object" ? raw : {}) as Record<string, unknown>;
        if ("mode" in input && (typeof input.mode !== "string" || !MODES.includes(input.mode as Mode)))
          throw new Error("invalid mode");
        if ("status" in input && typeof input.status !== "boolean") throw new Error("invalid status");
        await applySettings(input);
        return state();
      },
      speak: async (raw) => {
        const input = (raw && typeof raw === "object" ? raw : {}) as {text?: unknown};
        const text = typeof input.text === "string" ? input.text.trim() : "";
        return {ok: Boolean(text) && (await speak(text, "manual"))};
      },
      stop: async () => {
        await daemon("/stop", {});
        void emit();
        return {ok: true};
      },
      replay: async () => ({ok: Boolean((await daemon("/replay", {}))?.queued)}),
    });

    const toolRegistration = await ctx.tool.transform((editor) => {
      editor.add({
        name: "speak",
        description:
          "Speak a short message aloud right away through the user's local voice, mid-task. Replies already end with a speak line, so use this only for something the user should hear before the turn ends.",
        options: {codemode: true},
        input: {
          type: "object",
          properties: {
            text: {type: "string", description: "One or two short plain sentences to speak."},
          },
          required: ["text"],
          additionalProperties: false,
        },
        execute: async (input) => {
          const text = typeof (input as {text?: unknown})?.text === "string" ? (input as {text: string}).text.trim() : "";
          if (!text) return {content: "Nothing to speak."};
          return {content: (await speak(text, "manual")) ? `Speaking: ${text.slice(0, 200)}` : "Voice is muted or offline."};
        },
      });
    });

    const commandRegistration = await ctx.command.transform((editor) => {
      editor.add({
        name: "voice",
        description:
          "Control voice output: /voice on|off, mode <summary|on-demand>, voice <name>, speed <0.8-1.5>, volume <0.5-1>, status <on|off>, speak <text>, stop, replay.",
        execute: async (input) => {
          await runCommand(input);
        },
      });
    });

    const controller = new AbortController();
    void (async () => {
      try {
        for await (const event of ctx.event.subscribe({
          types: [
            "session.text.delta",
            "session.text.ended",
            "session.tool.failed",
            "session.execution.started",
            "session.execution.succeeded",
            "session.execution.failed",
            "session.execution.interrupted",
          ],
          signal: controller.signal,
        })) {
          try {
            await handleEvent(event as unknown as SpeechEvent);
          } catch (error) {
            console.error(`voice event: ${String(error)}`);
          }
        }
      } catch {}
    })();

    return () => {
      alive = false;
      controller.abort();
      void toolRegistration.dispose();
      void commandRegistration.dispose();
      if (registration) void registration.dispose();
    };
  },
});
