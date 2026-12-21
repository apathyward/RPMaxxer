-- Cold: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Cold.lua - restructured, not
-- reinvented. Clipped and unbothered. Filler, flattery and exclamation marks are cut,
-- pleasantries become a curt acknowledgement, and short remarks shrink to a word - or to "...".
-- Light: trimmed and flat. Heavy: long lines are cut off at ten words with "...", and an
-- exclamation sometimes gets a flat "That is all." tacked on.
-- DISCLAIMER (shown in the settings UI): this voice cuts messages down - filler, warmth and
-- exclamation marks go - so check the preview before anything that needs to land gently.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
local tenWords = ("%S+%s+"):rep(9) .. "%S+"

-- After a ten-word cut: drop the trailing punctuation, then any dangling function word the cut
-- left hanging ("... out of..." -> "..."), repeating so "of the" goes too.
local cutTail = { { pattern = "[,;:%.!%?]+%.%.%.$", replace = "...", minLevel = "heavy" } }
for _ = 1, 2 do
	for _, w in ipairs({ "for", "of", "to", "in", "on", "at", "with", "from", "by", "into", "about", "the", "a", "an", "and", "or", "but", "my", "your", "his", "her", "our", "their", "that", "this", "as", "than", "if", "because", "so" }) do
		cutTail[#cutTail + 1] = { pattern = "%s+" .. w .. "%.%.%.$", replace = "...", minLevel = "heavy" }
	end
	cutTail[#cutTail + 1] = { pattern = "[,;:%.!%?]+%.%.%.$", replace = "...", minLevel = "heavy" }
end

ns.RegisterVoiceV2({
	meta = {
		id = "cold",
		label = "Cold",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.3 },
		},
		disclaimer = "Cold cuts your message down - filler, warmth and exclamation marks are removed and short remarks shrink to a word or to \"...\" - so check the preview before anything that needs to land gently. Layered on top of a race/class voice, it only adds the occasional flat closer.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence swaps, always applied: filler goes, warmth cools.
	-- Plain interjections (yes/no/ok/thanks/sorry/wow...) live in the intents below.
	-- ===================================================================
	semantics = {
		phrases = {
			{ "my name is", { "I'm", "name's", "call me", "I'm called", "it's" } },
			-- filler goes
			{ "very", "" }, { "really", "" }, { "so", "", chance = 0.6 }, { "just", "" }, { "totally", "" }, { "honestly", "" }, { "basically", "" },
			{ "literally", "" }, { "kind of", "" }, { "sort of", "" }, { "a bit", "" }, { "a little", "" }, { "quite", "" }, { "pretty", "", chance = 0.7 },
			{ "actually", "" }, { "you know", "" }, { "i mean", "" }, { "i think", "" }, { "i guess", "" }, { "i feel like", "" },
			{ "to be honest", "" }, { "to be fair", "" }, { "obviously", "" }, { "definitely", "" }, { "absolutely", "" }, { "super", "" }, { "extremely", "" }, { "incredibly", "" },
			{ "thank you so much", "noted" }, { "thank you very much", "noted" }, { "thanks a lot", "noted" },
			-- warmth cools
			{ "amazing", "fine" }, { "awesome", "fine" }, { "wonderful", "fine" }, { "fantastic", "fine" }, { "great", "fine" }, { "excellent", "fine" }, { "perfect", "fine" }, { "beautiful", "fine" }, { "lovely", "fine" },
			{ "love", "tolerate" }, { "loved", "tolerated" }, { "adore", "tolerate" }, { "excited", "aware" }, { "thrilled", "aware" }, { "happy", "fine" }, { "glad", "fine" }, { "fun", "tolerable" },
 { "buddy", "you" }, { "pal", "you" }, { "mate", "you" }, { "dude", "you" }, { "bro", "you" }, { "man", "you" }, { "guys", "you lot" },
			{ "sweetheart", "you" }, { "darling", "you" }, { "dear", "you" }, { "everyone", "all of you" }, { "everybody", "all of you" },
			{ "terrible", "bad" }, { "horrible", "bad" }, { "awful", "bad" }, { "disaster", "problem" }, { "nightmare", "problem" }, { "crazy", "odd" }, { "insane", "odd" },
			{ "hate", "dislike" }, { "furious", "annoyed" }, { "angry", "annoyed" }, { "scared", "concerned" }, { "afraid", "concerned" }, { "terrified", "concerned" },
			{ "want to", "will" }, { "would like to", "will" }, { "would love to", "will" }, { "can't wait", "will wait" }, { "need to", "will" },
			{ "i'm sorry", "noted" }, { "i am sorry", "noted" }, { "my apologies", "noted" }, { "apologies", "noted" },
			{ "oh my god", "hm" }, { "oh my", "hm" },
			{ "a lot", "" }, { "lots", "some" }, { "tons", "some" }, { "forever", "a while" }, { "ages", "a while" }, { "everything", "it" },
		},
		guards = {
			{ word = "friend", to = "friend", after = { "my", "your", "his", "her", "our", "their", "a", "the", "old", "good", "best", "close" } },
			{ word = "friend", to = "you", notAfter = { "my", "your", "his", "her", "our", "their", "a", "the", "old", "good", "best", "close" } },
			{ word = "friends", to = "friends", after = { "my", "your", "his", "her", "our", "their", "the", "old", "good", "best", "close" } },
			{ word = "friends", to = "you lot", notAfter = { "my", "your", "his", "her", "our", "their", "the", "old", "good", "best", "close" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- tone shaping: exclamation marks go flat and repeated punctuation collapses
	-- (all levels); at heavy a line longer than ten words is cut off with "...". Rules run in
	-- order and none re-matches its own output.
	-- ===================================================================
	syntax = {
		{ pattern = "!+", replace = "." },
		{ pattern = "%?%?+", replace = "?" },
		{ pattern = "%.%.%.%.+", replace = "..." },
		-- a trailed-off "..." reaction reads better without the comma the line still carries
		{ pattern = "^(%.%.%.),%s*", replace = "%1 " },
		-- filler at the very start of a sentence is shielded from the phrase swaps
		{ pattern = "^[Ii] think%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] guess%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] mean%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] feel like%f[%A],?%s*", replace = "" },
		{ pattern = "^(" .. tenWords .. ")%s+%S.*$", replace = "%1...", minLevel = "heavy" },
		unpack(cutTail),
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table plus the
	-- pleasantry rules) and the heavy-only flat closer.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			-- pleasantries shrink to an acknowledgement. "hello"/"hi"/"howdy" and "hey"/"yo" are
			-- pre-rewritten by the shared lexicon to "greetings"/"ho"; list both forms.
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "greetings", "greetings there", "hail" }, phrases = { "Yes?" } },
			greetingCurt = { mode = "replace", triggers = { "hey", "yo", "ho" }, phrases = { "What" } },
			greetingMm = { mode = "replace", triggers = { "well met", "howdy" }, phrases = { "Mm" } },
			parting = { mode = "replace", triggers = { "goodbye", "farewell" }, phrases = { "Done here" } },
			partingBye = { mode = "replace", triggers = { "bye" }, phrases = { "Done" } },
			partingLater = { mode = "replace", triggers = { "see you later", "see you", "until next time", "cya" }, phrases = { "Later" } },
			morning = { mode = "replace", triggers = { "good morning" }, phrases = { "Morning" } },
			goodDay = { mode = "replace", triggers = { "good day" }, phrases = { "Mm" } },
			evening = { mode = "replace", triggers = { "good evening" }, phrases = { "Evening" } },
			afternoon = { mode = "replace", triggers = { "good afternoon" }, phrases = { "Afternoon" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Night" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing" }, phrases = { "fine", "I'm fine. You?", "fine. Next", "alive", "fine, as always" } },
			smalltalkGoing = { mode = "replace", triggers = { "how's it going", "hows it going", "how is it going" }, phrases = { "fine", "it goes", "fine. Next", "alive", "fine, as always" } },
			-- "what news"/"how fare you" are pre-rewritten by the lexicon to "what tidings"/
			-- "how fare you" ("sup"/"wassup" -> "how fare you"); list raw and post-lexicon forms.
			whatsup = { mode = "replace", triggers = { "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "nothing", "speak", "what", "nothing. You?", "what is it" } },
			whatNews = { mode = "replace", triggers = { "what news", "what tidings" }, phrases = { "speak" } },
			howFare = { mode = "replace", triggers = { "how fare you" }, phrases = { "fine" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "mm", "noted", "we've met now", "sure", "fine" } },
			-- a standalone "really"/"seriously" is the canned reply, not filler
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Really", "Hm", "Is that so" } },
			-- raw "please" is pre-rewritten by the lexicon to "if you would".
			pleaseExplain = { mode = "replace", triggers = { "please explain", "if you would explain" }, phrases = { "explain" } },
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please", "Do it" } },

			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye" }, phrases = { "Yes", "Mm", "Fine", "Yes. Obviously" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Fine", "Noted", "Mm", "If you say so" } },
			sure = { mode = "replace", triggers = { "sure", "certainly", "indeed" }, phrases = { "Fine", "Noted", "Mm", "If you say so" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "No", "Still no", "...no" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "great", "amazing", "sweet", "neat", "mighty" }, phrases = { "Adequate", "Fine", "Mm", "Acceptable" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "Hm", "Funny", "...", "Amusing, I suppose" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Careful", "Watch it", "Don't" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you" } },
			-- "need healing" is pre-rewritten by the lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Heal", "Healing. Now", "I'm hurt. Fix it" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "No mana", "Empty", "Mana. Wait" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "Back", "Here" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Moment", "Back soon", "Wait" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Away", "Gone a moment" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Adequate", "Done", "Fine", "That worked" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Mm", "Fine", "Don't mention it. Really" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "No idea", "Don't know", "..." } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Yes", "Agreed", "Mm" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Maybe", "We'll see", "..." } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Obviously", "Yes", "Fine" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "No", "Absolutely not", "Not happening" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "great spirits" }, phrases = { "Hm", "...", "Noted" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are pre-rewritten by the lexicon to "curse it"/
			-- "bah"/"dung".
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Tch", "...", "Typical" } },
			-- raw "oh no" is pre-rewritten by the lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Hm", "Of course", "Typical" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Stop", "Don't", "Enough" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Go", "Move", "Now" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Attack", "Kill it", "Go" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Run", "Out", "Leave" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever", "...", "Don't care" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait", "Hold", "Not yet" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Help", "Assist. Now" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Ready", "Yes", "Go ahead" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where are you", "Location" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow", "This way", "Come" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "Coming", "On my way", "Moving" } },
			-- raw "incoming" is pre-rewritten by the lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "Incoming", "Contact", "Here they come" } },
			-- raw "sorry"/"my bad" are pre-rewritten by the lexicon to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "Noted", "Fine", "My mistake" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Back, then", "Mm" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome", "Mm" } },
			thanks = { mode = "replace", triggers = { "thank you", "many thanks", "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Mm", "Noted", "Thanks" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "Luck", "Don't die", "Fine" } },
			-- raw "gotta go" is pre-rewritten by the lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "Leaving", "Done here", "Going" } },
			-- "let's fight" is uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Fight", "Go", "Now" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why", "Reason?", "..." } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What", "What now", "Speak" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long", "Time?", "Well?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who", "Who's that", "Name" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Anyone", "Hello", "..." } },

			-- heavy only: the light level's randomFlavorChance is 0
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "That is all." } },
		},
	},
})
