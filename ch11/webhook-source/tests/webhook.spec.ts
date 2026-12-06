/**
 * Tests of the webhook Source of Chapter 11 (book section 11.6.2, table 11-9).
 *
 * host(), queue() and the first test are the code blocks of 11.6.2 as printed (`>>> book` regions). The imports,
 * message() and the other tests cover the remaining rows of table 11-9; the book describes them but does not print them.
 * Copy this file to tests/webhook.spec.ts of a prototype checkout (see ../README.md).
 */
import { execFileSync } from 'node:child_process'
import { mkdtempSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { delimiter, join } from 'node:path'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { Engine, key, type OutboundMessage, type Trigger } from '../src/core/index.ts'
import { sourceContextOf, type SourceContextDeps } from '../src/app/source-context.ts'
import { Store } from '../src/app/store.ts'
import { Commands, commandError } from '../src/infra/commands.ts'
import { HealthBoard } from '../src/infra/health.ts'
import { KV } from '../src/kv.ts'
import { SettingsSchema, settingsPolicy } from '../src/policy.ts'
import { SourceRegistry } from '../src/sources/registry.ts'
import { apply, pollQueue, sendWebhook, webhookKind, webhookTrigger, type WebhookConfig } from '../src/sources/webhook.ts'
import { testDeployment } from './fixtures/deployment.ts'

// >>> book 11.6.2#1
function host(overrides: Partial<SourceContextDeps> = {}) {
  const store = new Store(join(mkdtempSync(join(tmpdir(), 'webhook-')), 'db.sqlite'))
  store.saveSettings(SettingsSchema.parse({
    sources: { webhook: { enabled: true, config: { conversations: [{ id: 'ops', listen: 'mentions' }] } } },
    policy: { sources: { webhook: { allowed: [{ id: 'alice' }] } } },
  }))
  // The registry claims the kind's health entries on the board, where the test reads them.
  const board = new HealthBoard()
  const sources = new SourceRegistry(() => store.settings(), board)
  sources.register(webhookKind)
  const engine = new Engine({ repo: store, scope: sources, policy: () => settingsPolicy(store.settings(), sources),
    assessor: { request: vi.fn() }, executor: { start: vi.fn(), deliver: vi.fn(), stop: vi.fn() },
    outbox: { send: vi.fn(), status: () => undefined, withdraw: vi.fn() } })
  const commands = new Commands(() => testDeployment(), {}, new AbortController().signal)
  const receive = vi.fn((trigger: Trigger) => { const result = engine.receive(trigger); engine.evaluateDue(); return result })
  // The Source's own notices go to the outbox, which keeps their receipts and sends nothing here.
  const deps: SourceContextDeps = { store, engine, outbox: { send: message => { store.receipts.add(message) } }, commands, sources,
    deployment: testDeployment(), ready: Promise.resolve(), configured: () => true, receive, ...overrides }
  return { ...deps, store, engine, commands, receive, health: board.all, ctx: sourceContextOf(deps, webhookKind) }
}
// <<< book

/** The queue as `hookq` answers it. */
// >>> book 11.6.2#2
function queue(h: ReturnType<typeof host>, answer: () => unknown) {
  vi.spyOn(h.commands, 'withSignal').mockReturnValue(h.commands)
  return vi.spyOn(h.commands, 'run').mockImplementation(async () => JSON.stringify(answer()))
}
// <<< book

/** One queue item as `hookq pull` and `hookq thread` print it. */
// A type alias, not an interface: the queue schemas are loose, so the parameter they type has an index signature.
type Item = { id: string; conversation: string; thread?: string; sender: { id: string; bot: boolean }; mentions_me: boolean
  text: string; at: string; url?: string }
/** By default, a human message from alice in the conversation ops that mentions the agent; `fields` override it. */
function message(id: string, fields: Partial<Item> = {}): Item {
  return { id, conversation: 'ops', sender: { id: 'alice', bot: false }, mentions_me: true, text: `message ${id}`,
    at: '2026-11-01T00:00:00.000Z', url: `https://hookq.example/ops/${id}`, ...fields }
}
const opened: Store[] = []
/** host(), with its store closed after the test. */
function tracked(overrides: Partial<SourceContextDeps> = {}) {
  const h = host(overrides)
  opened.push(h.store)
  return h
}
afterEach(() => {
  for (const store of opened.splice(0)) store.close()
  vi.restoreAllMocks()
})

// >>> book 11.6.2#3
it('takes in what the queue holds after the cursor, once, and moves the cursor after it', async () => {
  const h = host()
  queue(h, () => ({ me: 'agent', items: [message('m1'), { id: 'broken' }, message('m2', { conversation: 'elsewhere' })], next: 3 }))
  expect(await pollQueue(h.ctx, new AbortController().signal)).toEqual({ read: 3, unreadable: 1 })
  expect(await h.receive.mock.results[0]!.value).toBe('stored')
  expect(await h.receive.mock.results[1]!.value).toBe('filtered')
  expect(h.store.get(KV.webhook.cursor)).toBe(3)
  // An allowed sender who mentions the agent makes an explicit request.
  expect(h.engine.candidate(key('webhook', 'm1'))?.strength).toBe('explicit')
  await pollQueue(h.ctx, new AbortController().signal)
  expect(await h.receive.mock.results[2]!.value).toBe('duplicate')
  h.store.close()
})
// <<< book

describe('translation', () => {
  it('gives a message a stable id, its Thread and its sender, and the agent\'s own message no Trigger', () => {
    const trigger = webhookTrigger(message('m1'), 'agent')!
    expect(trigger).toMatchObject({ id: key('webhook', 'm1'), source: 'webhook', threads: [{ source: 'webhook', id: 'ops:m1' }],
      actor: { source: 'webhook', id: 'alice' }, human: true, addressed: 'mention', text: 'message m1',
      channel: { source: 'webhook', thread: 'webhook:ops:m1', address: { conversation: 'ops', message: 'm1' } },
      meta: { conversation: 'ops', messageId: 'm1', root: 'm1' } })
    // Reading the same message again gives the same Trigger, so a replay is a duplicate.
    expect(webhookTrigger(message('m1'), 'agent')).toEqual(trigger)
    // A reply joins the Thread of the message that started it.
    expect(webhookTrigger(message('m2', { thread: 'm1' }), 'agent')).toMatchObject({ threads: [{ id: 'ops:m1' }], meta: { root: 'm1' } })
    expect(webhookTrigger(message('m3', { sender: { id: 'ci', bot: true }, mentions_me: false }), 'agent')!.human).toBe(false)
    expect(webhookTrigger(message('m4', { mentions_me: false }), 'agent')).not.toHaveProperty('addressed')
    expect(webhookTrigger(message('m5', { sender: { id: 'agent', bot: true } }), 'agent')).toBeUndefined()
  })
})

describe('a poll round', () => {
  it('keeps its cursor when it is cut short', async () => {
    const h = tracked()
    h.store.set(KV.webhook.cursor, 1)
    const run = queue(h, () => ({ me: 'agent', items: [message('m2')], next: 2 }))
    const controller = new AbortController()
    controller.abort()
    await expect(pollQueue(h.ctx, controller.signal)).rejects.toThrow('The webhook Source stopped during the read')
    expect(run).toHaveBeenCalledWith('hookq', ['pull', '--after', '1', '--json'])
    expect(h.receive).not.toHaveBeenCalled()
    expect(h.store.get(KV.webhook.cursor)).toBe(1)
  })
})

describe('the Channel', () => {
  const reply: OutboundMessage = { id: 'r1', channel: { source: 'webhook', thread: 'webhook:ops:m1',
    address: { conversation: 'ops', message: 'm1' } }, text: 'Done', kind: 'reply' }
  const failure = (code: number) => commandError({ stderr: JSON.stringify({ error: { code, message: 'refused' } }), code: 1 }, 'hookq')

  it('replies under the message once per key, and answers gone only for a conversation that is gone', async () => {
    const h = tracked()
    const run = vi.spyOn(h.commands, 'run').mockResolvedValueOnce('')
    expect(await sendWebhook(h, reply)).toBe('sent')
    expect(run).toHaveBeenCalledWith('hookq', ['reply', '--conversation', 'ops', '--to', 'm1', '--key', 'r1', '--text', 'Done'])
    run.mockRejectedValueOnce(failure(410))
    expect(await sendWebhook(h, reply)).toBe('gone')
    // Any other failure is thrown, so the outbox retries it.
    run.mockRejectedValueOnce(failure(503))
    await expect(sendWebhook(h, reply)).rejects.toThrow('refused')
    await expect(sendWebhook(h, { ...reply, channel: { ...reply.channel, address: { conversation: 'ops' } } }))
      .rejects.toThrow('Missing webhook reply target')
  })
  it('only replies to conversations it still receives', () => {
    const config: WebhookConfig = { conversations: [{ id: 'ops', listen: 'mentions' }], pollSeconds: 30 }
    expect(webhookKind.channel!.allowed!({ conversation: 'ops', message: 'm1' }, config)).toBe(true)
    expect(webhookKind.channel!.allowed!({ conversation: 'elsewhere', message: 'm1' }, config)).toBe(false)
  })
})

describe('the Thread context', () => {
  it('reads a Thread a page at a time through the registry', async () => {
    const h = tracked()
    const trigger = webhookTrigger(message('m2', { thread: 'm1' }), 'agent')!
    const context = h.sources.threadContext(trigger)!
    expect(context.messageId).toBe('m2')
    const run = vi.spyOn(h.commands, 'run')
      .mockResolvedValueOnce(JSON.stringify({ items: [message('m1'), message('m2', { thread: 'm1', sender: { id: 'ci', bot: true } })],
        next: 'c2' }))
      .mockResolvedValueOnce(JSON.stringify({ items: [message('m3', { thread: 'm1' })] }))
    const first = await context.read(h.commands, 'thread', undefined)
    expect(run).toHaveBeenLastCalledWith('hookq', ['thread', '--conversation', 'ops', '--root', 'm1', '--json'])
    expect(first.messages).toEqual([
      { id: 'm1', from: 'alice', at: '2026-11-01T00:00:00.000Z', text: 'message m1', url: 'https://hookq.example/ops/m1' },
      { id: 'm2', from: 'ci', at: '2026-11-01T00:00:00.000Z', text: 'message m2', bot: true, url: 'https://hookq.example/ops/m2' }])
    expect(first.next).toBe('c2')
    const last = await context.read(h.commands, 'thread', 'c2')
    expect(run).toHaveBeenLastCalledWith('hookq', ['thread', '--conversation', 'ops', '--root', 'm1', '--json', '--after', 'c2'])
    expect(last.messages.map(item => item.id)).toEqual(['m3'])
    expect(last).not.toHaveProperty('next')
  })
})

describe('the plugin', () => {
  /** Runs the plugin entry on a registry that starts empty, as DSH loads it, and returns what it left before disposal. */
  async function plugin(overrides: Partial<SourceContextDeps>, settled: (health: Readonly<Record<string, unknown>>) => void) {
    const h = tracked()
    const board = new HealthBoard()
    const sources = new SourceRegistry(() => h.store.settings(), board)
    const deps: SourceContextDeps = { ...h, sources, ...overrides }
    const orchestrator = { ...deps, context: (kind: { kind: string; health: readonly string[] }) => sourceContextOf(deps, kind) }
    const disposers: (() => unknown)[] = []
    apply({ orchestrator, effect: (effect: () => () => unknown) => { disposers.push(effect()) } } as never)
    await vi.waitFor(() => settled(board.all))
    const registered = sources.kind('webhook')
    const health = { ...board.all }
    for (const dispose of disposers) await dispose()
    return { registered, health, after: sources.kind('webhook') }
  }

  it('registers the kind, waits for setup, and gives the kind up when disposed', async () => {
    const run = await plugin({ configured: () => false },
      health => expect(health.webhook).toMatchObject({ state: 'paused', code: 'setupPending' }))
    expect(run.registered).toBe(webhookKind)
    expect(run.after).toBeUndefined()
  })
  it('turns a failure that escapes the loop into the Source\'s health instead of an unhandled rejection', async () => {
    const run = await plugin({ ready: Promise.reject(new Error('the host did not start')) },
      health => expect(health.webhook).toMatchObject({ state: 'error' }))
    expect(run.health.webhook).toEqual({ state: 'error', detail: 'Error: the host did not start' })
  })
})

describe('the Source\'s part of the Policy', () => {
  const config: WebhookConfig = { conversations: [{ id: 'ops', listen: 'mentions' }, { id: 'all-hands', listen: 'all' }], pollSeconds: 30 }

  it('names who may originate work, and offers the unaddressed cells only where the Source observes', () => {
    const policy = webhookKind.policy!
    expect(policy.schema.parse({})).toEqual({ allowed: [] })
    expect(policy.schema.parse({ allowed: [{ id: 'alice', name: ' Alice ' }] })).toEqual({ allowed: [{ id: 'alice', name: 'Alice' }] })
    expect(() => policy.schema.parse({ allowed: [{ id: '' }] })).toThrow()
    expect(() => policy.schema.parse({ allowed: [], bots: [] })).toThrow()
    expect(policy.rows!(config)).toEqual([
      { id: 'ops', label: 'ops', note: { zh: '仅 @', en: '@ only' },
        cells: { listedUnaddressed: false, unlistedAddressed: true, unlistedUnaddressed: false } },
      { id: 'all-hands', label: 'all-hands', note: { zh: '全部消息', en: 'All' },
        cells: { listedUnaddressed: true, unlistedAddressed: true, unlistedUnaddressed: true } }])
  })
  it('receives the conversations it lists, from meta alone, on the row of each', () => {
    expect(webhookKind.scope!({ meta: { conversation: 'ops' } }, config)).toEqual({ listened: true, observed: false, row: 'ops' })
    expect(webhookKind.scope!({ meta: { conversation: 'all-hands' } }, config)).toEqual({ listened: true, observed: true, row: 'all-hands' })
    expect(webhookKind.scope!({ meta: { conversation: 'elsewhere' } }, config))
      .toEqual({ listened: false, reason: 'conversation_not_listed' })
  })
  it('gives the Executor the conversation of a Ticket it started, and nothing for another Source\'s', () => {
    const trigger = webhookTrigger(message('m1'), 'agent')!
    const values = webhookKind.environment!.values
    expect(values({ trigger, config } as never)).toEqual({ DSH_SUPERAGENT_WEBHOOK_CONVERSATION: 'ops' })
    expect(values({ trigger: { ...trigger, source: 'github' }, config } as never)).toEqual({ DSH_SUPERAGENT_WEBHOOK_CONVERSATION: '' })
  })
  it('finds the Triggers of the message ids a search names', () => {
    expect(webhookKind.find!('see m42 and m7, and m42 again')).toEqual({ threads: [], terms: ['m42', 'm7'] })
  })
})

// Not in the book: the Source against the fake hookq (fake-hookq/hookq in the companion repository, which apply.sh copies to
// tests/fixtures/hookq), run as a program on PATH the way DSH runs it, with no mocks. POSIX only, like the prototype.
describe.skipIf(process.platform === 'win32')('with the fake hookq', () => {
  const fixtures = join(import.meta.dirname, 'fixtures')
  function queueHost() {
    const env = { PATH: `${fixtures}${delimiter}${process.env.PATH ?? ''}`, HOOKQ_HOME: mkdtempSync(join(tmpdir(), 'hookq-')) }
    const commands = new Commands(() => testDeployment(), env, new AbortController().signal)
    /** Plays the people on the queue: `hookq say …` and `hookq gone …`. */
    const hookq = (...args: string[]) => execFileSync(join(fixtures, 'hookq'), args, { env: { ...process.env, ...env }, encoding: 'utf8' })
    return { ...tracked({ commands }), commands, hookq }
  }

  it('takes in what a person says, replies under it once, and drops a reply to a conversation that is gone', async () => {
    const h = queueHost()
    const said = JSON.parse(h.hookq('say', '--conversation', 'ops', '--from', 'alice', '--mention', '--text', 'please fix the typo')) as Item
    expect(await pollQueue(h.ctx, new AbortController().signal)).toEqual({ read: 1, unreadable: 0 })
    expect(await h.receive.mock.results[0]!.value).toBe('stored')
    expect(h.engine.candidate(key('webhook', said.id))?.strength).toBe('explicit')
    const reply: OutboundMessage = { id: 'r1', channel: { source: 'webhook', thread: `webhook:ops:${said.id}`,
      address: { conversation: 'ops', message: said.id } }, text: 'Done', kind: 'reply' }
    expect(await sendWebhook(h, reply)).toBe('sent')
    expect(await sendWebhook(h, reply)).toBe('sent')
    // The queue holds one reply, the agent's own message, which the next round reads and takes in as no Trigger.
    expect(await pollQueue(h.ctx, new AbortController().signal)).toEqual({ read: 1, unreadable: 0 })
    expect(h.receive).toHaveBeenCalledTimes(1)
    const context = h.sources.threadContext(webhookTrigger(said, 'agent')!)!
    const page = await context.read(h.commands, 'thread', undefined)
    expect(page.messages.map(item => [item.from, item.text])).toEqual([['alice', 'please fix the typo'], ['agent', 'Done']])
    h.hookq('gone', '--conversation', 'ops')
    expect(await sendWebhook(h, { ...reply, id: 'r2' })).toBe('gone')
  })
})
