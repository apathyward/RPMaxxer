-- Hype Teammate: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Hype.lua - restructured, not
-- reinvented. Relentlessly positive and encouraging, like the best cheerleader in the raid.
-- Light: upbeat. Heavy: full hype-squad energy, more exclamation and rallying cries.
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone dramatically, so it is not
-- picked by default for any channel and the UI nudges players to check the preview before using it.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "hype",
		label = "Hype Teammate",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.25 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.35 },
		},
		disclaimer = "Hype Teammate rewrites your message with relentless cheerleader energy as your main voice - check the preview before anything serious goes out. Layered on top of a race/class voice, it only adds hype leads/tails and exclamation points.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as the animal-form voices).
	-- ===================================================================
	semantics = {
		phrases = {
			{ "you all", { "the squad", "all of you legends", "team" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "you can call me", "I'm", "name's", "it's", "glad to say I'm" } },
			{ "friend", "teammate" }, { "friends", "teammates" },
			{ "enemy", "challenge" }, { "enemies", "challenges" },
			{ "everyone", "team" }, { "people", "team" },
			{ "home", "home base" }, { "house", "home base" },
			{ "fast", "lightning fast" }, { "quickly", "lightning fast" },
			{ "run", "sprint" }, { "fight", "give it our all" },
			{ "kill", "take down, nice work" },
			{ "angry", "fired up" }, { "mad", "fired up" },
			{ "happy", "pumped" },
			{ "tired", "worn out, but worth it" }, { "weary", "worn out, but worth it" },
			{ "gold", "rewards" }, { "money", "rewards" },
			{ "hurry", "let's go, let's go" },
			{ "afraid", "a little nervous, but ready" }, { "scared", "nervous, but we've got this" },
			-- raw "sure" is always pre-rewritten by the shared lexicon to "indeed" before this
			-- voice ever sees it, so both arrive here together.
			{ "indeed", "for sure" },
		},
	},

	-- ===================================================================
	-- SYNTAX -- punctuation gets more excited at heavy (period forced to an exclamation), and
	-- the old heavy-only "thick" table (a couple of asides, plus "good"/"nice" dialed up).
	-- ===================================================================
	syntax = {
		{ pattern = "^(.-[^.])%.$", replace = "%1!", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I am, totally,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I'll, no doubt,", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that's, seriously,", minLevel = "heavy" },
		{ pattern = "%f[%a][Gg]ood%f[%A]", replace = "amazing", minLevel = "heavy" },
		{ pattern = "%f[%a][Nn]ice%f[%A]", replace = "awesome", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers table).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "hey team", "hey hey", "hey everyone", "LET'S GO, hello" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "you've got this, bye", "stay awesome, bye", "later, champ" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "GOOD MORNING TEAM", "rise and grind" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening, let's finish strong" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night, champ, rest up", "sleep hard, win harder" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "what is up" }, phrases = { "ready to go, team", "what's the plan, let's do this", "just hyped for whatever's next", "locked in, what do we need", "let's make it happen" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "awesome to have you", "let's do great things together", "so glad you're here", "welcome to the team", "this is gonna be great" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going" }, phrases = { "feeling great, let's go", "pumped and ready", "never better, team", "amazing, thanks for asking", "ready to crush it" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye" }, phrases = { "absolutely" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "alright", "very well", "all right" }, phrases = { "you got it" } },
			ofcourse = { mode = "replace", triggers = { "of course", "certainly" }, phrases = { "of course", "obviously" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah" }, phrases = { "not this time, but good effort" } },
			thanksCasual = { mode = "replace", triggers = { "thanks" }, phrases = { "appreciate you", "thanks, team!" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "thank YOU, team", "thanks, team!" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "my fault", "i'm sorry", "i am sorry", "apologies", "my apologies" }, phrases = { "my bad, let's keep going" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "you've got this" } },
			-- raw "wow" is always pre-rewritten by the shared lexicon to "by the ancestors"/"by
			-- the spirits" before this voice ever sees it.
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "by the spirits", "great spirits" }, phrases = { "WOW", "oh my gosh" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "ugh", "dang", "come on" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "oh no", "oh no no no" } },
			-- "hah" is the only one of these forms the shared lexicon leaves untouched; lol/ha/
			-- lmao/ha ha all funnel to "haha, love it" and hehe/heh to "haha" via other explicit
			-- vocabulary in the old voice, so they're split into their own intents below.
			laugh = { mode = "replace", triggers = { "hah" }, phrases = { "HAHA", "hahaha, no way", "*loses it*" } },
			laughHaha = { mode = "replace", triggers = { "lol", "haha", "ha", "lmao", "ha ha" }, phrases = { "haha, love it" } },
			laughHeh = { mode = "replace", triggers = { "hehe", "heh" }, phrases = { "haha" } },
			-- raw "awesome" is always pre-rewritten by the shared lexicon to "mighty".
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat", "mighty" }, phrases = { "LET'S GO", "huge", "that's insane", "sick" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "watch out", "careful, careful", "heads up" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "behind you, GO" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "heals, heals", "heal me, let's go", "need healing, come on" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "out of mana, hold up", "need mana, one sec" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "i'm BACK", "back, let's go" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "back in a sec", "be right back, hold the hype" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "wait", "hold up", "one sec" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "away a sec", "stepping away, keep the energy up" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "LET'S GO", "huge, well done", "massive" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "any time", "you got it" } },
			-- "not sure" is always pre-rewritten by the shared lexicon to "not certain".
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure", "not certain" }, phrases = { "no idea", "who knows, let's find out" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "maybe", "could be, could be" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no way", "NO WAY" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "really?", "wait, really?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "stop", "hold up" } },
			-- bare "hurry" is just vocabulary (see semantics.phrases); "let's move" gets
			-- uncontracted to "let us move" before this voice ever sees it (same trap the
			-- shared "let's go" group already defends against with "let us go").
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry up", "move out", "let's move", "let us move" }, phrases = { "LET'S GO", "come on, come on", "move, move" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "GET THEM", "attack, go, go", "hit it" } },
			-- bare "run" is just vocabulary (see semantics.phrases).
			run = { mode = "replace", triggers = { "flee", "run away", "get out" }, phrases = { "RUN", "go, go, go, out" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatever", "eh" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "please", "come on, please" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help", "help, help", "need help here" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "READY", "ready, let's go", "so ready" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are you?", "where's everyone?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me", "on me, go" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way", "coming, coming" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "INCOMING", "here they come" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "WELCOME BACK", "you're back, let's go" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome", "welcome, let's go" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "i must go", "gotta go", "got to go" }, phrases = { "gotta go", "i'm out, peace" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice ever sees it
			-- (same trap the shared "let's go" group already defends against with "let us go").
			-- bare "fight" is left alone: it's just vocabulary, not a whole-remark reply.
			fight = { mode = "replace", triggers = { "let us fight", "to battle" }, phrases = { "LET'S FIGHT", "fight, fight" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "WHY?", "why though? let's hear it", "why? tell me, tell me" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "WHAT?", "what happened? let's go", "what's up, what's up?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long? let's GO", "how long? i'm ready now" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that? welcome", "who is THAT?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone there? let's go", "anyone? i'm here" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "Quick question, team:", "Hey, real talk:" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "Team, how about we", "Let's all" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "Let's gooo!", "You've got this!" } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "Let's go!!", "We've got this!", "That's the energy!" } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Hey team!", "Alright, let's do this.", "Woo!", "Let's run it back!", "Big moment!" } },
		},
	},
})
