"use strict";
//=====================================================================#
// OPENCODE VOICE - DESKTOP CONTROLS
//=====================================================================#
// Settings page, composer pill and palette commands for the shared Kokoro
// voice daemon. Playback lives there, reached through the server part; this
// only reads and changes its settings.
const {Command, ComposerPill, Plugin, SettingsPage, Style} = require("@opencode/plugin/gui");
const {createSignal} = require("solid-js");

const ACCENT = "var(--color-v2-icon-icon-accent)";
const SUCCESS = "var(--color-v2-state-fg-success)";
const WARNING = "var(--color-v2-state-fg-warning)";
const DANGER = "var(--color-v2-state-fg-danger)";
const INFO = "var(--color-v2-state-fg-info)";
const MUTED = "var(--color-v2-text-text-muted)";
const FAINT = "var(--color-v2-text-text-faint)";
const TRACK = "var(--color-v2-background-bg-layer-02)";
const BORDER = "var(--color-v2-border-border-muted)";
const TEXT = "var(--color-v2-text-text-base)";

// The closing spoken-summary blockquote: an accent box with a right-side replay badge.
const VOICE_BOX = 'html body [data-component="text-part"] [data-component="markdown"] > [data-markdown-block]:last-child > blockquote:last-child';
const CSS = `
${VOICE_BOX} {
  position: relative !important;
  margin: 14px 0 0 !important;
  padding: 10px 42px 10px 14px !important;
  border: 1px solid color-mix(in srgb, ${ACCENT} 62%, transparent) !important;
  border-radius: 10px !important;
  background: color-mix(in srgb, ${ACCENT} 8%, var(--color-v2-background-bg-layer-01)) !important;
  color: ${ACCENT} !important;
  font-style: italic !important;
  box-shadow: 0 0 0 1px color-mix(in srgb, ${ACCENT} 8%, transparent), 0 0 16px color-mix(in srgb, ${ACCENT} 12%, transparent) !important;
  cursor: pointer;
}
${VOICE_BOX} > p {
  margin: 0 !important;
  color: inherit !important;
}
${VOICE_BOX}::after {
  content: "▶";
  position: absolute;
  right: 10px;
  top: 50%;
  transform: translateY(-50%);
  display: flex;
  align-items: center;
  justify-content: center;
  width: 24px;
  height: 24px;
  border-radius: 6px;
  background: color-mix(in srgb, ${ACCENT} 16%, transparent);
  color: ${ACCENT};
  font-size: 11px;
  font-style: normal;
  line-height: 1;
  opacity: .85;
}
${VOICE_BOX}:hover::after { opacity: 1; }
`;

// Matches rpc.ts. The desktop only reads ids, method names and events.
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
    speak: {
      input: {
        type: "object",
        properties: {text: {type: "string"}},
        required: ["text"],
        additionalProperties: false,
      },
      output: {type: "object", properties: {ok: {type: "boolean"}}, additionalProperties: true},
    },
    stop: {
      input: {type: "object", properties: {}, additionalProperties: false},
      output: {type: "object", properties: {ok: {type: "boolean"}}, additionalProperties: true},
    },
    replay: {
      input: {type: "object", properties: {}, additionalProperties: false},
      output: {type: "object", properties: {ok: {type: "boolean"}}, additionalProperties: true},
    },
  },
  events: {
    changed: {schema: {type: "object", properties: {}, additionalProperties: true}},
  },
};

// Keep in sync with server.ts MODES and voices in ai/shared/voice/voice.nix
const MODES = [
  ["summary", "Spoken summary", "The short line the agent ends each reply with."],
  ["on-demand", "On demand", "Only the speak tool or /voice speak."],
];
const VOICES = [
  ["af_heart", "Heart", "US female, warm"],
  ["af_bella", "Bella", "US female, bright"],
  ["af_sarah", "Sarah", "US female"],
  ["af_aoede", "Aoede", "US female, soft"],
  ["bf_emma", "Emma", "UK female"],
];
const SPEEDS = ["0.8", "1.0", "1.2", "1.5"];
const VOLUMES = ["0.5", "0.75", "1.0"];

function node(tag, style, text) {
  const el = document.createElement(tag);
  if (style) el.style.cssText = style;
  if (text !== undefined) el.textContent = text;
  return el;
}

function button(label, style = "") {
  const el = node(
    "button",
    `font:12px system-ui,sans-serif;padding:5px 10px;border-radius:6px;border:1px solid ${BORDER};background:transparent;color:${TEXT};cursor:pointer;${style}`,
    label,
  );
  el.type = "button";
  return el;
}

function section(title, desc) {
  const root = node("div", "display:flex;flex-direction:column;gap:7px;padding:10px 0;border-top:1px solid var(--color-v2-border-border-muted);");
  const head = node("div", `font-weight:600;color:${TEXT};`, title);
  root.append(head);
  if (desc) root.append(node("div", `font-size:12px;line-height:1.45;color:${MUTED};`, desc));
  return root;
}

module.exports = Plugin.define({
  setup(ctx) {
    const voice = ctx.client.rpc(Voice);
    const [state, setState] = createSignal(null);
    let stopped = false;
    let current = null;
    const painters = new Set();
    const targetDirectory = () => {
      try {
        const session = ctx.sessions.current();
        return session?.directory ? String(session.directory) : "";
      } catch {
        return "";
      }
    };
    let activeDirectory = targetDirectory();
    const optionsFor = (directory) => (directory ? {location: {directory}} : undefined);

    if (Style) ctx.add(Style, CSS);

    // Clicking the boxed spoken summary replays it; a text selection still copies normally.
    const onVoiceClick =
      typeof document === "undefined"
        ? null
        : (event) => {
            const target = event.target instanceof Element ? event.target : null;
            const box = target?.closest("blockquote");
            if (!box || !box.matches(VOICE_BOX)) return;
            const first = box.querySelector(":scope > p:first-child") ?? box;
            if (!(first.textContent ?? "").trimStart().startsWith("🔊")) return;
            if (typeof window !== "undefined" && window.getSelection?.()?.toString()) return;
            void voice.replay({}, optionsFor(targetDirectory())).catch(() => {});
          };
    if (onVoiceClick) document.addEventListener("click", onVoiceClick);

    const paint = () => {
      for (const painter of [...painters]) {
        if (!painter.root.isConnected) {
          painters.delete(painter);
          continue;
        }
        painter.sync();
      }
    };

    const set = (value) => {
      current = value;
      if (!stopped) setState(value);
      paint();
    };

    const refresh = async (directory = targetDirectory()) => {
      if (directory !== activeDirectory) activeDirectory = directory;
      try {
        const value = await voice.state({}, optionsFor(directory));
        if (!stopped && directory === activeDirectory) set(value);
      } catch {}
    };

    const apply = async (partial, directory = targetDirectory()) => {
      if (directory !== activeDirectory) activeDirectory = directory;
      try {
        const result = await voice.update(partial, optionsFor(directory));
        if (directory === activeDirectory) set(result);
        return true;
      } catch (error) {
        ctx.toast.show({variant: "error", title: "Voice setting failed", description: String(error)});
        return false;
      }
    };

    const toggleMute = async (directory = targetDirectory()) => {
      const same = directory === activeDirectory;
      if (!same) activeDirectory = directory;
      const latest = current && same ? current : await voice.state({}, optionsFor(directory)).catch(() => null);
      if (!latest) return;
      await apply({muted: !latest.muted}, directory);
      ctx.toast.show({
        variant: "default",
        title: latest.muted ? "Voice on" : "Voice muted",
      });
    };

    void refresh();
    let unsubscribe = () => {};
    try {
      unsubscribe = voice.events.on("changed", (event) => {
        const at = event?.location?.directory;
        if (at && activeDirectory && at !== activeDirectory) return;
        if (!event?.data || typeof event.data !== "object") return;
        set(event.data);
      });
    } catch {}
    const timer = setInterval(() => void refresh(), 4000);

    ctx.add(ComposerPill, {
      id: "voice",
      order: 30,
      show: (input) => {
        const directory = input?.session?.directory ? String(input.session.directory) : targetDirectory();
        if (directory !== activeDirectory) {
          activeDirectory = directory;
          void refresh(directory);
        }
        const value = state();
        if (!value) return undefined;
        return {
          icon: "status",
          label: value.muted ? "voice off" : value.speaking ? "voice speaking" : `voice · ${value.voice}`,
          tone: !value.muted && value.speaking ? "success" : undefined,
          title: value.muted ? "Voice is muted; click to unmute" : "Click to mute or open voice settings",
          rows: [
            {
              id: "mute",
              label: value.muted ? "Unmute voice" : "Mute voice",
              icon: "status",
              run: () => void toggleMute(directory),
            },
            {
              id: "settings",
              label: "Voice settings",
              icon: "terminal",
              run: () => ctx.layout.settings("voice"),
            },
            {
              id: "replay",
              label: "Replay last",
              icon: "status",
              run: () => void voice.replay({}, optionsFor(directory)).catch(() => {}),
            },
          ],
        };
      },
    });

    ctx.add(Command, () => ({
      id: "voice.mute",
      title: "Toggle voice mute",
      keywords: "voice mute speak audio",
      section: "general",
      run: () => void toggleMute(),
    }));

    ctx.add(Command, () => ({
      id: "voice.settings",
      title: "Open voice settings",
      keywords: "voice settings kokoro speech",
      section: "general",
      run: () => ctx.layout.settings("voice"),
    }));

    ctx.add(SettingsPage, {
      id: "voice",
      title: "Voice",
      entries: [
        {id: "voice-mode", title: "Voice mode", description: "Spoken summary or on demand", keywords: "voice speech mode summary"},
        {id: "voice-pick", title: "Voice", description: "Kokoro voice", keywords: "voice kokoro heart bella sarah aoede emma"},
        {id: "voice-speed", title: "Speed", description: "How fast the voice speaks", keywords: "voice speed rate"},
        {id: "voice-volume", title: "Volume", description: "Playback volume", keywords: "voice volume loudness"},
      ],
      render: () => {
        const root = node(
          "div",
          "display:flex;flex-direction:column;gap:10px;padding:4px 0;font:13px system-ui,sans-serif;",
        );
        const status = node("div", `font-size:12px;line-height:1.5;color:${MUTED};`);
        root.append(status);

        const groups = new Map();

        const choiceGroup = (title, desc, id, options, key) => {
          const box = section(title, desc);
          box.id = id;
          const row = node("div", "display:flex;gap:6px;flex-wrap:wrap;");
          const buttons = new Map();
          for (const [value, label] of options) {
            const b = button(label);
            b.onclick = async () => {
              const parsed = key === "speed" || key === "volume" ? Number(value) : value;
              await apply({[key]: parsed});
            };
            buttons.set(String(value), b);
            row.append(b);
          }
          box.append(row);
          groups.set(key, {buttons, numeric: key === "speed" || key === "volume", valueOf: (s) => s[key]});
          root.append(box);
        };

        choiceGroup(
          "Voice mode",
          "What gets spoken. Spoken summary reads the short line the agent ends each reply with; on demand only uses the speak tool or /voice speak.",
          "voice-mode",
          MODES.map(([value, label]) => [value, label]),
          "mode",
        );
        choiceGroup(
          "Voice",
          "Local Kokoro voice, shared with Claude Code. Runs offline on the CPU; changes apply to the next sentence.",
          "voice-pick",
          VOICES.map(([value, label]) => [value, label]),
          "voice",
        );
        choiceGroup("Speed", "Speaking rate.", "voice-speed", SPEEDS.map((value) => [value, `${value}×`]), "speed");
        choiceGroup("Volume", "Playback volume for PipeWire.", "voice-volume", VOLUMES.map((value) => [value, `${Math.round(Number(value) * 100)}%`]), "volume");

        const behavior = section("Behavior", "Mute stops the current sentence and queues nothing new; status lines speak short finish and failure updates only.");
        const row = node("div", "display:flex;gap:6px;flex-wrap:wrap;");
        const statusButton = button("Status lines: on");
        statusButton.onclick = async () => {
          if (!current) return;
          await apply({status: !current.status});
        };
        const muteButton = button("Mute");
        muteButton.onclick = () => void toggleMute();
        const sample = button("Speak sample");
        sample.onclick = async () => {
          if (!current || current.muted) {
            ctx.toast.show({variant: "default", title: "Voice is muted", description: "Unmute first to hear the sample."});
            return;
          }
          try {
            const result = await voice.speak(
              {text: "This is the OpenCode voice. Choose a voice, speed and mode in Settings."},
              optionsFor(targetDirectory()),
            );
            if (!result.ok) ctx.toast.show({variant: "error", title: "Could not speak"});
          } catch (error) {
            ctx.toast.show({variant: "error", title: "Could not speak", description: String(error)});
          }
        };
        const replay = button("Replay last");
        replay.onclick = async () => {
          try {
            const result = await voice.replay({}, optionsFor(targetDirectory()));
            if (!result.ok) ctx.toast.show({variant: "default", title: "Nothing to replay or voice is muted"});
          } catch (error) {
            ctx.toast.show({variant: "error", title: "Could not replay", description: String(error)});
          }
        };
        const stop = button("Stop");
        stop.onclick = () => void voice.stop({}, optionsFor(targetDirectory())).catch(() => {});
        row.append(statusButton, muteButton, sample, replay, stop);
        behavior.append(row);
        root.append(behavior);

        const sync = () => {
          const value = current;
          if (!value) {
            status.textContent = "Voice daemon is not responding (systemctl --user status kokoro-voice).";
            status.style.color = WARNING;
            return;
          }
          status.style.color = value.speaking ? ACCENT : value.muted ? WARNING : MUTED;
          status.textContent = value.speaking
            ? `Speaking: ${value.current || "…"}`
            : value.muted
              ? "Voice is muted."
              : `Voice is on: ${value.voice}, ${value.speed}×, ${Math.round(value.volume * 100)}%, mode ${value.mode}.`;
          for (const [key, group] of groups) {
            const active = group.valueOf(value);
            for (const [choice, b] of group.buttons) {
              const on = group.numeric ? Number(choice) === Number(active) : choice === String(active);
              b.style.borderColor = on ? ACCENT : BORDER;
              b.style.background = on ? `color-mix(in srgb, ${ACCENT} 16%, transparent)` : "transparent";
              b.setAttribute("aria-pressed", String(on));
            }
          }
          statusButton.textContent = `Status lines: ${value.status ? "on" : "off"}`;
          statusButton.style.borderColor = value.status ? SUCCESS : BORDER;
          muteButton.textContent = value.muted ? "Unmute" : "Mute";
          muteButton.style.borderColor = value.muted ? DANGER : BORDER;
          muteButton.style.color = value.muted ? DANGER : TEXT;
        };
        sync();
        painters.add({root, sync});
        return root;
      },
    });

    return () => {
      stopped = true;
      clearInterval(timer);
      unsubscribe();
      if (onVoiceClick) document.removeEventListener("click", onVoiceClick);
    };
  },
});
