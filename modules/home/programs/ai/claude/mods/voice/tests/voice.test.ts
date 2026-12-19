import { expect, mock, test } from 'claude-code/testing'

const REPLY = 'The band is built.\n\n🔊 The voice controls are in the band. Rebuild to try them.'
const QUOTED_REPLY = 'The band is built.\n\n> 🔊 The voice controls are in the band. Rebuild to try them.'
const LINE = 'The voice controls are in the band. Rebuild to try them.'
const SURFACES = ['terminal', 'desktop'] as const

type World = { state: Record<string, unknown> | null; calls: string[] }

// Answers the daemon over its socket from `w.state`, and records each request.
const world = (on: Parameters<typeof mock.store>[0], w: World) => {
  mock.store(on)
  const clock = mock.clock(on, { now: 1_000_000 })
  on('session.start', ($, e) => ({ cwd: e.cwd }))
  on('command.register', () => ({ value: { command: 'speech' } }))
  on('http.fetch', ($, e) => {
    if (!w.state) throw new Error('connect ENOENT')
    const path = e.url.replace('http://kokoro', '')
    w.calls.push(`${e.init?.method ?? 'GET'} ${path} ${e.init?.body ? String(e.init.body) : ''}`.trim())
    return { value: { status: 200, ok: true, headers: {}, text: JSON.stringify(w.state) } }
  })
  return clock
}

const props = (text: string) => ({ text, isFirstOfReply: true })

test('the 🔊 line leaves the reply and gets its own box', async ($, on) => {
  const w: World = { state: { voice: 'af_heart', speed: 1, volume: 1, muted: false, voices: [], speaking: false, last: '' }, calls: [] }
  world(on, w)
  await $.session.start({ surface: 'terminal', isInteractive: true, cwd: '/work' })
  for (const surface of SURFACES) {
    const msg = await $.ui.mount({ plugin: 'voice', surface, component: 'AssistantMessage', props: props(REPLY) })
    expect(await msg.find({ text: LINE })).toBeDefined()
    expect(await msg.find({ key: 'replay' })).toBeDefined()
    expect(JSON.stringify(await msg.find({ key: 'spoken' }))).toContain('round')
    await msg.unmount()
  }
})

test('a blockquoted 🔊 line leaves the reply and gets its own box', async ($, on) => {
  const w: World = { state: { voice: 'af_heart', speed: 1, volume: 1, muted: false, voices: [], speaking: false, last: '' }, calls: [] }
  world(on, w)
  await $.session.start({ surface: 'terminal', isInteractive: true, cwd: '/work' })
  for (const surface of SURFACES) {
    const msg = await $.ui.mount({
      plugin: 'voice',
      surface,
      component: 'AssistantMessage',
      props: props(QUOTED_REPLY),
    })
    expect(await msg.find({ text: LINE })).toBeDefined()
    expect(await msg.find({ key: 'replay' })).toBeDefined()
    await msg.unmount()
  }
})

test('a reply without a 🔊 line draws as it was', async ($, on) => {
  world(on, { state: null, calls: [] })
  await $.session.start({ surface: 'terminal', isInteractive: true, cwd: '/work' })
  const msg = await $.ui.mount({ plugin: 'voice', surface: 'desktop', component: 'AssistantMessage', props: props('Just a reply.') })
  expect(await msg.find({ key: 'spoken' })).toBeUndefined()
  await msg.unmount()
})

test('replay speaks this line again, even while muted', async ($, on) => {
  const w: World = { state: { voice: 'af_heart', speed: 1, volume: 1, muted: true, voices: [], speaking: false, last: '' }, calls: [] }
  world(on, w)
  await $.session.start({ surface: 'terminal', isInteractive: true, cwd: '/work' })
  for (const surface of SURFACES) {
    w.calls.length = 0
    const msg = await $.ui.mount({ plugin: 'voice', surface, component: 'AssistantMessage', props: props(REPLY) })
    await msg.press({ key: 'replay' })
    expect(w.calls).toContain(`POST /speak ${JSON.stringify({ text: LINE, kind: 'manual', force: true })}`)
    await msg.unmount()
  }
})

test('the marker pulses while the daemon speaks this line', async ($, on) => {
  const w: World = { state: { voice: 'af_heart', speed: 1, volume: 1, muted: false, voices: [], speaking: true, last: LINE }, calls: [] }
  const clock = world(on, w)
  await $.session.start({ surface: 'terminal', isInteractive: true, cwd: '/work' })
  await clock.advance(10_000)
  const desk = await $.ui.mount({ plugin: 'voice', surface: 'desktop', component: 'AssistantMessage', props: props(REPLY) })
  expect(JSON.stringify(await desk.findAll({ type: 'Svg' }))).toContain('keyframes')
  await desk.unmount()
  const term = await $.ui.mount({ plugin: 'voice', surface: 'terminal', component: 'AssistantMessage', props: props(REPLY) })
  expect(JSON.stringify(await term.find({ text: '🔊' }))).toContain('success')
  await term.unmount()
})
