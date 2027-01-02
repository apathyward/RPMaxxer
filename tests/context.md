# tests/

These scripts run under plain `lua5.1` (no WoW client needed) by stubbing the handful of WoW API
functions the addon touches (`CreateFrame`, `UnitRace`, `UnitClass`, `UnitSex`, `UnitExists`,
`UnitIsPlayer`, `geterrorhandler`, `SlashCmdList`) and then `loadfile`-ing every `.lua` path listed
in `RPMaxxer.toc`, **except** anything under `Interface\` (those need real UI templates — see
`Interface/context.md`).

- `run.lua` — unit-style checks (`check(name, condition, ...)`), covering engine mechanics
  (`E.Compile`/`E.Apply`/`E.Everyday`/`E.Speak`), settings migration, individual voice bug fixes,
  and the gender-detection helpers. Has a short list of pre-existing flaky/failing cases unrelated
  to most changes (see the root `context.md`); don't chase those unless specifically asked to.
- `samples.lua` — golden-corpus audit (`lua5.1 tests/samples.lua [show]`). Runs every corpus line
  through every registered voice/level (via `ns.voiceOrder`, so new voices are covered
  automatically) and fails on structural defects (double punctuation, repeated words, wrong
  article, broken color/hyperlink codes, text over 255 bytes, missing capitalization) or a
  modern/slang word that should have been translated but wasn't. Pass `show` to print five example
  lines per voice/level — useful for eyeballing a new voice or lexicon rule's actual output.
- `phrasepool.lua` / `corpus.lua` - phrase pool (control + 25-line batches + 200 pool lines) and the per-run sampler (RPM_SEED, RPM_SAMPLE).
- `untested.lua` - Lexicon entries no pool line exercises yet (major-update input).
- `gapreport.lua` - shared-layer gap report: corpus words kept by >= 90% of voices (Lexicon/engine candidates).
- `readthrough.lua` - fixed sample per voice and level for the human/AI read-through.
- `accentcheck.lua` - guided quality loop for accent and class voices: per-voice charters (theme, markers, coverage
  targets, forbid words), GREAT/GOOD/NEEDS WORK verdicts, meaning/off-theme/intensity checks, and DRIFT/REGRESSION/
  STALL guards via the gitignored `tests/.accentcheck-state` (`--rebase`, `--no-state`, `--reset`). Exit 1 = hard
  flag or guard trip, 2 = NEEDS WORK only. Charters are data in `charters.lua` (corpus in `corpus.lua`); create and vet them with `charter.lua` (`list`/`draft`/`check`). Full usage in `docs/TOOLS.md`. Also run `probes.lua` and `shapecheck.lua`
  (standalone, not covered by `run.lua`).

## When adding a test
Prefer `run.lua` for anything with a precise expected condition (a specific bug fix, a specific
helper's return value). Use `samples.lua`'s corpus only for broad "does this still look right
across every voice" coverage, not for one specific assertion.

`selftest.lua <key>` ends with a quality gate (charter check, then accentcheck). No charter or NEEDS WORK counts as a problem. Workflow: `docs/PROCESS.md` "Voice quality workflow".
