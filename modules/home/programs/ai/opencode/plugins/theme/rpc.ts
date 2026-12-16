//=====================================================================#
// OPENCODE DANK THEME - RPC CONTRACT
//=====================================================================#
import {Rpc} from "@opencode/plugin/rpc";

const none = {type: "object", properties: {}, additionalProperties: false} as const;

const flags = {
  aurora: {type: "boolean"},
  accentChrome: {type: "boolean"},
  accentIcons: {type: "boolean"},
  composerGlow: {type: "boolean"},
  chatCards: {type: "boolean"},
  compactChat: {type: "boolean"},
  paletteRoles: {type: "boolean"},
  chatLabels: {type: "boolean"},
  turnDividers: {type: "boolean"},
} as const;

const prefs = {
  type: "object",
  properties: flags,
  required: Object.keys(flags),
  additionalProperties: false,
} as const;

const payload = {
  type: "object",
  properties: {
    theme: {type: "object", additionalProperties: true},
    css: {type: "string"},
    updatedAt: {type: "number"},
    prefs,
  },
  required: ["theme", "css", "updatedAt", "prefs"],
  additionalProperties: false,
} as const;

export const ThemeRpc = Rpc.define({
  id: "dank-theme",
  methods: {
    read: {input: none, output: payload},
    update: {
      input: {
        type: "object",
        properties: flags,
        additionalProperties: false,
      },
      output: payload,
    },
    reset: {input: none, output: payload},
  },
  events: {
    changed: {schema: payload},
  },
});
