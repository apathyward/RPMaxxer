Drop openers and closers functionality. Keep for later
Look for more fake feeling stuff

Focus on
Morphology
Syntax
High frequency semantics
Phonology/orthography
Pragmatics

Repurpose openers and closers as intent. Greeting parting agreement warning battlecry thanks apology. More suggestions? As many as possible. 
Then replace phrases and statements sith the language specific response
Add a hard cooldoen or probability. Or 1 in 8 messages. 

Start with
Top 100 function words
Top 300 core verbs
20 clause patterns per voice
Route old openers and closers through intent triggers instead. 

Pipeline order
Shield symbols and slash commands,  overrides, mid sentence proper nouns
Normalise typo slang and dropped -g
Whole remark match BRB, swap it and stop
Clause and syntax patterns, reshape sentence structure 
Multi word phrases, longest first.  Night elf beats night
Morphology Nd single word semantics. Pronouns aux and core verbs
Phonology sound shifts run last
Check forms for exceptions to tidy pass and their specific approved types of exceptions
Tidy pass fix capitalization, articles, doubled spaces. Doubled punctuation

Density budget
Light target 20-30% of words touched
Heavy target 45-60%
Long sentences skip optional flavor Phonology tweaks

Punctuation and cadence
Languages have different needs. Slow talkers in lore need more commas between phrases or ...
Fast need less commas periods and more exclamation
Cold/undead - replace other punctuation with . Trim trailing filler
Some races can't use soft language and it needs to be stripped for lore accuracy. An orc won't say please

Ambiguous words
Back well right like run pull and more
Don't swap blindly. Do a 1 word look behind and ahead. 

Auto regular vervlb inflections
Fight fight fighting fought
Store root mapping for them and auto conjugate. Irregular verbs need manual entries. You can write these. 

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
