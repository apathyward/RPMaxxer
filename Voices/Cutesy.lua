local _, ns = ...

-- Cutesy: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Cutesy.lua - restructured, not
-- reinvented. Bubbly, diminutive, giggly: "light" is a light sprinkle of cute, "heavy" is full
-- baby-talk energy with more "~" tacked on and heavier flavor chance.
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone with giggly baby-talk, so it
-- is not picked by default for any channel and the UI nudges players to check the preview.
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "cutesy",
		label = "Cutesy",
		kind = "personality",
		raceTokens = {},
		allLower = true,
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.18 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.32 },
		},
		disclaimer = "Cutesy rewrites your message with giggly baby-talk as your main voice - check the preview if you want to stay readable. Layered on top of a race/class voice, it only adds the odd giggle, tilde and soft tail.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as Flirty/the animal-form voices).
	-- ===================================================================
	semantics = {
		phrases = {
			{ "you all", { "all of you", "everybody", "you cuties" } },
			{ "my name is", { "you can call me", "it's", "hehe, it's", "people call me", "my name's" } },
			{ "friend", "bestie" }, { "friends", "besties" },
			{ "enemy", "meanie" }, { "enemies", "meanies" },
			{ "everyone", "everyone~" }, { "people", "people~" },
			{ "home", "cozy spot" }, { "house", "cozy spot" },
			{ "fast", "zoom zoom" }, { "quickly", "zoom zoom" }, { "run", "zoom" },
			{ "fight", "scuffle" }, { "kill", "squish" },
			{ "angry", "grumpy" }, { "mad", "grumpy" },
			{ "happy", "super happy" },
			{ "tired", "sleepy" }, { "weary", "sleepy" },
			{ "gold", "shinies" }, { "money", "shinies" },
			{ "hurry", "hurry hurry~" },
			{ "afraid", "a lil scared" }, { "scared", "eek, scared" },
		},
	},

	-- ===================================================================
	-- SYNTAX -- a few heavy-only clause asides (the old "thick" table) plus the heavy-only
	-- period -> "~" punctuation shift the old applyTone() did before any flavor lead/tail.
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I am, hehe,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I'll, yay,", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that's, teehee,", minLevel = "heavy" },
		{ pattern = "%f[%a][Yy]ou are%f[%A]", replace = "you're, hehe,", minLevel = "heavy" },
		{ pattern = "%.$", replace = "~", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = { mode = "replace", triggers = { "hi", "hello", "hiya", "hey", "yo", "greetings", "ho", "sup", "howdy", "hello there", "hi there", "hey there", "well met" }, phrases = { "hiiii", "hewwo", "hiiii everyone", "hai hai~" } },
			parting = { mode = "replace", triggers = { "bye", "goodbye", "see you", "see ya", "cya", "later", "farewell", "night", "gn", "see you later", "until next time" }, phrases = { "byeee", "see ya~", "bye bye~" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning~", "morning sunshine~" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening~" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "nini~", "good night~ sweet dreams" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "super duper good, teehee", "feeling bubbly today", "great, thanks for asking~", "just peachy", "all smiles today" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "whats up", "what is up", "sup" }, phrases = { "just vibing~", "nothing much, hehe", "just being cute, obviously", "what's good~", "just here being adorable" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "yay, new friend", "eeee, hi", "so happy to meet you~", "yay, so happy", "new buddy, hooray" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "yesss~", "yep, yep", "mhm", "yup yup" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "alright", "all right", "very well" }, phrases = { "okie dokie", "okie", "alrighty" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "sure thing~" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah" }, phrases = { "nooo", "nope, nope", "no thank you", "nuh-uh" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "thank you sooo much~", "thank youuu!" } },
			thanksCasual = { mode = "replace", triggers = { "thanks" }, phrases = { "thanks~", "Thankies!" } },
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies" }, phrases = { "sowwy", "oopsie, sorry~", "so sorry" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "good luck, hugs", "luck, luck", "good luck, you got this~" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg" }, phrases = { "wowie", "oooh", "woooow" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "hehe", "teehee", "*giggles*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" }, phrases = { "yay", "so cute", "aww, nice", "adorable" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "careful, please", "oh, be careful", "watch out, okay?" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "eep, behind you" } },
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need heals", "need a heal" }, phrases = { "ouchie, heal me", "boo boo, heal please", "heal me, pretty please" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "out of sparkles", "need mana, oopsie" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm baaack", "back, hi hi" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly", "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "back in a jiffy", "be right back, don't miss me too much", "wait, wait", "hold on, hehe", "one sec" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "away for a teeny moment", "stepping away, hugs" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "yay, good job", "so well done", "you did it" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "you're welcome, hugs", "aww, any time" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I dunno", "no idea, hehe" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "same", "me too", "yes, yes" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "maybe", "mayyybe" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "of course", "totes" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no wayyy", "nuh uh" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "really?", "for realsies?" } },
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap" }, phrases = { "oh, fiddlesticks", "aw, poop", "ugh" } },
			ohno = { mode = "replace", triggers = { "oh no", "uh oh" }, phrases = { "oh noes", "uh oh" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "stop it", "nooo, stop" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry up", "move out", "let's move" }, phrases = { "let's gooo", "c'mon", "hurry, hurry" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "get 'em", "attack, pew pew", "boop them" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "ruuun", "eep, run" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatevs", "meh" } },
			please = { mode = "replace", triggers = { "please", "i beg you" }, phrases = { "pretty please", "pleeease" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help, please", "heeelp", "help me, pretty please" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "ready", "ready, yay", "all set" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are you?", "where'd everyone go?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me", "this way, c'mon" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way", "coming, coming" } },
			inc = { mode = "replace", triggers = { "incoming" }, phrases = { "incoming, eep", "here they come" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "welcome back, yay", "you're back, hi" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, hi hi", "welcome, friend" } },
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "i must go" }, phrases = { "gotta go, bye bye", "off I go" } },
			fight = { mode = "replace", triggers = { "let's fight", "to battle" }, phrases = { "fight, fight", "let's go, pew pew" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "why?", "but why though?", "why, why, why?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "what?", "what is it?", "whatcha got?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long?", "how much longer, pretty please?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that?", "ooh, who's that?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone there?", "hello? anyone? yoo-hoo" } },

			questionTail = { mode = "suffix", sentenceTypes = { question = true }, phrases = { "pwease?", "hehe~" } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "yay!!", "teehee!" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "ooh, let's", "hehe, how about we" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "pwease~", "kay~" } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Hehe~", "Teehee~", "Ooh~", "Eee~", "Yay~" } },
		},
	},
})
