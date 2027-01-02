# Voices/

One file per voice. A voice is either a **race** (Orc, Troll, Tauren, Undead, Skyborne Elf, Human,
Dwarf, Gnome, Night Elf), a **class** (Warrior, Paladin, Hunter, Rogue, Priest, Shaman, Mage,
Warlock, and DruidClass.lua for "out of form" druid), a **form** (Bear, Cat, Walrus, Chicken,
GhostWolf), or a **personality** (Flirty, Aggressive, Cutesy, Hype, Gloomy, Chaotic, Paranoid,
Warm, Cold). Every file registers itself with the shared engine in `Loom/Loom.lua`.

## Shape of a voice file
- `everyday` table: short reply idioms (`yes`, `no`, `brb`, `gg`, `heal`, `friend`/`friends`,
  `_tails` suffix phrases, etc.) consumed by `E.Everyday` for one-word/short chat triggers. Entries
  can be a plain string, an array of random choices, or (for gender-dependent wording like
  "brother"/"sister"/"sibling") a function called with no args that reads `ns.PlayerGender()`.
- `normal` / `thick` rule tables (variable names only - the two levels a voice actually reports to
  the engine are the string keys `"light"` and `"heavy"`, checked as `level == "heavy"`): ordered
  `{ from, to }` pairs compiled once via `E.Compile` and applied via `E.Apply`. "Light" is light
  flavoring; "heavy" is heavier accent/grammar rewriting (dropped helper verbs, phonetic spelling,
  etc.). Put a longer/more-specific multi-word rule *before* (so it's checked ahead of) a shorter
  rule that's a substring of it — `E.Compile` buckets by first word, so `{"the horde", ...}` and
  `{"horde", ...}` don't fight as long as the longer one is a genuine separate rule (see
  Human.lua/NightElf.lua for the "the Horde" double-article fix).
- `translate(s, level, ctx)` function: the entry point `Loom/Loom.lua` calls. Runs lexicon fixes,
  then the voice's own rule table, then any voice-specific post-processing (preface lines, case
  fixups, etc.).

## Gender conventions
- `ns.PlayerGender()` / `ns.PlayerIsFemale()` (in `Data/Settings.lua`) are for wording about the
  *speaker* — e.g. Orc's "brother"/"sister" picks, Human's "good sir"/"m'lady". Leave these as-is;
  they're unrelated to who you're talking to.
- `ctx.targetGender` (`"male"`, `"female"`, or `nil`) is who the line is being said *to* — currently
  only populated for whispers (see `Chat/Intercept.lua`), to avoid guessing wrong about someone
  you haven't actually targeted or whispered. Only use it for a voice's blanket, non-contextual
  address term for *the listener* (e.g. Dwarf's generic "lad"), not for words the player typed
  that could describe a third party. See `Voices/DwarfV3.lua`'s `addressForTarget` for the pattern:
  a final word-level gsub over the fully-translated string, using `E.MatchCase` to preserve case,
  gated on `ctx.targetGender` being set so unknown targets keep today's default wording unchanged.

## Multiple levels per voice
Most voices only expose `"light"`/`"heavy"`, but a voice can register more entries in its
`levels` array plus matching `levelNotes` (short description shown in the Settings UI dropdown -
no separate UI code needed, both are read dynamically by `Interface/Panel.lua`'s level dropdown
and `E.LevelValid` in `Loom/Loom.lua`). `Voices/UndeadV3.lua` is the example to copy: it has 5
levels - `"light"` (locked jaw), `"heavy"` (Gutterspeak), `"apothecary"` (Royal Apothecary
Society - clinical/courteous, now with a touch of unhinged mad-scientist flavor), `"scourge"`
(a cold, passive, collective hive-mind register - "we"/"our"/"us", no sense of individuality,
mindless-thrall-under-the-Lich-King flavor), and `"lich"` (a haughty, grandiose, singular
villain-overlord register - "I"/"my"/"me", condescending toward "mortals", the opposite number
of scourge). Each extra level gets its own dedicated `xSpeech(text, ctx, kind)` function with its
own vocabulary/everyday table, greeting arrays, sentence-style handling, and opener/closer
arrays, wired into the voice's `translate` function via an `elseif level == "..."` branch.

## Known engine pitfalls to avoid when adding to any voice
- **No generic `_tails` suffix arrays appended indiscriminately** to every reply - they can
  double up with an unrelated word swap on the same line (e.g. a "trail"-themed greeting next to
  a `friend` -> `trail-mate` swap produced "trail trail-mate" - fixed in `Voices/HunterV3.lua`).
  Keep every canned reply a complete, standalone line instead.
- **Sentence-style leads/tails must be complete, grammatical sentences on their own** - a
  dangling fragment like "I propose we" stacked in front of an already-complete canned reply
  reads as broken grammar. If a tail needs to follow text that might not already end in
  punctuation, insert a boundary explicitly (`if not E.EndsWithMark(s) then s = s .. "." end`)
  before appending it, rather than relying on `E.ApplySentenceStyle`'s tail mechanism to add one.
- **Keep vocabulary swaps narrow/safe** - don't blanket-replace common words that have many valid
  everyday meanings (e.g. `person`, `dead`, `kill`, `corpse`) just to chase flavor; it breaks
  ordinary sentences containing that word. Prefer flavoring greetings/canned replies/openers
  instead of mid-sentence noun/verb swaps when the word has broad legitimate use.
- **`whole = true` rules only fire when the matched phrase is a genuine clause** - bounded by
  start-of-string/punctuation on both sides with no intervening words, and the punctuation must
  immediately follow with no space (see `Loom/Loom.lua`'s `E.Apply`). A multi-word `whole` trigger
  like `"that is hard"` only matches when the player's message is literally that clause (e.g.
  "That's hard." - note `E.Uncontract` runs before a voice's own table, so write triggers in their
  *uncontracted* form), not when it's buried mid-sentence. This is also how `Voices/FlirtyV3.lua`'s
  playful, PG-13 "innuendo" replies work (`that is hard`, `nice package`, etc.) - occasional,
  chance-gated misreadings of a whole clause, never a mid-sentence word swap, so they can't ever
  break grammar.
- **Check `E.Everyday`/explicit-rule precedence before adding `everyday.X`**: explicit rules in a
  voice's own table win ties against generated `E.Everyday` rules by array order, so adding a new
  `everyday.thanks` entry does nothing if that voice already has its own explicit `thanks` rule
  elsewhere - add new reply variety to the *existing* rule's array instead, or add an explicit
  override ahead of the generated rule in the table passed to `E.Everyday`.

- **Heavy vs light contrast:** put stronger words in `{ light = "x", heavy = "y" }` pairs (phrases, modifiers) and
  keep light a mild sample; `levels` caps alone barely move contrast. Check with `lua5.1 tests/accentcheck.lua <key>`.
  Every new heavy word must also be listed in that voice's charter `m` markers in `tests/accentcheck.lua`, or it
  won't count as coverage. Use adjectives for adjective slots (not "a poor bet" after "too").
- **Intransitive/place-sense words:** "tank", "work", "run", "show" need `before`/`after` guards or `E.VerbKeep`/
  `E.PlaceLead` entries (Loom/Pipeline.lua) so "go to work" or "run low" stay intact. `atEnd` only means no word
  follows; a comma does not stop the lookahead, so use a `before = {...}` list.
- **Replace-mode intents next to leftover clauses** ("gg that was a good fight, see you later") can stack: keep canned
  replies short and standalone (Gnome victory bloat fix).
- **Quiet light, loud heavy:** to stop light "blanket swapping" wrap everyday string phrases in a `heavyOnlyPhrases`
  helper (see Noble, Corporate, Skyborne) or use level-table verbs `to = { light = "drink", heavy = "imbibe" }`.
  Undead click rules (`tk-`, `-clk`) and the charter's `lm` per-level markers are documented in `tests/charters.lua`.
- **Do not give a voice words its charter forbids** (Orc/Undead "aye", Gnome dialect spelling); fix the voice, or
  relax the charter deliberately (Rogue "yo").

## Voice types and testing (current)
A user picks exactly ONE voice type (race, class or personality), plus an optional druid-form/Ghost Wolf
toggle that applies on race or class only. Personalities replace the race/class voice and never layer
(`ns.BaseVoice`, `ns.ClassVoice`, `ns.ActiveVoice` in `Data/Settings.lua`). Every voice is on V2.
Run `tests/probes.lua <key> --flag-only` (10 categories incl. `sloppy` bad grammar) and `tests/shapecheck.lua`
before committing. The engine protects links, colour codes, `{marks}`, times like `5pm`, `(..)`, `//..` and
`<..>` text; a whole-remark `replace` intent keeps a typed trailing "?".

## V2 migration: `ns.RegisterVoiceV2` (Loom/Pipeline.lua)
Most voices have been rewritten from the legacy `translate(s, level, ctx)` function style above
onto `ns.RegisterVoiceV2({...})`, a declarative schema (syntax/phrases/semantics.verbs/
semantics.modifiers/semantics.guards/phonology/pragmatics/cadence) compiled by `Loom/Pipeline.lua`
into the same kind of `translate` function. When migrating a remaining legacy voice:

- **Mine the voice's own established personality, don't default to generic safe words.** Every
  voice has an existing `everyday` table and flavor text (e.g. Paladin's devout "By the Light"/
  "Praise the Light" replies, Shaman's elemental/ancestral "the spirits say", Orc's blunt
  "zug zug"/"Lok'tar"/dropped articles). Common action verbs (heal, bandage, defend, carry,
  attack...) should reflect that SAME personality, not converge on whichever bland word happens to
  be grammatically safe ("mend"/"patch up" show up identically in half the voices from the first
  migration pass - a missed opportunity for flavor). E.g. Paladin's heal is `"lay hands upon
  {obj}"` (an actual Paladin ability), Priest's is `"channel the Light into {obj}"`, Shaman's is
  `"call on the spirits to mend {obj}"`, Orc's is blunt `"fix {obj} up"`/`"patch {obj} up"`
  (distinct from the civilized "mend" other voices use), Warrior's heal is simply `"bandage"`
  (warriors don't elaborate). A class/race's overall register (how much grammar to break at
  "heavy") should also match its established fluency - compare Orc's heavily broken "me" grammar
  and dropped articles against Priest/Paladin's consistently proper grammar - rather than letting
  every voice converge toward the same middle-of-the-road fluency.
- **This flavor pass covers the ENTIRE vocabulary of a voice, not just one or two signature
  verbs.** It is not enough to flavor `heal`/`bandage` and leave `semantics.modifiers` (adjectives/
  adverbs like good/strong/quick/careful), `pragmatics` (agreement/disagreement/greeting intents),
  `everyday` replies, nicknames, and every other `semantics.verbs` entry (attack/defend/retreat/
  help/carry/shoot/lead/...) at generic, interchangeable wording. When migrating OR revisiting a
  voice, walk every one of these sections and ask "would this specific word/phrase choice make
  sense coming from any other voice, or only from this one?" - if the answer is "any voice", find
  a more specific choice. Two concrete fluency-extreme examples to calibrate against:
  - **Orc**: should read as noticeably LESS fluent than a civilized voice at every register,
    not just "heavy" - short, blunt, declarative words (strong/smash/crush rather than
    good/attack/retreat), terser sentences, contempt for weakness, pride in strength and the
    Horde, broken/dropped-article grammar escalating further at "heavy". Never read as merely a
    slightly-rough version of standard English; it should feel distinctly cruder throughout.
  - **Paladin**: should read as MORE fluent/elevated than a civilized voice, not just devout -
    formal, oratorical, almost grandiose vocabulary, paired with a self-righteous/arrogant
    undertone (confident, morally certain, a little smug) running through agreement/disagreement
    replies and greetings as well as action verbs - while staying clearly distinct from Priest,
    whose holy flavor should stay gentle/humble/compassionate rather than commanding or prideful.
  Every voice has its own calibration point along these axes (how fluent/grammatical vs. how
  flavorful/thematic its word choices are) rooted in its established lore and existing
  `everyday`/flavor text - look for it explicitly rather than defaulting every voice to the same
  middle ground, and apply it to the full vocabulary breadth, including future voices not yet
  migrated (Undead, Warlock, DruidClass, the animal forms, and the personality voices).
- **Transitive-verb object-attachment bug** (the single most common bug found across every batch
  of migrations so far): a `semantics.verbs` entry whose `to` is a multi-word phrase embedding its
  own bare noun or particle (e.g. `heal`->"bind the wound", `defend`->"hold the ground",
  `carry`->"bear the burden", `shoot`->"loose an arrow") breaks when the sentence's own trailing
  object pronoun is appended right after it with no connector ("I will bind the wound you."). Two
  fixes, in order of preference:
  1. **Use the `obj = true` + `{obj}` placeholder feature** (see `Loom/context.md`) for any
     separable phrasal verb where the object naturally goes *before* the particle in real English
     ("patch {obj} up" -> "patch you up", not "patch up you"). Put `{obj}` at the very end of the
     `to` text, or immediately before a single trailing particle - never in the middle followed by
     more words, since the no-object fallback has to read correctly when a full noun-phrase object
     ("heal the wounded soldier") trails naturally after it instead of a pronoun.
  2. For phrases that don't need the object to move (the object can just as well go at the very
     end), end the phrase in a trailing preposition and **set `obj = true` on the rule** (no
     literal `{obj}` placeholder needed for this case): `"hold the ground for"`, `"loose an arrow
     at"`, `"channel the Light into"`. `E.Apply` now automatically strips that trailing preposition
     whenever nothing at all follows the verb (a bare "I will defend." has no object to attach the
     preposition to), while still leaving it in place when a pronoun or full noun-phrase object
     follows (see `Loom/context.md`'s "dangling trailing preposition" entry for the mechanism).
     **`obj = true` must only be set on verbs that are genuinely transitive** - don't set it on an
     intransitive idiom that already reads fine bare and just happens to end in a word that looks
     like a preposition (`wait`->"haud on", `continue`->"press on" are complete sentences as-is and
     must NOT get `obj = true`). Test every multi-word verb target with a trailing pronoun ("I will
     <target> you."), a full noun-phrase object ("I will <target> the wounded soldier."), AND no
     object at all ("I will <target>.") - all three must read as complete, grammatical sentences.
     Prefer `tests/selftest.lua <voicekey>` (see its header comment) instead of writing a one-off
     throwaway script for this - it already sweeps ~35 common transitive verbs and a word-sense
     ambiguity check; pass extra sentences as CLI args to probe the bare/full-NP shapes directly.
- **Word-sense ambiguity**: a bare root word that's plausibly both a verb and a common noun (the
  historical example: "camp" meaning "lie in wait" vs. "a campsite") will mis-swap whenever the
  noun sense appears, since `semantics.verbs`/`semantics.modifiers` have no neighbor-guard support
  (unlike `semantics.guards`, which supports `after`/`before`/`notAfter`/`notBefore`). Either move
  such a word to `semantics.guards` if a safe neighbor pattern exists, or don't add the mapping.
- **Preposition/adverb dual-function words** (near/close/by...): a modifier mapping to an idiom
  that only works adverbially ("close at hand") breaks when the word is used prepositionally
  before a noun phrase ("close at hand the camp"). Use an idiom that works both ways ("close by"),
  or a safe identity/near-identity mapping, instead.


2. Register it in `RPMaxxer.toc`'s file list (after `Loom/Loom.lua` and the `Lexicon/*.lua` files).
3. Add it to whatever selection list surfaces it in `Interface/Panel.lua` and `Data/Settings.lua`
   (race/class/form/personality grouping) so players can actually pick it.
4. Add a few lines to `tests/samples.lua`'s corpus coverage expectations if it introduces new
   slang/jargon that should be flagged when left untranslated.

## update changes
orc needs to refer to himself as Me or me. Me like to eat fish. Me get a haircut and become beautiful orc. analyze the rule i want to create here and make the grammar work

any other classes or races that could use a similar change?

