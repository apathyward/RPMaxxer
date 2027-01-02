# Migration Status, Handoff & Backlog

Living checklist for the V1 -> V2 voice migration. Spec: `update.md`. Working rules: `docs/PROCESS.md`.
Tools: `docs/TOOLS.md`. New voices still to build: `docs/PERSONALITIES.md`.
Engine detail: `Loom/context.md`; per-voice guidance: `Voices/context.md`.

**Release version: 3.1.1** (3.1.1 = patch: shared charter markers replaced with unique in-theme words, new ERROR in charter.lua check for shared markers; 3.1.0 = minor update, all 39 voices GREAT on the full check twice in a row, targets unchanged; 3.0.0 was: 3.0.0 = all 39 voices re-upgraded on the phrase pool, files renamed <Name>V3.lua; random-seed runs still dip to GOOD by 1-2 coverage points on a few voices (warm, detachedscholar, dwarf, druidclass, cat, warlock, hype); 2.7.0 = 2.7.0 = 2.6.2 plus: guided accentcheck, class-voice fixes, heavy-contrast pass. 2.6.2 = 2.6.1 plus: Gnome/Dwarf phrasing fixes and `tests/accentcheck.lua`. 2.6.1 = 2.6.0 plus: light accent tweaks for Dwarf/Gangster/Tauren/Gnome. 2.6.0 = 2.5.2 plus: Orc accent phonology (no Warhammer slang). 2.5.2 = 2.5.1 plus: Undead edge remarks fixed (Pipeline strips the `everyday_` intent prefix; `sorry`/`night` are edge intents). 2.5.1 = 2.5.0 plus: Veteran/Warrior/Undead/Gangster phrasing polish. 2.5.0 = 2.4.0 plus: whole-corpus audit fixes (comma-less edge openers, goodluck/with tail, go-to-work and make-it keeps, loot verb, I-am-not doubling via `unless`, Chaotic/Cat/Gnome/Gloomy fixes). 2.4.0 = 2.3.0 plus: Corporate phrasing fixes, unused personality overlay/everyday code removed. 2.3.0 = 2.2.0 plus: animal-form thanks/congrats/disagree sayings, "thanks for X" and comma-less openers ("gg that was close") in edge remarks, formal-only delve/plunder, Aggressive want/demand removed. 2.2.0 = 2.1.0 plus: social openers/closers inside longer messages, more plain-verb Lexicon cleanup. 2.1.0 = 2.0.0 plus: expanded per-voice sayings for all 34 voices, plain-verb audit, `keep`/`keepInf` compound-sentence guards, no class-voice nicknames. 2.0.0 = 2.0.0 = 1.20.2 plus: later sentences are no longer mistaken for names, "these arms and mail" agreement, duplicate-clause collapse, Orc and "dont no" fixes. 1.20.2 added clause-level rewriting on 34 "v3" voices, a noun-context check, verb argument data, a runtime sanity fallback, more protected names and an always-uppercase Hype; 1.20.1 added protected names, MMO shorthand and the "5k" and nickname fixes) (`RPMaxxer.toc`, README changelog and the download note all match; to be published as release v1.20.0 after the in-game test; the previous release is v1.19.0).

## Status (V1 dictionary/translate() -> V2 `ns.RegisterVoiceV2` Loom Pipeline)

**Done** (migrated; races also thematically audited): Dwarf, Troll, Tauren, Human, Gnome, NightElf, Orc,
Skyborne, Hunter, Paladin, Warrior, Rogue, Priest, Shaman, Mage, Warlock, DruidClass, Undead (5 levels),
Cat, Walrus, Bear, Chicken, GhostWolf (all 5 animal forms; form voices need only light grammar). All 7
races' full-vocabulary audits complete.

**Done**: Flirty, Aggressive, Cutesy, Gloomy, Hype, Paranoid, Warm, Chaotic, Cold (migrated to V2 - see below for the engine piece this needed).

**Not yet migrated** (V1 style): none. All 9 legacy personalities are on V2.

**New personalities built** (V2, wired in `.toc`): Gangster, Corporate, Noble, Prophet, Veteran, Actor,
Detached Scholar (all 7 done).

**Design decision (user):** personalities are NOT layered over a race/class voice. The player picks exactly
one voice TYPE via radio buttons (Race / Class / Personality) and then a voice of that type from a
dropdown (`d.voiceType`, `d.race`, `d.class`, `d.personality`; `ns.BaseVoice()`). Druid forms / Ghost Wolf
stay a toggle and apply on top of race or class, never on a personality.
The layering path is removed from `E.Speak` (no `opts.personality`); the Personality settings page is gone and old
overlay saves migrate into the voice pick (`Data/Settings.lua`). The unused `.overlay`/`.everyday` pieces
the Pipeline derived for personalities were removed in 2.4.0.

## v3 voices (clause-level pass)

A voice is "v3" when its `meta` sets `generation = 3` and `syntaxClauses = true`: its anchored `syntax`
patterns also run on later clauses (", " / "; " / sentence ends / and, but, then, so, because, while), on top of
the engine-wide noun-context check and shared verb-argument data (`E.TransitiveVerbs`). Enabled for 34 voices
(all but the animal forms, which have no levels). Hunter and Rogue keep their telegraphic style across clauses
("will patch you up and will take out the boss"). Unanchored patterns never run per clause. Compare before/after with a fixed
`math.random` stub; `tests/ControlVoice.lua` (`control`) is the plain-English baseline.

**Runtime sanity check (`E.Sane`, `Loom/Loom.lua`):** every translation is checked before it is returned: no template
leaks (`{`, `}`, NUL), no lost or duplicated stashed span (link, name, number), not empty, no doubled function word
("in in", "the the"; "I... I" stutters are allowed). A failing result is retried without extras, then one level
lighter, then falls back to plain text. Set `E.SanityLog = function(key, level, text, out) end` to see rejections.
First real catch: Rogue "charge" -> "rush in" doubled the particle ("rush in in"). Agreement/tense was measured across
all voices (he/she + base verb, I/we + -s verb, a/an, did + past): no real violations, so no fixer stage was built.

**Moderate pass:** a capital after a sentence end is no longer shielded as a proper noun (previously every
sentence after the first kept its first word untranslated); "this gear" -> "these arms and mail"; "mb, my bad" no
longer says "my mistake, my mistake" (E.Tidy collapses a repeated 2+ word clause); Orc "write" and "parry" fixed.
Checked and left alone: digit tokens (2v2, 3k, 50%) are fine; guards are already context-gated per entry, so a
global noun check would break intentional noun guards; density caps work as configured per level.

**Open-issue sweep (re-tested on orc, mage, undead, walrus):** "i dont no where" now becomes "don't know" (Fixes);
"should of", "thx for the help", "listen to", "afk for a sec", "make sure", "angry", the Walrus "ice to huddle"
greeting (an intentional pun) and "wtf" all read fine today and are CLOSED. Accepted as in-character heavy pidgin,
not bugs: Orc/Undead heavy "It 3 o'clock" (copula dropped) and Undead heavy "listen him". "carry" -> "bear the burden
for" and "dying" -> "falling in battle" are intentional flavor. `docs/VOICE_EXAMPLES.md` regenerated (Hype is uppercase).

**Thematic redo (PR #16): DONE for all 39 voices** per `docs/VOICE_THEMES.md` (creative brief). Sample
outputs: `docs/VOICE_EXAMPLES.md`. Shared-Lexicon fixes: "gg" -> "well fought", dungeon kept as dungeon,
"run/do a dungeon" -> "delve into", "run a raid" -> "lead", loot verb -> "plunder" (noun stays "spoils")
(`Lexicon/Azeroth.lua`). Known remaining: Bear is cave-man speech (`tests/run.lua` requires it), Tauren
"shield-bearer" verb line, fight->duel turns "well fought" into "well dueled". ("an mighty" is fixed
engine-side in `Loom/Loom.lua`: "an" before a consonant word becomes "a".)
**Voice expansion: DONE for all 39 voices** (more verbs, nouns, modifiers, phrases, collocation guards per
voice, in the theme from `docs/VOICE_THEMES.md`; each verified with 0 probe flags, `tests/run.lua` and
`tests/samples.lua` passing). Known remaining issues (shared Lexicon, not fixed): "raid" -> "war-band"/"war party" reads oddly as a verb;
"wtf" -> "What in the Nether" matches no intent; "carry" -> "bear the burden for"; "make sure" -> "make
indeed"; "afk for a sec" doubles "for a moment"; Prophet/Veteran `go`/`wait` + pronoun shapecheck notes.

**Whole-pool baseline (after 3.0.0):** `RPM_SAMPLE=all accentcheck --all --runs=4 --no-state --trend=<label>` is the release gate (see docs/PROCESS.md "Update cycles"); rows are in `tests/trend.csv`. At the baseline about 18 voices sit GOOD on soft notes only (heavy coverage 1-8 points under target, heavy-vs-light intensity): Actor, Aggressive, Bear (cub marker), Gloomy, Hunter, Hype, Nightelf, Paladin, Paranoid, Priest, Prophet, Rogue, Veteran, Warlock, Warrior. Raising heavy `randomFlavorChance` is saturated (cooldown-gated); the next minor update must add per-message vocabulary rules for these. Hard flags at baseline are fixed.
**Voice quality loop (handoff, after 2.7.0):** `tests/accentcheck.lua` is a guided loop for the 8 accent and 9 class
voices (charters = my own guesses from the themes; sanity-check them). On branch `round14` (unreleased, user said no
release for now) all 17 voices score GREAT (`--runs=4 --no-state`). How: heavy-only `{ light, heavy }` noun/adjective
pairs (boss/dungeon/cave/chest/healer/herbs/inn...) per voice, each new heavy word also added to that voice's charter
`m` markers, Cutesy's strongest light rules moved to heavy, shorter Gnome victory phrases. Lowering `densityCap` alone
does nothing. Known random flags: Dwarf "Dream on", Rogue "I'm in", one probe flag per run, Warrior "walk the line you"
shapecheck suspect (pre-existing `patrol` rule), and the occasional `tests/run.lua` "trailing thanks" flake. Open
Since then (branch `round14`, unreleased): all 39 voices (9 races, 9 classes, 16 personalities, 5 druid forms) have a
charter and score 100 in `accentcheck --runs=4 --no-state`; Undead's five levels are all scored. `draft = true` was removed from all
charters at the user's request, so every voice can rate GREAT; 22 charters are still my guesses from
`docs/VOICE_THEMES.md` and want the user's review. `tests/charter.lua` (`list`/`draft`/`check`) is level-aware and integrated into
selftest's quality gate (`--no-quality` skips it). Levers used: `heavyOnlyPhrases` wrapper (Noble, Corporate, Skyborne,
Chaotic, Scholar variant), level-table verbs, heavy-only marker entries, syntax rules with `minLevel = "heavy"`.
Forms: charter `kind = "form"`, Bear is light-only, `allowTic = { "bear" }` exempts its by-design name repetition.
NEXT: user reviews the charters; then merge/release only when asked. Open
smell: Gnome can stack a victory phrase with a parting phrase after a multi-clause message.

**Order of remaining work (current):**
1. **In-game test (user, partly done).** Basic voice picker and translation confirmed working. Still untested in
   game: item links in chat at the start/middle/end, export, other small features, each individual voice.
2. Fix whatever the in-game test finds.
3. DONE: engine fixes, shared-Lexicon cleanup and the known-unfixed grammar list (see "Open-issue sweep" and
   "Moderate pass" above).
4. DONE (2.4.0): unused personality `.overlay`/`.everyday` pieces removed.
5. Final: full regression (`tests/run.lua`, `tests/samples.lua`, shapecheck over everything), refresh stale
   docs (`update.md` current-state note), README/changelog and version bump, release (check for a PR
   template first).
Backlog items 1-3 and 7 below are DONE (item 7's expansion finished; only its in-game hand-off remains,
see step 1).

**Personality note:** personalities are ordinary Pipeline voices (`meta.kind = "personality"`); whole-clause `pragmatics.intents` entries replace the old `everyday` table + `E.Everyday`, and sentence-type-gated `mode = "prefix"`/`"suffix"` intents replace the old opener arrays. See `Loom/context.md` and `Voices/FlirtyV3.lua`.

## Notes round after v2.0.0
- Done: modern `|cnIQ4:` item links survive at the start of a message (`E.Protect` + a pipe-count guard in `E.Speak`); Orc says "me" for I/am; shared Lexicon is register-aware (courtly rewrites of thanks/sorry/hello/yes/ok/bye/please etc. apply only to voices with `meta.register = "formal"`: Noble, Actor, Prophet, DetachedScholar, Mage, Paladin, Priest, Warlock, NightElf, Skyborne, Corporate; the word list is `FORMAL_ONLY` in `Loom/Loom.lua`).
- Still open (from the notes in `Lexicon/context.md`, `Voices/context.md`, `docs/VOICE_EXAMPLES.md`): per-voice greetings/thanks/sayings with variants for the casual voices; roleplay-friendly nicknames (`Lexicon/Nicknames.lua`); dedupe the ~120 conflicting rules across Lexicon files (Azeroth vs Gaming vs Slang vs Texting); plain-English verbs instead of invented ones; compound-sentence grammar; optional "me" for Troll light / Tauren.

## Round 3 (2.1.0)
- Done: compound-sentence guards (`keep`/`keepInf` on verb rules; `E.VerbKeep`, `E.BareVerbs`); irregular past no longer "sayed"; plain Lexicon verbs; 34 voices got 8-14 phrases per greeting/parting/thanks/apology/welcome/congrats/good-luck/agree/disagree intent with formality audited; ~200 padded verb rules removed; class voices have no nicknames.
- Still open: see Round 4.

## Round 4 (2.2.0)
- Done: edge remarks (`stageEdgeRemarks` in `Loom/Pipeline.lua`): a leading or trailing clause that is a greeting/thanks/apology/welcome/congrats/good-luck/parting trigger ("Thanks, that was great", "..., thanks a lot") is swapped for a voice phrase and stashed; the rest is translated normally. Lexicon rules that changed meaning were removed (wipe, tanking, update, interrupt, weekday names, retired, ks'd); stfu is "be quiet". Unused `OBJDET` removed from Chaotic. "stay alive" no longer reproduces as "stay still standing". Light-level greetings audited and fine. Deliberate doubled greetings ("hey hey", "night night~") are exempt in `tests/samples.lua` and `tests/probes.lua`.
- In-game test (user): basic functionality of the voice picker and translation works. Item links at the start, middle and end of a message are covered by an all-voice automated test (`tests/run.lua`); not yet tested in game: the same positions in chat, export, other small features, and each individual voice.
- Still open: a mixed line whose edge clause has a tail ("Thanks for the help") still uses word-level swaps.

## Round 5 (2.3.0)
- Done: animal-form everyday groups (thanks, congrats, disagree); edge remarks handle "thanks for X" and bare openers/praise phrases; stashed phrases capitalise after sentence punctuation; delve/plunder Lexicon rules apply only to formal voices; Aggressive meaning-changing want/ask-for rules removed.
- Not done in 2.3.0 (done in 2.4.0): removing the unused personality `.overlay`/`.everyday` pieces; a fuller audit of flavour oddities (Corporate, Chaotic "HELLO hello hello").

## Round 6 (2.4.0)
- Done: Corporate ("100 capital", "proceed", "immediately" instead of "at this time"); removed `buildPersonalityEveryday`/`buildPersonalityOverlay` and the `.everyday`/`.overlay` fields; Chaotic "HELLO hello hello" no longer reproduces.

## Round 7 (2.5.0)
- Done: audit of all 39 voices. Edge remarks: comma-less openers ("gg that was..."), praise/thanks/greeting phrases of 2-3 words, more intent key names (`victory`, `welcomeBack`...), more fillers (buddy, pal...), "good luck with X". Engine: `E.KeepGoTo` (go/head to work/school/bed...), `E.VerbKeep.make = {"it"}`, syntax rules take `unless = <pattern>`, plain-register Lexicon drops `loot`->`spoils`. Voices: Chaotic loot verb, Cat want/need, Gloomy "make it", Mage/Shaman/etc. `^I am not` no longer doubled, victory triggers include "well fought" for six voices.
- Undead edge remarks fixed in 2.5.2 (its "tk" is deliberate flavour). The Dwarf/Rogue probe flags are legitimate idioms ("Dream on", "I'm in").

## Handoff notes for a fresh session
- Verify any uncommitted agent work with loadfile, shapecheck, selftest, probes, `tests/run.lua`,
  `tests/samples.lua`, then commit path-scoped (message via temp file + `git commit -F`, with the
  `Co-authored-by: copilot-swe-agent[bot] <198982749+Copilot@users.noreply.github.com>` trailer).
- allLower form voices: `hooks.postTranslate` must lowercase stashed capitalised words
  (`for i,v in ipairs(ctx.saved or {}) do if v:find("^%u[%a']*$") then ctx.saved[i]=v:lower() end end`);
  see Bear/Walrus. Form voices need only light grammar strictness.
- Never put an edit and a test run in the same parallel tool batch (the test can run first).
- Spawn agents in pairs with the pre-authorized, plain-single-command, own-file-only rules in `docs/PROCESS.md`.
- Lesson (Warlock/DruidClass): guards are subject to the per-sentence density budget and can be skipped on
  short sentences, so for Lexicon pre-rename restores (steed->mount, gather->farm, astride->mounted) add
  deterministic two-word `phrases` entries ("must steed"->"must mount", "the gather"->"the farm") as well.
- Shared-Lexicon fixes already made: melee/ranged left as jargon; "mount my/the.." -> "ride ..",
  "mount up" -> "saddle up", "mounted his.." -> "climbed upon ..", "park the.." -> "leave the..",
  "a/the/my farm" kept, "carried the.." kept; "pull the X" voice rules now end in a preposition.

## Post-migration backlog (do AFTER all voices are on V2, not before)
1. Build the 7 new personalities and add their `.toc` lines. DONE.
2. Probe-quality pass: DONE. `tests/probes.lua` has 10 categories (incl. `sloppy` bad grammar, ~970 runs per
   voice); every voice was fixed against it. Final flags: 0 everywhere except Cold 5 (its deliberate ten-word
   heavy cut-off drops numbers/length), NightElf 1, Undead 1, Walrus 1 (all judged false positives). Shared
   engine fixes made: verb "tank", OOC `(..)`/`//`/`<..>` protection, times like 5pm, "?" kept on whole-remark
   replies, ".!" bug, `fewerCommas` keeps "1,234". Recurring voice-bug patterns (check in any new voice):
   bare `ready` intent trigger eating "?", noun uses of fight/pass/watch/mine/kill rewritten as verbs, tags
   burying "?", dropped negation in "I don't know", `^(.-)%.$` rules hitting "...".
   Known unfixed (Lexicon/Loom, report-only): "dying"->"falling", `no`->"nay" in "i dont no where",
   "thx for the help" and "listen to" doubling "to" in several voices, "should of gone" -> "gone took leave",
   "hit"/"cast" past==root verbs only fixed where the voice sets `forms.ed` (Orc/Tauren/Dwarf/Gnome; engine rule in Pipeline.lua `verbRules`; other voices unchecked). Fixed: "who's <noun>"->"whose", "less people"->"fewer people".
   Fixed later: MMO shorthand (lf2m, g2g, l2p, "10 min", subjectless gonna/wanna/gotta, crit verb after auxiliaries, bubble hearth, grats). "wtf"->"what in the Nether" and "spec"->"calling" are intentional.
   noun "mine" -> pronoun rule (fixed for Orc/Bear/Tauren). Shapecheck suspects are resolved: intransitive verbs
   are skipped for the pronoun shape (`INTRANSITIVE` in tests/shapecheck.lua), "signal" now takes "to", Paladin/Priest/Shaman "mark" -> "heed".
3. DONE (context docs updated; they used to list some voices as unmigrated; document
   `tests/probes.lua`, `tests/shapecheck.lua`, the allLower stash lowercase rule).
4. Engine fixes noted by agents: `E.Speak` lowercases allLower output BEFORE restoring the stash on purpose
   (DECIDED: keep; lowercasing after would corrupt item/player links and the color codes the stash protects, so the
   per-voice lowercase-stash workaround in Bear/Cat/Chicken/Walrus stays); `levelNotes` passes through `RegisterVoiceV2` (DONE; Undead sets it in meta); `tests/selftest.lua` now runs custom sentences at every declared level (DONE); nicknames CONFIRMED applied and now shielded for all 23 voices incl. lich (see docs/NICKNAMES.md);
   Undead lich now uses nicknames too (kept; V1 skipped them).
5. Known open voice issues: Undead "I will farm it" stays "gather it"; heavy "It's 3 o'clock" ->
   "It 3 o'clock"; Walrus/Chicken "angry" -> "an wrathful" (Lexicon), "tank" -> "shield-bearer" is not
   restorable (hyphen defeats matching), "hello/hi there" two-word rules not matching.
6. Shared-Lexicon cleanup: audit remaining pre-renames that break grammar (heal -> "channel healing",
   pull, guys, etc.) once at the Lexicon level instead of per voice.
7. After the probe-quality pass (item 2): expand EVERY voice that is on V2, whatever its kind (race,
   class, personality, or form/creature) so each file is more comprehensive: add many more
   words/phrases (vocabulary swaps, phrase rules, intents) to each voice file. Then PROMPT THE USER for
   an in-game test: they will install the addon in World of Warcraft and run it to see how it
   functions live. Do not skip this hand-off; wait for their feedback before finishing.
8. Final: full regression (`tests/run.lua`, `tests/samples.lua`, shapecheck over everything), then finish
   PR #13/#14 (check for a PR template first) and update docs/changelog.

## Protected names
`Lexicon/Names.lua` lists WoW proper names (dungeons, raids, battlegrounds, zones, characters, factions, expansions, languages, items, addons) that `E.Protect` stashes before any word swap. `any` = every capitalisation; `caps` = only when capitalised (ambiguous words like "The Nexus", or items such as Hearthstone that are translated in lowercase). Playable race names are deliberately excluded because voices nickname them. Add new names to that file.

## Hype is always uppercase
`meta.allUpper = true` (Voices/HypeV3.lua, wired through Loom/Pipeline.lua) makes `E.Speak` uppercase the whole message, including layered over a race/class voice. Stashed plain words (names, numbers) are uppercased too via `E.UpperStash`; links, colour codes, raid marks and slash commands are left as typed.
