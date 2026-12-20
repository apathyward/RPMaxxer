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
  when a full noun-phrase object trails naturally after it.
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
