# Standard Test Tools

Always allowed for agents (plain single commands, no pipes/redirects):

| Command | Purpose |
|---|---|
| `lua5.1 -e "local f,e=loadfile('Voices/XV3.lua') print(f and 'OK' or e)"` | syntax/load check |
| `lua5.1 tests/run.lua` | full regression (expect `All tests passed`) |
| `lua5.1 tests/samples.lua` | golden corpus over every voice/level (expect 0 problems) |
| `lua5.1 tests/selftest.lua <key> ["sentence" ...]` | quick checks; extra sentences probe verb shapes; also runs the quality gate (charter check + accentcheck; `--no-quality` skips; forms exempt) |

`tests/ControlVoice.lua` is a test-only plain-English voice (`control`): it changes nothing itself, so its output shows what the shared engine (Normalize, Lexicon, protected names) does alone. It is loaded by `selftest.lua` and `probes.lua` only, is not in `RPMaxxer.toc` and is not in the release zip: `lua5.1 tests/selftest.lua control "sentence"`.
| `lua5.1 tests/shapecheck.lua <key> [--flag-only] [--level light\|heavy]` | introspects a voice's verb roots and runs each through bare/pronoun/full-NP shapes at every level; flags dangling prepositions, missing connectors, doubled words. Some flags on intransitive idioms are expected false positives — use judgment |
| `lua5.1 tests/probes.lua <key> [rp\|social\|slang\|verbshape\|traps\|combat\|group\|world\|edge\|sloppy] [--flag-only]` | categorized realistic RP/MMO chat corpus run through EVERY declared level; flags doubled words, dangling prepositions, "a <vowel>", double punctuation, known-bad fragments, protected tokens (links/numbers/names) changed, lost negation, lost "?", mixed terminal punctuation, far-shorter output, leaked internal tokens, space before punctuation, runaway letters; negation is learned per voice so dialect spellings ("nevah", "notk") are not false flags |

Probe categories: `rp` in-character speech; `social` everyday replies; `slang` internet/gaming slang;
`verbshape` one verb in bare/pronoun/NP/passive/past/-ing shapes; `traps` word-sense and Lexicon
pre-rename collisions; `combat` weapons/melee/ranged/spells/interrupts/CC/threat; `group` dungeon and raid
chat; `world` quests/trade/gear/PvP/guild; `edge` punctuation, links, numbers, caps, very short/long lines;
`sloppy` bad grammar, typos, missing punctuation and text-speak (the engine must stay stable and not make it worse).

Rules: agents run probes in full (not just `--flag-only`) to eyeball flavor. When a new bug class is
found, add a line to the matching category instead of inventing a one-off probe. Unchanged output is
counted, not flagged (light is intentionally sparse), but a very high unchanged count deserves a flavor
review. Remaining false positives (e.g. intentional repeats like "ok ok ok") are noted in `docs/STATUS.md`.

Orchestrator-only: `git status --short`. Expected clean baseline: `All tests passed` and
`checked 27324 lines across 66 voice/level pairs, 0 problems` (pair count grows with new levels/voices).

## Accent check
**Rating rubric (computed by `tests/accentcheck.lua`, never by judgement):** score starts at 100 and loses points per hard flag and per soft note.
- NEEDS WORK: any hard flag (artefact, negation lost, bloat, doubled word, dangling "to"/"in", padding, off-theme word) or score < 70.
- GOOD: no hard flags but score < 90 or any soft note (coverage below `target` for a level, heavy < 1.15x light new words, one marker > 55% of heavy hits, light rewriting > 45% of content words, light leaving outputs untouched, a repeated added word > 30% of outputs).
- GREAT: score >= 90 and no soft notes. Also capped at GOOD when the charter is missing or `draft = true`.
Coverage = share of outputs containing at least one charter marker (`m`, plus per-level `lm`). Caveat: markers and targets are written by a person (or drafted from current output by `charter.lua draft`), so GREAT means "meets its own charter"; charter review is the human check.

**Shared-layer and review tools:** `lua5.1 tests/gapreport.lua [--top=N] [--threshold=PCT]` lists corpus words almost no voice changes (Lexicon/engine gaps); `--voice=<key>` lists the words that one voice leaves unchanged (per-voice vocabulary work). `--trend=<label>` on accentcheck keeps one row per label and voice in `tests/trend.csv` (re-runs replace it). `lua5.1 tests/readthrough.lua <key> [--n=8]` prints a fixed, deterministic sample at every level for a human/AI read. Charters carry `reviewed = "name YYYY-MM-DD"` as the human sign-off; `charter.lua check` warns when it is missing.

**Corpus and untested entries:** `tests/phrasepool.lua` is the phrase pool (control, batches, pool); `tests/corpus.lua` builds each run from it (`RPM_SEED=<n>|random`, `RPM_SAMPLE=<n>|all`). `lua5.1 tests/untested.lua [--limit=N] [--file=Slang]` lists Lexicon entries no pool line exercises.

`lua5.1 tests/accentcheck.lua [voicekey ...] [--show] [--runs=N] [--strict] [--rebase] [--no-state] [--reset]` is a guided quality loop. It runs ~50 in-game sentences through each voice at light and heavy and scores it against the voice's theme charter (`PROFILE` in the script: theme, own markers, coverage targets, forbidden words). Checks: grammar artefacts, integrity (numbers, item links, bloat), meaning (negations and "?" survive, no padding phrases, no stacked flavour lines, narrow swaps), theme (off-theme words, coverage, marker diversity, heavy more intense than light) and repetition. Output: score, verdict (GREAT / GOOD / NEEDS WORK), and at most a few file-specific next actions. NEEDS WORK triggers a PAUSE: re-read the charter, restate the goal, make at most 2 edits, re-run. Guard rails keep a voice on-theme: pass history in `tests/.accentcheck-state` (gitignored) flags DRIFT (own-marker coverage down >15 points vs first-run baseline), REGRESSION (score down >4 or more hard flags; revert first) and STALL (3 passes still NEEDS WORK; re-confirm the goal). `--rebase` resets the baseline only for a human-approved redesign. Voices without a charter (class voices) are capped at GOOD until one is added. Exit 1 = hard flag/off-theme/guard trip, 2 = NEEDS WORK only.

## Charter tool (creating and vetting theme charters)
Charters (theme, markers, coverage targets, forbid words) live in `tests/charters.lua`; the shared sentences live in
`tests/corpus.lua`. `accentcheck.lua` reads both (`--all` = every voice with a charter). A charter must come from the
THEME in `docs/VOICE_THEMES.md`, not from what the voice currently outputs, or the voice would always pass its own test.

- `lua5.1 tests/charter.lua list`: every voice with kind, levels and charter status (rated / DRAFT / MISSING).
- `lua5.1 tests/charter.lua draft <key> [--write]`: proposes markers that occur in BOTH the voice's output and its theme
  section (output-only words are listed as REVIEW, never added), kind-default targets, and a forbid list. `--write`
  appends it to `tests/charters.lua` with `draft = true`.
- `lua5.1 tests/charter.lua check [key ...]`: validates charters (too few markers, invalid patterns, markers shared with
  other charters (ERROR unless listed in SHARED_OK, the pre-3.1.1 legacy list: give the voice its own word instead), markers never hit by the voice, weak theme backing, coverage below target, forbid words the theme uses
  or the voice's own markers match). Exit 1 on any ERROR.

Workflow: `list` -> `draft` -> human edit (prune generic markers, add theme words the voice SHOULD use) -> `check` ->
`accentcheck` and improve the VOICE until GREAT -> a human removes `draft = true`. Draft charters cap at GOOD. If
coverage is below target, fix the voice; never lower a target to match the output.

Levels: every charter has `target.light` and `target.heavy`. Voices with extra levels (Undead: apothecary, scourge, lich)
add `target.<level>` and may add `lm = { <level> = { markers } }` for vocabulary specific to that level; `accentcheck`
scores every declared level and `charter.lua check` warns when a declared level has no target.
