//=====================================================================#
// OPENCODE VOICE - RPC CONTRACT
//=====================================================================#
import {Rpc} from "@opencode/plugin/rpc";

const none = {type: "object", properties: {}, additionalProperties: false} as const;

const settings = {
  mode: {type: "string"},
  voice: {type: "string"},
  speed: {type: "number"},
  volume: {type: "number"},
  status: {type: "boolean"},
  muted: {type: "boolean"},
} as const;

const state = {
  type: "object",
  properties: {
    ...settings,
    speaking: {type: "boolean"},
    current: {type: "string"},
    queued: {type: "number"},
    last: {type: "string"},
  },
  required: ["mode", "voice", "speed", "volume", "status", "muted", "speaking", "current", "queued", "last"],
  additionalProperties: false,
} as const;

export const VoiceRpc = Rpc.define({
  id: "voice",
  methods: {
    state: {input: none, output: state},
    update: {
      input: {
        type: "object",
        properties: settings,
        additionalProperties: false,
      },
      output: state,
    },
    speak: {
      input: {
        type: "object",
        properties: {text: {type: "string"}},
        required: ["text"],
        additionalProperties: false,
      },
      output: {
        type: "object",
        properties: {ok: {type: "boolean"}},
        required: ["ok"],
        additionalProperties: false,
      },
    },
    stop: {
      input: none,
      output: {
        type: "object",
        properties: {ok: {type: "boolean"}},
        required: ["ok"],
        additionalProperties: false,
      },
    },
    replay: {
      input: none,
      output: {
        type: "object",
        properties: {ok: {type: "boolean"}},
        required: ["ok"],
        additionalProperties: false,
      },
    },
  },
  events: {
    changed: {schema: state},
  },
});
