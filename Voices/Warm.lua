-- Warm: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Warm.lua - restructured, not
-- reinvented. Kind, patient and encouraging. Orders turn into requests, insults into gentle
-- teasing, and there is always a word of reassurance to spare. Light: softened phrasing and a
-- kind lead/tail now and then. Heavy: every request gets its "please", every success gets
-- praise, and "dear heart" creeps into the address.
-- DISCLAIMER (shown in the settings UI): this voice rewrites orders into requests and softens
-- sharp words, so check the preview if you need to be blunt.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "warm",
		label = "Warm",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.25 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.35 },
		},
		disclaimer = "Warm rewrites your message to be gentle and encouraging as your main voice - orders become requests and sharp words soften, so check the preview if you need to be blunt. Layered on top of a race/class voice, it only adds kind leads/tails and the occasional reassurance.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied. Orders become
	-- requests, sharp words soften, address turns affectionate.
	-- ===================================================================
	semantics = {
		phrases = {
			{ "my name is", { "I'm", "please, call me", "my name is", "you can call me", "I go by" } },
			-- orders become requests
			{ "give me", "could I have" }, { "you need to", "you might want to" }, { "you have to", "it might help to" }, { "you should", "you might" }, { "you must", "please" },
			{ "shut up", "hush now, dear" }, { "be quiet", "hush now, dear" }, { "go away", "could you give me a moment" }, { "leave me alone", "I need a little space, sorry" },
			{ "hurry up", "whenever you're ready, no rush" }, { "come on", "come along" }, { "do it", "if you could" },
			-- these "now" phrases are about time, not a command, so they're spared the softening below
			{ "right now", "right now" }, { "for now", "for now" }, { "just now", "just now" }, { "by now", "by now" },
			{ "now", "when you can", chance = 0.4 },
			-- sharp words soften
			{ "stupid", "a bit silly" }, { "idiot", "silly goose" }, { "moron", "silly goose" }, { "noob", "newcomer" }, { "fool", "dear" }, { "loser", "friend" },
			{ "hate", "don't love" }, { "hated", "didn't love" }, { "ugly", "unusual" }, { "terrible", "rough" }, { "horrible", "rough" }, { "awful", "rough" }, { "worst", "hardest" },
			{ "bad", "not great, but we'll manage" }, { "sucks", "is hard, I know" }, { "fail", "stumble" }, { "failed", "stumbled" }, { "wipe", "setback" }, { "wiped", "had a setback" },
			{ "angry", "upset" }, { "mad", "upset" }, { "furious", "quite upset" }, { "annoying", "a little trying" }, { "annoyed", "a little worn" },
			{ "crazy", "quite something" }, { "insane", "quite something" },
			{ "the kill", "the kill" }, { "a kill", "a kill" }, { "this kill", "this kill" }, { "that kill", "that kill" }, { "my kill", "my kill" }, { "your kill", "your kill" }, { "his kill", "his kill" }, { "her kill", "her kill" }, { "our kill", "our kill" }, { "their kill", "their kill" }, { "first kill", "first kill" }, { "kill steal", "kill steal" },
			{ "die", "fall" }, { "died", "fell" }, { "dead", "down" }, { "kill", "take care of" }, { "killed", "took care of" }, { "destroy", "see off" },
			{ "scared", "nervous" }, { "afraid", "nervous" }, { "lonely", "in need of company" }, { "tired", "a little weary" }, { "sad", "a little low" },
			-- address
			{ "man", "friend" }, { "dude", "friend" }, { "bro", "friend" }, { "guys", "everyone" }, { "guy", "fellow" }, { "kid", "little one" }, { "kids", "little ones" },
			{ "everyone", "everyone" }, { "everybody", "everyone" }, { "stranger", "new friend" }, { "strangers", "new friends" },
			-- warmth grows (plain interjections - thanks/sorry/ok - live in the intents below)
			{ "good", "lovely", chance = 0.4 }, { "nice", "lovely" }, { "cool", "wonderful" }, { "great", "wonderful" },
		},
	},

	-- ===================================================================
	-- SYNTAX -- the old heavy-only "thick" table. Ordering matters: patterns run in sequence on
	-- the whole sentence, so "could/would you" and "dear" go before the rules that emit those
	-- same words, and none of them can re-match its own output.
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a][Cc]ould you%f[%A]", replace = "could you, please,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]ould you%f[%A]", replace = "would you, please,", minLevel = "heavy" },
		{ pattern = "%f[%a][Cc]an you%f[%A]", replace = "could you, please,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]ill you%f[%A]", replace = "would you, please,", minLevel = "heavy" },
		{ pattern = "%f[%a][Dd]ear%f[%A]", replace = "dear heart", minLevel = "heavy" },
		{ pattern = "%f[%a][Ff]riends%f[%A]", replace = "dear hearts", minLevel = "heavy" },
		{ pattern = "%f[%a][Ff]riend%f[%A]", replace = "dear heart", minLevel = "heavy" },
		{ pattern = "%f[%a][Ee]veryone%f[%A]", replace = "everyone, dears", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] need to%f[%A]", replace = "I would love to", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e need to%f[%A]", replace = "we would do well to", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] want%f[%A]", replace = "I would love", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] need%f[%A]", replace = "I would be grateful for", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e need%f[%A]", replace = "we could really use", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]ell done%f[%A]", replace = "beautifully done, I'm so proud", minLevel = "heavy" },
		{ pattern = "%f[%a][Gg]ood job%f[%A]", replace = "beautifully done, I'm so proud", minLevel = "heavy" },
		{ pattern = "%f[%a][Nn]ice work%f[%A]", replace = "beautifully done, I'm so proud", minLevel = "heavy" },
		{ pattern = "%f[%a][Dd]on't worry%f[%A]", replace = "don't you worry, I'm here", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii]t's fine%f[%A]", replace = "it's quite all right", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii]t is fine%f[%A]", replace = "it's quite all right", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "I rather feel", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] believe%f[%A]", replace = "I do believe", minLevel = "heavy" },
		{ pattern = "%f[%a][Mm]aybe%f[%A]", replace = "perhaps, if you'd like", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers/reassurance).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			-- raw "hello"/"hi"/"hey"/"yo" are pre-rewritten by the shared lexicon to "greetings"/"ho",
			-- so both forms are listed.
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "ho", "hail", "well met" }, phrases = { "hello there", "oh hello", "lovely to see you", "hello there", "well hello" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "cya" }, phrases = { "take care, friend", "goodbye, be well", "safe travels, dear", "until next time, take care", "go gently" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning, sunshine" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "sleep well" } },
			-- "what news" is pre-rewritten by the shared lexicon to "what tidings".
			news = { mode = "replace", triggers = { "what news", "what tidings" }, phrases = { "What's on your mind?" } },
			-- "sup"/"wassup" are pre-rewritten to "how fare you" (or "what's up"/"what news").
			howfare = { mode = "replace", triggers = { "how fare you" }, phrases = { "How are you?" } },
			whatsup = { mode = "replace", triggers = { "what's up", "what is up", "whats up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "how are you, dear", "what's on your mind", "everything all right", "how can I help", "what can I do for you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "so lovely to meet you", "a pleasure, truly", "wonderful to meet you", "I'm so glad to meet you", "welcome, friend" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "how are you, dear", "I'm well, thank you for asking. And you", "I'm lovely, and you", "all the better for seeing you", "well, and yourself" } },
			-- raw yes/yep/yup/sure/ok/okay are pre-rewritten to "aye"/"indeed"/"very well".
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Of course, gladly", "Yes, happily", "Yes, of course", "Gladly" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Of course", "That sounds lovely", "Whatever you need", "All right, happily" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Of course, gladly", "Yes, happily", "Gladly" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "I'm afraid not, I'm sorry", "Not this time, but soon", "No, but thank you for asking" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks", "thank you very much" }, phrases = { "Thank you so much", "That's so kind, thank you", "Thank you, truly" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm", "tyvm" }, phrases = { "Thank you so much", "That's so kind, thank you", "Thank you, truly" } },
			-- raw "sorry"/"my bad" are always pre-rewritten to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "sry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "I'm so sorry, truly", "Forgive me, I didn't mean to", "Oh, I'm sorry" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "gl" }, phrases = { "Good luck, you've got this", "Take care out there", "Luck be with you, friend" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "great spirits" }, phrases = { "Oh my", "Goodness", "Oh, how wonderful", "My word" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are pre-rewritten to "curse it"/"bah"/"dung".
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Oh dear", "Oh, bother", "Well, that's a shame" } },
			-- raw "oh no" is pre-rewritten to "alas".
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh no, are you all right?", "Oh dear", "Oh no, I'm sorry" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh", "ha, by the light" }, phrases = { "*laughs warmly*", "Oh, you do make me smile", "Ha, that's lovely", "*chuckles fondly*" } },
			-- raw "awesome" is pre-rewritten to "mighty".
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "Oh, how lovely", "That's wonderful", "I'm so glad", "That warms my heart" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Please be careful", "Take care of yourself", "Mind yourself, please" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you, careful now" } },
			-- "need healing" is pre-rewritten to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Could I trouble you for a heal, when you have a moment?", "A little healing, please, if you can spare it", "I'm hurt, but no rush" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "I need a moment for mana, thank you for your patience", "Out of mana, sorry, one moment" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm back, did you miss me?", "Back now, thank you for waiting" } },
			-- raw "brb" is pre-rewritten to "i will return shortly"/"back shortly"/"back in a moment".
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly", "brb" }, phrases = { "Back in a moment, take care of each other", "One moment, I won't be long", "Be right back, don't go anywhere" } },
			-- raw "afk" is pre-rewritten to "away from my post"/"away for a moment"/"stepping away a moment".
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post", "afk" }, phrases = { "Stepping away a moment, be well", "Away briefly, back soon" } },
			-- raw "gg"/"wp" are pre-rewritten to "good fight"/"well fought"/"a fine fight"/"well done".
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight", "gg", "wp" }, phrases = { "Beautifully done", "I'm so proud of you", "You were wonderful", "Well done, truly" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Any time at all", "It was my pleasure", "Of course, always" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I'm not certain, I'm sorry", "I wish I knew", "I'm not sure, but we'll find out together" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "I feel the same", "Yes, exactly", "I agree wholeheartedly" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Perhaps, we'll see", "Maybe so", "It might be" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course", "Naturally, gladly", "Yes, absolutely" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "Oh, I don't think so", "Surely not" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Oh, truly?", "Is that so?", "Really? How wonderful" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Please, wait a moment", "Hold on, please", "Easy now" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Let's go together", "Onward, whenever you're ready", "Come along, dears" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Let's take care of this together", "Go on, I'm right behind you", "Together now" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Run, stay safe", "Get clear, please", "Go, I'll cover you" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever makes you happy", "As you like, friend" } },
			friend = { mode = "replace", triggers = { "friend" }, phrases = { "friend", "dear" } },
			friends = { mode = "replace", triggers = { "friends" }, phrases = { "friends", "everyone", "all of you dears" } },
			-- raw "please" is always pre-rewritten to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please", "If you would be so kind", "Please, if you can" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Take your time, no rush", "Of course, I'll wait", "Whenever you're ready" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Could someone lend a hand, please?", "A little help, if you can spare it", "I could use a hand" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Ready whenever you are", "Ready, let's do this together", "I'm ready, friends" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where did you get to, dear?", "Are you all right? Where are you?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, I've got you", "This way, stay close", "Come with me" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way", "omw" }, phrases = { "On my way, hold on", "Coming, I'll be right there", "Almost there" } },
			-- raw "inc"/"incoming" are always pre-rewritten to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "inc", "they approach" }, phrases = { "Incoming, stay together", "Here they come, stay safe", "Careful, they're coming" } },
			wb = { mode = "replace", triggers = { "welcome back", "wb" }, phrases = { "Welcome back, we missed you", "There you are, welcome back" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome, make yourself at home", "Welcome, friend", "So glad you're here" } },
			-- raw "gotta go" is always pre-rewritten to "got to go"; "gtg" to "i must be off".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go", "gtg" }, phrases = { "I have to go, take care of yourselves", "Off I go, be well", "I must go, but it was lovely" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice sees it; bare
			-- "fight" is just vocabulary, not a whole-remark reply.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Let's do this, together", "To battle, carefully", "Stay together, we've got this" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why's that, dear?", "Oh? Why?", "May I ask why?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What is it, dear?", "What happened? Are you all right?", "Yes, friend?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long, do you think?", "No rush, but how long?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who's that, friend?", "Oh, who might that be?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Is anyone there, friends?", "Hello? Anyone about?" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "If you don't mind me asking,", "Forgive me, but" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "How about we", "Perhaps, if everyone's happy, we" } },
			imperativeLead = { mode = "prefix", sentenceTypes = { imperative = true }, phrases = { "Would you mind," } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "whenever you're ready.", "if it's no trouble.", "take your time." } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "I'm so glad!", "Isn't that wonderful!", "Oh, bless you!" } },
			opener = { mode = "prefix", phrases = { "Oh,", "Ah,", "Well now,", "There now.", "Dear one." } },
			reassurance = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true, suggestive = true, imperative = true }, phrases = { "You've got this.", "I'm right here.", "Take your time.", "We'll manage together.", "No rush at all.", "I believe in you." } },
		},
	},
})

