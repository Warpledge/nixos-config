// Finding the closing 🔊 line in a reply block; plain helpers, no `$`.

// The daemon's MARKER (ai/shared/voice/server.py), per line; keep the two in step.
const MARKER = /^[\s>*_-]*🔊️?[*_\s:]*(.+?)[*_\s]*$/

/** The reply without its closing 🔊 line, and that line's words; null when it has none. */
export const splitSpoken = (text: string): { rest: string; line: string } | null => {
  const lines = text.replace(/\s+$/, '').split('\n')
  const m = MARKER.exec(lines[lines.length - 1] ?? '')
  if (!m?.[1]) return null
  return { rest: lines.slice(0, -1).join('\n').replace(/\s+$/, ''), line: m[1].trim() }
}

/** Letters and digits only, for matching the daemon's cleaned line to the drawn one. */
const norm = (s: string): string => s.toLowerCase().replace(/[^\p{L}\p{N}]+/gu, '')

export const isSameLine = (a: string, b: string): boolean => {
  const x = norm(a)
  return x !== '' && x === norm(b)
}

export const MARK_PX = 18

/** The 🔊 as a picture, pulsing unless the viewer asks for reduced motion. */
export const markSvg = (pulse: boolean): string => {
  const anim = pulse
    ? '<style>@media (prefers-reduced-motion: no-preference){text{animation:p 1.2s ease-in-out infinite}}@keyframes p{50%{opacity:.3}}</style>'
    : ''
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${MARK_PX} ${MARK_PX}">${anim}<text x="1" y="14" font-size="14">🔊</text></svg>`
}
