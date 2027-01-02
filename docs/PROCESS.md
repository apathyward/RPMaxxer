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
lower a target to make a voice pass. Cheap scripts first: every measuring step below costs no AI credits; use AI only to
write fixes and to do the read-through, and never re-read theme text per voice (the charter holds it).
1. **Measure and expand the shared layers first.** `lua5.1 tests/gapreport.lua` lists corpus words that >= 90% of voices
   leave unchanged: these are `Lexicon/*.lua` / engine (`Loom/Pipeline.lua`, `Loom/Loom.lua`) candidates. Add shared entries
   for the meaningful ones, then run `tests/run.lua`, `tests/samples.lua` and `accentcheck --all` to see the effect on all
   39 voices. Lexicon pre-renames run before voice rules; voice keys must target the renamed word.
2. **Expand each voice and accent** (every race, class, personality, druid form, and Undead level) on top of the new
   shared layer: themed vocabulary, heavy-only `{ light, heavy }` entries, level rules. Only the verb rule and theme rules apply.
3. **Charter is valid.** `lua5.1 tests/charter.lua check [key]` (missing? `charter.lua draft <key> --write`, then prune
   markers against `docs/VOICE_THEMES.md`). Charters measure a voice; they never improve it. Edit the voice, not the charter.
4. **Scripted quality checks.** `lua5.1 tests/selftest.lua <key>` (shape checks + quality gate), then
   `lua5.1 tests/accentcheck.lua <key> --runs=4 --no-state`. Rubric: `docs/TOOLS.md`. GREAT stays score >= 90, no soft notes.
5. **Read-through (second quality signal).** `lua5.1 tests/readthrough.lua <key>` prints a fixed sample at every level. Judge
   meaning, naturalness and theme; the scripts cannot. Fix bad lines in the voice (verb rule: never a phrase that changes
   meaning or pads it).
6. **Not GREAT? Improve and repeat from step 2 (or step 1 if the gap is shared).** At most 2 changes per pass; revert on
   REGRESSION. A gap that several voices share belongs in the Lexicon or engine, not in each voice.
7. **Confirm:** `tests/run.lua`, `tests/samples.lua`, probes, shapecheck, then `accentcheck --all --runs=4 --no-state` run
   twice in a row; every voice must be GREAT both times (random variance), with no guard trips.
8. **Charter sign-off.** A human adds `reviewed = "name YYYY-MM-DD"` to the charter after reading its theme, markers and
   forbid list and the read-through. `charter.lua check` warns on every unreviewed charter; `list` shows the status.
9. **Release linkage (only when the user asks for a release).** Require step 7 green (two consecutive runs) and step 8
   complete (no UNREVIEWED warnings, or list the open ones in the release notes). Then sync the version in `RPMaxxer.toc`,
   `update.md`, `README.md` and `docs/STATUS.md`, and describe voice changes in the release notes.
## Update cycles (each one grows the Lexicon and the voices while keeping quality)
**Principle: the test set only ever grows.** Each update adds NEW lines and NEW Lexicon entries, and every voice is judged on
material it has not seen before plus everything it has already passed. Nothing is deleted, so quality is cumulative and
the voices are measured on ever more varied, more complex input.
Review input is `tests/phrasepool.lua` via `tests/corpus.lua`: 3 control lines, the `regressions` (every input that ever
exposed a bug, always run), the NEWEST 25-line batch (always; unseen by the voices until this update), and a sample of
the rest (`RPM_SAMPLE`, default 40; `all` = whole pool).
- **Discovery (random seeds, `RPM_SEED=random`):** finds NEW problems. Only hard flags matter here; each flagged input is
  added to `regressions` so it is tested forever. Coverage dips of 1-2 points on a random draw are sampling noise, not a finding.
- **Gate (whole pool, `RPM_SAMPLE=all lua5.1 tests/accentcheck.lua --all --runs=4 --no-state --trend=<version>`):** the
  deterministic pass/fail for release; it gets stricter and broader every update because the pool grows. `--trend` appends
  one row per voice to `tests/trend.csv` so quality and coverage can be compared across updates.
- **New entries must be exercised:** every Lexicon entry or engine rule added in an update needs at least one pool line that
  triggers it (`lua5.1 tests/untested.lua` must list none of the new entries), so new vocabulary is verified in every voice,
  not assumed.
**Minor update (voices version +0.1, e.g. 3.0 -> 3.1; previously called "small update"). Prompt: "run a minor update":**
1. Write 25 NEW lines of how normal players chat in WoW (young, old, casual, LFG/trade/guild/whisper, slang, typos) as a
   new batch in `tests/phrasepool.lua`. Never delete old lines.
2. Add new entries to EXISTING Lexicon files (`Lexicon/*.lua`, plus engine rules if the gap is shared); see `tests/gapreport.lua`.
3. Discovery: `RPM_SEED=random lua5.1 tests/accentcheck.lua --all --runs=3 --no-state` a few times (hard flags to `regressions`), then the whole-pool gate above,
   then `tests/run.lua`, `tests/samples.lua`.
4. Write the findings (examples of each issue: input, output, voice, level; what is not levelled light vs heavy) and
   PROMPT THE USER to approve the fixes. Then run steps 2-9 of the quality workflow above.
   **GREAT gate (both update types): every voice and every accent/level must reach GREAT before the update is done or any
   release is cut.** Fix, re-run `accentcheck --all --runs=3 --no-state` on the default seed AND with `RPM_SEED=random`,
   and repeat until all voices are GREAT on two consecutive runs of each (plus `tests/run.lua` and `tests/samples.lua`
   clean). Do not release, or bump the version, while any voice is below GREAT on the whole-pool gate; report any voice that cannot get there.
5. **Bar review (every cycle, in the findings).** Judge whether raising the GREAT bar (score, coverage targets, soft-note
   limits in `tests/accentcheck.lua` / `tests/charters.lua`) is productive and meaningful before proposing it:
   - Productive: raise only if >= 90% of voices were GREAT on two consecutive runs with room to spare (score >= 95, coverage
     >= target + 3) and the raise would separate voices that are actually weaker. Report how many voices sit within 3 points of
     a threshold and how many flipped verdict between two runs (flake rate); if flips come from sampling noise, add runs or
     margin instead of raising the bar.
   - Meaningful: a higher bar must track something a reader notices (fewer broken lines, more themed lines, a clearer light vs
     heavy step), not just a bigger number. Never lower a bar to pass; never raise one the voices cannot reach without
     padding or blanket swapping; weigh the AI credits the extra fixes would cost against that gain.
   Put the recommendation and its evidence in the findings for the user to decide; do not change a bar on your own.
**Major update (new major version, e.g. 3.0 -> 4.0). Prompt: "run a major update":** everything in a minor update (including the GREAT gate), plus:
- a large batch of new Lexicon entries (many more than a minor update adds), and
- `lua5.1 tests/untested.lua` to list Lexicon entries no phrase exercises yet: write pool lines for them, then run the WHOLE
  pool (`RPM_SAMPLE=all`, `RPM_SEED=random` optional) so every entry is tested at least once before release.
The version is bumped only when a release is requested (see step 9 above); the user has said not to release until asked.

- Commits: path-scoped, message via temp file + `git commit -F`, with the
  `Co-authored-by: copilot-swe-agent[bot] <198982749+Copilot@users.noreply.github.com>` trailer.

## Agent prompt requirements
- **Pre-authorize** all expected actions up front (lua5.1 tests, editing its one voice file, git scoped
  to that file) so agents never pause for routine permission. Only a real judgment call outside that
  should reach the user; the orchestrator should make such calls itself.
- **Every git command carries a path scoped to the agent's own file** (`git diff --stat -- Voices/XV3.lua`).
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
