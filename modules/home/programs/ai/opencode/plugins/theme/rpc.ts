//=====================================================================#
// OPENCODE DANK THEME - RPC CONTRACT
//=====================================================================#
import {Rpc} from "@opencode/plugin/rpc";

const none = {type: "object", properties: {}, additionalProperties: false} as const;

const payload = {
  type: "object",
  properties: {
    theme: {type: "object", additionalProperties: true},
    css: {type: "string"},
    updatedAt: {type: "number"},
  },
  required: ["theme", "css", "updatedAt"],
  additionalProperties: false,
} as const;

export const ThemeRpc = Rpc.define({
  id: "dank-theme",
  methods: {
    read: {input: none, output: payload},
  },
  events: {
    changed: {schema: payload},
  },
});
