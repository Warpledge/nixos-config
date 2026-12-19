// The band's voice row: plain helpers only (the daemon calls stay in register.tsx,
// since the engine refuses `$` passed into another file).
import type { VoiceState } from '../types'

// The daemon snaps to these (ai/shared/voice/server.py); keep in step with it.
export const SPEEDS = ['0.8', '1.0', '1.2', '1.5'] as const
export const VOLUMES = ['0.5', '0.75', '1.0'] as const

/** The daemon's /state answer, or null when it isn't the shape the row draws. */
export const parseVoice = (text: string): VoiceState | null => {
  try {
    const raw = JSON.parse(text) as Record<string, unknown>
    if (typeof raw.voice !== 'string' || typeof raw.speed !== 'number' || typeof raw.volume !== 'number') return null
    return {
      voice: raw.voice,
      speed: raw.speed,
      volume: raw.volume,
      muted: raw.muted === true,
      voices: Array.isArray(raw.voices) ? raw.voices.filter((v): v is string => typeof v === 'string') : [raw.voice],
      speaking: raw.speaking === true,
      last: typeof raw.last === 'string' ? raw.last : '',
    }
  } catch {
    return null
  }
}

/** The option value a number matches, so the dropdown shows the daemon's setting. */
export const nearest = (list: readonly string[], n: number): string =>
  list.reduce((best, v) => (Math.abs(Number(v) - n) < Math.abs(Number(best) - n) ? v : best), list[0] ?? '')

export const speedLabel = (v: string): string => `${v}×`
export const volumeLabel = (v: string): string => `${Math.round(Number(v) * 100)}%`

export const statusWord = (s: VoiceState): string => (s.muted ? 'Muted' : s.speaking ? 'Speaking' : 'Ready')

/** The Try button's line, in the voice and speed it demonstrates. */
export const sampleLine = (s: VoiceState): string => `This is ${s.voice} at ${s.speed} times speed.`

export const DOT_PX = 12

/** The status dot; it pulses while speaking unless the viewer asks for reduced motion. */
export const dotSvg = (fill: string, pulse: boolean): string => {
  const anim = pulse
    ? '<style>@media (prefers-reduced-motion: no-preference){circle{animation:p 1.2s ease-in-out infinite;transform-origin:center}}@keyframes p{50%{opacity:.35;transform:scale(.7)}}</style>'
    : ''
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${DOT_PX} ${DOT_PX}">${anim}<circle cx="6" cy="6" r="4" fill="${fill}"/></svg>`
}
