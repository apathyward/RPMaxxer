-- Aggressive: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Aggressive.lua - restructured, not
-- reinvented. Blunt, confrontational, short on patience. Light: terse and a little sharp.
-- Heavy: dialed up to full confrontation, with softeners stripped and exclamation everywhere.
-- DISCLAIMER (shown in the settings UI): this voice dramatically rewrites tone and can make a
-- harmless line read like a threat or a challenge, so it is not picked by default for any
-- channel and the UI nudges players to check the preview before using it.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "aggressive",
		label = "Aggressive",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.25 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.35 },
		},
		disclaimer = "Aggressive rewrites your message with a sharp, confrontational edge as your main voice - check the preview before sending anything you don't want to sound like a threat. Layered on top of a race/class voice, it only adds blunt leads/tails and sharper punctuation.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as the animal-form voices).
	-- ===================================================================
	semantics = {
		phrases = {
			{ "you all", { "all of you", "the lot of you", "every one of you" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "name's", "the name's", "remember it:", "they call me", "it's" } },
			{ "friend", "ally, don't push it" }, { "friends", "allies, don't push it" },
			{ "enemy", "target" }, { "enemies", "targets" },
			{ "everyone", "all of you" }, { "people", "lot of you" },
			{ "home", "base" }, { "house", "base" },
			{ "fast", "fast, obviously" }, { "quickly", "fast, obviously" },
			{ "run", "move" }, { "kill", "crush" },
			{ "angry", "furious" }, { "mad", "furious" },
			{ "happy", "fired up" },
			{ "tired", "still standing" }, { "weary", "still standing" },
			{ "gold", "spoils" }, { "money", "spoils" },
			{ "hurry", "move it" },
			{ "afraid", "on edge, not scared" }, { "scared", "on edge" },
		},
	},

	-- ===================================================================
	-- SYNTAX -- punctuation gets sharper at heavy (period forced to an exclamation), and the
	-- old heavy-only "thick" table (softeners stripped, hedges and modals bluntly shortened).
	-- ===================================================================
	syntax = {
		{ pattern = "^(.-[^.])%.$", replace = "%1!", minLevel = "heavy" },
		{ pattern = "%f[%a][Pp]lease,?%s*", replace = "", minLevel = "heavy" },
		{ pattern = "%f[%a][Kk]indly%s*", replace = "", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] think%f[%A]%s*", replace = "", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] believe%f[%A]%s*", replace = "", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]ould you%f[%A]", replace = "will you", minLevel = "heavy" },
		{ pattern = "%f[%a][Cc]ould you%f[%A]", replace = "can you", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I'm", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] would%f[%A]", replace = "I", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers table).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "yeah", "what do you want", "what", "yeah, what" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "get lost then", "whatever, I'm out", "later" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "morning. don't talk to me yet" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "evening. what" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "night. finally", "go to bed already" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "what do you want", "spit it out", "say your piece", "what now", "talk fast" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "don't waste my time", "we'll see if you're worth it", "hmph, fine", "try not to disappoint me", "good, now prove it" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "ready to fight, what about you", "fine, why do you care", "still standing, obviously", "never better, bring it on", "good enough to wreck something" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "obviously" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "fine, whatever" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "fine" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "no, end of discussion" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "yeah, whatever, thanks", "yeah, thanks" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "yeah, thanks" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "tch, my bad" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "don't screw it up" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "huh" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "damn it", "ugh", "blast" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "great, just great", "oh, perfect" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "ha", "hah, pathetic", "*snorts*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" }, phrases = { "finally", "about time", "not bad, for once" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "watch it", "don't screw this up", "careful, idiot" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "behind you, move" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "heal me, now", "where are my heals", "heal me, damn it" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "out of mana, hold on", "need mana, wait" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "back. miss me?", "I'm back, move" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "back in a sec, don't die", "hold on, back shortly" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "wait", "hold on", "hang on, damn it" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "stepping away, don't touch anything", "away a sec" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "good. finally", "about damn time", "not bad" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "yeah, yeah", "don't mention it. ever" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "how should I know", "no idea, figure it out" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "obviously", "yeah, same", "for once, agreed" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "maybe", "doubt it" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "of course", "obviously" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no way", "not a chance in hell" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "really?", "seriously?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "stop", "knock it off" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "move it", "let's go, now", "hurry up" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "kill it", "get them", "attack, now" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "run", "get out, now", "move" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatever", "don't care" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "oh, manners. there, I said it", "just do it", "do it. now." } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help, now", "need a hand here", "help me, come on" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "ready", "been ready", "ready, let's go" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where the hell are you?", "where is everyone?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me", "on me, now", "keep up" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way", "coming, hold on" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "incoming", "here they come" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "back already?", "about time you're back" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, don't slow us down", "welcome" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "gotta go", "I'm out" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice ever sees it
			-- (same trap the shared "let's go" group already defends against with "let us go").
			-- bare "fight" is left alone: it's just vocabulary, not a whole-remark reply.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "let's fight", "bring it" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "why?", "why? spit it out", "give me one good reason" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "what?", "what now?", "what do you want?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long?", "how long are we going to stand around?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that?", "who wants to know?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone there?", "anyone? speak up" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "Answer me:", "Spit it out:", "Cut to it:", "Make it quick:" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "We're doing this:", "Here's the plan, like it or not:" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "Now!", "Move!", "No excuses!" } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "Don't test me!", "Deal with it!" } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Tch.", "Hmph.", "Grr.", "Enough.", "Move." } },
		},
	},
})
