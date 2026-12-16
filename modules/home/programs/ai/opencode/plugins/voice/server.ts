//=====================================================================#
// OPENCODE VOICE - LOCAL PIPER SPEECH (SERVER)
//=====================================================================#
// Speaks streamed assistant replies and short status lines through local
// Piper voices and PipeWire. No cloud speech and no microphone input.
import {spawn, type ChildProcess} from "node:child_process";
import {unlink} from "node:fs/promises";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {randomUUID} from "node:crypto";
import {Plugin} from "@opencode/plugin";
import {VoiceRpc} from "./rpc";

// Nix fills these in from users/<name>/settings.nix and the pinned models
const PIPER = "__PIPER__";
const PW_PLAY = "__PW_PLAY__";
const VOICE_FILES: Record<string, string> = {
  amy: "__VOICE_AMY__",
  lessac: "__VOICE_LESSAC__",
  ryan: "__VOICE_RYAN__",
};
const DEFAULTS = {
  mode: "__VOICE_MODE__",
  voice: "__VOICE__",
  speed: Number("__VOICE_SPEED__"),
  volume: Number("__VOICE_VOLUME__"),
  status: "__VOICE_STATUS__" === "1",
  muted: false,
};

type Mode = "stream" | "after-turn" | "key-points" | "on-demand";
type Settings = {
  mode: Mode;
  voice: string;
  speed: number;
  volume: number;
  status: boolean;
  muted: boolean;
};
type QueueItem = {text: string; kind: "reply" | "status" | "manual"};
type StreamState = {
  raw: string;
  inCode: boolean;
  full: string;
  ended: string;
};

const MODES: readonly Mode[] = ["stream", "after-turn", "key-points", "on-demand"];
const VOICES = Object.keys(VOICE_FILES);
const MAX_QUEUE = 24;
const MAX_SPEAK = 600;
const STATUS_GAP_MS = 3500;

function clamp(value: number, min: number, max: number) {
  return Math.min(max, Math.max(min, value));
}

function validSettings(value: unknown, base: Settings): Settings {
  const raw = (value && typeof value === "object" ? value : {}) as Record<string, unknown>;
  const mode = typeof raw.mode === "string" && MODES.includes(raw.mode as Mode) ? (raw.mode as Mode) : base.mode;
  const voice = typeof raw.voice === "string" && VOICES.includes(raw.voice) ? raw.voice : base.voice;
  const speed = typeof raw.speed === "number" && Number.isFinite(raw.speed) ? clamp(raw.speed, 0.5, 2) : base.speed;
  const volume =
    typeof raw.volume === "number" && Number.isFinite(raw.volume) ? clamp(raw.volume, 0.1, 1) : base.volume;
  const status = typeof raw.status === "boolean" ? raw.status : base.status;
  const muted = typeof raw.muted === "boolean" ? raw.muted : base.muted;
  return {mode, voice, speed, volume, status, muted};
}

// Markdown and code are noisy spoken; keep the prose and status words
function spoken(text: string) {
  return String(text ?? "")
    .replace(/```[\s\S]*?```/g, " ")
    .replace(/`([^`]+)`/g, "$1")
    .replace(/!\[([^\]]*)\]\([^)]+\)/g, "$1")
    .replace(/\[([^\]]+)\]\([^)]+\)/g, "$1")
    .replace(/https?:\/\/\S+/g, " ")
    .replace(/^\s{0,3}(#{1,6}|>|[-*+]|\d+\.)\s+/gm, "")
    .replace(/[*_~|]/g, " ")
    .replace(/<\/?[^>]+>/g, " ")
    .replace(/[✅✔]/g, " OK ")
    .replace(/[⚠️⚠]/g, " warning ")
    .replace(/[❌✖]/g, " failed ")
    .replace(/[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}]/gu, " ")
    .replace(/\s+/g, " ")
    .trim();
}

function keyPoints(text: string) {
  const lines = String(text ?? "").split("\n");
  const out: string[] = [];
  let wanted = false;
  for (const raw of lines) {
    const line = raw.trim();
    if (!line) {
      wanted = true;
      continue;
    }
    if (/^#{1,6}\s+/.test(line)) {
      out.push(line.replace(/^#{1,6}\s+/, ""));
      wanted = true;
      continue;
    }
    if (!wanted) continue;
    const cleaned = spoken(line);
    if (!cleaned) continue;
    const first = cleaned.match(/^.{1,220}?(?:[.!?](?=\s|$)|$)/)?.[0] ?? cleaned;
    out.push(first);
    wanted = false;
  }
  return out.join(" ");
}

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

export default Plugin.define({
  id: "voice",
  async setup(ctx) {
    const defaults = {
      ...(DEFAULTS as Settings),
      mode: MODES.includes(DEFAULTS.mode as Mode) ? (DEFAULTS.mode as Mode) : "stream",
      voice: VOICES.includes(DEFAULTS.voice) ? DEFAULTS.voice : "amy",
    };
    let settings: Settings = validSettings(await ctx.storage.get("settings"), defaults);
    // One-time reset for saved settings that enabled tool status chatter.
    if (!(await ctx.storage.get("statusQuiet"))) {
      settings = {...settings, status: false};
      await ctx.storage.set("settings", settings);
      await ctx.storage.set("statusQuiet", true);
    }
    let registration: Awaited<ReturnType<typeof ctx.rpc.register>> | undefined;
    let alive = true;
    let generation = 0;
    let speaking = false;
    let current = "";
    let currentKind: QueueItem["kind"] | "" = "";
    let last = "";
    let active: ChildProcess | undefined;
    let activeTemp = "";
    let lastStatusAt = 0;
    let lastQueued = {text: "", at: 0};
    const queue: QueueItem[] = [];
    const sessions = new Map<string, StreamState>();
    const seenEvents = new Set<string>();
    const seenOrder: string[] = [];
    const sessionCache = new Map<string, {child: boolean; directory: string}>();
    const here = (ctx as {location?: {directory?: unknown; workspaceID?: unknown}}).location;

    const state = () => ({
      mode: settings.mode,
      voice: settings.voice,
      speed: settings.speed,
      volume: settings.volume,
      status: settings.status,
      muted: settings.muted,
      speaking,
      current,
      queued: queue.length,
      last,
    });

    const emit = async () => {
      if (!registration || !alive) return;
      try {
        await registration.events.emit("changed", state());
      } catch {}
    };

    const stopPlayback = (clearQueue = true) => {
      generation += 1;
      if (clearQueue) queue.length = 0;
      if (active && !active.killed) {
        try {
          active.kill("SIGTERM");
        } catch {}
      }
      active = undefined;
      speaking = false;
      current = "";
      currentKind = "";
      void emit();
    };

    const cleanupTemp = async (path: string) => {
      if (!path) return;
      try {
        await unlink(path);
      } catch {}
    };

    const runProcess = (command: string, args: readonly string[], token: number) =>
      new Promise<void>((resolve, reject) => {
        if (!alive || token !== generation || settings.muted) {
          resolve();
          return;
        }
        let child: ChildProcess;
        try {
          child = spawn(command, [...args], {stdio: ["ignore", "ignore", "pipe"]});
        } catch (error) {
          reject(error);
          return;
        }
        active = child;
        let stderr = "";
        child.stderr?.on("data", (chunk: Buffer) => {
          if (stderr.length < 500) stderr += chunk.toString();
        });
        child.on("error", (error) => {
          if (active === child) active = undefined;
          reject(error);
        });
        child.on("close", (code, signal) => {
          if (active === child) active = undefined;
          if (token !== generation || !alive) {
            resolve();
            return;
          }
          if (code === 0) resolve();
          else reject(new Error(`${command} exited ${code ?? signal ?? "?"}: ${stderr.trim().slice(0, 200)}`));
        });
      });

    const playItem = async (item: QueueItem, token: number) => {
      const model = VOICE_FILES[settings.voice] ?? VOICE_FILES.amy;
      const config = model.endsWith(".onnx") ? `${model}.json` : model;
      const wav = join(tmpdir(), `opencode-voice-${randomUUID()}.wav`);
      activeTemp = wav;
      try {
        if (token !== generation || !alive || settings.muted) return;
        const text = item.text.slice(0, MAX_SPEAK);
        await runProcess(
          PIPER,
          [
            "-m",
            model,
            "-c",
            config,
            "-f",
            wav,
            "--length-scale",
            String(clamp(1 / clamp(settings.speed, 0.5, 2), 0.5, 2)),
            "--volume",
            "1.0",
            "--",
            text,
          ],
          token,
        );
        if (token !== generation || !alive || settings.muted) return;
        await runProcess(PW_PLAY, ["--volume", String(settings.volume), wav], token);
      } catch (error) {
        // A failed voice model or missing audio device must not break a session
        console.error(`voice: ${String(error)}`);
      } finally {
        if (activeTemp === wav) activeTemp = "";
        await cleanupTemp(wav);
      }
    };

    const drain = async () => {
      if (!alive || speaking || settings.muted) return;
      const item = queue.shift();
      if (!item) return;
      const token = generation;
      speaking = true;
      current = item.text;
      currentKind = item.kind;
      if (item.kind !== "status") last = item.text;
      void emit();
      try {
        await playItem(item, token);
      } finally {
        if (token === generation && alive) {
          speaking = false;
          current = "";
          currentKind = "";
          void emit();
        }
        void drain();
      }
    };

    const enqueue = (raw: string, kind: QueueItem["kind"] = "manual", force = false) => {
      if (!alive || (!force && settings.muted)) return false;
      const text = spoken(raw);
      if (!text) return false;
      const now = Date.now();
      if (!force && text === lastQueued.text && now - lastQueued.at < 4000) return false;
      lastQueued = {text, at: now};
      if (force) settings = {...settings, muted: false};
      if (queue.length >= MAX_QUEUE) queue.shift();
      queue.push({text: text.slice(0, MAX_SPEAK), kind});
      if (kind !== "status") last = text.slice(0, MAX_SPEAK);
      void emit();
      void drain();
      return true;
    };

    const statusLine = (raw: string) => {
      if (!settings.status || settings.mode === "on-demand" || settings.muted) return;
      if ((speaking && currentKind === "status") || queue.some((item) => item.kind === "status")) return;
      const now = Date.now();
      if (now - lastStatusAt < STATUS_GAP_MS) return;
      lastStatusAt = now;
      enqueue(raw, "status");
    };

    const applySettings = async (partial: Partial<Settings>) => {
      const before = settings;
      settings = validSettings({...settings, ...partial}, settings);
      if (settings.muted) stopPlayback(true);
      await ctx.storage.set("settings", settings);
      void emit();
      return before;
    };

    const voiceTool = async (raw: unknown) => {
      const input = (raw && typeof raw === "object" ? raw : {}) as {text?: unknown};
      const text = typeof input.text === "string" ? input.text.trim() : "";
      if (!text) return {content: "Nothing to speak."};
      if (settings.muted) return {content: "Voice is muted."};
      enqueue(text, "manual");
      return {content: `Speaking: ${text.slice(0, 200)}`};
    };

    const replay = () => {
      if (settings.muted || !last) return false;
      enqueue(last, "reply", true);
      return true;
    };

    const setSetting = async (key: keyof Settings, value: string) => {
      if (key === "mode") {
        const mode = value as Mode;
        if (!MODES.includes(mode)) throw new Error(`voice mode must be one of ${MODES.join(", ")}`);
        await applySettings({mode});
      } else if (key === "voice") {
        if (!VOICES.includes(value)) throw new Error(`voice must be one of ${VOICES.join(", ")}`);
        await applySettings({voice: value});
      } else if (key === "speed") {
        const speed = Number(value);
        if (!Number.isFinite(speed) || speed < 0.5 || speed > 2) throw new Error("speed must be between 0.5 and 2");
        await applySettings({speed});
      } else if (key === "volume") {
        const volume = Number(value);
        if (!Number.isFinite(volume) || volume < 0.1 || volume > 1) throw new Error("volume must be between 0.1 and 1");
        await applySettings({volume});
      } else if (key === "status") {
        if (value !== "on" && value !== "off") throw new Error("status must be on or off");
        await applySettings({status: value === "on"});
      }
    };

    const runCommand = async (raw: unknown) => {
      const input = (raw && typeof raw === "object" ? raw : {}) as Record<string, unknown>;
      const prompt = (input.prompt && typeof input.prompt === "object" ? input.prompt : {}) as {text?: unknown};
      const args = String(prompt.text ?? input.text ?? "")
        .trim()
        .split(/\s+/)
        .filter(Boolean);
      const action = (args.shift() ?? "").toLowerCase() || (settings.muted ? "on" : "off");
      if (action === "on" || action === "unmute") {
        await applySettings({muted: false});
        enqueue("Voice on.", "status");
      } else if (action === "off" || action === "mute") {
        await applySettings({muted: true});
      } else if (action === "status") {
        const value = (args[0] ?? "").toLowerCase();
        if (value && value !== "on" && value !== "off") throw new Error("usage: /voice status on|off");
        await applySettings({status: value === "on"});
      } else if (action === "mode") {
        await setSetting("mode", (args[0] ?? "").toLowerCase());
      } else if (action === "voice") {
        await setSetting("voice", (args[0] ?? "").toLowerCase());
      } else if (action === "speed") {
        await setSetting("speed", args[0] ?? "");
      } else if (action === "volume") {
        await setSetting("volume", args[0] ?? "");
      } else if (action === "speak") {
        const text = String(prompt.text ?? input.text ?? "")
          .trim()
          .replace(/^speak\s+/i, "");
        if (!text) throw new Error("usage: /voice speak <text>");
        enqueue(text, "manual");
      } else if (action === "stop") {
        stopPlayback(true);
      } else if (action === "replay") {
        if (!replay()) throw new Error("nothing to replay or voice is muted");
      } else if (action === "help") {
        // The command palette already lists the description.
      } else {
        throw new Error(
          "usage: /voice [on|off|mode <stream|after-turn|key-points|on-demand>|voice <amy|lessac|ryan>|speed <0.5-2>|volume <0.1-1>|status <on|off>|speak <text>|stop|replay]",
        );
      }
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

    const streamState = (sessionID: string) => {
      let item = sessions.get(sessionID);
      if (!item) {
        item = {raw: "", inCode: false, full: "", ended: ""};
        sessions.set(sessionID, item);
        if (sessions.size > 30) {
          const first = sessions.keys().next().value;
          if (typeof first === "string") sessions.delete(first);
        }
      }
      return item;
    };

    const pullSentences = (state: StreamState, flush = false) => {
      const out: string[] = [];
      let guard = 0;
      while (guard++ < 64) {
        if (state.inCode) {
          const end = state.raw.indexOf("```");
          if (end < 0) {
            if (state.raw.length > 3) state.raw = state.raw.slice(-3);
            break;
          }
          state.raw = state.raw.slice(end + 3).replace(/^[a-zA-Z0-9_-]*\n?/, "");
          state.inCode = false;
          continue;
        }
        const start = state.raw.indexOf("```");
        if (start >= 0) {
          const before = state.raw.slice(0, start);
          state.raw = state.raw.slice(start + 3);
          state.inCode = true;
          if (before.trim()) out.push(before);
          continue;
        }
        let cut = -1;
        for (let index = 0; index < state.raw.length; index++) {
          const ch = state.raw[index];
          if (ch !== "." && ch !== "!" && ch !== "?" && ch !== "\n") continue;
          const next = state.raw[index + 1];
          if (next === undefined) {
            if (flush) cut = index;
            break;
          }
          if (/\s/.test(next)) {
            cut = index;
            break;
          }
        }
        if (cut < 0) break;
        const sentence = state.raw.slice(0, cut + 1);
        state.raw = state.raw.slice(cut + 1).replace(/^\s+/, "");
        if (sentence.trim()) out.push(sentence);
      }
      if (flush && state.raw.trim()) {
        out.push(state.raw);
        state.raw = "";
      }
      return out;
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
      const state = streamState(sessionID);

      if (event.type === "session.text.delta") {
        const delta = typeof data.delta === "string" ? data.delta : "";
        if (!delta) return;
        state.full += delta;
        state.ended = "";
        if (settings.mode === "stream" && !settings.muted) {
          state.raw += delta;
          for (const sentence of pullSentences(state)) enqueue(sentence, "reply");
        }
        return;
      }

      if (event.type === "session.text.started") {
        state.full = "";
        state.ended = "";
        return;
      }

      if (event.type === "session.text.ended") {
        if (typeof data.text === "string" && data.text.trim()) {
          state.full = data.text;
          state.ended = data.text;
        }
        if (settings.mode === "stream" && !settings.muted) {
          for (const sentence of pullSentences(state, true)) enqueue(sentence, "reply");
        }
        return;
      }

      if (event.type === "session.tool.failed") {
        statusLine("A tool failed.");
        return;
      }

      if (event.type === "session.execution.started") {
        // A fresh execution starts a new reply; keep the stream buffer clean.
        state.raw = "";
        state.inCode = false;
        return;
      }

      if (event.type === "session.execution.succeeded") {
        if (state.ended || !state.full) state.full = state.ended || state.full;
        const text = state.full;
        if (settings.mode === "after-turn" && !settings.muted) {
          if (text.trim()) {
            const clean = spoken(text);
            if (clean) {
              last = clean.slice(0, MAX_SPEAK);
              for (const sentence of clean.match(/[^.!?]+[.!?]*/g) ?? [clean]) enqueue(sentence, "reply");
            }
          }
        } else if (settings.mode === "key-points" && !settings.muted) {
          const summary = keyPoints(text);
          if (summary) {
            last = summary.slice(0, MAX_SPEAK);
            enqueue(summary, "reply");
          }
        }
        state.full = "";
        state.ended = "";
        state.raw = "";
        state.inCode = false;
        if (settings.mode !== "on-demand") statusLine("Done.");
        return;
      }

      if (event.type === "session.execution.failed") {
        state.raw = "";
        state.inCode = false;
        state.full = "";
        statusLine("The task failed.");
        return;
      }

      if (event.type === "session.execution.interrupted") {
        state.raw = "";
        state.inCode = false;
        stopPlayback(true);
      }
    };

    registration = await ctx.rpc.register(VoiceRpc, {
      state: async () => state(),
      update: async (raw) => {
        const input = (raw && typeof raw === "object" ? raw : {}) as Record<string, unknown>;
        if ("mode" in input && (typeof input.mode !== "string" || !MODES.includes(input.mode as Mode)))
          throw new Error("invalid mode");
        if ("voice" in input && (typeof input.voice !== "string" || !VOICES.includes(input.voice)))
          throw new Error("invalid voice");
        if ("speed" in input && (typeof input.speed !== "number" || !Number.isFinite(input.speed) || input.speed < 0.5 || input.speed > 2))
          throw new Error("invalid speed");
        if ("volume" in input && (typeof input.volume !== "number" || !Number.isFinite(input.volume) || input.volume < 0.1 || input.volume > 1))
          throw new Error("invalid volume");
        if ("status" in input && typeof input.status !== "boolean") throw new Error("invalid status");
        if ("muted" in input && typeof input.muted !== "boolean") throw new Error("invalid muted");
        const next = validSettings({...settings, ...input}, settings);
        await applySettings(next);
        return state();
      },
      speak: async (raw) => {
        const input = (raw && typeof raw === "object" ? raw : {}) as {text?: unknown};
        const text = typeof input.text === "string" ? input.text.trim() : "";
        if (!text || settings.muted) return {ok: false};
        enqueue(text, "manual");
        return {ok: true};
      },
      stop: async () => {
        stopPlayback(true);
        return {ok: true};
      },
      replay: async () => ({ok: replay()}),
    });

    const toolRegistration = await ctx.tool.transform((editor) => {
      editor.add({
        name: "speak",
        description:
          "Speak a short message aloud through the user's local Piper voice. Use for a key finding, a status update, or anything the user should hear now instead of only reading.",
        options: {codemode: true},
        input: {
          type: "object",
          properties: {
            text: {type: "string", description: "One or two short sentences to speak."},
          },
          required: ["text"],
          additionalProperties: false,
        },
        execute: async (input) => voiceTool(input),
      });
    });

    const commandRegistration = await ctx.command.transform((editor) => {
      editor.add({
        name: "voice",
        description:
          "Control voice output: /voice on|off, mode <stream|after-turn|key-points|on-demand>, voice <amy|lessac|ryan>, speed <0.5-2>, volume <0.1-1>, status <on|off>, speak <text>, stop, replay.",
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
            "session.text.started",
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
      stopPlayback(true);
      if (activeTemp) void cleanupTemp(activeTemp);
      void toolRegistration.dispose();
      void commandRegistration.dispose();
      if (registration) void registration.dispose();
    };
  },
});
