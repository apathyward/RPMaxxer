-- Gangster: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Braggadocio and rhythmic street slang, confident and menacing-but-
-- playful, kept fantasy-flavored: the squad, the crew, the bag, stacks and bread.
-- Light: occasional swagger tags and a few word swaps. Heavy: constant flexing and boasting.
-- DISCLAIMER (shown in the settings UI): this voice swaps in heavy slang and swagger, so it is
-- not picked by default for any channel and the UI nudges players to check the preview first.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table) and `.overlay` (a tone-only pass over a base voice's output)
-- straight from the `pragmatics.intents` table below.
ns.RegisterVoiceV2({
	meta = {
		id = "gangster",
		label = "Gangster",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.22 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.35 },
		},
		disclaimer = "Gangster rewrites your message in boastful street slang as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds swagger leads/tails and punchier punctuation.",
	},

	morphology = {},

	semantics = {
		phrases = {
			{ "you all", { "the whole crew", "all y'all" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "they call me", "the name's", "you can call me" } },
			{ "friend", { "homie", "fam" } }, { "friends", { "homies", "fam" } },
			{ "enemy", "opp" }, { "enemies", "opps" },
			{ "gold", "stacks" }, { "money", "bread" },
			{ "everyone", "the whole crew" }, { "people", "folks" },
			{ "quickly", "quick, no cap" }, { "fast", "quick" },
			{ "the kill", "the W" },
			{ "kill", { "take out", "drop" } },
			{ "happy", "hyped" },
			{ "go home", "head to the spot" }, { "going home", "heading to the spot" },
			{ "at home", "at the spot" },
			{ "angry", "heated" },
			{ "tired", "worn out, but still standing" },
			{ "hurry", "step on it" },
			{ "afraid", "shook" }, { "scared", "shook" },
			{ "the best", "the top dog" },
			{ "my guild", "my crew" }, { "the guild", "the crew" },
			{ "party", "squad" }, { "group", "squad" },
			{ "treasure", "the bag" }, { "rich", "stacked" },
		},
	},

	-- Heavy-only boasting; each rule's output is guarded so it cannot re-match itself.
	syntax = {
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I'm", minLevel = "heavy" },
		{ pattern = "%f[%a][Yy]ou are%f[%A]", replace = "you're", minLevel = "heavy" },
		{ pattern = "%f[%a][Kk]indly%s*", replace = "", minLevel = "heavy" },
		{ pattern = "%f[%a]very%f[%A]", replace = "straight up", minLevel = "heavy" },
		{ pattern = "%.$", replace = ", you know it.", minLevel = "heavy", chance = 0.2 },
	},

	pragmatics = {
		cooldownMessages = 5,
		cooldownSeconds = 45,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "yo, what's good", "what's good, fam", "look who's here, my guy", "yo yo, the squad's here" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "peace out, fam", "catch you on the flip", "stay stacked, homie", "I'm out, respect" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "morning, fam, time to get that bread", "rise and grind, homie" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "evening, fam, still living large", "good one, homie, keep it smooth" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "night, fam, dream of stacks", "rest up, homie, we run it tomorrow" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice sees them, and "sup"/"wassup" to "how fare you" - list every raw
			-- and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "livin' large, what about you", "just flexing, what's good", "same old, running the town, you", "chillin' with the squad, you", "all gravy, flexing daily, you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "respect, fam, glad we linked up", "good to meet you, homie, stick with the squad", "pleasure's mine, you picked the right crew", "respect, fam, now you're with the squad", "good to meet you, homie, welcome to the crew" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "livin' large, fam, you", "stacked and smooth, you", "all good, running the show, you", "can't complain, the bag's full", "good, fam, the crew's eating" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "for sure, fam", "you know it", "facts" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "bet", "say less", "we good, fam" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "for sure, homie", "you got it", "bet" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "nah, fam", "no way, homie", "not happening" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "respect, fam, I owe you one", "much respect, homie", "appreciate you, the crew remembers" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "respect", "preciate it, fam", "good looking out, homie" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "my bad, fam, I'll make it right", "that's on me, homie", "my fault, respect for stickin' with me" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "go get that bag, fam", "stay lucky, homie", "good luck, you got this" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "yo, that's wild", "straight up, whoa", "no cap, that's crazy" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "aw man, not cool", "come on, fam", "that's cold, homie" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "aw, that's not good", "yo, we got a problem", "uh oh, fam, trouble" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "ha, that's funny, fam", "haha, you wild", "*laughs, smooth*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "straight fire", "that's what I'm talking about", "smooth, fam", "clean" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "watch your back, fam", "stay sharp, homie", "eyes up, squad" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "got you, one's behind you, fam", "yo, behind you, watch it" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "fam, I need a lil healing", "yo, healer, patch me up", "heal me up, homie, I'm hurtin'" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "I'm tapped out, fam, need mana", "bone dry on mana, give me a sec", "out of mana, hold the line" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm back, fam, miss me", "back in the building, squad", "yo, I'm back, did we miss the bag" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "be right back, fam, hold it down", "brb, keep the spot warm", "back in a sec, squad" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "hold up, fam", "chill a sec, homie", "hang tight, squad" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "stepping out a sec, fam", "gotta step away, hold it down", "away a minute, don't spend my stacks" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "that's how we run it", "clean work, squad", "that's how we roll, fam", "respect, flawless" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "anytime, fam", "no sweat, homie", "we got you, that's what the crew's for" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "no clue, fam", "ain't got the intel, homie", "dunno, ask the crew" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "facts, fam", "word, same here", "you said it, homie" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "could be, fam", "we'll see, homie", "maybe, let's see how it plays" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "of course, fam", "you know it", "obviously, I'm him" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no way, fam", "no cap? no way", "that's wild, no way" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "for real?", "no cap?", "straight up?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "chill, fam", "hold up, stop right there", "cut it out, homie" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "let's roll, squad", "step on it, fam", "time to move, crew" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "get 'em, squad", "take 'em out, fam", "flex on 'em, crew" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "scatter, squad", "bounce, fam, now", "dip, regroup later" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatever, fam, I'm still stacked", "don't care, I'm good", "you do you, homie" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "do me a solid, fam", "I'm askin' nice here, homie", "show some love, squad" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "squad, I need backup", "fam, I need a hand here", "yo, got my back" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "locked in, fam", "born ready, squad", "ready to run it" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where the crew at?", "yo, where you at, fam?", "where's the squad?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "roll with me, squad", "stick with me, fam", "on me, crew" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "rolling up, fam", "on my way, save me a spot", "pullin' up, squad" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "heads up, squad, opps incoming", "company's here, fam", "here they come, get ready" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "welcome back, fam", "look who's back, the squad missed you", "yo, you're back, respect" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome to the spot, fam", "welcome, you're with the crew now", "come on in, homie" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "gotta bounce, fam", "I'm out, squad, respect", "got to dip, catch you later" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "let's go, squad, time to flex", "bring it, crew", "let's scrap, fam" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "why, fam?", "why though, homie?", "what's the angle?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "what's good?", "what's the move?", "say what, fam?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long, fam?", "how long we posted up here?", "when we rolling, squad?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that, fam?", "who dat?", "who's the new face?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone in the crew?", "who's rolling with me?", "any squad out there?" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "Yo, real talk:", "Aight, fam:", "Check it:" } },
			questionTail = { mode = "suffix", sentenceTypes = { question = true }, phrases = { "fam?", "homie?", "no cap?" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "Squad, listen up:", "Here's the play:", "Aight, crew:" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "fam!", "squad!", "respect!" } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "that's how we roll!", "no cap!", "stay winning!" } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Yo,", "Aight,", "Real talk,", "Check it," } },
		},
	},
})
