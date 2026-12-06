// A stand-in for the prototype's management API, for the smoke test of the chapter scripts (scripts/smoke.sh).
// Not part of the book. It answers the routes the scripts call with responses shaped like the prototype's views
// (src/app/http.ts, src/app/views/*.ts at the pinned commit), refuses requests without the x-orchestrator-request
// header as the prototype does, answers 409 to a save with a stale revision, and appends every write to $MOCK_LOG.
//
// Usage: MOCK_LOG=writes.jsonl node scripts/mock-api.mjs <port>
import { appendFileSync } from 'node:fs'
import { createServer } from 'node:http'

const port = Number(process.argv[2] ?? 3099)
const log = process.env.MOCK_LOG
const now = '2026-12-01T08:00:00.000Z'
const DEFAULT_RULES = [
  { id: 'copy', name: 'Copy fixes', enabled: true, instruction: 'Explicit requests to correct a typo, wording, punctuation or existing translation. Preserve product promises and business meaning.' },
  { id: 'visual', name: 'Visual fixes', enabled: true, instruction: 'Explicit implementation requests for local spacing, alignment, overflow or styling.' },
]
const blocks = {
  policy: { value: { rules: DEFAULT_RULES, sources: { github: { allowed: [{ id: 'octocat' }], admission: {} } } }, revision: 2 },
  eval: { value: { mode: 'observe', timeoutSeconds: 120, model: null }, revision: 1 },
  executor: { value: { model: null, maxWorkers: 3, directory: '', prepare: '', blockedCommands: [] }, revision: 3 },
}
const sources = {
  github: { value: { enabled: true, config: { repository: 'acme/widgets', cli: '/home/me/.local/bin/gh-agent', observeIssues: false,
    observePulls: false, observeComments: false, observeCi: false } }, revision: 4 },
  feishu: { value: { enabled: true, config: { cli: '/home/me/.local/bin/lark-bot', chats: [], directMessages: true, otherChats: 'none' } },
    revision: 1 },
}
let prompts = { revision: 7, config: { sections: {}, skills: {} } }

const routes = {
  'GET state': () => ({ setup: { problem: null }, load: { running: 3, queued: 2, maxWorkers: 3 }, masterId: 'main', paused: false,
    health: { runtime: { state: 'ready', at: now }, github: { state: 'ready', detail: '12 notifications', at: now },
      feishu: { state: 'error', detail: 'lark-bot exited with code 1', at: now } } }),
  'GET settings': () => ({ policyVersion: 'v-mock', blocks,
    sources: Object.entries(sources).map(([id, block]) => ({ id, kind: id, ...block })) }),
  'GET sources': () => [
    { id: 'github', installed: true, enabled: true, state: 'running', stats: { received: 8, filtered: 0, lastAt: now }, filtered: [], dropped: [] },
    { id: 'feishu', installed: true, enabled: true, state: 'running', stats: { received: 3, filtered: 1, lastAt: now }, dropped: [],
      filtered: [{ id: 'feishu:om_sample', at: now, actor: { id: 'ou_sample' }, preview: '帮我看看这个报错', reason: 'chat_not_listened' }] },
  ],
  'GET prompts': () => ({ current: prompts, defaultChanged: ['runtime/policy'] }),
}

function write(method, path, body) {
  if (log) appendFileSync(log, JSON.stringify({ method, path, body }) + '\n')
}
function save(target, body) {
  if (body?.revision !== target.revision) return [409, { error: 'The settings changed since you read them' }]
  target.value = body.value
  target.revision += 1
  return [200, { revision: target.revision, restarting: false }]
}

createServer((req, res) => {
  let raw = ''
  req.on('data', chunk => { raw += chunk })
  req.on('end', () => {
    const reply = (status, value) => { res.writeHead(status, { 'content-type': 'application/json' }); res.end(JSON.stringify(value)) }
    if (req.headers['x-orchestrator-request'] !== '1') return reply(403, { error: 'Missing x-orchestrator-request header' })
    const path = new URL(req.url, 'http://localhost').pathname.replace(/^\/orchestrator\/api\//, '')
    const key = `${req.method} ${path}`
    if (routes[key]) return reply(200, routes[key]())
    let body
    try { body = raw ? JSON.parse(raw) : undefined } catch { return reply(400, { error: 'Invalid JSON' }) }
    let match
    if (req.method === 'PUT' && (match = path.match(/^settings\/(policy|eval|executor)$/))) {
      write('PUT', path, body); return reply(...save(blocks[match[1]], body))
    }
    if (req.method === 'PUT' && (match = path.match(/^settings\/source:([a-z][a-z0-9-]*)$/))) {
      if (!sources[match[1]]) return reply(404, { error: 'Source kind not installed' })
      write('PUT', path, body); return reply(...save(sources[match[1]], body))
    }
    if (key === 'PUT prompts') {
      if (body?.baseRevision !== prompts.revision) return reply(409, { error: 'The prompts changed since you read them' })
      write('PUT', path, body)
      prompts = { revision: prompts.revision + 1, config: body.config }
      return reply(200, { revision: prompts.revision, context_delivery: 'none' })
    }
    if (req.method === 'POST' && (match = path.match(/^tickets\/([^/]+)\/(retry|stop)$/))) {
      write('POST', path, body); return reply(200, match[2] === 'retry' ? { retried: true } : { stopped: true })
    }
    return reply(404, { error: `No route ${key}` })
  })
}).listen(port, '127.0.0.1', () => console.log(`mock management API on http://127.0.0.1:${port}/orchestrator/api`))
