# Standard Test Tools

Always allowed for agents (plain single commands, no pipes/redirects):

| Command | Purpose |
|---|---|
| `lua5.1 -e "local f,e=loadfile('Voices/X.lua') print(f and 'OK' or e)"` | syntax/load check |
| `lua5.1 tests/run.lua` | full regression (expect `All tests passed`) |
| `lua5.1 tests/samples.lua` | golden corpus over every voice/level (expect 0 problems) |
| `lua5.1 tests/selftest.lua <key> ["sentence" ...]` | quick checks; extra sentences probe verb shapes (light/heavy only) |
| `lua5.1 tests/shapecheck.lua <key> [--flag-only] [--level light\|heavy]` | introspects a voice's verb roots and runs each through bare/pronoun/full-NP shapes at every level; flags dangling prepositions, missing connectors, doubled words. Some flags on intransitive idioms are expected false positives — use judgment |
| `lua5.1 tests/probes.lua <key> [rp\|social\|slang\|verbshape\|traps\|combat\|group\|world\|edge] [--flag-only]` | categorized realistic RP/MMO chat corpus run through EVERY declared level; flags doubled words, dangling prepositions, "a <vowel>", double punctuation, known-bad fragments |

Probe categories: `rp` in-character speech; `social` everyday replies; `slang` internet/gaming slang;
`verbshape` one verb in bare/pronoun/NP/passive/past/-ing shapes; `traps` word-sense and Lexicon
pre-rename collisions; `combat` weapons/melee/ranged/spells/interrupts/CC/threat; `group` dungeon and raid
chat; `world` quests/trade/gear/PvP/guild; `edge` punctuation, links, numbers, caps, very short/long lines.

Rules: agents run probes in full (not just `--flag-only`) to eyeball flavor. When a new bug class is
found, add a line to the matching category instead of inventing a one-off probe. Unchanged output is
counted, not flagged (light is intentionally sparse), but a very high unchanged count deserves a flavor
review. Improvement of the probe set itself is a deferred task (`docs/STATUS.md`, backlog item 2).

Orchestrator-only: `git status --short`. Expected clean baseline: `All tests passed` and
`checked 27324 lines across 66 voice/level pairs, 0 problems` (pair count grows with new levels/voices).
