//=====================================================================#
// SESSION COCKPIT - RPC CONTRACT
//=====================================================================#
import {Rpc} from "@opencode/plugin/rpc";

const source = {
  type: "object",
  properties: {
    key: {type: "string"},
    tokens: {type: "number"},
  },
  required: ["key", "tokens"],
  additionalProperties: false,
} as const;

const reading = {
  type: "object",
  properties: {
    updatedAt: {type: "number"},
    limit: {type: "number"},
    system: {type: "number"},
    tools: {type: "number"},
    mcp: {type: "number"},
    messages: {type: "number"},
    residual: {type: "number"},
    sources: {type: "array", items: source},
  },
  required: ["updatedAt", "limit", "system", "tools", "mcp", "messages", "residual", "sources"],
  additionalProperties: false,
} as const;

const check = {
  type: "object",
  properties: {
    name: {type: "string"},
    bucket: {type: "string"},
    state: {type: "string"},
    link: {type: "string"},
  },
  required: ["name", "bucket", "state", "link"],
  additionalProperties: false,
} as const;

const prReading = {
  type: "object",
  properties: {
    available: {type: "boolean"},
    number: {type: "number"},
    title: {type: "string"},
    state: {type: "string"},
    draft: {type: "boolean"},
    url: {type: "string"},
    reviewDecision: {type: "string"},
    mergeState: {type: "string"},
    baseRefName: {type: "string"},
    headRefName: {type: "string"},
    error: {type: "string"},
    checks: {
      type: "object",
      properties: {
        total: {type: "number"},
        passing: {type: "number"},
        failing: {type: "number"},
        pending: {type: "number"},
        skipped: {type: "number"},
        items: {type: "array", items: check},
      },
      required: ["total", "passing", "failing", "pending", "skipped", "items"],
      additionalProperties: false,
    },
    fetchedAt: {type: "number"},
  },
  required: ["available", "checks", "fetchedAt"],
  additionalProperties: false,
} as const;

export const RailRpc = Rpc.define({
  id: "session-rail",
  methods: {
    context: {
      input: {
        type: "object",
        properties: {sessionID: {type: "string"}},
        required: ["sessionID"],
        additionalProperties: false,
      },
      output: reading,
    },
    pr: {
      input: {
        type: "object",
        properties: {directory: {type: "string"}},
        required: ["directory"],
        additionalProperties: false,
      },
      output: prReading,
    },
  },
  events: {
    changed: {
      schema: {
        type: "object",
        properties: {sessionID: {type: "string"}},
        required: ["sessionID"],
        additionalProperties: false,
      },
    },
  },
});
