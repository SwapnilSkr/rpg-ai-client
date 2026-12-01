#!/usr/bin/env bun
/**
 * Fills app_pt.arb and app_es.arb for every key app_en.arb has and they lack.
 *
 *   bun run tool/l10n_translate.ts --dry          # no call; the plan and cost
 *   bun run tool/l10n_translate.ts --cap=0.10     # the real run (orchestrator)
 *
 * Contract: everlore-docs/phases/app-language.md §1.6. English is the source;
 * the model only writes words. Every answer is checked structurally against the
 * English message (same {placeholders}, same ICU plural/select shape, no
 * extra or missing keys); a failing item is asked once more, then left out and
 * listed. The ARBs are written with keys in the template's order. The key is
 * read from OPENROUTER_API_KEY in the environment only; nothing reads .env.
 */
import { existsSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'

const ROOT = join(dirname(import.meta.path), '..')
const dirArg = process.argv.find((a) => a.startsWith('--arb-dir='))
const ARB_DIR = dirArg ? dirArg.slice(10) : join(ROOT, 'lib', 'l10n')
const BATCH = 80
const MODEL = process.env.L10N_MODEL || 'deepseek/deepseek-v4.1-flash-1017'
// USD per million tokens; an estimate for the projection and the cap only.
const PRICE_IN = Number(process.env.L10N_PRICE_IN ?? 0.2)
const PRICE_OUT = Number(process.env.L10N_PRICE_OUT ?? 0.6)

const args = process.argv.slice(2)
const DRY = args.includes('--dry')
const capArg = args.find((a) => a.startsWith('--cap='))
const CAP = capArg ? Number(capArg.slice(6)) : 0.1
if (!Number.isFinite(CAP) || CAP <= 0) fail('--cap must be a positive number of dollars.')

type Arb = Record<string, unknown>

interface Lang {
  code: 'pt' | 'es'
  name: string
  variety: string
  /** Product words that are translated as ordinary words, per the glossary. */
  glossary: Record<string, string>
}

// Same wording as the server's reply-language registry, so the app and the
// stories speak one Portuguese and one Spanish.
const LANGS: Lang[] = [
  {
    code: 'pt',
    name: 'Portuguese',
    variety: 'Brazilian Portuguese: address the player as "você", never "tu" or its verb forms',
    glossary: {
      Realm: 'Reino', Realms: 'Reinos', Keepsakes: 'Lembranças', 'Lore Tome': 'Tomo do Saber',
      Forge: 'Forja', Echoes: 'Ecos', Ink: 'Tinta', 'Story Ink': 'Tinta',
    },
  },
  {
    code: 'es',
    name: 'Spanish',
    variety: 'neutral Latin American Spanish: "ustedes" for the plural, never "vosotros" or its verb forms; "tú" for the player',
    glossary: {
      Realm: 'Reino', Realms: 'Reinos', Keepsakes: 'Recuerdos', 'Lore Tome': 'Tomo del Saber',
      Forge: 'Forja', Echoes: 'Ecos', Ink: 'Tinta', 'Story Ink': 'Tinta',
    },
  },
]

const KEEP_AS_NAMES = 'Everlore, Noa, and every character, place and world name stay exactly as written.'

function fail(message: string): never {
  console.error(message)
  process.exit(1)
}

function readArb(path: string): Arb {
  if (!existsSync(path)) return {}
  return JSON.parse(readFileSync(path, 'utf8')) as Arb
}

const isMessageKey = (k: string) => !k.startsWith('@')

// ── ICU shape ───────────────────────────────────────────────────────────────

interface ArgShape {
  type: 'arg' | 'plural' | 'select'
  /** select branch names, which must match exactly; plurals only need `other`. */
  branches: string[]
}

/** The {placeholders} of a message and the shape of each ICU argument. */
function shapeOf(message: string): Map<string, ArgShape> | null {
  const shapes = new Map<string, ArgShape>()
  let ok = true

  const body = (s: string, from: number, until: string | null): number => {
    let i = from
    while (i < s.length) {
      const c = s[i]
      if (c === "'") {
        // ICU quoting: '' is a quote, 'x' escapes braces up to the next quote.
        if (s[i + 1] === "'") { i += 2; continue }
        const end = s.indexOf("'", i + 1)
        i = end < 0 ? s.length : end + 1
        continue
      }
      if (c === '}' && until !== null) return i
      if (c === '{') { i = arg(s, i); continue }
      i++
    }
    return i
  }

  const arg = (s: string, open: number): number => {
    const close = matchBrace(s, open)
    if (close < 0) { ok = false; return s.length }
    const inner = s.slice(open + 1, close)
    const parts = splitTop(inner, 2)
    const name = parts[0].trim()
    if (!/^[A-Za-z_]\w*$/.test(name)) { ok = false; return close + 1 }
    const kind = parts[1]?.trim()
    if (kind === 'plural' || kind === 'select' || kind === 'selectordinal') {
      const branches: string[] = []
      const rest = parts[2] ?? ''
      let i = 0
      while (i < rest.length) {
        while (i < rest.length && /\s/.test(rest[i])) i++
        if (i >= rest.length) break
        const keyStart = i
        while (i < rest.length && rest[i] !== '{' && !/\s/.test(rest[i])) i++
        const key = rest.slice(keyStart, i)
        while (i < rest.length && /\s/.test(rest[i])) i++
        if (rest[i] !== '{') { ok = false; break }
        const end = matchBrace(rest, i)
        if (end < 0) { ok = false; break }
        branches.push(key)
        body(rest.slice(i + 1, end) + '}', 0, '}')
        i = end + 1
      }
      const type = kind === 'select' ? 'select' : 'plural'
      shapes.set(name, { type, branches })
      if (!branches.includes('other')) ok = false
    } else if (!shapes.has(name)) {
      shapes.set(name, { type: 'arg', branches: [] })
    }
    return close + 1
  }

  body(message, 0, null)
  return ok ? shapes : null
}

function matchBrace(s: string, open: number): number {
  let depth = 0
  for (let i = open; i < s.length; i++) {
    if (s[i] === '{') depth++
    else if (s[i] === '}' && --depth === 0) return i
  }
  return -1
}

/** Splits `name, plural, one{..} other{..}` on its first `max` top-level commas. */
function splitTop(s: string, commas: number): string[] {
  const out: string[] = []
  let depth = 0
  let start = 0
  for (let i = 0; i < s.length && out.length < commas; i++) {
    if (s[i] === '{') depth++
    else if (s[i] === '}') depth--
    else if (s[i] === ',' && depth === 0) { out.push(s.slice(start, i)); start = i + 1 }
  }
  out.push(s.slice(start))
  return out
}

/** Why `translated` is not a faithful shape of `source`, or null when it is. */
export function shapeProblem(source: string, translated: unknown): string | null {
  if (typeof translated !== 'string' || !translated.trim()) return 'empty answer'
  const a = shapeOf(source)
  const b = shapeOf(translated)
  if (!a) return 'the English message is not valid ICU'
  if (!b) return 'not valid ICU (unbalanced braces or a plural without "other")'
  for (const [name, shape] of a) {
    const got = b.get(name)
    if (!got) return `missing {${name}}`
    if (got.type !== shape.type) return `{${name}} changed from ${shape.type} to ${got.type}`
    if (shape.type === 'select') {
      const want = [...shape.branches].sort().join('|')
      if ([...got.branches].sort().join('|') !== want) return `select {${name}} branches differ`
    }
  }
  for (const name of b.keys()) if (!a.has(name)) return `extra {${name}}`
  return null
}

// ── The plan ────────────────────────────────────────────────────────────────

const en = readArb(join(ARB_DIR, 'app_en.arb'))
if (!Object.keys(en).length) fail('lib/l10n/app_en.arb is missing or empty.')
const enKeys = Object.keys(en).filter(isMessageKey)

function describe(key: string): string {
  const meta = en[`@${key}`] as { description?: string } | undefined
  return meta?.description ?? ''
}

interface Plan { lang: Lang; arb: Arb; missing: string[]; extra: string[] }

const plans: Plan[] = LANGS.map((lang) => {
  const arb = readArb(join(ARB_DIR, `app_${lang.code}.arb`))
  const have = Object.keys(arb).filter(isMessageKey)
  return {
    lang,
    arb,
    missing: enKeys.filter((k) => typeof arb[k] !== 'string' || !(arb[k] as string).trim()),
    extra: have.filter((k) => !(k in en)),
  }
})

function systemPrompt(lang: Lang): string {
  const glossary = Object.entries(lang.glossary).map(([k, v]) => `${k} -> ${v}`).join('; ')
  return [
    `You translate the text of a mobile story-game app from English into ${lang.name} (${lang.variety}).`,
    'Keep the tone short, warm and natural for a game menu, not literal.',
    `Product words: ${glossary}. ${KEEP_AS_NAMES}`,
    'Keep every {placeholder} exactly as written, and keep ICU plural/select syntax valid: translate only the text inside the branches, keep the argument names, and keep the keyword "other" (use the plural forms the target language needs: one/other, plus many for Portuguese and Spanish when the number can be a million or more).',
    'Never mention AI, models or technical terms. Do not add or remove sentences.',
    'Answer with one JSON object mapping each given key to its translation. No other text.',
  ].join('\n')
}

function userPrompt(keys: string[]): string {
  const items = keys.map((k) => {
    const d = describe(k)
    return { key: k, english: en[k], ...(d ? { context: d } : {}) }
  })
  return JSON.stringify(items, null, 1)
}

const batchesOf = (keys: string[]) => {
  const out: string[][] = []
  for (let i = 0; i < keys.length; i += BATCH) out.push(keys.slice(i, i + BATCH))
  return out
}

// Rough tokens: 4 characters each. Output is about as long as the input.
const tokens = (text: string) => Math.ceil(text.length / 4)
const cost = (tin: number, tout: number) => (tin * PRICE_IN + tout * PRICE_OUT) / 1e6

function estimate(plan: Plan) {
  let tin = 0
  let tout = 0
  const batches = batchesOf(plan.missing)
  for (const keys of batches) {
    tin += tokens(systemPrompt(plan.lang)) + tokens(userPrompt(keys))
    tout += Math.ceil(tokens(keys.map((k) => String(en[k])).join('')) * 1.4) + keys.length * 8
  }
  return { batches: batches.length, tin, tout, usd: cost(tin, tout) }
}

// ── Model call ──────────────────────────────────────────────────────────────

let spent = 0

async function ask(lang: Lang, keys: string[]): Promise<Record<string, unknown>> {
  const apiKey = process.env.OPENROUTER_API_KEY
  if (!apiKey) fail('OPENROUTER_API_KEY is not set in the environment.')
  const sys = systemPrompt(lang)
  const usr = userPrompt(keys)
  const res = await fetch('https://openrouter.ai/api/v1/chat/completions', {
    method: 'POST',
    headers: { Authorization: `Bearer ${apiKey}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      model: MODEL,
      temperature: 0.2,
      response_format: { type: 'json_object' },
      messages: [{ role: 'system', content: sys }, { role: 'user', content: usr }],
    }),
  })
  if (!res.ok) throw new Error(`OpenRouter ${res.status}`)
  const data = (await res.json()) as {
    choices?: { message?: { content?: string } }[]
    usage?: { prompt_tokens?: number; completion_tokens?: number }
  }
  const tin = data.usage?.prompt_tokens ?? tokens(sys + usr)
  const content = data.choices?.[0]?.message?.content ?? ''
  spent += cost(tin, data.usage?.completion_tokens ?? tokens(content))
  const text = content.trim().replace(/^```(?:json)?\s*|\s*```$/g, '')
  const parsed = JSON.parse(text) as unknown
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) throw new Error('not an object')
  return parsed as Record<string, unknown>
}

function projectedBatchCost(lang: Lang, keys: string[]) {
  const tin = tokens(systemPrompt(lang)) + tokens(userPrompt(keys))
  const tout = Math.ceil(tokens(keys.map((k) => String(en[k])).join('')) * 1.4) + keys.length * 8
  return cost(tin, tout)
}

async function run(plan: Plan): Promise<{ done: Record<string, string>; left: string[]; stopped: boolean }> {
  const done: Record<string, string> = {}
  let left: string[] = []
  const attempt = async (keys: string[]): Promise<string[]> => {
    if (spent + projectedBatchCost(plan.lang, keys) > CAP) return keys
    let answer: Record<string, unknown> = {}
    try { answer = await ask(plan.lang, keys) } catch (e) { console.error(`  call failed: ${(e as Error).message}`) }
    const bad: string[] = []
    for (const k of keys) {
      const problem = shapeProblem(String(en[k]), answer[k])
      if (problem) { bad.push(k); console.error(`  ${plan.lang.code} ${k}: ${problem}`) } else done[k] = answer[k] as string
    }
    return bad
  }
  for (const keys of batchesOf(plan.missing)) {
    if (spent + projectedBatchCost(plan.lang, keys) > CAP) { left.push(...keys); continue }
    const bad = await attempt(keys)
    if (bad.length) left.push(...(await attempt(bad))) // one retry, then out
  }
  const stopped = left.some((k) => !(k in done)) && spent >= CAP * 0.8
  left = left.filter((k) => !(k in done))
  return { done, left, stopped }
}

function writeArb(plan: Plan, done: Record<string, string>) {
  const out: Arb = { '@@locale': plan.lang.code }
  for (const k of enKeys) {
    const v = typeof plan.arb[k] === 'string' && (plan.arb[k] as string).trim() ? plan.arb[k] : done[k]
    if (typeof v === 'string') out[k] = v
  }
  writeFileSync(join(ARB_DIR, `app_${plan.lang.code}.arb`), JSON.stringify(out, null, 2) + '\n')
}

// ── Main ────────────────────────────────────────────────────────────────────

async function main() {
  console.log(`l10n_translate  model=${MODEL}  batch=${BATCH}  cap=$${CAP.toFixed(2)}${DRY ? '  (dry run: no call is made)' : ''}`)
  console.log(`template: ${enKeys.length} keys`)
  let total = 0
  for (const plan of plans) {
    const e = estimate(plan)
    total += e.usd
    console.log(
      `  ${plan.lang.code}: ${plan.missing.length} missing, ${e.batches} batch(es), ~${e.tin} tokens in, ~${e.tout} out, ~$${e.usd.toFixed(4)}` +
        (plan.extra.length ? `, ${plan.extra.length} extra key(s) will be dropped: ${plan.extra.join(', ')}` : ''),
    )
    if (DRY && plan.missing.length) {
      const first = batchesOf(plan.missing)[0]
      console.log(`    first batch asks for: ${first.slice(0, 5).join(', ')}${first.length > 5 ? ', ...' : ''}`)
    }
  }
  console.log(`projected cost: ~$${total.toFixed(4)} (cap $${CAP.toFixed(2)})${total > CAP ? '  OVER THE CAP: the run would stop early' : ''}`)
  if (DRY) return

  const problems: string[] = []
  for (const plan of plans) {
    if (!plan.missing.length && !plan.extra.length) continue
    const { done, left } = await run(plan)
    writeArb(plan, done)
    console.log(`${plan.lang.code}: wrote ${Object.keys(done).length}, left out ${left.length}`)
    for (const k of left) problems.push(`${plan.lang.code}: ${k}`)
  }
  console.log(`spent ~$${spent.toFixed(4)}`)
  if (problems.length) {
    console.log('Left out (still missing; fix by hand or run again):')
    for (const p of problems) console.log(`  ${p}`)
    process.exitCode = 2
  }
}

if (import.meta.main) await main()
