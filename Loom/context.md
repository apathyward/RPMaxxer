# Loom/

`Loom.lua` is the shared translation engine every voice calls into. Pure Lua 5.1 with no WoW API
calls, which is what makes it runnable under plain `lua5.1` outside the game (see `tests/run.lua`).

## Key pieces
- `ns.AddLexicon(list)` / `ns.AddFixes(list)` — voice-agnostic rule lists registered by
  `Lexicon/*.lua` files; compiled lazily and shared by every voice.
- `E.Compile(list)` — buckets `{from, to}` rules by the first word of `from` (lowercased) into
  `c.by[word1]`, sorted longest-phrase-first within a bucket. This is why a more specific two-word
  rule and a shorter one-word rule that's a prefix of it don't double up as long as both are
  present as explicit entries — the tokenizer matches the longest rule it can at each position.
- `E.Apply(text, compiled)` — walks the tokenized text applying compiled rules. A rule's `to` can
  be a literal string, an array of random choices, or a function (called with the matched source
  text); an array entry can itself be a function. A rule flagged `obj = true` (set from
  `semantics.verbs` entries with `obj = true`, see `Loom/Pipeline.lua`'s `verbRules`) may put a
  literal `{obj}` placeholder in its `to` text: if a recognized personal-pronoun object
  (you/him/her/them/us/me/it/thee) immediately follows the matched verb, its own voice-specific
  form is spliced into the placeholder and the pronoun token is consumed, so a separable phrasal
  verb reads "patch you up" instead of the ungrammatical "patch up you" a plain trailing-append
  would produce. If no such pronoun follows (bare verb, or a full noun-phrase object like "heal
  the wounded soldier"), the placeholder collapses away and the original words after the verb are
  left untouched. **Always put `{obj}` at the very end of the `to` text, or immediately before a
  single trailing particle** ("patch {obj} up") — never in the middle followed by more words
  ("slip {obj} a quick patch"), since the collapsed (no-pronoun) form still has to read correctly
  when a full noun-phrase object trails naturally after it. **Even when `{obj}` sits right before
  a single trailing particle, check that the particle's meaning survives with the object
  collapsed away or trailing after it** - "patch up"/"back up"/"finish off" all keep their core
  meaning as bare phrases, but a resultative particle like "clear" in "pull {obj} clear" does NOT:
  "I will pull clear." reads as retreating, not rescuing someone, and "pull clear the wounded
  soldier." is ungrammatical word order regardless (natural English needs "pull the wounded
  soldier clear", object before the particle, no exceptions) - found in `Voices/Warrior.lua`'s
  rescue/save entries, fixed by dropping the particle construction for a plain single-word verb
  (`extract`/`retrieve`) instead, which needs no `{obj}` at all since a bare word swap never
  displaces the words that already follow it in the source sentence.
- **Dangling trailing preposition (`obj = true` without a literal `{obj}`)**: many transitive verbs
  were migrated as a `to` phrase that simply ends in a bare preposition and relies on the source
  sentence's own object to trail naturally after it (e.g. `defend -> "hold the line for"`, so
  "I will defend you." becomes "I will hold the line for you."). This reads fine when a pronoun or
  a full noun-phrase object follows, but is ungrammatical when there is no object at all - a
  perfectly common, grammatical English sentence ("I will defend.") comes out "I will hold the
  line for." with nothing to attach to. `E.Apply` fixes this automatically for any rule with
  `obj = true` set, with NO `{obj}` placeholder required: when nothing at all follows the match
  (true end of clause - not a pronoun, not a noun phrase), it strips a single recognized trailing
  preposition word (to/for/on/upon/unto/into/at/with/toward(s)/against/of - see
  `TRAILING_PREPOSITIONS` near `OBJECT_PRONOUNS`) immediately before the end of `to`, so it becomes
  "I will hold the line." instead. When a pronoun or full noun phrase genuinely follows, the
  preposition is left alone (it's needed). **Only set `obj = true` on verbs that are genuinely
  transitive in English** - don't set it on an intransitive idiom that already reads fine bare and
  just happens to end in a preposition-shaped word (`wait -> "haud on"`, `continue -> "press on"` -
  these are complete sentences as-is and must NOT get `obj = true`, since that would incorrectly
  strip "on" from a legitimate idiom if a different rule rewrite ever made it collide with the
  preposition list). This check is additive to (and independent of) the `{obj}` splice above: a
  rule can use either `obj = true` alone (bare-trailing-preposition verbs, no reordering needed) or
  `obj = true` with a literal `{obj}` placeholder (phrasal/separable verbs needing reordering) -
  both benefit from the dangling-preposition strip.
- `E.MatchCase(src, to)` — case-preservation helper (ALL-CAPS / Capitalized / as-is). Reuse this
  instead of writing bespoke case logic (see `Voices/Dwarf.lua`'s target-gender address swap).
- `E.LowerFirst(s)` — lowercases the first letter of a string *unless* the sentence's first word is
  the standalone pronoun "I". Use this (not a raw `s:sub(1,1):lower()`) whenever a voice lowercases
  the start of a clause after stitching a preface onto it, so "I" doesn't get mangled into a stray
  "i" (see Paladin.lua/Shaman.lua/DruidClass.lua).
- `E.Everyday(voice, trigger, ctx)` — short-chat-phrase lookup against a voice's `everyday` table,
  including the lexicon's neutral synonyms of common triggers (ty/brb/gg/...).
- `E.Speak(voiceName, level, text, maxLen, opts)` — the actual public entry point called by
  `Chat/Intercept.lua`. Builds the `ctx` table passed to a voice's `translate()` (includes `ic`,
  `name`, `extras`, and `targetGender`), truncates to `maxLen` bytes, and returns the final string.
- `E.GlossRacials(text)` / `opts.racialGloss` — when the player opts in (`Data/Settings.lua`'s
  `d.racialGloss`, off by default), appends a plain-English parenthetical right after an
  in-universe saying like "Lok'tar ogar" so the rest of the line still reads naturally past the
  closing paren. Uses the same stash-and-placeholder technique as `E.Protect`/`E.Restore` and
  matches the glossary longest-phrase-first so a short entry ("Lok'tar") can't also fire inside a
  longer one it's a prefix of ("Lok'tar ogar"). Applied in `E.Speak` after `E.Restore`, at every
  return point.

## Editing guidance
Changes here affect every voice at once — prefer putting voice-specific wording in `Voices/` and
only touch `Loom.lua` for genuinely shared mechanics (as with the `E.LowerFirst` helper, added once
and reused by three voices that had copy-pasted the same buggy inline lowercasing).

## Personality voices on the Pipeline (`meta.kind == "personality"`)
A personality (Flirty, Aggressive, ...) is picked as the main voice and replaces race/class (the UI no longer
layers it, so `.overlay` and `.everyday` are derived but currently unused; layering was designed as: a tone-only
overlay on top of whatever race/class/form voice is actually selected (see `ns.RegisterVoice`'s
`.everyday`/`.overlay` fields and `E.Speak` in `Loom.lua`)). `ns.RegisterVoiceV2` derives both of
those automatically from the blueprint's `pragmatics.intents` when `meta.kind == "personality"` -
no extra fields needed:
- `.everyday` — every `mode == "replace"` intent's triggers/phrases, compiled the same whole-
  clause-only way `E.Everyday` compiles a legacy voice's table, resolved at the voice's first
  declared level (this lookup runs before the base voice's own level is known).
- `.overlay` — runs only the cadence/pragmatics stage (punctuation shaping, cooldown-gated
  prefix/suffix flavor lines) over text the base voice already translated; no vocabulary swap, so
  it can never fight with the base voice's own word choices. Sentence-type-gated flavor lines
  (the old hand-written `sentenceStyles`/opener arrays) are just `pragmatics.intents` entries with
  `mode = "prefix"`/`"suffix"` and a `sentenceTypes` filter, same mechanism every other voice uses
  for its own cooldown-gated flavor (see `Voices/Dwarf.lua`'s `flavorOpener`/`flavorCloser`).
- A personality voice still needs `semantics.phrases` (and, rarely, `syntax`) for its own vocabulary
  when picked as the *main* voice; that part works exactly like any other Pipeline voice.
- Pick trigger words defensively: several are pre-renamed by the shared global lexicon before any
  voice ever sees them (`Lexicon/Texting.lua`: hello/hi -> "greetings", hey/yo -> "ho", bye/goodbye
  -> "farewell", yes -> "aye", sorry -> "my apologies", okay/ok -> "very well" ...) - list both the
  raw and the post-lexicon canonical form as triggers, the same defensive convention already used
  in `Voices/Dwarf.lua`/`Voices/Troll.lua`.

- Edge remarks: after the whole-remark check, `stageEdgeRemarks` (Pipeline.lua) swaps a leading/trailing clause that matches a social intent (greeting/thanks/apology/welcome/congrats/goodluck/parting, `EDGE_INTENTS`) for a stashed voice phrase; the rest of the message is translated normally.
