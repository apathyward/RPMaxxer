# Working Process & Agent Rules

Tools are listed in `docs/TOOLS.md`; status in `docs/STATUS.md`.

## Versioning
Semantic versioning, MAJOR.MINOR.PATCH: MAJOR for breaking changes (saved settings, removed features) or an engine
overhaul, MINOR for new voices or features, PATCH for bug and data fixes. Keep `RPMaxxer.toc`, the README
changelog, `docs/STATUS.md` and `update.md` in step. Run permission-gated commands in the main agent, not in sub-agents.

## Batching and review
- Run 2 (at most 3) concurrent background agents, each scoped to exactly one voice file. Agents
  share one git working directory, so a broad revert by one can destroy a sibling's uncommitted work.
- **Mandatory exit review before committing:** the orchestrator re-verifies independently (loadfile,
  selftest plus manual bare/pronoun/NP sentences, probes, full `tests/run.lua` + `tests/samples.lua`)
  rather than trusting the agent's report; this has repeatedly caught missed bugs.
- Resolve flagged issues immediately, before the next batch.

## Voice quality workflow (every voice change and every version upgrade)
One loop, in this order. Shared layers first, so improvements trickle down to every voice. Do not hand-pick markers or
lower a target to make a voice pass.
1. **Expand the shared layers first.** `Lexicon/*.lua` (word and phrase vocabulary, intents) and the engine rules
   (`Loom/Pipeline.lua`, `Loom/Loom.lua`: pronouns, verbs, negation, phrases). Add coverage here before touching a voice.
   Then run `tests/run.lua`, `tests/samples.lua`, and `accentcheck --all` to see the effect on all 39 voices.
   Remember Lexicon pre-renames run before voice rules; voice keys must target the renamed word.
2. **Expand each voice and accent** (every race, class, personality, druid form, and Undead level) on top of the new
   shared layer: themed vocabulary, heavy-only `{ light, heavy }` entries, level rules. Only the verb rule and theme rules apply.
3. **Charter is valid.** `lua5.1 tests/charter.lua check [key]` (missing? `charter.lua draft <key> --write`, then prune
   markers against `docs/VOICE_THEMES.md`). Charters measure a voice; they never improve it. Edit the voice, not the charter.
4. **Quality checks.** `lua5.1 tests/selftest.lua <key>` (shape checks + quality gate), then
   `lua5.1 tests/accentcheck.lua <key> --runs=4 --no-state`. Rating rubric: `docs/TOOLS.md`.
5. **Not GREAT? Improve and repeat from step 2 (or step 1 if the gap is shared).** At most 2 changes per pass; revert on
   REGRESSION. A gap that several voices share belongs in the Lexicon or engine, not in each voice.
6. **Regression and confirm:** `tests/run.lua`, `tests/samples.lua`, probes, shapecheck; `accentcheck --all --runs=4 --no-state`
   twice (random variance) must show every voice GREAT with no guard trips.
7. `draft = true` caps a charter at GOOD; all charters were un-drafted on request but the user still wants to review them.
- Commits: path-scoped, message via temp file + `git commit -F`, with the
  `Co-authored-by: copilot-swe-agent[bot] <198982749+Copilot@users.noreply.github.com>` trailer.

## Agent prompt requirements
- **Pre-authorize** all expected actions up front (lua5.1 tests, editing its one voice file, git scoped
  to that file) so agents never pause for routine permission. Only a real judgment call outside that
  should reach the user; the orchestrator should make such calls itself.
- **Every git command carries a path scoped to the agent's own file** (`git diff --stat -- Voices/X.lua`).
  Never bare `git diff/status/stash/reset/checkout .`/`add -A`; an unscoped command triggers a dialog.
- **No ad-hoc scripts of any kind:** no scratch files (repo or `/tmp`), no heredoc/inline `lua5.1 - <<EOF`
  snippets, no python/sed/cat/rm, no pipes/redirects/`&&` chains/`cd`. Use the standard tools; if they
  can't answer a question, say so in the report. This ban never applies to the standard runners
  (`tests/run.lua`, `tests/samples.lua`, selftest, shapecheck, probes) — state that explicitly in any
  prompt or corrective message.
- Tell agents the Lexicon pre-rename traps (they run BEFORE voice rules): farm->gather, loot->spoils,
  tank->shield-bearer, summon->call forth, horse->steed, house->hut, bar/pub->tavern, beer->ale,
  bird->fowl, child->youngling, church->chapel, student->pupil, teacher->tutor, my bad->my fault,
  angry->wrathful after articles, etc.
- Tell agents not to edit Lexicon or test files; they report issues instead.
- **MANDATORY for every agent, every batch, no exceptions: paste this block verbatim into every agent prompt** (omitting it is what makes agents stop and ask
  the user for authorization; Aggressive did, and also ran `git stash`, which is forbidden):
  > PRE-AUTHORIZED (never ask for permission for these): edit ONLY `Voices/<X>.lua`; run
  > `lua5.1 -e "local f,e=loadfile('Voices/<X>.lua') print(f and 'OK' or e)"`, `lua5.1 tests/selftest.lua <key> [sentences]`,
  > `lua5.1 tests/shapecheck.lua <key> [--flag-only]`, `lua5.1 tests/probes.lua <key> [category] [--flag-only]`,
  > `lua5.1 tests/run.lua`, `lua5.1 tests/samples.lua`; and `git diff --stat -- Voices/<X>.lua` (path-scoped
  > only). NEVER: `git stash/checkout/reset/add/commit`, bare `git status/diff`, scratch files (repo or `/tmp`),
  > heredocs/inline scripts, pipes/redirects/`&&` chains/`cd`, package installs, or edits to any other file.
  > If you need anything outside this list, do not ask; skip it and note it in your final report.
  > Pass multiple sentences as arguments to ONE selftest command, never a loop; never survey outputs
  > across voices (the cross-voice review is reserved until all voices are on V2).
  Also send this block to any already-running agent via `write_agent` if it starts asking for permission.
  Agent prompts must also state: probes run in full for the `sloppy` category too (bad grammar must not get
  worse); a voice must never drop a negation ("dont"), turn a question into a statement, or alter links,
  numbers, times, `(..)`/`//` out-of-character text or `<tags>` (the engine protects those; don't rewrite
  around it in the voice); one voice file per agent; never edit `Lexicon/`, `Loom/` or `tests/`, report instead.
- **Verb rule, include in every agent prompt:** a voice verb may become a synonym of the same meaning or a
  short idiom that fits the voice. It may never become a phrase that changes what is said or pads it
  ("wait" -> "hold the line", "learn" -> "come to know", "eat" -> "partake of"). When unsure, leave the plain verb.
- When agent behavior needs tightening, update this file.

## Voice-writing conventions
- A voice's entire vocabulary (verbs, modifiers, guards, pragmatics, nicknames) must reflect its lore
  personality at its own calibrated fluency (Orc rough/blunt, Paladin elevated/arrogant, Priest devotional,
  Warrior blunt, Shaman elemental/ancestral, Mage arcane/scholarly; see `Voices/context.md`).
- A `semantics.verbs` entry whose `to` ends in a bare trailing preposition and is truly transitive needs
  `obj = true` so a dangling preposition is stripped when nothing follows (`Loom/context.md`). Never set
  it on intransitive idioms that already read fine bare ("wait"->"haud on").
- Guards (`before`/`after`/`notBefore`/`notAfter`) check ONE adjacent token; an intervening filler word
  slips past. Prefer right-context checks (a verb slot is reliably followed by a determiner/pronoun).
- Guards are also skipped by the per-sentence density budget on short sentences: add deterministic
  two-word `phrases` restores for collisions rather than relying on guards alone.
- Word-sense collision pattern: make the verb root an identity no-op, add explicit `forms`, then add
  neighbor-aware guards.
