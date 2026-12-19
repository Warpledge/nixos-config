//=====================================================================#
// VOICE - SPOKEN REPLY SUMMARIES FOR CLAUDE CODE
//=====================================================================#
// Adds the speak-line instruction to the system prompt and, when a main-loop
// turn answers, posts the reply to the shared Kokoro daemon
// (ai/shared/voice/), which speaks its closing 🔊 line.
import type { Hook, Register } from 'claude-code'

// The `$` every hook gets; the module exports no name for it
type Api = Parameters<Hook<'turn.complete'>>[0]

// claude.nix fills these in from voice.nix
const SOCKET = '__VOICE_SOCKET__'
const INSTRUCTION: string = __SPEAK_INSTRUCTION__

const USAGE =
  'Usage: /speech on | off | stop | replay | voice <name> | speed <0.8-1.5> | volume <0.5-1>'

type DaemonState = {
  voice: string
  speed: number
  volume: number
  muted: boolean
  voices: string[]
  queued?: boolean
}

// One request to the daemon; offline answers undefined instead of failing the hook
async function daemon(
  $: Api,
  path: string,
  body?: Record<string, unknown>,
): Promise<DaemonState | undefined> {
  try {
    const res = await $.http.fetch(`http://kokoro${path}`, {
      method: body ? 'POST' : 'GET',
      headers: { 'Content-Type': 'application/json' },
      body: body ? JSON.stringify(body) : undefined,
      socketPath: SOCKET,
    })
    return res.ok ? (JSON.parse(res.text) as DaemonState) : undefined
  } catch {
    return undefined
  }
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({
      // /voice is Claude Code's own voice-input command
      name: 'speech',
      description: 'Spoken reply summaries: on, off, stop, replay, voice, speed, volume',
    })
    return next(e)
  })

  on('prompt.compose', async ($, e, next) => {
    const result = await next(e)
    return {
      sections: [...result.sections, { id: 'voice:speak-line', text: INSTRUCTION, scope: 'session' }],
    }
  })

  on('turn.complete', async ($, e, next) => {
    if (e.agentId === undefined && e.reason === 'answer' && e.answer.trim()) {
      // Not awaited: speech must never hold up the end of a turn
      void daemon($, '/speak', { text: e.answer, kind: 'reply' })
    }
    return next(e)
  })

  on('command.run', { command: 'speech' }, async ($, e) => {
    const [action = '', value = ''] = e.args.trim().toLowerCase().split(/\s+/)
    let state: DaemonState | undefined
    if (action === 'on' || action === 'off') {
      state = await daemon($, '/settings', { muted: action === 'off' })
    } else if (action === 'stop') {
      state = await daemon($, '/stop', {})
    } else if (action === 'replay') {
      state = await daemon($, '/replay', {})
      if (state && !state.queued) return { text: 'Nothing to replay, or voice is muted.' }
    } else if (action === 'voice' || action === 'speed' || action === 'volume') {
      if (!value) return { text: USAGE }
      state = await daemon($, '/settings', { [action]: action === 'voice' ? value : Number(value) })
    } else if (action) {
      return { text: USAGE }
    } else {
      state = await daemon($, '/state')
    }
    if (!state) return { text: 'The voice daemon is not running (systemctl --user status kokoro-voice).' }
    const label = state.muted ? 'off' : 'on'
    return {
      text: `Voice ${label}: ${state.voice}, ${state.speed}×, ${Math.round(state.volume * 100)}%. Voices: ${state.voices.join(', ')}.`,
    }
  })
}
