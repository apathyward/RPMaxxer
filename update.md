# RPMaxxer — Loom Engine & Voice Architecture Upgrade Spec (Comprehensive)

## Context & Constraints
Before making any changes, read `context.md`, `Loom/context.md`, `Voices/context.md`, and `tests/context.md`.
- **Runtime:** Pure Lua 5.1 (WoW Forever, Interface 16001). Synchronous on chat send; keep typical execution under ~1ms.
- **Performance at Scale:** Because voices will hold **hundreds of verbs, phrases, and substitutions**, compile single-word lookups (morphology, auto-conjugated verbs, modifiers, guards) into **O(1) hash tables at load time** and tokenize messages once per pass rather than running hundreds of linear `string.gsub` loops per message.
- **Compatibility:** Preserve all `HordeICOnly` SavedVariables migration identifiers and existing `|c`/`|H` link shielding.
- **Validation:** Every change must pass `lua5.1 tests/run.lua` and `lua5.1 tests/samples.lua` (no new regressions).

## Goal
Upgrade RPMaxxer from a dictionary + random opener/closer translator into a **comprehensive, transfer-based 6-layer voice engine** that reshapes novel sentences naturally without relying on random openers/closers.

**Critical Requirement 1 — Explicit Extensibility:**
Every single layer, pipeline stage, intent bucket, accent level, and rule type MUST be **data-driven and open for expansion**. Do NOT hardcode race names, fixed enums, fixed accent levels (`light`/`heavy` only), or closed lists of clause patterns in `Loom/Loom.lua`. Adding a new voice, a new accent tier (e.g., `apothecary`), a new intent bucket, a new guard type, or a new pipeline pass in the future must require **zero** core engine rewrites.

**Critical Requirement 2 — Go Comprehensive (Floors, Not Caps):**
Do NOT be conservative with vocabulary, grammar, or pattern counts. All numbers listed below are **minimum targets**—generate **more** of every category wherever it improves naturalness, variety, and Azeroth lore coverage. Do not truncate lists or leave placeholders like `-- add more here`. Populate each voice thoroughly:
- **Core Verbs:** Target **300+ verbs** per voice (regular roots auto-conjugated to `-s/-ed/-ing` + explicit irregulars) covering everyday speech, movement, combat, healing, social interaction, trade, crafting, and dungeon/raid callouts.
- **Syntax / Clause Patterns:** **40–80+ patterns** per voice (questions, imperatives, suggestions, conditionals, hedging, complaints, time/location frames, combat callouts).
- **Multi-Word Phrases & Idioms:** **100–200+ phrases** per voice (sorted longest-first at load time).
- **Morphology:** Exhaustive coverage of pronouns, auxiliaries, modals, contractions, negatives, articles, prepositions, and determiners.
- **Modifiers (Adjectives & Adverbs):** **100–150+ high-frequency modifiers** per voice.
- **Neighbor-Word Guards:** **25–40+ ambiguous English/WoW words** guarded (`right`, `well`, `like`, `back`, `run`, `pull`, `tank`, `roll`, `drop`, `farm`, `pop`, `stack`, `split`, `wipe`, `kite`, `mark`, `sap`, `check`, `need`, `pass`, etc.).
- **Pragmatics (Intent Buckets):** **15–20+ intent buckets** (migrate all 55 existing lore phrases AND expand with additional lore-accurate variants per bucket).

---

## 1. Extensible Pipeline Order (`Loom/Loom.lua`)
Implement the translation pipeline as an **ordered, pluggable stage registry** (numeric priorities in steps of 10 so future stages can be inserted between them without renumbering):

| Priority | Stage | Responsibility |
| :--- | :--- | :--- |
| `10` | **Shield** | Protect `|c`/`|H` links, user custom overrides, and **mid-sentence capitalized proper nouns** (any capitalized word not at sentence start and not `"I"`). Support extensible shield matchers. |
| `20` | **Normalize** | Fix typos/slang (`im` -> `I'm`, `yall` -> `you all`, dropped `-g`) so all downstream layers see clean English. |
| `30` | **Pragmatics (Whole-Remark)** | If the entire message matches an intent bucket (e.g., standalone `brb`, `ty`, `hi`, `oom`), replace and **short-circuit** (skip grammar/word passes). |
| `40` | **Syntax (Clause Patterns)** | Reshape sentence/clause structure (`I think <X>`, `Can we <X>`) while English is still clean. |
| `50` | **Multi-Word Phrases** | Longest-first phrase swaps (ensures `"night elf"` always beats `"night"`). |
| `60` | **Morphology & Semantics** | O(1) lookup for function words + 300+ core verbs (with auto-conjugation) + modifiers, respecting **neighbor-word guards**. |
| `70` | **Phonology / Orthography** | Systematic sound/spelling shifts (`-ing` -> `-in'`, `th-` -> `d-`). Runs after lexical swaps so it accents newly introduced words too. |
| `80` | **Cadence & Pragmatics (Flavor)** | Punctuation/rhythm adjustments, softener stripping, and **cooldown-gated** intent flavor (replaces random openers/closers). |
| `90` | **Tidy & Unshield** | Restore shielded tokens, fix `a`/`an`, capitalization, doubled spaces, and doubled punctuation. |

---

## 2. Density Budget & Cooldowns (Engine-Level Controls)
- **Density Budget:** Having 300+ verbs and 100+ phrases gives massive *coverage* across any topic, while the **density budget** prevents *over-translating* any single sentence. Track the ratio of transformed words to total words per message. Each voice/level declares a target cap (e.g., `light = 0.30`, `heavy = 0.55`, extensible per level). Once a message hits its budget, skip optional/low-priority swaps so output stays readable and natural.
- **Pragmatic Cooldowns:** Track `lastFlavorTime` and `messagesSinceFlavor` in Loom state. Cap optional lore interjections (e.g., max 1 per 60s or 1 per 6 messages). Default random opener/closer chance to `0` on `light` and `0–0.05` on `heavy`.

---

## 3. Extensible Voice Blueprint Schema (`Voices/<Name>.lua`)
Every voice file should follow this declarative schema. All sub-tables are **optional** and **open-ended** (voices only define what they need, and new keys/tiers can be added freely):

```lua
return {
  meta = {
    id = "dwarf",
    tone = { "boisterous", "earthy", "direct" },
    -- Extensible accent tiers (light, heavy, apothecary, etc.)
    levels = {
      light = { densityCap = 0.30, randomFlavorChance = 0.00 },
      heavy = { densityCap = 0.55, randomFlavorChance = 0.05 },
    },
    contractions = "compress", -- "keep" | "expand" | "compress" | custom handler key
    extra = {}, -- Reserved for future voice-specific flags
  },

  -- LAYER 1: Morphology (Exhaustive function words — ~50% of all chat)
  -- Entries can be strings, tables of variants (for variety), or { light = ..., heavy = ... }
  morphology = {
    pronouns     = {},
    auxiliaries  = {},
    modals       = {},
    negatives    = {},
    articles     = {},
    prepositions = {},
    determiners  = {},
  },

  -- LAYER 2: Syntax (Target: 40–80+ clause & sentence patterns per voice)
  -- Open-ended ordered array; supports captures and optional minLevel / sentenceType filters.
  syntax = {
    -- { pattern = "^I think (.+)", replace = "I reckon %1", minLevel = "light" },
  },

  -- LAYER 3: Semantics (Target: 300+ verbs, 100–150+ modifiers, 100–200+ phrases, 25–40+ guards)
  semantics = {
    -- Regular verbs: engine auto-generates -s, -ed, -ing at load time into an O(1) lookup table
    verbs = {
      -- { root = "help", to = "aid", regular = true }
      -- { root = "go", to = "march", forms = { past = "marched", ing = "marching" } }
    },
    modifiers = {}, -- High-frequency adjectives & adverbs (support variant arrays for variety)
    phrases   = {}, -- Multi-word idioms & expressions (auto-sorted longest-first at load time)

    -- Neighbor-word guards: prevent ambiguous words from misfiring.
    -- Extensible: supports `after`, `before`, `notAfter`, `notBefore`, `atStart`, `atEnd`.
    guards = {
      -- { word = "right", to = "true", after = { "be", "is", "are", "you're" }, notAfter = { "turn", "go", "the" } },
    },
  },

  -- LAYER 4: Phonology / Orthography (Systematic sound shifts)
  phonology = {
    rules = {
      -- { match = "ing$", replace = "in'", minLevel = "light", minWordLen = 5 },
    },
    exclude = {
      -- Words or patterns phonology must never touch
    },
  },

  -- LAYER 5: Cadence & Punctuation
  cadence = {
    stripSofteners = {},
    punctuation = {}, -- e.g., exclamation, commaPause, dash
    maxWords = nil,
  },

  -- LAYER 6: Pragmatics (Target: 15–20+ intent buckets; migrate & expand all 55 existing phrases)
  pragmatics = {
    cooldownSeconds = 60,
    cooldownMessages = 6,
    intents = {
      greeting     = { triggers = { "hi", "hey", "hello", "yo" }, mode = "replace", phrases = {} },
      parting      = { triggers = { "bye", "cya", "gn", "g2g" },  mode = "replace", phrases = {} },
      agreement    = { triggers = { "yes", "ok", "sure", "k" },   mode = "replace", phrases = {} },
      disagreement = { triggers = { "no", "nope", "nah" },        mode = "replace", phrases = {} },
      thanks       = { triggers = { "ty", "thanks", "thx" },      mode = "replace", phrases = {} },
      apology      = { triggers = { "sorry", "mb", "oops" },      mode = "replace", phrases = {} },
      warning      = { triggers = { "careful", "watch out", "inc", "pat" }, mode = "prefix", phrases = {} },
      battlecry    = { triggers = { "!" }, requiresCombatVerb = true, mode = "suffix", phrases = {} },
      victory      = { triggers = { "gg", "wp", "grats", "gz" },  mode = "replace", phrases = {} },
      waiting      = { triggers = { "brb", "afk", "sec", "hold on" }, mode = "replace", phrases = {} },
      resources    = { triggers = { "oom", "need mana", "heal me" }, mode = "replace", phrases = {} },
      -- Expand freely with additional buckets (loot, wipe, praise, taunt, tavern, confusion, etc.)
    },
  },

  -- Optional extension hook for bespoke voice behavior (e.g., Bear, Cold, Undead)
  hooks = {},
}
```

---

## Progress Tracker & Process Conventions (living section — update as work proceeds)

**Read this section first for current status.** Full engine/feature detail lives in `Loom/context.md`;
full per-voice migration/thematic guidance lives in `Voices/context.md`. This section is just the
up-to-date checklist + the working conventions discovered along the way, so a fresh agent or session
can get oriented in one read instead of re-deriving process from scratch.

### Migration status (V1 dictionary/translate() -> V2 `ns.RegisterVoiceV2` Loom Pipeline)
Done (migrated + thematic-fluency audit complete, full vocabulary calibrated to lore personality):
Dwarf, Troll, Tauren, Human, Gnome, NightElf, Orc, Skyborne, Hunter, Paladin, Warrior, Rogue,
Priest, Shaman, Mage, Warlock, DruidClass, Undead (5 levels), Cat, Walrus, Bear (form voices need only light grammar). (All 7 races' full-vocabulary audits complete.)

Not yet migrated (still V1 dictionary style): the remaining 12 voices (animal Forms:
Chicken/GhostWolf; Personalities: Flirty/Aggressive/Cutesy/Hype/Gloomy/Chaotic/
Paranoid/Warm/Cold). Next batch: Chicken + GhostWolf.

**Handoff / lessons for a fresh session:**
- Chicken + GhostWolf agents were in flight (uncommitted edits to their own Voices files); verify with
  loadfile, shapecheck, selftest, probes, `tests/run.lua`, `tests/samples.lua`, then commit path-scoped.
- allLower form voices: `hooks.postTranslate` must lowercase stashed capitalised words
  (`for i,v in ipairs(ctx.saved or {}) do if v:find("^%u[%a']*$") then ctx.saved[i]=v:lower() end end`);
  see Bear/Walrus. Form voices (Bear etc.) need only light grammar strictness.
- Never put an edit and a test run in the same parallel tool batch (test can run before the edit lands).
- Remaining order: Chicken/GhostWolf, then the 9 V1 personalities, then the 7 new ones, then the
  probe-quality pass + full re-verification (see the deferred item under the probe tool below).
- Spawn agents in pairs with the pre-authorized, plain-single-command, own-file-only rules above.

**Post-migration backlog (do AFTER all voices are on V2 — not before):**
1. Build the 7 new personalities (see Queued section above) and add their `.toc` lines.
2. Probe-quality pass: improve `tests/probes.lua` (10+ strong probes per category, smarter flags for
   mangled jargon, dropped objects, changed meaning), then re-verify ALL voices against it, then fix.
3. Update `Voices/context.md` / `Loom/context.md` (still lists some voices as unmigrated; document
   `tests/probes.lua`, `tests/shapecheck.lua`, the allLower stash lowercase rule).
4. Engine fixes noted by agents: `E.Speak` should lowercase allLower output AFTER restoring the stash
   (removes the per-voice workaround); `RegisterVoiceV2` should pass `levelNotes` through (Undead sets
   it manually); `tests/selftest.lua` should accept custom sentences at every level (it only does
   light/heavy, so Undead's apothecary/scourge/lich rely on probes); confirm the pipeline applies
   nicknames (Cat dropped its V1 `E.Nicknames` call); lich should skip nicknames as in V1.
5. Known open voice issues: Undead "I will farm it" stays "gather it"; heavy "It's 3 o'clock" ->
   "It 3 o'clock"; Walrus/Chicken "angry" -> "an wrathful" (Lexicon), "tank" -> "shield-bearer" is not
   restorable (hyphen defeats matching), "hello/hi there" two-word rules not matching.
6. Shared-Lexicon cleanup: audit remaining pre-renames that break grammar (heal -> "channel healing",
   pull, guys, etc.) once at the Lexicon level instead of per voice.
7. Final: full regression (`tests/run.lua`, `tests/samples.lua`, shapecheck over everything), then
   finish PR #13 (check for a PR template first) and update docs/changelog.

**Lesson (Warlock/DruidClass):** guards are subject to the per-sentence density budget and can be
skipped on short sentences, so for Lexicon pre-rename restores (steed->mount, gather->farm,
astride->mounted) add deterministic two-word `phrases` entries ("must steed"->"must mount",
"the gather"->"the farm") in addition to guards.

**Queued — new personality voices (no V1 file exists yet; must be created from scratch, not
migrated)**, to be added to the migration batch queue after the existing unmigrated voices above
are done, unless reprioritized:
- **Gangster/rapper** — braggadocio, boastful, rhythmic slang register.
- **Corporate** — board-meeting speak, buzzword-heavy, overly formal business jargon.
- **Noble** — condescending, overly formal, aristocratic disdain.
- **Prophet** — cryptic, mystic, speaks in omens/prophecies/metaphors.
- **Veteran** — grizzled, short clipped sentences, world-weary, constantly compares the current
  fight to past wars.
- **Actor** — over-the-top theatrical, turns every minor trash pull into a five-act tragedy,
  Shakespearean/archaic language, dramatic asides.
- **Detached Scholar** — treats every situation as an experiment, makes clinical/academic
  observations, analytical and emotionally detached register.

Since these have no existing V1 file to mine for established personality/vocabulary, each one needs
a full personality spec worked out (voice/tone, sample everyday replies, greetings, flavor
flourishes) before it can be handed to a background agent to build as a new V2 voice directly —
unlike the migration-from-V1 agents, there is no "read the old file" step, so the agent prompt must
supply the full personality brief itself. Wiring a new personality voice in requires only: (1)
create `Voices/<Name>.lua` with `ns.RegisterVoiceV2({ meta = { kind = "personality", ... } })`, (2)
add one `Voices\<Name>.lua` line to `RPMaxxer.toc` — the personality dropdown in
`Interface/Panel.lua` already iterates `ns.voices` dynamically by `kind == "personality"`, so no
other code changes are needed.

### Established process conventions
- **Batches of 6, run as 3 pairs of 2 concurrent background agents.** Each agent is scoped to exactly
  one voice file and told explicitly not to touch any other file, including via `git checkout`/`stash`/
  `reset` run on anything broader than its own file (background agents share one git working
  directory, so a careless broad revert in one agent can destroy a sibling agent's uncommitted work —
  this has happened once; scope every git operation to the single file).
- **Mandatory exit review before committing**: after each pair finishes, the orchestrator independently
  re-verifies (loadfile, `tests/selftest.lua <voice>` plus manual bare/pronoun/full-noun-phrase probe
  sentences, full `tests/run.lua` + `tests/samples.lua` regression) rather than trusting the agent's
  own report alone — this has repeatedly caught bugs the agent's own testing missed.
- **Resolve flagged issues immediately**, before moving on to the next batch, rather than batching
  fixes for later.
- Use `tests/selftest.lua <voicekey> [extra sentences...]` as the standard reusable verification tool
  (not a one-off throwaway script per agent) — extra CLI-arg sentences are the way to probe the
  bare/pronoun/full-NP shapes of a specific verb.
- Every voice's **entire vocabulary** (verbs, modifiers, guards, pragmatics/everyday replies,
  nicknames) must reflect its established lore personality at its own calibrated fluency/flavor
  point — not just the heal/bandage verbs. See `Voices/context.md` for the per-voice calibration
  examples (Orc rough/blunt, Paladin elevated/arrogant, Priest devotional, Warrior blunt, Shaman
  elemental/ancestral, Mage arcane/scholarly) and apply the same rigor to every future voice.
- A `semantics.verbs` entry whose `to` text ends in a bare trailing preposition and is genuinely
  transitive needs `obj = true` (no literal `{obj}` placeholder required) so `E.Apply` can strip the
  dangling preposition when nothing follows the verb at all — see `Loom/context.md`'s "dangling
  trailing preposition" entry. Never set `obj = true` on an intransitive idiom that already reads
  fine bare (e.g. "wait"->"haud on").
- **Standard probe tool: `tests/probes.lua <voicekey> [rp|social|slang|verbshape|traps|combat|group|world|edge] [--flag-only]`**
  — a categorized corpus of realistic roleplay/MMO chat (in-character speech, everyday replies,
  internet/gaming slang, one verb in bare/pronoun/NP/passive/past/-ing shapes, known word-sense and
  Lexicon-rename traps, punctuation/link/length edge cases) run through EVERY level the voice
  declares, auto-flagging doubled words, dangling prepositions, "a <vowel>", double punctuation and
  known-bad fragments ("steed my", "the gather", "astride his", "glade the", "bore the burden the").
  Agents must run it (full, not just --flag-only, so they can eyeball flavor) in addition to
  shapecheck/selftest. When a new bug class is found, add a line to its category instead of
  inventing a one-off probe. Unchanged output is counted, not flagged (light is intentionally
  sparse), but a voice with a very high unchanged count deserves a flavor review.
- **Probe/test quality pass (deferred):** once every voice (incl. the 7 new personalities) is on V2,
  (1) improve `tests/probes.lua` itself — grow each category toward high-quality coverage and add
  smarter flags (jargon mangled, objects dropped, meaning changed) — then (2) re-verify ALL voices
  against it. Do NOT re-verify finished voices before then. Shared-Lexicon fixes already made:
  melee/ranged left as jargon; "mount my/the.." -> "ride ..", "mount up" -> "saddle up",
  "mounted his.." -> "climbed upon ..", "park the.." -> "leave the..", "a/the/my farm" kept,
  "carried the.." kept; "pull the X" voice rules now end in a preposition ("draw their attention to").
- Use `tests/shapecheck.lua <voicekey> [--flag-only] [--level light|heavy]` as the standard
  full-vocabulary checker — introspects a V2 voice's own blueprint for its real, current verb-root
  list and runs every root through bare/pronoun/full-noun-phrase shapes at every declared level,
  auto-flagging dangling prepositions, missing object connectors, and doubled words. Agents must
  use this and `tests/selftest.lua` instead of writing their own one-off throwaway test/check
  scripts, and must never create scratch/temp files anywhere (not in the repo, not in `/tmp`) to do
  this kind of verification — everything needed is printed straight to stdout by the two standard
  tools. **This ban covers inline/heredoc scripts too, not just separate files** — an agent piping
  a multi-line Lua snippet into `lua5.1` via `lua5.1 - <<EOF ... EOF` (e.g. to stub the WoW API
  and walk a voice's compiled blueprint looking for collisions) is the same anti-pattern as writing
  a `.lua` file to disk and must not happen either; it trips the platform's own "one-off checker
  script conflicts with the standard-checks instruction" permission dialog and blocks the user for
  no reason (caught live during the DruidClass migration). If `shapecheck.lua`+`selftest.lua`
  genuinely can't answer a verification question an agent needs, the agent should say so in its
  report rather than writing throwaway code to work around it. **This ban is only about
  agent-written ad-hoc scripts** — it never applies to the repo's own existing standard test
  runners, `tests/run.lua` and `tests/samples.lua` (the full-regression pair), which every agent
  must still run as part of full verification alongside `shapecheck.lua`/`selftest.lua`; a
  corrective message narrowing an agent to "only shapecheck+selftest" wording previously caused an
  agent to needlessly ask permission to run `tests/run.lua` too — be explicit that the standard
  runners are always allowed when writing or correcting a prompt. Some shapecheck flags are
  expected false positives for genuinely intransitive idioms (e.g. "wait"->"haud on", "dismount"/"smith" not
  taking a person object) — use judgment, don't blindly rewrite every flag.
- **Every background-agent prompt must pre-authorize its expected actions up front** (running any
  `lua5.1` test command, editing its one assigned voice file, running git scoped to that file) so
  the agent never has to pause mid-task to ask the user for routine permission — that pausing is
  exactly the babysitting this whole batching workflow exists to avoid. Only a genuine judgment
  call outside what was pre-authorized should ever surface to the user, and the orchestrator should
  make that call itself wherever possible rather than leaving an agent blocked.
- **Every git command in an agent prompt must carry an explicit path argument scoped to its own
  voice file** (`git diff -- Voices/X.lua`, `git diff --stat -- Voices/X.lua`, `git checkout --
  Voices/X.lua`) — never a bare/unscoped form (`git diff`, `git status`, `git diff --stat` with no
  path, `git checkout .`, `git stash`, `git reset`, `git add -A`). A bare git command exceeds a
  single-file-scoped agent's declared authorization and triggers a permission prompt even when run
  alongside a properly-scoped one in the same shell invocation — so scope *every* git invocation,
  with no exceptions, not just the "main" one.
- **A single-token lookahead/lookbehind guard condition (`before`/`after`/`notBefore`/`notAfter`) is
  not always enough to disambiguate a word's part of speech** — an intervening filler word (a
  heavy-accent framing phrase between the modal and the verb; an adjective between a determiner and
  its noun) can slip past a one-word check. When the left-context side is unreliable, check the
  right-context side instead (e.g. a verb-slot word is reliably followed immediately by a
  determiner/pronoun opening its object noun phrase, whereas the same word used as a bare noun
  isn't followed by anything of the kind) — found and fixed in Gnome's "glade"/"park" collision
  guard this session.

