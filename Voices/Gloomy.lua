-- Gloomy: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Gloomy.lua - restructured, not
-- reinvented. Resigned, deflated, perpetually expecting the worst - in the spirit of a certain
-- gloomy donkey, but in its own words. Light: a tired sigh under everything. Heavy: fully
-- deflated, exclamation points lose their nerve and trail off into "...".
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone with resigned, deflated
-- phrasing, so it is not picked by default for any channel and the UI nudges players to check
-- the preview before using it.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "gloomy",
		label = "Gloomy",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.2 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.3 },
		},
		disclaimer = "Gloomy rewrites your message with resigned, deflated phrasing as your main voice - check the preview if you want the point to still land. Layered on top of a race/class voice, it only adds sighing leads/tails and trailing punctuation.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as the other personality voices). Plain
	-- interjections/acknowledgements (yes/no/ok/sure/thanks/sorry/wow/ha...) are NOT repeated
	-- here - they're common enough words that a blanket mid-sentence swap breaks ordinary
	-- sentences (see Voices/context.md), so they live only in `pragmatics.intents` below as
	-- whole-remark replies.
	-- ===================================================================
	semantics = {
		phrases = {
			{ "you all", { "all of you", "the rest of you" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "they call me", "it's, for what it's worth", "I'm", "I suppose I'm", "I go by" } },
			{ "friend", "the one who puts up with me" }, { "friends", "the few who put up with me" },
			{ "enemy", "another thing going wrong" }, { "enemies", "more things going wrong" },
			{ "everyone", "everyone, apparently" }, { "people", "everyone, apparently" },
			{ "home", "wherever I end up" }, { "house", "wherever I end up" },
			{ "fast", "fast, not that it helps" }, { "quickly", "fast, not that it helps" },
			{ "run", "shuffle along" }, { "fight", "deal with it, somehow" }, { "kill", "deal with, eventually" },
			{ "angry", "tired of it, mostly" }, { "mad", "tired of it, mostly" },
			{ "happy", "not unhappy, for once" },
			{ "tired", "always tired, really" }, { "weary", "always tired, really" },
			{ "gold", "a little something, I guess" }, { "money", "a little something, I guess" },
			{ "hurry", "hurry, I suppose, if it matters" },
			{ "afraid", "resigned to it" }, { "scared", "it was bound to happen" },
		},
	},

	-- ===================================================================
	-- SYNTAX -- the old heavy-only "thick" table (clause asides) plus the heavy-only exclamation
	-- -> "..." punctuation shift the old applyTone() did (deflated energy losing its nerve).
	-- ===================================================================
	syntax = {
		{ pattern = "([^!?])!$", replace = "%1...", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I am, for what it's worth,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I suppose I will", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] would%f[%A]", replace = "I suppose I would", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that is, I guess,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "I suppose", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] believe%f[%A]", replace = "I suppose", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers table).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "oh. hello", "hi, if you must", "greetings, for what it's worth", "oh. it's you" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "goodbye, I guess", "farewell, not that it changes much", "bye, I suppose" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning. allegedly", "morning. another one" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening. it got dark again" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night. not that I'll sleep", "night. whatever" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "nothing good, probably", "not much, as usual", "the same gray sky, I suppose", "oh, nothing worth mentioning", "just getting through it" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "nice to meet you too, I suppose", "well, that's something, I guess", "hope it works out better than usual", "nice of you to say, anyway", "a pleasure, for now" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "oh, the usual", "could be worse, probably", "still here, somehow", "about as well as can be expected", "same as always, unfortunately" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "yes, unfortunately", "aye, for what little it's worth", "indeed, apparently", "If we must", "Yes... sigh" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "fine, so be it" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "if you insist" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course", "Naturally" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "no, probably for the best", "No, as expected", "Of course not" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "oh, thanks, I suppose", "Many thanks, I suppose." } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "thanks, for what it's worth", "Thanks, I suppose." } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "sorry, as usual", "Sorry, as always", "My fault, naturally" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "good luck, for all the good it'll do", "Good luck, you'll need it", "Luck. Ha" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "by the spirits", "great spirits" }, phrases = { "huh. figures", "Huh", "Well. That happened" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Of course", "Typical", "Ugh" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh no. Naturally", "Of course this happens" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "hah, sure", "Heh", "Ha, I suppose", "*sighs, almost smiles*" } },
			-- raw "awesome" is always pre-rewritten by the shared lexicon to "mighty".
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "How nice, I suppose", "Good, for now", "That's... something" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Careful, not that it helps", "Watch out, for all the good it does", "Careful" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you, naturally" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Heal me, if you care to", "I'm dying, as usual", "Healing would be nice, I suppose" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "Out of mana, of course", "Empty, like everything" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm back, sadly", "Back. Did anyone notice" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Back shortly, probably", "Stepping away, not that it matters" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait", "Hold on, a moment", "One moment, sigh" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Away a moment", "Gone a while, you won't miss me" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Well done, I suppose", "Good work, for once", "It could have been worse" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Don't mention it", "It was nothing, like most things" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I don't know. I rarely do", "No idea, as always" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Agreed, sadly", "Same, unfortunately", "I suppose so" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Maybe. Probably not", "Perhaps, but I doubt it" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "No way", "Never, obviously" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Really?", "Oh, really" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Stop", "Stop, please" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Let's go, I suppose", "Come on, if we must", "Fine, let's move" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Attack, for all the good it does", "Get them, I suppose" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Run, as usual", "Flee, we always do" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever", "Does it matter" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please", "Please, if it's not too much" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Help, if anyone cares", "Help me, I suppose" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Ready, I suppose", "As ready as I'll ever be" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where are you?", "Where did everyone go? Typical" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, if you like", "This way, I think" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "On my way, slowly", "Coming, I suppose" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "Incoming, of course", "Here they come. Wonderful" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back, I suppose", "You're back. Good, I think" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome, for what it's worth", "Welcome" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "I must be off".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "I have to go", "Leaving now, not that it matters" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice ever sees it
			-- (same trap the shared "let's go" group already defends against with "let us go").
			-- bare "fight" is covered by the `semantics.phrases` swap above, which also fires for
			-- a standalone "fight" (whole-remark replies are checked first and short-circuit, so
			-- both can coexist without conflict).
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Fight, I suppose", "Let's get this over with" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why? Does it matter?", "Why indeed", "Why? It won't help" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What now?", "What is it this time?", "What? More bad news?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long? Forever, probably", "How much longer? Not that it matters" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who's that? Probably bad news", "Who? Oh. Someone" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Anyone there? No, of course not", "Anyone? Didn't think so" } },

			questionTail = { mode = "suffix", sentenceTypes = { question = true }, phrases = { "not that it matters, but...", "for what it's worth." } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "I suppose we could", "not that it'll help, but we could" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "if that even helps.", "for all the good it'll do.", "Not that it'll help." } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "I suppose that's something.", "well, there it is." } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Oh.", "Well.", "Hm.", "Ugh.", "Figures." } },
		},
	},
})
