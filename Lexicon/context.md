# Lexicon/

Voice-agnostic word/phrase substitutions, applied to every voice before its own rule table runs.
Each file calls `ns.AddLexicon({ {from, to}, ... })` (see `Loom/context.md` for how `from`/`to`
pairs are compiled/applied) or, for `Fixes.lua` specifically, `ns.AddFixes(...)`.

- `Fixes.lua` — typing-shorthand/typo repair that runs first, before anything else sees the line
  ("im" -> "I'm", "dont" -> "don't", "hellooo" -> "hello", stretched/squashed letters).
- `Azeroth.lua` — the world and its mechanics in in-universe terms ("the internet" -> "the ether",
  "dps is" -> "damage dealing is").
- `Slang.lua`, `Texting.lua`, `Gaming.lua`, `Mundane.lua`, `Life.lua` — modern slang, texting
  abbreviations, gaming jargon, everyday mundane words, and general-life phrasing, each swapped for
  an Azeroth-flavored equivalent.
- `Nicknames.lua` — name/nickname handling shared across voices.

## Adding a rule
Put it in the file that best matches its category above (don't duplicate a rule across files).
Order multi-word rules before any shorter rule that's a prefix of them so the longer, more specific
match wins (see `Loom/context.md`'s note on `E.Compile`'s per-bucket ordering). Context-sensitive
rules (e.g. "my boss" vs. bare "boss") belong near the top of the relevant list with a comment
explaining why they need to run first.

Run `lua5.1 tests/samples.lua` after adding/removing a lexicon rule — it flags lines where a
modern/slang word should have been translated but wasn't, across every voice.

##Update needed
some of the files here trigger all the time regardless of race class form or personality. they should all have their own entries based on those. specific thanks for orcs, for example. each language should be separate. 

In addition I'd like to add alot more custom greetings and sayings for each voice. and variants for each. including thanks and all of those. 

redo the nicknames each class uses to be more role-playing friendly. a hunter shouldn't call an orc a tusk tracker. it doesn't make sense. 

lastly, we need to make sure grammar is proper when making longer or compound sentences. 


