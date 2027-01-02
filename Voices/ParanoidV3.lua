-- Paranoid: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Paranoid.lua - restructured, not
-- reinvented. Suspicious of everything, convinced someone is always listening. Light: a little
-- guarded. Heavy: full conspiracy-brain, glancing over its own shoulder mid-sentence.
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone with suspicious,
-- conspiracy-brained phrasing, so it is not picked by default for any channel and the UI
-- nudges players to check the preview before using it.
local _, ns = ...
ns.RegisterVoiceV2({
	meta = {
		id = "paranoid",
		label = "Paranoid",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.45, randomFlavorChance = 0.01 },
			heavy = { densityCap = 0.75, randomFlavorChance = 0.5 },
		},
		disclaimer = "Paranoid rewrites your message with suspicious, conspiracy-brained phrasing as your main voice - check the preview before sending anything important. Layered on top of a race/class voice, it only adds wary leads/tails and the odd glance over its shoulder.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied. Plain
	-- interjections/acknowledgements (yes/no/ok/sure/thanks/sorry/wow/ha...) are NOT repeated
	-- here - a blanket mid-sentence swap breaks ordinary sentences (see Voices/context.md), so
	-- they live only in `pragmatics.intents` below as whole-remark replies.
	-- ===================================================================
	semantics = {
		phrases = {
			{ "road", { light = "road (watched)", heavy = "road (watched)" } },
			{ "hub", { light = "hub", heavy = "hub (full of eyes)" } },
			{ "mount", { light = "mount", heavy = "steed (careful)" } },
			{ "loot", { light = "stash", heavy = "loot (a trap?)" } },
			{ "priest", { light = "priest (a spy?)", heavy = "priest (listening)" } },
			{ "rest", { light = "rest", heavy = "rest (watch the exit)" } },
			{ "drop", { light = "drop", heavy = "drop (a trap?)" } },
			{ "adds", { light = "adds", heavy = "adds (listening)" } },
			{ "blade", { light = "concealed blade", heavy = "careful blade" } },
			{ "boss", { light = "boss", heavy = "boss (watching)" } },
			{ "herbs", { light = "herbs", heavy = "herbs (careful)" } },
			{ "champion", { light = "whoever is behind this", heavy = "champion (watching us)" } },
			{ "gold", { light = "gold", heavy = "stash (shh)" } },
			{ "chest", { light = "suspicious chest", heavy = "trapped chest" } },
			{ "gate", { light = "gate (watch the exit)", heavy = "gate (watch the exit)" } },
			{ "cave", { light = "cave", heavy = "cave (they are listening)" } },
			{ "merchant", { light = "merchant", heavy = "merchant (a spy?)" } },
			{ "herbs", { light = "herbs", heavy = "herbs (shh)" } },
			{ "mage", { light = "mage", heavy = "mage (watching us)" } },
			{ "sword", { light = "concealed blade", heavy = "careful sword" } },
			{ "steed", { light = "steed", heavy = "steed, suspiciously quiet" } },
			{ "nobody", { light = "nobody (supposedly)", heavy = "no one (they know)" } },
			{ "dungeon", { light = "dark hideout", heavy = "dark hideout (whisper)" } },
			{ "you all", { "all of you", "every one of you", "you people" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "that's classified, but it's", "officially, it's", "don't repeat this, it's", "allegedly, it's", "for the record, it's" } },
			-- people (the Lexicon renders boss as "champion", tank as "shield-bearer", group as "band")
			{ "friend", "someone I think I can trust" }, { "a friend", "someone I think I can trust" },
			{ "my friend", "someone I think I can trust" }, { "dear friend", "someone I think I can trust" },
			{ "friends", "the ones I trust" }, { "my friends", "the ones I trust" },
			{ "buddy", "someone I think I can trust" }, { "pal", "someone I think I can trust" },
			{ "ally", "someone on our side, supposedly" }, { "allies", "those on our side, supposedly" },
			{ "enemy", "spy" }, { "an enemy", "a spy" }, { "the enemy", "the spies" },
			{ "enemies", "spies" }, { "monster", "thing in the shadows" }, { "monsters", "things in the shadows" },
			{ "a monster", "a thing in the shadows" }, { "the monster", "the thing in the shadows" },
			{ "champion", "whoever is behind this" }, { "the champion", "whoever is behind this" },
			{ "a champion", "whoever is behind this" }, { "champions", "the ones behind this" },
			{ "shield-bearer", "decoy" }, { "a shield-bearer", "a decoy" }, { "the shield-bearer", "the decoy" },
			{ "shield-bearers", "decoys" },
			{ "band", "the ones I trust" }, { "the band", "the ones I trust" }, { "a band", "a few I trust" },
			{ "my band", "the ones I trust" }, { "our band", "the ones I trust" }, { "bands", "cells" },
			{ "party", "the ones I trust" }, { "guild", "the ones I trust" }, { "the guild", "the ones I trust" },
			{ "team", "the ones I trust" }, { "everyone", "everyone, allegedly" }, { "everybody", "everybody, allegedly" },
			{ "people", "people, allegedly" }, { "stranger", "possible spy" }, { "strangers", "possible spies" },
			{ "guards", "informants" }, { "the guards", "the informants" }, { "guard", "informant" },
			{ "healer", { light = "medic", heavy = "medic (a spy?)" } }, { "mender", { light = "medic", heavy = "medic (a spy?)" } },
			{ "traitor", "mole" }, { "traitors", "moles" }, { "thief", { light = "thief", heavy = "snoop" } }, { "thieves", { light = "thieves", heavy = "snoops" } },

			-- places and things
			{ "home", "my safehouse" }, { "at home", "at my safehouse" }, { "go home", "slip back to my safehouse" },
			{ "going home", "slipping back to my safehouse" }, { "hut", "safehouse" }, { "a hut", "a safehouse" },
			{ "the hut", "the safehouse" }, { "my hut", "my safehouse" },
			{ "tavern", "den of informants" }, { "a tavern", "a den of informants" },
			{ "the tavern", "the den of informants" }, { "inn", "den of informants" },
			{ "the inn", "the den of informants" }, { "an inn", "a den of informants" },
			{ "town", "town (full of eyes)" }, { "the town", "the town (full of eyes)" }, { "city", "city (full of eyes)" },
			{ "village", "village (everyone's watching)" },
			{ "weapon", "hidden blade" }, { "weapons", "hidden blades" }, { "a weapon", "a hidden blade" },
			{ "battle", "ambush" }, { "battles", "ambushes" }, { "a battle", "an ambush" }, { "the battle", "the ambush" },
			{ "a fight", "an ambush" }, { "the fight", "the ambush" }, { "this fight", "this ambush" },
			{ "that fight", "that ambush" }, { "good fight", "ambush (supposedly good)" },
			{ "war", "conspiracy" }, { "the war", "the conspiracy" },
			{ "food", "food (maybe poisoned)" }, { "ale", "drink (maybe poisoned)" }, { "an ale", "a drink (maybe poisoned)" },
			{ "a drink", "a drink (maybe poisoned)" }, { "dungeon", "dark hideout" }, { "deep delve", "dark hideout" },
			{ "a deep delve", "a dark hideout" }, { "the deep delve", "the dark hideout" },
			{ "gold", "stash" }, { "coin", "stash" }, { "coins", "stash" }, { "gold coins", "stash" },
			{ "money", "stash" }, { "treasure", "hidden stash" }, { "spoils", "stash" }, { "loot", "stash" },
			{ "reward", "payoff (suspicious)" }, { "rewards", "payoffs (suspicious)" },
			{ "a gift", "a suspicious gift" }, { "the gift", "the suspicious gift" },
			{ "bank", "hidden vault" }, { "price", "price (suspiciously high)" },

			-- more people and things (outputs avoid verb roots, since phrases feed the verb pass)
			{ "sword", "concealed blade" }, { "swords", "concealed blades" }, { "armor", "armor (just in case)" },
			{ "armour", "armor (just in case)" }, { "road", "road (watched)" }, { "roads", "roads (all watched)" },
			{ "steed", "getaway steed" }, { "steeds", "getaway steeds" }, { "my mount", "my getaway ride" },
			{ "your mount", "your getaway ride" }, { "a mount", "a getaway ride" }, { "the mount", "the getaway ride" },
			{ "mounts", "getaway rides" }, { "companion", "suspiciously loyal companion" },
			{ "companions", "suspiciously loyal companions" }, { "task", "task (probably a setup)" },
			{ "tasks", "tasks (probably setups)" }, { "dungeons", "dark hideouts" }, { "cities", "cities (full of eyes)" },
			{ "war party", "cabal" }, { "war parties", "cabals" }, { "the war party", "the cabal" }, { "war band", "cabal" }, { "war bands", "cabals" }, { "the war band", "the cabal" }, { "the war bands", "the cabals" }, { "the war parties", "the cabals" },
			{ "warband", "the ones I trust" }, { "the warband", "the ones I trust" }, { "my warband", "the ones I trust" },
			{ "our warband", "the ones I trust" }, { "a warband", "a cell I trust" }, { "warbands", "cells" },
			{ "leader", { light = "leader", heavy = "figurehead" } }, { "leaders", { light = "leaders", heavy = "figureheads" } }, { "player", { light = "player", heavy = "possible plant" } },
			{ "players", "possible plants" }, { "a man", "a man (probably a spy)" }, { "the man", "the man (probably a spy)" },
			{ "that man", "that man (probably a spy)" }, { "men", "men (probably spies)" },
			{ "a woman", "a woman (probably a spy)" }, { "the woman", "the woman (probably a spy)" },
			{ "that woman", "that woman (probably a spy)" }, { "women", "women (probably spies)" },
			{ "kid", "kid (possibly an informant)" }, { "kids", "kids (possibly informants)" },
			{ "youngling", "youngling (possibly an informant)" }, { "younglings", "younglings (possibly informants)" },
			{ "the king", "the king (a puppet, surely)" }, { "our king", "our king (a puppet, surely)" },
			{ "tonight", "tonight (when they move)" }, { "daylight", "daylight (no cover)" },
			{ "all day", "all day (every minute watched)" }, { "drinks", "drinks (maybe poisoned)" },
			{ "a sword", "a concealed blade" }, { "the sword", "the concealed blade" },

			-- verb collocations that must be settled before the verb pass sees the bare verb
			{ "come back", "slip back" }, { "comes back", "slips back" }, { "coming back", "slipping back" }, { "came back", "slipped back" },
			{ "come in", "slink in" }, { "come out", "slink out" }, { "come over", "slink over" }, { "come on", "keep up, quietly" },
			{ "go back", "slip back" }, { "goes back", "slips back" }, { "going back", "slipping back" }, { "went back", "slipped back" },
			{ "go in", "slip in" }, { "go inside", "slip inside" }, { "go out", "slip out" }, { "go there", "slip over there" },
			{ "went there", "slipped over there" }, { "went home", "slipped back to my safehouse" },
			{ "hurry up", "get a move on, quietly," }, { "hurried up", "got a move on, quietly," },
			{ "find out", "learn" }, { "found out", "learned" }, { "finding out", "learning" }, { "finds out", "learns" },
			{ "run out of", "be out of" }, { "runs out of", "is out of" }, { "running out of", "nearly out of" }, { "ran out of", "was out of" },
			{ "look for", "search for" }, { "looks for", "searches for" }, { "looking for", "searching for" }, { "looked for", "searched for" },
			{ "look like", "seem like" }, { "looks like", "seems like" }, { "looked like", "seemed like" }, { "look into", "investigate" },
			{ "look out for", "beware of" }, { "watch out for", "beware of" }, { "watch out", "beware" },
			{ "stay here", "lie low here" }, { "stay put", "lie low" }, { "stay behind", "lie low behind" },
			{ "stay with me", "lie low with me" }, { "stay close", "keep close" }, { "stay back", "lie low back there" },
			{ "meet at", "rendezvous at" }, { "meet in", "rendezvous in" }, { "meet up", "rendezvous" },
			{ "fight with", "confront" }, { "fight against", "confront" }, { "fights with", "confronts" },
			{ "fought with", "confronted" }, { "fighting with", "confronting" }, { "fight for", "stand up for" },
			{ "as follows", "as listed" }, { "tired of", "sick of" }, { "weary of", "sick of" }, { "the following", "the next" }, { "sleeping bag", "bedroll" },
			{ "sold out", "cleaned out" }, { "told you so", "warned you" }, { "let us say", "let us suppose" },
			{ "help me", "help me (quietly)" }, { "help you", "help you (quietly)" },
			{ "help us", "help us (if it's real help)" }, { "i lost", "I was set up and lost" },
			{ "we lost", "we were set up and lost" }, { "they lost", "they were set up and lost" },
			{ "you lost", "you were set up and lost" },

			-- frames
			{ "need help", "need help (if you're really helping)" }, { "needs help", "needs help (if anyone is really helping)" },
			{ "some help", "some help (if it's real)" }, { "your help", "your help (if it's real)" },
			{ "my help", "my help (if you trust it)" }, { "the help", "the help (if it was real)" },
			{ "for help", "for help (if anyone is really helping)" }, { "any help", "any help (if it's real)" },
			{ "more help", "more help (if it's real)" },
			{ "thanks for the help", "thanks for the help (if it was really help)" },
			{ "thank you for the help", "thank you for the help (if it was really help)" },
			{ "meet me", "meet me in secret" }, { "meet us", "meet us in secret" },
			{ "give up", "slip away" }, { "gave up", "slipped away" }, { "giving up", "slipping away" }, { "gives up", "slips away" },
			{ "take care", "watch your back" }, { "take a break", "lie low" },
			{ "i understand", "I understand, I think" }, { "to be honest", "if I'm honest, which is risky" },
			{ "i swear", "I swear, quietly" }, { "good luck", "good luck, watch your back" },
			{ "well fought", "well fought (supposedly)" }, { "a fine fight", "an ambush (supposedly fine)" },
			{ "a lot of", "far too many" }, { "a lot", "far too much" },
			{ "alone", "alone (or are we?)" }, { "nobody", "nobody (supposedly)" }, { "no one", "no one (supposedly)" },
			{ "nowhere", "nowhere (that I know of)" },
			{ "the others", "the others (can we trust them?)" },
			{ "anybody", { light = "anybody (watching us?)", heavy = "anybody (listening?)" } },
			{ "anyone", { light = "anyone (watching us?)", heavy = "anyone (listening?)" } },
			{ "someone", { light = "someone (a spy?)", heavy = "someone (listening?)" } },
			{ "somebody", { light = "somebody", heavy = "somebody (listening?)" } },
			{ "flight master", { light = "flight master", heavy = "flight master (a spy?)" } },
			{ "weather", { light = "weather", heavy = "weather (a trap?)" } },
			{ "plan", { light = "plan", heavy = "plan (a trap?)" } },
			{ "door", { light = "door", heavy = "door (who's behind it?)" } },
			{ "key", { light = "key", heavy = "key (stolen?)" } },
			{ "camp", { light = "camp", heavy = "camp (they're watching)" } },
			{ "tower", { light = "tower", heavy = "tower (watchers inside)" } },
			{ "bridge", { light = "bridge", heavy = "bridge (a trap?)" } },
			{ "ship", { light = "ship", heavy = "ship (a trap?)" } },
			{ "zeppelin", { light = "zeppelin", heavy = "zeppelin (a trap?)" } },
			{ "mail", { light = "mail", heavy = "mail (opened, surely)" } },
			{ "creature", { light = "creature (watching)", heavy = "creature (watching us)" } },
			{ "elite", { light = "elite", heavy = "elite (a spy?)" } },
			{ "resurrection", { light = "resurrection", heavy = "resurrection (no one watching?)" } },
			{ "mining", { light = "mining", heavy = "mining (careful)" } },
			{ "recipe", { light = "recipe", heavy = "recipe (a trap?)" } },
			{ "flasks", { light = "flasks", heavy = "flasks (suspicious)" } },
			{ "battleground", { light = "battleground", heavy = "battleground (a trap?)" } },
			{ "rogue", { light = "rogue", heavy = "rogue (a spy?)" } },
			{ "mailbox", { light = "mailbox", heavy = "mailbox (watched)" } },
			{ "map", { light = "map", heavy = "map (who drew it?)" } },
			{ "invite", { light = "invite (suspicious)", heavy = "invite (a trap?)" } },
			{ "outside", { light = "outside", heavy = "outside (they're watching)" } },
			{ "water", { light = "water (careful)", heavy = "water (watched)" } },
			{ "tomorrow", { light = "tomorrow", heavy = "tomorrow (if they let us)" } },
			{ "risky", { light = "risky (a trap?)", heavy = "risky (they know)" } },
			{ "stuck", { light = "stuck", heavy = "stuck (a trap?)" } },
			{ "lost", { light = "lost", heavy = "lost (a trap?)" } },
			{ "stack up", { light = "stack up", heavy = "stack up behind me" } },
			{ "teacher", { light = "teacher", heavy = "teacher (a spy?)" } },
			{ "trainer", { light = "trainer", heavy = "trainer (a spy?)" } },
			{ "market", { light = "market", heavy = "market (full of spies)" } },
			{ "auction hall", { light = "auction hall", heavy = "auction hall (full of spies)" } },
			{ "portal", { light = "portal", heavy = "portal (a trap?)" } },
		},

		modifiers = {
			["almost"] = { light = "almost", heavy = "nearly" },
			["anyone"] = { light = "anyone", heavy = "anyone at all" },
			["someone"] = { light = "someone", heavy = "some stranger" },
			good = "supposedly good", great = "suspiciously great", nice = "suspiciously nice",
			fine = "allegedly fine", okay = "allegedly okay", perfect = "suspiciously perfect",
			safe = "supposedly safe", quiet = "too quiet", calm = "too calm", peaceful = "too peaceful",
			empty = "eerily empty", easy = "alarmingly easy", free = "free (supposedly)",
			angry = "on edge", wrathful = "on edge", mad = "on edge", happy = "cautiously pleased",
			tired = "sleepless", weary = "sleepless",
			afraid = "wary", scared = "rightfully wary",
			alone = "alone, supposedly",
			strange = "suspicious", odd = "eerie", honest = "allegedly honest",
			ready = "prepared (I think)", prepared = "prepared (I think)",
			quickly = "quietly and fast", fast = "suspiciously fast",
			bad = "ominous", big = "conspicuously big", small = "inconspicuous", strong = "suspiciously strong",
			weak = "suspiciously weak", slow = "suspiciously slow", dead = "supposedly dead", new = "suspiciously new",
			simple = "alarmingly easy", mighty = "unnervingly good",
		},

		verbs = {
			-- go/run/fight are ambiguous ("go ahead", "run out of", "an easy fight"), so they live in guards below
			{ root = "flee", to = "slip away", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { s = "slips away", ing = "slipping away", ed = "slipped away" } },
			{ root = "kill", to = "silence", obj = true, regular = true, forms = { s = "silences", ing = "silencing", ed = "silenced" } },
			{ root = "slay", to = "silence", obj = true, sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "silences", ing = "silencing", ed = "silenced" } },
			{ root = "find", to = "track down", obj = true, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "tracks down", ing = "tracking down", ed = "tracked down" } },
			{ root = "hide", to = "lie low", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "lies low", ing = "lying low", ed = "lay low" } },
			{ root = "steal", to = "snatch", obj = true, sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, forms = { s = "snatches", ing = "snatching", ed = "snatched" } },
			{ root = "follow", to = "tail", sourceForms = { s = "follows", ing = "following", ed = "followed" }, forms = { s = "tails", ing = "tailing", ed = "tailed" } },
			{ root = "try", to = "attempt", regular = true },
			{ root = "buy", to = "procure", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "procures", ing = "procuring", ed = "procured" } },
			{ root = "defend", to = "stand guard for", obj = true, regular = true, forms = { s = "stands guard for", ing = "standing guard for", ed = "stood guard for" } },
		},

		guards = {
			-- go: only swapped before a destination word, never "go ahead"/"go on"/"going to <verb>"
			{ word = "go", to = "slip away", before = { "to", "with", "into", "after", "through", "over", "alone", "first", "now", "without" } },
			{ word = "goes", to = "slips away", before = { "to", "with", "into", "after", "through", "over", "alone", "first", "now" } },
			{ word = "going", to = "slipping away", before = { "with", "into", "after", "through", "over", "alone", "first", "without" } },
			{ word = "went", to = "slipped away", before = { "to", "with", "into", "after", "through", "over", "alone", "first", "without" } },
			-- run: only when it means moving fast
			{ word = "run", to = "sneak", before = { "away", "to", "from", "for", "past", "behind", "back", "home", "off", "in", "out", "through", "around", "ahead", "into", "up", "down", "now", "there", "here" } },
			{ word = "run", to = "sneak", atEnd = true },
			{ word = "runs", to = "sneaks", before = { "away", "to", "from", "for", "past", "behind", "back", "home", "off", "in", "out", "through", "around", "ahead", "into" } },
			{ word = "running", to = "sneaking", before = { "away", "to", "from", "for", "past", "behind", "back", "home", "off", "in", "out", "through", "around", "ahead", "into", "up", "down", "now", "there", "here" } },
			{ word = "running", to = "sneaking", atEnd = true },
			{ word = "ran", to = "snuck", before = { "away", "to", "from", "for", "past", "behind", "back", "home", "off", "in", "out", "through", "around", "ahead", "into", "up", "down", "there", "here" } },
			{ word = "ran", to = "snuck", atEnd = true },
			-- fight: noun after a determiner or adjective, verb otherwise
			{ word = "fight", to = "ambush", after = { "a", "the", "this", "that", "another", "one", "good", "great", "big", "hard", "easy", "tough", "epic", "fine", "long", "short", "final", "first", "last", "next", "boss", "our", "my", "your", "their", "his", "her", "no", "every", "each", "fair", "real", "bad", "simple", "whole", "entire", "same", "first" } },
			{ word = "fight", to = "confront", notAfter = { "a", "the", "this", "that", "another", "one", "good", "great", "big", "hard", "easy", "tough", "epic", "fine", "long", "short", "final", "first", "last", "next", "boss", "our", "my", "your", "their", "his", "her", "no", "every", "each", "fair", "real", "bad", "simple", "whole", "entire", "same" } },
			{ word = "fights", to = "ambushes", after = { "the", "these", "those", "many", "all", "two", "three", "some", "more", "few", "good", "big", "hard", "boss", "our", "my", "your", "their" } },
			{ word = "fights", to = "confronts", notAfter = { "the", "these", "those", "many", "all", "two", "three", "some", "more", "few", "good", "big", "hard", "boss", "our", "my", "your", "their" } },
			{ word = "fighting", to = "confronting" },
			{ word = "fought", to = "confronted" },
			-- night: not the race ("night elf") and not "good night"
			{ word = "night", to = "night (when they move)", notBefore = { "elf", "elves", "elven", "elf's", "warrior", "warriors", "blade", "sabre", "watch", "time" }, notAfter = { "good" } },
			-- "tank" the verb (the noun is pre-renamed by the Lexicon); "boss" may survive un-renamed
			{ word = "tank", to = "take the hits from", before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "whoever" } },
			{ word = "tank", to = "take the hits", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "whoever" } },
			{ word = "spoils", to = "snatch", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- the old heavy-only "thick" table: conspiratorial asides mid-clause.
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a]war%-bands%f[%A]", replace = "cabals" },
		{ pattern = "%f[%a]war%-band%f[%A]", replace = "cabal" },
		{ pattern = "%f[%a]([Aa])n bone%-weary%f[%A]", replace = "%1n exhausted" },
		{ pattern = "%f[%a]bone%-weary%f[%A]", replace = "exhausted" },
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I am, allegedly,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I will, quietly,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "I suspect", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] believe%f[%A]", replace = "I suspect", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers table).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "who's asking", "hi, keep it down", "careful, greetings", "were you followed", "who's asking, hello", "hi. Anyone see you", "hello. Shh", "oh, it's you. Prove it", "hey. Look behind you", "hi, I'm watching", "hello, if that's you", "greetings. Shh" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya", "later", "laters", "ttyl" }, phrases = { "watch your back, bye", "stay vigilant, farewell", "bye, trust no one", "goodbye. Take the back way", "bye. Tell no one", "see you. If I'm not followed", "later. Check behind you", "farewell. Stay off the main roads", "bye, and don't look back", "see you. Act normal on the way out" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "morning. did you check the locks", "good morning. Did anyone follow you", "morning. Anything strange overnight", "good morning. The streets feel too quiet", "morning. Who's up this early", "good morning. Stay alert today", "morning. I didn't sleep, in case you wondered", "good morning, if it's really morning" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "evening. they come out at dusk", "good evening. Stay where the light is", "evening. Lock up early", "good evening. Did you notice the shadows", "afternoon. It's too quiet", "good afternoon. Keep your back to the wall", "evening. Nothing good happens after dark", "good evening, if it's safe out" } },
			nightTime = { mode = "replace", triggers = { "good night", "gn", "night", "nighty night" }, phrases = { "good night. sleep with one eye open", "night. check under the bed", "good night. Lock the door twice", "night. Keep one ear open", "good night. Don't trust the quiet", "night. Watch the windows", "good night. They're out there", "night. Sleep lightly", "good night. Leave a light on" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "who wants to know", "the walls have ears, so hush", "something's off, I can feel it", "can't say, might be listening", "not much, allegedly" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "how do I know you're really you", "we'll see about that", "suspicious, but nice to meet you", "can't be too careful, nice to meet you", "noted, nice to meet you, I suppose" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you doing", "how's it going", "hows it going" }, phrases = { "still being watched, but fine", "can't be too careful, but ok", "alert as always", "holding up, they haven't got me yet", "fine, probably bugged" } },
			smalltalkToday = { mode = "replace", triggers = { "how are you today" }, phrases = { "still being watched today, but fine", "can't be too careful today, but ok", "alert as always today", "holding up today, they haven't got me yet", "fine today, probably bugged" } },
			-- raw "yes"/"yep"/"yup" are pre-rewritten by the shared lexicon to "aye", "sure" to "indeed".
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Yes... but why do you ask", "Yes, I think, who wants to know", "Yes. Keep your voice down", "Yeah. But who told you", "Yes. Don't repeat it", "Yep, and I didn't say that", "Yes, unfortunately, they know", "Indeed. I've been saying that", "Yes. Someone's listening, though" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right", "k", "kk", "kay" }, phrases = { "Fine, but I'm watching", "Alright, cautiously", "Very well, quietly" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Sure, but who's asking" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course... wait, why?" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "No", "No, and don't ask again", "Absolutely not, it's a trap", "No. That's exactly what they want", "Nope. Not falling for it", "No. Who put you up to this", "Nah. Too suspicious", "No. Someone's been talking", "No, and keep your voice down", "Never. I see what you're doing" } },
			thanks = { mode = "replace", triggers = { "thank you", "many thanks", "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Many thanks. Keep this quiet.", "Thanks. Don't tell anyone", "Thank you. I owe you, quietly", "Thanks. You didn't see me here", "Thanks. I'll remember who helped", "Thank you. Let's not speak of it", "Thanks, I think. Can I trust this", "Thanks. Did anyone see that", "Much appreciated. Stay sharp" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "Sorry, I was distracted, watching", "My bad, I thought I saw something", "Sorry. I thought we were being watched", "Sorry, I didn't mean to draw attention", "My fault. I should have checked first", "Sorry. I'm jumpy, that's all", "Apologies. I got spooked", "I'm sorry. I don't trust anyone, even myself", "Sorry. Forgive me, I'm on edge" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "supposedly good fortune and supposedly good fighting", "supposedly good fortune, and may your blades stay sharp" }, phrases = { "Good luck, watch your back", "Luck, you'll need it", "Good luck. Check every corner", "Good luck. Trust no one out there", "Good luck. Stay out of sight", "Good luck. Don't go alone", "Good luck. Keep your eyes open", "Good luck. Come back in one piece", "Luck to you. Someone's watching" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "grats", "gz", "gratz" }, phrases = { "Congratulations. Too good to be true", "Congrats. Don't let them see you celebrate", "Well done. Stay sharp anyway", "Congrats. I mean it, I think", "Congratulations. Keep it quiet", "Congrats. Enjoy it before something goes wrong", "Congrats. Who's jealous now", "Congratulations. Don't let your guard down" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "by the spirits", "great spirits" }, phrases = { "Whoa, did you see that", "Hm, that's... unsettling" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung", "wtf", "what in the nether", "what the hell" }, phrases = { "I knew it", "They're onto us", "Ugh, of course", "What is going on, who is behind this" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh no, they found us", "I knew this would happen" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "Heh, nervously", "Ha... was that a joke?", "*laughs, looking around*" } },
			-- raw "awesome" is always pre-rewritten by the shared lexicon to "mighty".
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "Nice... too nice", "Good, suspiciously good", "Hm, that's fine, I guess" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Careful, they're watching", "Watch out, it's a trap", "Be careful, trust no one" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you, I knew it" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Heal me, quickly, before they notice", "I'm hurt, don't tell anyone, heal me", "Need healing, discreetly" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "Out of mana, don't tell them", "Low on mana, they'll know" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm back, did anyone follow me", "Back, was anyone watching" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly", "brb", "back soon", "right back" }, phrases = { "Back shortly, don't let anyone follow", "Stepping away, watch my back" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait, did you hear that", "Hold on, something's wrong", "One moment, let me check" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post", "afk", "away from keyboard" }, phrases = { "Away a moment, trust no one", "Gone a second, stay alert" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight", "gg", "gj", "wp" }, phrases = { "Well done... too easy", "Good work, but something's off", "Well played, I suppose, hm" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries", "np", "yw" }, phrases = { "You're welcome, I think", "Don't mention it, to anyone", "No problem. Keep it between us", "Anytime. Just don't tell anyone", "You're welcome. Did anyone see", "It's nothing. Stay quiet", "No trouble. Watch your back", "Sure. You'd do the same, I hope", "No worries. Forget I was here" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I don't know, and that worries me", "No idea, which is suspicious" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Agreed, cautiously", "Same, but keep it quiet", "I suppose, hm" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Maybe, it's hard to say", "Perhaps, but who's asking" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "No way, it's a trap", "Never, they'd know" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Really? Who told you?", "Is that so? How do you know?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Stop, listen", "Stop, did you hear that" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Let's go, quietly", "Move, before they notice", "Hurry, stay low" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Get them before they get us", "Attack, carefully", "Strike first" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Run, they're coming", "Flee, don't look back", "Get out, now" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever, I don't trust it", "Fine, suspicious as it is" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would", "pls", "plz", "pretty please" }, phrases = { "Please, quietly", "Please, before it's too late" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Help, they're here", "Help me, quietly", "I need help, trust me" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Ready, I guess, are we sure", "Ready, stay alert", "I'm ready, watch the shadows" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where are you? Were you followed?", "Where did everyone go? Too quiet" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, stay low", "This way, quietly" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "On my way, carefully", "Coming, keeping to the shadows" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "Incoming, I told you", "They're here, I knew it" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back, were you followed?", "You're back, anyone see you?" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome, we don't get many visitors", "Welcome, cautiously" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "I must be off".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "I have to go, they're watching", "Leaving, don't follow me" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice ever sees it
			-- (same trap the shared "let's go" group already defends against with "let us go").
			-- bare "fight" is covered by the `semantics.phrases` swap above.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Fight, they're after us", "Let's fight, carefully" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why? Why do you want to know?", "Why? Who's asking?", "Why? That's suspicious" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What? What did you hear?", "What now? They're watching", "What? Keep your voice down" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long? Too long, they'll find us", "How long? We can't stay here" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who's that? Don't trust them", "Who? Who sent them?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Anyone there? I know you're there", "Anyone? Show yourself" } },

			-- Rare, context-triggered tags only (no stock openers/closers); the pattern may be tested
			-- against the source or the translated text.
			fightTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "ambush", phrases = { "keep your voice down!", "they're listening!" } },
			fightTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "fight", phrases = { "keep your voice down!", "they're listening!" } },
			stashTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "stash", phrases = { "...don't flaunt it", "...and don't tell anyone" } },
			gold = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "gold", phrases = { "...don't flaunt it", "...and don't tell anyone" } },
		},
	},
})
