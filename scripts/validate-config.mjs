// Validate this repository's JSON settings blocks with the prototype's own schemas.
//
// Usage: node --experimental-transform-types scripts/validate-config.mjs --prototype <checkout> [--policy <file>]...
//   Without --policy it checks every policy and source block of the repository (what CI runs):
//   - ch07/policy/full-policy.json and solutions/ch07-policy-draft/policy-draft.json, as whole policy blocks;
//   - each ch07/policy/fragments/*.json merged into the default policy the way merge-policy.sh merges it;
//   - the default rules copied into full-policy.json against the prototype's defaults (they must match exactly);
//   - ch06/6.3-feishu/source-feishu.json against the Feishu kind's configuration schema.
// Placeholders of the book (<operator-login>, …) are replaced by sample values before parsing.
// Needs Node 22.19+ (the prototype's own requirement) for --experimental-transform-types.
import { readFileSync, readdirSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'

const args = process.argv.slice(2)
const at = name => { const i = args.indexOf(name); return i >= 0 ? args[i + 1] : undefined }
const prototype = at('--prototype')
if (!prototype) { console.error('usage: validate-config.mjs --prototype <checkout> [--policy <file>]...'); process.exit(2) }
const root = resolve(import.meta.dirname, '..')
const load = path => import(pathToFileURL(join(resolve(prototype), path)).href)

const { PolicyConfigSchema } = await load('src/policy.ts')
const { SourceRegistry } = await load('src/sources/registry.ts')
const { githubKind } = await load('src/sources/github.ts')
const { feishuKind } = await load('src/sources/feishu.ts')
const registry = new SourceRegistry(() => ({}))
registry.register(githubKind)
registry.register(feishuKind)

const SAMPLE = { '<operator-login>': 'octocat', 'oc_…': 'oc_sample', '"…"': '"Sample chat"' }
const read = path => {
  let text = readFileSync(path, 'utf8')
  for (const [from, to] of Object.entries(SAMPLE)) text = text.split(from).join(to)
  return JSON.parse(text)
}
const isObject = value => value && typeof value === 'object' && !Array.isArray(value)
const deepMerge = (base, add) => {
  if (!isObject(base) || !isObject(add)) return add
  const out = { ...base }
  for (const [key, value] of Object.entries(add)) out[key] = key in base ? deepMerge(base[key], value) : value
  return out
}
/** The merge of merge-policy.sh: rules by id, everything else deeply, arrays replaced. */
const mergePolicy = (base, fragment) => {
  const { rules = [], ...rest } = fragment
  const merged = deepMerge(base, rest)
  merged.rules = [...base.rules]
  for (const rule of rules) {
    const i = merged.rules.findIndex(item => item.id === rule.id)
    if (i >= 0) merged.rules[i] = rule; else merged.rules.push(rule)
  }
  return merged
}

let failures = 0
const check = (label, run) => {
  try { run(); console.log(`ok   ${label}`) } catch (error) { failures++; console.log(`FAIL ${label}\n     ${String(error.message ?? error).split('\n').join('\n     ')}`) }
}
const policy = value => { const parsed = PolicyConfigSchema.parse(value); registry.validatePolicy(parsed.sources); return parsed }

const explicit = args.flatMap((arg, i) => arg === '--policy' ? [args[i + 1]] : [])
if (explicit.length) {
  for (const file of explicit) check(file, () => policy(read(file)))
} else {
  const defaults = PolicyConfigSchema.parse({})
  for (const file of ['ch07/policy/full-policy.json', 'solutions/ch07-policy-draft/policy-draft.json']) {
    check(file, () => policy(read(join(root, file))))
  }
  check('ch07/policy/full-policy.json keeps the default rules word for word', () => {
    const full = read(join(root, 'ch07/policy/full-policy.json'))
    for (const rule of defaults.rules) {
      const copy = full.rules.find(item => item.id === rule.id)
      if (JSON.stringify(copy) !== JSON.stringify(rule)) throw new Error(`rule ${rule.id} differs from the prototype's default`)
    }
  })
  const dir = join(root, 'ch07/policy/fragments')
  for (const name of readdirSync(dir).filter(name => name.endsWith('.json')).sort()) {
    check(`ch07/policy/fragments/${name} merged into the default policy`, () => policy(mergePolicy(defaults, read(join(dir, name)))))
  }
  check('ch06/6.3-feishu/source-feishu.json', () => {
    const block = read(join(root, 'ch06/6.3-feishu/source-feishu.json'))
    if (typeof block.enabled !== 'boolean') throw new Error('enabled must be true or false')
    feishuKind.schema.parse(block.config)
  })
}
process.exit(failures ? 1 : 0)
