/** What the daemon is saying, polled from GET /state; `last` is the line it speaks or spoke. */
export type Speech = { speaking: boolean; last: string }

declare module 'claude-code' {
  interface PluginState {
    voice: {
      speech: Speech | null
      /** Flips each poll while speaking, so the terminal's marker blinks. */
      phase: boolean
    }
  }
}
