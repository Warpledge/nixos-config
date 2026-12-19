//=====================================================================#
// OPENCODE VOICE - TUI FOOTER STATUS
//=====================================================================#
import {Plugin} from "@opencode/plugin/tui";
import {VoiceRpc} from "./rpc";

const REFRESH_MS = 4000;

export default Plugin.define({
  id: "voice-tui",
  async setup(context) {
    const [state, setState] = context.storage.memory("voice-tui", {
      initial: {ok: false, muted: false, speaking: false, current: "", voice: "af_heart", mode: "summary"},
    });

    let stopped = false;
    const refresh = async () => {
      try {
        const value = await context.client.rpc(VoiceRpc).state({});
        if (stopped) return;
        setState((draft) => {
          draft.ok = true;
          draft.muted = value.muted;
          draft.speaking = value.speaking;
          draft.current = value.current;
          draft.voice = value.voice;
          draft.mode = value.mode;
        });
      } catch {
        if (stopped) return;
        setState((draft) => {
          draft.ok = false;
        });
      }
    };

    await refresh();
    const timer = setInterval(() => void refresh(), REFRESH_MS);

    const render = () => {
      const value = state();
      if (!value.ok) return <text fg={context.theme.text.muted}>voice ?</text>;
      const tone = value.muted ? context.theme.text.muted : value.speaking ? context.theme.text.success : context.theme.text.warning;
      const label = value.muted ? "voice off" : value.speaking ? "voice speaking" : `voice ${value.voice}`;
      return (
        <box flexDirection="row" gap={1}>
          <text fg={context.theme.text.muted}>♪</text>
          <text fg={tone}>{label}</text>
        </box>
      );
    };

    const promptSlot = context.ui.slot({append: "prompt.footer.status", render});
    const homeSlot = context.ui.slot({append: "home.footer.status", render});
    return () => {
      stopped = true;
      clearInterval(timer);
      promptSlot();
      homeSlot();
    };
  },
});
