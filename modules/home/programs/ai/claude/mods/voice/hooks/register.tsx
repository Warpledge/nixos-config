//=====================================================================#
// VOICE - SPOKEN REPLY SUMMARIES FOR CLAUDE CODE
//=====================================================================#
// Adds the speak-line instruction to the system prompt and, when a main-loop
// turn answers, posts the reply to the shared Kokoro daemon
// (ai/shared/voice/), which speaks its closing 🔊 line. Each reply's 🔊 line
// is drawn in its own outlined box with a replay button; the stored reply
// is unchanged.
import { atom, read, update } from 'claude-code'
import type { EngineInterface, Hook, Register } from 'claude-code'

import type { Speech } from '../types'
import { MARK_PX, isSameLine, markSvg, splitSpoken } from './spoken'

// The `$` every hook gets; the module exports no name for it
type Api = Parameters<Hook<'turn.complete'>>[0]

// claude.nix fills these in from voice.nix
const SOCKET = '__VOICE_SOCKET__'
const INSTRUCTION: string = __SPEAK_INSTRUCTION__

const USAGE =
  'Usage: /speech on | off | stop | replay | voice <name> | speed <0.8-1.5> | volume <0.5-1>'

/** Polls each second while speech is likely, else every IDLE_TICKS ticks. */
const TICK_MS = 1_000
const IDLE_TICKS = 10
const BUSY_MS = 20_000

const speech = atom({ plugin: 'voice', key: 'speech' } as const, null as Speech | null)
const phase = atom({ plugin: 'voice', key: 'phase' } as const, false)

/** Until when the mod polls each second: after a reply or a replay. */
let busyUntil = 0

type DaemonState = {
  voice: string
  speed: number
  volume: number
  muted: boolean
  voices: string[]
  speaking?: boolean
  last?: string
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

/** Reads what the daemon is saying; a change redraws the reply boxes. */
async function poll($: EngineInterface): Promise<void> {
  const s = await daemon($, '/state')
  const next: Speech | null = s ? { speaking: s.speaking === true, last: s.last ?? '' } : null
  if (next?.speaking) await update($, phase, p => !p)
  const now = await read($, speech)
  if (JSON.stringify(next) !== JSON.stringify(now)) await update($, speech, () => next)
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({
      // /voice is Claude Code's own voice-input command
      name: 'speech',
      description: 'Spoken reply summaries: on, off, stop, replay, voice, speed, volume',
    })
    let tick = 0
    $.clock.every(TICK_MS, async () => {
      tick += 1
      const s = await read($, speech)
      if (s?.speaking || (await $.clock.now()) < busyUntil || tick % IDLE_TICKS === 0) await poll($)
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
      busyUntil = (await $.clock.now()) + BUSY_MS
      // Not awaited: speech must never hold up the end of a turn
      void daemon($, '/speak', { text: e.answer, kind: 'reply' })
    }
    return next(e)
  })

  // The reply as the engine draws it, minus its 🔊 line, which gets a box of its own
  on('ui.render', { component: 'AssistantMessage' }, async ($, e, next) => {
    const split = splitSpoken(e.props.text)
    if (!split) return next(e)
    const ui = $.ui.resolve(e)
    const { Box, Button, Text } = ui
    const Svg = e.surface !== 'terminal' && 'Svg' in ui ? ui.Svg : null
    const s = await read($, speech)
    const live = !!s?.speaking && isSameLine(s.last, split.line)
    const blink = live && (await read($, phase))
    const reply = split.rest ? await next({ ...e, props: { ...e.props, text: split.rest } }) : null
    const mark = Svg
      ? <Svg key="mark" source={markSvg(live)} alt={live ? 'Speaking' : 'Spoken'} width={MARK_PX} height={MARK_PX} isInteractive />
      : <Text key="mark" color={live ? 'success' : 'claude'} dimColor={blink}>🔊</Text>
    return (
      <Box flexDirection="column">
        {reply}
        <Box key="spoken" flexDirection="row" borderStyle="round" borderColor="claude" paddingX={1} marginTop={reply ? 1 : 0} alignItems="flex-start">
          <Box key="mark-box" flexShrink={0} marginRight={1}>{mark}</Box>
          <Box key="line" flexGrow={1} flexShrink={1}>
            <Text color="claude" italic>{split.line}</Text>
          </Box>
          <Box key="replay-box" flexShrink={0} marginLeft={1}>
            <Button
              key="replay"
              label={'▶'}
              onPress={async () => {
                busyUntil = (await $.clock.now()) + BUSY_MS
                await daemon($, '/speak', { text: split.line, kind: 'manual', force: true })
                await poll($)
              }}
            />
          </Box>
        </Box>
      </Box>
    )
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
