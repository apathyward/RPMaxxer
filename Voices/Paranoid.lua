-- Paranoid: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Paranoid.lua - restructured, not
-- reinvented. Suspicious of everything, convinced someone is always listening. Light: a little
-- guarded. Heavy: full conspiracy-brain, glancing over its own shoulder mid-sentence.
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone with suspicious,
-- conspiracy-brained phrasing, so it is not picked by default for any channel and the UI
-- nudges players to check the preview before using it.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "paranoid",
		label = "Paranoid",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 0.45, randomFlavorChance = 0.02 },
			heavy = { densityCap = 0.75, randomFlavorChance = 0.05 },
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
			{ "healer", "medic I hope is trustworthy" }, { "mender", "medic I hope is trustworthy" },
			{ "traitor", "mole" }, { "traitors", "moles" }, { "thief", "snoop" }, { "thieves", "snoops" },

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

			-- frames
			{ "need help", "need help (if you're really helping)" }, { "needs help", "needs help (if anyone is really helping)" },
			{ "some help", "some help (if it's real)" }, { "your help", "your help (if it's real)" },
			{ "my help", "my help (if you trust it)" }, { "the help", "the help (if it was real)" },
			{ "for help", "for help (if anyone is really helping)" }, { "any help", "any help (if it's real)" },
			{ "more help", "more help (if it's real)" },
			{ "thanks for the help", "thanks for the help (if it was really help)" },
			{ "thank you for the help", "thank you for the help (if it was really help)" },
			{ "meet me", "meet me, in secret," }, { "meet us", "meet us, in secret," },
			{ "give up", "slip away" }, { "gave up", "slipped away" }, { "giving up", "slipping away" }, { "gives up", "slips away" },
			{ "take care", "watch your back" }, { "take a break", "lie low" },
			{ "i understand", "I understand, I think" }, { "to be honest", "if I'm honest, which is risky" },
			{ "i swear", "I swear, quietly" }, { "good luck", "good luck, watch your back" },
			{ "well fought", "well fought (supposedly)" }, { "a fine fight", "an ambush (supposedly fine)" },
			{ "a lot of", "far too many" }, { "a lot", "far too much" },
			{ "alone", "alone (or are we?)" }, { "nobody", "nobody (supposedly)" }, { "no one", "no one (supposedly)" },
			{ "nowhere", "nowhere (that I know of)" },
			{ "the others", "the others (can we trust them?)" },
		},

		modifiers = {
			good = "supposedly good", great = "suspiciously great", nice = "suspiciously nice",
			fine = "allegedly fine", okay = "allegedly okay", perfect = "suspiciously perfect",
			safe = "safe... for now", quiet = "too quiet", calm = "too calm", peaceful = "too peaceful",
			empty = "suspiciously empty", easy = "suspiciously easy", free = "free (supposedly)",
			angry = "on edge", wrathful = "on edge", mad = "on edge", happy = "cautiously pleased",
			tired = "tired of watching my back", weary = "tired of watching my back",
			afraid = "on alert", scared = "rightfully cautious",
			alone = "alone, supposedly",
			strange = "suspicious", odd = "suspicious", honest = "allegedly honest",
			ready = "prepared (I think)", prepared = "prepared (I think)",
			quickly = "fast, before they notice", fast = "fast, before they notice",
		},

		verbs = {
			{ root = "go", to = "slip away", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "slips away", ing = "slipping away", ed = "slipped away" } },
			{ root = "run", to = "sneak", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "sneaks", ing = "sneaking", ed = "snuck" } },
			{ root = "flee", to = "slip away", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { s = "slips away", ing = "slipping away", ed = "slipped away" } },
			{ root = "wait", to = "hold still", sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "holds still", ing = "holding still", ed = "held still" } },
			{ root = "hurry", to = "hurry, quietly,", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "hurries, quietly,", ing = "hurrying, quietly,", ed = "hurried, quietly," } },
			{ root = "kill", to = "silence", obj = true, regular = true, forms = { s = "silences", ing = "silencing", ed = "silenced" } },
			{ root = "slay", to = "silence", obj = true, sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "silences", ing = "silencing", ed = "silenced" } },
			{ root = "fight", to = "confront", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "confronts", ing = "confronting", ed = "confronted" } },
			{ root = "attack", to = "ambush", obj = true, regular = true },
			{ root = "defeat", to = "unmask", obj = true, regular = true },
			{ root = "find", to = "track down", obj = true, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "tracks down", ing = "tracking down", ed = "tracked down" } },
			{ root = "hide", to = "lie low", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "lies low", ing = "lying low", ed = "lay low" } },
			{ root = "trust", to = "trust (cautiously)", regular = true, forms = { s = "trusts (cautiously)", ing = "trusting (cautiously)", ed = "trusted (cautiously)" } },
			{ root = "steal", to = "snatch", obj = true, sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, forms = { s = "snatches", ing = "snatching", ed = "snatched" } },
		},

		guards = {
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
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I am, allegedly,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I will, quietly,", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that is, suspiciously,", minLevel = "heavy" },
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
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "who's asking", "keep your voice down, hi", "careful what you say, greetings", "were you followed" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "watch your back, bye", "stay vigilant, farewell", "bye, trust no one" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "morning. did you check the locks" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "evening. they come out at dusk" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night. sleep with one eye open", "night. check under the bed" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "who wants to know", "the walls have ears, so hush", "something's off, I can feel it", "can't say, might be listening", "not much, allegedly" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "how do I know you're really you", "we'll see about that", "suspicious, but nice to meet you", "can't be too careful, nice to meet you", "noted, nice to meet you, I suppose" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you doing", "how's it going", "hows it going" }, phrases = { "still being watched, but fine", "can't be too careful, but ok", "alert as always", "holding up, they haven't got me yet", "fine, probably bugged" } },
			smalltalkToday = { mode = "replace", triggers = { "how are you today" }, phrases = { "still being watched today, but fine", "can't be too careful today, but ok", "alert as always today", "holding up today, they haven't got me yet", "fine today, probably bugged" } },
			-- raw "yes"/"yep"/"yup" are pre-rewritten by the shared lexicon to "aye", "sure" to "indeed".
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Yes... but why do you ask", "Yes, I think, who wants to know" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Fine, but I'm watching", "Alright, cautiously", "Very well, quietly" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Sure, but who's asking" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course... wait, why?" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "No", "No, and don't ask again", "Absolutely not, it's a trap" } },
			thanks = { mode = "replace", triggers = { "thank you", "many thanks", "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Many thanks. Keep this quiet." } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "Sorry, I was distracted, watching", "My bad, I thought I saw something" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "Good luck, watch your back", "Luck, you'll need it" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "by the spirits", "great spirits" }, phrases = { "Whoa, did you see that", "Hm, that's... unsettling" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "I knew it", "They're onto us", "Ugh, of course" } },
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
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Back shortly, don't let anyone in", "Stepping away, watch my back" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait, did you hear that", "Hold on, something's wrong", "One moment, let me check" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Away a moment, trust no one", "Gone a second, stay alert" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Well done... too easy", "Good work, but something's off", "Well played, I suppose, hm" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "You're welcome, I think", "Don't mention it, to anyone" } },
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
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please, quietly", "Please, before it's too late" } },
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
