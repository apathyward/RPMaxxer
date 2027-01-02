# RPMaxxer

A WoW **Forever** (Interface 16001) addon that puts your chat in character. RPMaxxer began life as a Horde-only project and now covers both factions.

**What it does:** type normally, and your message comes out sounding like your race (Horde or Alliance), your class, your druid/shaman form, or a personality. Modern-sounding words get swapped for Azeroth-flavored ones too — "in game" becomes "in Azeroth", "server" becomes "realm", "logging off" becomes "retiring to the inn", "glhf" becomes "good fortune and good fighting". Common typing shortcuts are fixed first ("im" → "I'm", "dont", "cuz", "hellooo"), so every voice gets clean text to work with.

Your race is detected automatically, so there's nothing to set up — just talk.

## Install

1. Go to the [latest release](https://github.com/apathyward/RPMaxxer/releases/latest) and download **`RPMaxxer.zip`** (not "Source code").
2. Unzip it into `_forever_/Interface/AddOns/`. The zip already contains a single `RPMaxxer/` folder, so you don't need to rename anything.
3. Make sure the file ends up at `_forever_/Interface/AddOns/RPMaxxer/RPMaxxer.toc`, then restart the game.

> Grabbed GitHub's "Source code (zip)" instead? Rename the extracted folder (e.g. `RPMaxxer-3.1.1`) to exactly `RPMaxxer` — the folder name has to match the `.toc` file's name or WoW won't load it.

> **Upgrading from an older install?** Delete the old `HordeICOnly` folder first. WoW stores saved settings under the addon folder's name, so moving to RPMaxxer means settings start from defaults — re-pick your voices once. (If you'd rather keep them, rename `WTF/Account/<account>/SavedVariables/HordeICOnly.lua` and each `WTF/Account/<account>/<realm>/<character>/SavedVariables/HordeICOnly.lua` to `RPMaxxer.lua` before launching, and the addon adopts them.)

## Voices

Every voice has its own vocabulary and grammar, and reacts differently depending on whether you asked a question, gave a command, made a suggestion, or shouted something.

**Races** (light and heavy accent, picked automatically from your character; the menus only list your own faction's races, plus Skyborne Elf, which both factions can play):

Horde:
- **Orc** — "me" speech, clipped commands. "okay" → "dabu"
- **Troll** — patois, double negatives ("don't know nuttin'"). "luck" → "juju"
- **Tauren** — formal, long pauses. "tomorrow" → "when the sun rises again"
- **Skyborne Elf** — no contractions, dramatic phrasing. "annoying" → "tiresome"
- **Undead** — three accents: light (locked jaw), heavy ("Gutterspeak", clicks and clacks — invented for this addon, not real lore), and apothecary (Royal Apothecary Society)

Alliance:
- **Human** — Stormwind courtesy, "aye"/"nay", "Light be with you". "tomorrow" → "on the morrow"
- **Dwarf** — Ironforge burr, "lad"/"lass", "wee", "ye". "drink" → "dram"
- **Gnome** — rapid technical chatter, "fascinating!", "recalibrate". "broken" → "malfunctioning"
- **Night Elf** — grave and formal, "Elune guide you", "ishnu-alah". "tomorrow" → "when the moon next rises"

**Classes** (available to any race; pick one per chat channel in settings):
Warrior, Paladin, Hunter, Rogue, Priest, Shaman, Mage, Warlock, and Druid (out of form).

**Forms** (only shown for classes that have them; override the race voice automatically while shapeshifted):
- **Druid:** Bear (speaks in third person using your character's name, e.g. "Barry need heal"), Cat, aquatic Walrus, and travel form (Cat, or Chicken if you're a Skyborne Elf of either faction)
- **Shaman:** Ghost Wolf

The Thalassian (Skyborne) phrases are from memory and unchecked.

**Personality voices** (you pick exactly one voice — a race, a class or a personality — and a personality replaces your race/class voice rather than combining with it; set it globally in settings or per chat channel):
- **Flirty** ⚠️ — full of pet names and euphemisms; rewrites heavily
- **Aggressive** ⚠️ — blunt and confrontational; rewrites heavily
- **Cutesy** ⚠️ — giggly, lowercase, diminutive; rewrites heavily
- **Hype Teammate** ⚠️ — relentlessly upbeat cheerleader; rewrites heavily
- **Gloomy** ⚠️ — resigned and deflated, always expecting the worst (not a verbatim quote of any character, just that general vibe); rewrites heavily
- **Chaotic** ⚠️ — manic glee, bursts of laughter, treats everything like a joke; rewrites heavily
- **Paranoid** ⚠️ — convinced someone's always listening; rewrites heavily
- **Warm** ⚠️ — kind and patient: orders become requests, insults soften to teasing, and there's always a word of reassurance; rewrites heavily
- **Cold** ⚠️ — clipped and unbothered: filler, flattery and exclamation marks are cut, short remarks shrink to a word or to "...", and heavy cuts long lines short; rewrites heavily

⚠️ Every personality dramatically changes what you typed, not just the flavor text — the settings UI marks them "(dramatic rewrite)" wherever you pick a voice, as a reminder to check the preview before you send.

## Settings

Click the bear on the minimap, or type `/rpmaxxer`. Right-click the bear to turn the addon on or off.

- **Faction-aware menus:** an Alliance character sees Human, Dwarf, Gnome, Night Elf and Skyborne Elf in the race pickers; a Horde character sees Orc, Troll, Tauren, Undead and Skyborne Elf. Hidden voices can still be typed into `/rpmaxxer race` or `/rpmaxxer voice`.
- **Per channel:** turn the accent on/off and pick a voice — **Auto** (your form if shapeshifted, else your race), **Always my race**, or any fixed voice (including classes). Guild chat is off by default. `/1`–`/3` are on, `/4`–`/10` (e.g. an OOC channel on `/6`) are off — toggle any of them here.
- **Out of character:** start a message with `(` or `//` to send it untouched.
- **Custom words:** add your own word/phrase replacements — see below.
- **Saved per character:** on/off, voice, accent level, gender, and all per-channel settings are stored separately for each character. Custom words, the minimap button position and feedback data are shared across your account.

### Custom words

Type what you want replaced and what to replace it with, then pick where it applies: your race voice, your class voice, a form/nickname voice, a personality voice, out-of-character `(...)` lines only, or always. These run *before* any voice's own rules, so your replacement always wins — a voice can't quietly swap it back. Entries are listed with a remove button and are included in `/rpmaxxer export`.

## Commands

| Command | Does |
|---|---|
| `/rpmaxxer on` / `off` / `status` / `help` | Turn the addon on/off, or check status |
| `/rpmaxxer race <auto\|orc\|troll\|tauren\|undead\|skyborne\|human\|dwarf\|gnome\|nightelf\|bear\|cat\|walrus\|chicken>` | Set your race/form accent |
| `/rpmaxxer level <light\|heavy\|apothecary>` | Set accent strength |
| `/rpmaxxer channel <say\|yell\|party\|raid\|guild\|officer\|whisper\|instance\|emote\|1-10> [on\|off]` | Toggle a channel |
| `/rpmaxxer voice <channel> <auto\|race\|voice>` | Set a channel's voice (channel `1`–`10` also works) |
| `/rpmaxxer forms [on\|off]` | Toggle automatic form voices |
| `/rpmaxxer guild [on\|off]`, `/rpmaxxer ic [on\|off]` | Toggle guild chat, Azeroth-word conversion |
| `/rpmaxxer test <text>` | Preview a translation without sending it |
| `/rpmaxxer feedback [on\|off]`, `/rpmaxxer flag [note]`, `/rpmaxxer export`, `/rpmaxxer clear` | See "Help improve the addon" below |

## Help improve the addon (optional, off by default)

Turn on "Help improve the addon" in settings. While on, it saves **word counts only** to your own saved variables — words you type in public say/yell/channel chat. It never saves full sentences, player names, whispers, party, raid, or guild chat.

- `/rpmaxxer flag` marks your last line as a bad translation.
- `/rpmaxxer export` shows a copyable submission link (`github.com/apathyward/RPMaxxer/issues/new?template=slang-submission.yml`) plus a block to paste into it. Nothing is sent automatically — WoW addons can't use the network.
- `/rpmaxxer clear` deletes everything saved.

Maintainers run `tools/propose.sh <issue numbers>` to turn submissions into a tested PR; nothing merges on its own.

Check your game's addon rules before turning this on. The beta client may not load saved variables (bug 34 on ClassicWoWCommunity/forever-bugs), so settings and saved feedback can reset on relog.

## Changelog

- **3.1.1:** patch: every voice now has its own in-theme marker words. Words that several voices shared (nigh, afar, foremost, any soul, reckon and more) were replaced with voice-specific ones, and a new check stops shared markers from being added again.
- **3.1.0:** minor update: 25 new WoW-chat test lines, new Lexicon entries (one sec, wrong turn, stay safe, low on mana and more), hand-written themed vocabulary for Aggressive, Bear, Hype, Night Elf, Paladin, Paranoid, Priest, Prophet, Rogue, Veteran, Warlock and Warrior, and fixes for bloated or dangling outputs in Corporate, Detached Scholar, Gangster, Skyborne, Undead, Chicken and Walrus. All 39 voices GREAT on the full check (two consecutive runs) with no targets lowered.
- **3.0.0:** every voice file is now `Voices/<Name>V3.lua`; all 39 voices upgraded against the expanded phrase pool (heavy clearly stronger than light, more themed vocabulary, bloat and dangling-ending fixes), phrase pool with update cycles (minor/major), charter tooling (gapreport, readthrough, untested) and a GREAT gate on the default seed.
- **2.7.0:** guided `tests/accentcheck.lua` (charters, verdicts, drift/regression guards); class voices and Tauren/Orc/Undead/Cutesy fixes with stronger heavy contrast; engine guards for place-sense, duplicate group nouns and opener casing.
- **2.6.2:** Gnome "watch out"/"sell"/"wait" phrasing fixed, Dwarf "too hard" fixed; new `tests/accentcheck.lua` quality script for accented voices.
- **2.6.1:** Dwarf gets more Scots sounds (aboot, oot, noo, hoose, yer), Gangster drops -g at both levels, Tauren adds "kin" phrasing, Gnome gets occasional stutter starts.
- **2.6.0:** Orc gets a clipped accent (da/dat/dis/dem/dey, plus wot/wif/ya/yer and dropped -g at heavy) and a few more Warcraft catchphrases; "loot" no longer becomes "spoils" mid-sentence.
- **2.5.2:** Undead now handles edge remarks (opening/closing greetings, thanks, sorry, good night swapped for its own phrases).
- **2.5.1:** Veteran says "trench" instead of "trench push", Warrior greeting and Undead "tk. you" phrasing polished, Gangster gets plain "good luck" phrases so "good luck with the boss" keeps its tail.
- **2.5.0:** Openers with no comma ("gg that was a good fight", "thank you that was great") now use the voice's own phrase. "Good luck with the boss" keeps its tail. "Go to work" and "make it" keep their plain verbs. "Loot" is no longer turned into the noun "spoils" as a verb. Fixed doubled "I am, as my calculations show" in several voices, Cat "demand", and more.
- **2.4.0:** Corporate says "capital" instead of "budget", "proceed" for "go ahead" and "immediately" instead of "at this time". Removed unused personality overlay code (no change to how voices sound).
- **2.3.0:** Animal forms (Bear, Cat, Chicken, Ghost Wolf, Walrus) now answer thanks, congratulations and disagreement, and more thanks/sorry phrasings. "Thanks for the help" and "gg that was close" keep the voice's phrase plus the rest of the sentence. Casual voices no longer say "delve" or "plunder"; Aggressive no longer turns "want" into "demand".
- **2.2.0:** Greetings, thanks, apologies and goodbyes at the start or end of a longer message ("Thanks, that was great") now use the voice's own phrases too. Removed Lexicon rewrites that changed meaning (wipe, interrupt, update, weekdays).
- **2.1.0:** Every voice has many more greetings, thanks, apologies, welcomes, congrats, good-luck and agree/disagree replies, with formal voices kept formal. Plain English verbs replace invented or padded ones across the Lexicon and voices (about 200 rules). Compound sentences keep "wait until" and "help me kill" intact. Class voices no longer invent race nicknames. Duplicate Lexicon rules removed; modern item links send correctly; Orc says "me".
- **2.0.0:** First 2.x release (the engine overhaul since 1.20.1). Everything in 1.20.2 below, plus: sentences after the first are now translated instead of being skipped as "names", "this gear" becomes "these arms and mail", repeated phrases like "my mistake, my mistake" are collapsed, and a few Orc and typo fixes.
- **1.20.2:** Better sentence structure: voices now reshape later clauses, not just the start of a sentence ("we go now and me rest"), nouns like "a cheap shot" are no longer treated as verbs, and verbs with particles read naturally ("gather him up"). A safety check falls back to a lighter level or plain text if a translation comes out broken. Hundreds more protected names (spells, bosses, zones), personalities no longer layer onto races or classes, and Hype is always uppercase.
- **1.20.1:** Famous Azeroth names (dungeons, raids, battlegrounds, zones, bosses, factions, expansions, addons) are never translated, and common dungeon abbreviations like "ony" and "brd" expand to the real name. Better MMO shorthand: LF2M, g2g, l2p, "ty gg", grats, "invite me", "10 min", "gonna grab", "crit" as a verb. Numbers like 5k are kept whole, and nicknames for other races are no longer rewritten by the voice.
- **1.20.0:** You now pick exactly **one** voice type with radio buttons — Race, Class or Personality — and a dropdown of that type (the druid-form and Ghost Wolf toggles apply on race or class only); personalities no longer layer over a race/class. Seven new personalities: **Gangster, Corporate, Noble, Prophet, Veteran, Actor, Detached Scholar**, and the older personalities moved to the new engine. Dwarf, Troll and Undead got a quality pass (no more mangled negations like "nevah"/"notk" being lost). Messages are no longer altered inside `(...)`/`((...))`, `//` out-of-character text or `<tags>`, times like "5pm" stay intact, "Ready?" keeps its "?", and "I will tank it" keeps the verb. All 39 voices were rebuilt around their own themes with far larger vocabularies and verb associations (dungeon/raid/loot phrasing, "gg", "afk for a sec", "make sure", "should of"), "an" before a consonant becomes "a", past tense is kept for verbs like "hit", "who's sword" reads "whose", "less people" becomes "fewer people", "gonna go" no longer doubles, and the word "mine" keeps its noun sense.
- **1.15.0:** Renamed to **RPMaxxer** (folder `RPMaxxer`, slash `/rpmaxxer`) because it isn't Horde-only any more: four **Alliance race voices** — Human, Dwarf, Gnome and Night Elf — join Orc, Troll, Tauren, Undead and the shared Skyborne Elf, each with its own greetings, everyday replies, nicknames and thick accent. Race pickers now show only your own faction's races plus Skyborne Elf (Chicken travel form works for Skyborne druids on either side). Two new personalities: **Warm** (orders become requests, insults soften, reassurance tails) and **Cold** (filler, flattery and "!" stripped; thick cuts lines at ten words and sometimes answers "..."). Everyday replies gained question groups (why/what/how long/who/anyone there), voice tag-ons for more variety (Troll ", mon", Dwarf ", lad", Cold "..."), and a personality overlay now also answers stand-alone remarks in its own idiom before the race voice accents them. More typing habits are cleaned up first: "yall"/"ya'll"/"yal"/"youse"/"yinz"/"you guys" → "you all" (every voice then addresses the group its own way), any dropped-g word ("lookin", "killin", "healin"…) is restored before translation (so a Troll always gets "lookin'" rather than a mix), plus "cmon", "aint", "sup", "fr", "lmk", "hbu" and friends. The tidy pass now collapses doubled helper verbs ("be be", "is are") and doubled marks ("??", "?.").
- **1.14.0:** Settings are now saved **per character** instead of account-wide: on/off, race, accent level, personality, gender and every per-channel toggle/voice pick belong to the character you set them on, so an Orc warrior and a Troll priest on the same account no longer fight over one config. Each character starts from defaults on first login after this update (the old account-wide picks are not carried over, so re-pick your voice once). Custom words, the minimap button position and feedback data stay shared across the account. The settings window is now two columns (voice and channel settings on the left; preview, custom words and feedback on the right) so it fits on screen, with a working close button in the top-right corner. Bear form no longer says "cub cub" for "you guys"/"you all"/"you are a friend" — those now come out as "cubs", "all cubs" or "<name> like cub". Greetings and partings ("hello", "hey", "yo", "bye", "good morning"...) are now in each voice's own idiom instead of the generic "greetings"/"ho"/"farewell" — a Troll says "Hey mon", an Orc "Throm-ka", a Cat "mrrp", a Bear "rawr, hello cub" — across every race, class, form and personality. Beyond greetings, every voice now has its own replies for the everyday chat players actually type — yes/no/ok, ty/yw, gg/wp/grats, brb/afk/back, lol, heal me/oom, wait/hold on, ready, where are you, follow me/omw/incoming, careful/behind you, sorry, good luck, gotta go and more (including the forms the built-in lexicon normalizes them to), so a Troll answers "Ya mon", an Orc "Dabu, I march" and a Bear "bear smash" instead of all voices falling back to the same neutral phrasing. These whole-remark replies only fire when the phrase stands alone or as its own clause, so "I'm sure that's right" is left intact.
- **1.13.0:** Gender-aware self-reference, closing a gap versus other accent addons: Orc and Warrior no longer always call you "brother"/"shield-brother" when you say "friend" — it now matches your own character's gender ("sister"/"shield-sister" too), using the game's own gender flag rather than guessing. This only ever affects words about *your own* character, never a guess about anyone else in the sentence. A new **Gender** dropdown in settings (auto/male/female) overrides the detected value, for anyone who'd rather not rely on it.
- **1.12.0:** Replaced the Sarcastic personality with **Chaotic** — manic glee and bursts of laughter instead of dry deadpan, since sarcasm in a group's chat can land as genuinely hostile; anyone with Sarcastic picked is switched over automatically. `/rpmaxxer export` now shows a copyable link straight to the GitHub "Slang submission" issue template, above the export-data box, so it's obvious where the data actually goes.
- **1.11.0:** Personality voices can now *layer* on top of a race/class/form instead of only replacing it: a new global "Personality overlay" setting adds just the tone (openers, leads/tails, punctuation) without touching the base voice's vocabulary. All seven personalities now carry a disclaimer, since even the lighter overlay mode noticeably changes tone. Every voice (race, class and form) now has nicknames for the Alliance races too (human, dwarf, gnome, night elf), matching the style it already uses for Horde races. Fixed a word-order bug this surfaced: several voices (Bear, Cat, Chicken, Walrus, Tauren) have their own single-word swap for "night" ("dark time", "prowling hour", and so on) that ran before the race-name lookup, breaking "night elf" apart before it could be recognized as one phrase — nicknames now always run first.
- **1.10.0:** Seven personality voices, selectable per channel instead of a race/class/form: Flirty, Aggressive, Cutesy, Hype Teammate, Gloomy, Sarcastic, and Paranoid. Flirty and Aggressive dramatically rewrite your text, so the settings UI marks them "(dramatic rewrite)" in every voice dropdown and on the accent-level row. Custom word/phrase substitutions gained a matching "Personality voice" category.
- **1.9.3:** Fixed two more cases of broken word order after a swap: Orc's hardcoded "let's go" -> "to battle" word swap was firing at the same time as the newer suggestive-sentence framework, producing doubled-up lines like "I say we to battle kill the champion now!" ("to battle" is now one of the possible sentence leads instead, so it never stacks with the others). Also fixed the global "interrupt" -> "break the spell" swap reading badly in front of a direct object ("break the spell the healer") — it's now "silence", which reads correctly and is also the lingo raiders already use.
- **1.9.2:** README rewritten for readability (quick TL;DR up top, Commands/Layout as tables, Voices section now also documents all nine class voices, which were previously missing from the docs). Added `CURSEFORGE.md` with ready-to-paste CurseForge project page field values. Settings UI: the custom word/phrase section now explains what it does and that it always overrides a voice's own rules, with extra spacing added so the longer text doesn't crowd the fields below it. Fixed four voices where a "kill X" line read with broken word order after swapping (e.g. Priest's "end their suffering the boss", Troll's "send ta Bwonsamdi da boss", Druid's "return to the earth the boss", Ghost Wolf's "take as prey the boss") — all now read as correct sentences.
- **1.9.1:** Custom word/phrase substitutions now always win: they're applied before the global lexicon and before a voice's own grammar, and are shielded (the same mechanism that protects item links and color codes) so a voice can no longer silently re-swap your override afterward. The sentence-type framework (question/exclamation/command/suggestion phrasing) is now wired into every remaining voice, not just Orc, Tauren and Troll — all races, all nine classic classes, and all forms (Bear, Cat, Chicken, Walrus, Ghost Wolf) react differently depending on how a line is phrased. Login now prints a one-line reminder: "Type /rpmaxxer help for commands." Profiled `E.Speak`: ~0.2ms for a typical chat line and ~2.5ms worst case for a 250-character line across every voice, so there's no meaningful lag from this addon; a single dropped message is far more likely to be Blizzard's own chat flood throttle than anything in this addon, since the chat hook runs fully synchronously with no yield points.
- **1.9.0:** Golden-corpus regression test (`tests/samples.lua`, now run in CI) covers every race/class/form voice against 70 realistic chat lines and checks for empty output, bad spacing, broken `|c`/`|H` escape sequences, repeated words, and "a"/"an" mistakes. New sentence-type framework in the Loom engine (`E.SentenceType`, `E.ApplySentenceStyle`): Orc, Tauren and Troll now react differently to a question, an exclamation, a command, or a suggestion ("Let's go" -> Orc "To battle"), instead of only ever doing word-for-word swaps.
- **1.8.1:** Minimap button icon is now masked circular (it was showing as a square).
- **1.8.0:** Custom word/phrase substitutions: add your own replacements in settings, gated by category (race, class, form/nickname, out-of-character only, or always) so they apply exactly where you'd expect; listed with removal and included in `/rpmaxxer export`. Race, accent level and per-channel voice pickers are now proper dropdown menus instead of click-to-cycle buttons.
- **1.6.1:** Deeper form voices. Bear drops "to" in infinitives ("need to eat" -> "need eat") and drops "will"/"shall". Cat, Walrus and Chicken get haughty/laid-back/jumpy hedging phrases. Fixed a long-standing bug: "sure" was always rewritten to "indeed", breaking "I'm not sure" into "I'm not indeed" in every voice; "not sure"/"I'm sure" are now handled correctly.
- **1.6.0:** Deeper race voices. Orc thick occasionally drops a leading subject for clipped commands ("Me need help" -> "Need help"). Troll gets patois double negatives ("don't know nuttin'"). Tauren gets more formal/subjunctive phrasing ("were I in your place"). Skyborne gets a few dramatic-fronted phrases ("scarcely can I credit"). Fixed a bug where Skyborne's "wait" swap broke sentences like "I would wait".
- **1.5.5:** Small fixes: Bear greetings and "how are you", Troll "going to the", Chicken "weary bones".
- **1.5.4:** Better flow: commas after back-soon phrases, "Barry sorry," and names or friends before "that was".
- **1.5.3:** Fewer clucks and stutters for Chicken, fewer pauses for Walrus. Fixed "no problem" (Chicken, apothecary) and "good luck" (Orc thick). Cat thick keeps the comma after "grooming".
- **1.5.2:** Fixes the repeat collapse so it catches every repeat (1.5.1 missed some). Use 1.5.2, not 1.5.1.
- **1.5.1:** Speech flow: repeated words ("pod-mate pod-mate", "orrk orrk") are collapsed; intro phrases get a comma.
- **1.5.0:** Cat, Walrus and Chicken rewritten with word swaps instead of tacked-on sounds; Walrus and Chicken gain a thick level. Bear keeps its caveman voice for thanks and sorry, and has world words (honey, cave, cubs). More swaps for all four races. Sounds are rarer, and openers like "my apologies" now get a comma.
- **1.4.0:** about 350 more race-specific word swaps (family, feelings, time, danger, food and more) for Orc, Troll, Tauren and Skyborne; "a idle" now becomes "an idle".
- **1.3.0:** Orc, Troll, Tauren and Skyborne voices rebuilt: words are swapped for race words instead of adding "dabu" or "lok'tar" to the end.
- **1.2.0:** opt-in feedback and export, `tools/` for community reports, Undead thick easier to read on long words, many translation fixes, expanded dictionaries, numbered channels.
- **1.1.0:** druid forms, per-channel voices, settings window.

## Layout

| Folder | What's in it |
|---|---|
| `Loom/` | The engine — tokenizing, dictionary lookups, grammar rules, sentence-type styling |
| `Lexicon/` | Shared word lists (modern → Azeroth terms) |
| `Voices/` | One file per voice (race, class, form, or personality) |
| `Data/` | Settings, custom words, feedback storage |
| `Chat/` | Chat box hook and slash commands |
| `Interface/` | Settings window and minimap button |
| `tools/` | Scripts maintainers use to turn community reports into PRs |

Tests: `lua5.1 tests/run.lua` (unit/regression) and `lua5.1 tests/samples.lua` (golden-corpus audit).

All code is original. EzAccent, TrollChat and SpeakDaTroll inspired the idea only.
