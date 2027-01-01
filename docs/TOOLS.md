# Standard Test Tools

Always allowed for agents (plain single commands, no pipes/redirects):

| Command | Purpose |
|---|---|
| `lua5.1 -e "local f,e=loadfile('Voices/X.lua') print(f and 'OK' or e)"` | syntax/load check |
| `lua5.1 tests/run.lua` | full regression (expect `All tests passed`) |
| `lua5.1 tests/samples.lua` | golden corpus over every voice/level (expect 0 problems) |
| `lua5.1 tests/selftest.lua <key> ["sentence" ...]` | quick checks; extra sentences probe verb shapes (light/heavy only) |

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
`lua5.1 tests/accentcheck.lua [voicekey ...] [--show] [--runs=N] [--strict]` runs ~50 in-game sentences (combat, groups, social, trade, opinions, short replies, numbers and item links) through the accented voices (default: orc troll dwarf undead gangster cutesy gnome tauren) at light and heavy. It flags grammar artefacts (doubled words, "for to", "too a", dangling prepositions, spacing, lowercase start), integrity problems (lost numbers, altered item links, bloated output), and scores accent coverage, escalation (heavy vs light) and repetitive added words. It ends with a per-voice verdict (GREAT / GOOD / NEEDS WORK) and a recommendation. Exit code 1 means a broken output; `--strict` also fails on quality notes. Run it after changing a voice's phonology, verbs or phrases.
