local _, ns = ...

-- Flirty: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Flirty.lua - restructured, not
-- reinvented. Leans on pet names and euphemism rather than grammar changes: "light" is a light
-- flirtatious touch, "heavy" is full-on, over-the-top flirting with more pet names and asides.
-- DISCLAIMER (shown in the settings UI): this voice dramatically rewrites tone and can turn an
-- ordinary line into something far more suggestive than intended, so it is not picked by
-- default for any channel and the UI nudges players to check the preview before using it.
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "flirty",
		label = "Flirty",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.15 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.30 },
		},
		disclaimer = "Flirty rewrites your message with heavy pet names and euphemism as your main voice - check the preview before sending anything serious. Layered on top of a race/class voice, it only adds pet names, leads/tails and the occasional wink.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as the animal-form voices).
	-- ===================================================================
	semantics = {
		phrases = {
			{ "you all", { "all of you darlings", "my darlings", "you lovely lot" } },
			{ "my name is", { "you may call me", "they call me", "the name's", "if you must know, it's", "darling, it's" } },
			{ "friend", "darling" }, { "friends", "darlings" },
			{ "enemy", "rival (and not a very interesting one)" }, { "enemies", "rivals (none very interesting)" },
			{ "everyone", "all you lovely people" }, { "people", "lovely people" },
			{ "home", "my humble abode" }, { "house", "my humble abode" },
			{ "fast", "swift as a wink" }, { "quickly", "swift as a wink" }, { "run", "dash off" },
			{ "fight", "scuffle" }, { "kill", "dispatch, with style" },
			{ "angry", "a little hot-headed" }, { "mad", "a little hot-headed" },
			{ "happy", "positively glowing" },
			{ "tired", "worn out, but still radiant" }, { "weary", "worn out, but still radiant" },
			{ "gold", "a little something" }, { "money", "a little something" },
			{ "hurry", "quickly now, darling" },
			{ "afraid", "a little flustered" }, { "scared", "a bit weak in the knees" },
			-- Playful, PG-13 innuendo: whole-clause only (bounded, see Voices/context.md), chance-
			-- gated so it stays occasional. Triggers use the uncontracted form ("that is") since
			-- the pipeline's uncontract stage runs before this one.
			{ "that is hard", { "Is it now? How intriguing, darling", "Oh? Do tell" }, whole = true, chance = 0.5 },
			{ "that is tough", { "Is it now? How intriguing, darling", "Oh? Do tell" }, whole = true, chance = 0.5 },
			{ "nice package", { "Why, thank you for noticing, darling", "Flattery will get you everywhere" }, whole = true, chance = 0.5 },
			{ "i have wood", { "Do you now? How convenient, darling", "Well, aren't you handy" }, whole = true, chance = 0.5 },
			{ "my staff broke", { "Oh dear, we'll have to find you a new one", "I'm sure it has some life left in it" }, whole = true, chance = 0.5 },
			{ "that is a big one", { "Is it now, darling", "My, my" }, whole = true, chance = 0.5 },
			{ "big pull", { "Ooh, aren't we ambitious", "I do love a bold move, darling" }, whole = true, chance = 0.5 },
		},
	},

	-- ===================================================================
	-- SYNTAX -- a few heavy-only clause asides (the old "thick" table).
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "if my heart serves me right", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] believe%f[%A]", replace = "call it a hunch, darling", minLevel = "heavy" },
		{ pattern = "^I am (.+)", replace = "I am, darling, %1", minLevel = "heavy" },
		{ pattern = "^I will (.+)", replace = "I'll, just for you, %1", minLevel = "heavy" },
		{ pattern = "%f[%a][Yy]ou are%f[%A]", replace = "you, darling, are", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that, darling, is", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = { mode = "replace", triggers = { "hi", "hello", "hiya", "hey", "yo", "greetings", "ho", "sup", "howdy", "hello there", "hi there", "hey there", "well met" }, phrases = { "well hello", "well hello there", "hey there", "hey there, gorgeous" } },
			parting = { mode = "replace", triggers = { "bye", "goodbye", "see you", "see ya", "cya", "later", "farewell", "night", "gn", "see you later", "until next time" }, phrases = { "until next time, darling", "until we meet again, gorgeous", "bye for now, cutie" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning, sunshine", "morning, gorgeous" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening, darling" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night, sweet thing", "sweet dreams, cutie" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "all the better now that you're here", "feeling quite charming, thanks for asking", "wonderful, especially now", "delightful, and you", "simply smitten today" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "whats up", "what is up", "sup" }, phrases = { "just thinking about you", "nothing much, just admiring the view", "oh, just being irresistible", "what's on your mind, handsome", "just here looking fabulous" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "the pleasure is all mine, darling", "what a sight you are", "charmed, truly", "what a delight you are", "finally, someone worth meeting" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "of course, darling" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "alright", "very well" }, phrases = { "anything for you" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "for you? always" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah" }, phrases = { "not today, sorry darling" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "you flatter me" } },
			thanksCasual = { mode = "replace", triggers = { "thanks" }, phrases = { "much obliged, sweetheart", "oh, you're too kind", "such a charmer" } },
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies" }, phrases = { "forgive me, darling" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "go get 'em, gorgeous" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg" }, phrases = { "my, my" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "heh, you're charming" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" }, phrases = { "ooh, I like that", "gorgeous", "now that's attractive", "mm, lovely" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "careful, I'd hate to see you hurt", "watch yourself, handsome", "easy there, darling" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "behind you, gorgeous" } },
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need heals", "need a heal" }, phrases = { "kiss it better? heal me", "I need a healer's touch", "heal me, darling" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "I'm spent, darling", "running low, sweetie" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "miss me? I'm back", "back, darling" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly", "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "don't go anywhere, back soon", "back in a moment, gorgeous" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "stepping away, think of me", "away a moment, darling" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "well done, handsome", "impressive, darling", "mm, nicely done" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "any time, gorgeous", "for you? always" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "no idea, darling", "couldn't say, cutie" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "mm, agreed", "same, darling", "you read my mind" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "maybe, if you ask nicely", "perhaps, darling" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "of course, darling", "obviously, gorgeous" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no way, sweetie", "oh, never" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "really, darling?", "oh really?" } },
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap" }, phrases = { "ugh, darling", "oh, bother" } },
			ohno = { mode = "replace", triggers = { "oh no", "uh oh" }, phrases = { "oh no, sweetie", "oh dear, darling" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "stop, naughty", "easy, darling" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry up", "move out", "let's move" }, phrases = { "come with me, gorgeous", "let's go, darling", "hurry, cutie" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "get them, handsome", "show me what you've got", "attack, darling" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "run, sweetie", "let's get out of here, darling" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatever you say, darling", "if you like, sweetie" } },
			please = { mode = "replace", triggers = { "please", "i beg you" }, phrases = { "please, darling", "pretty please" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help a girl out", "help me, handsome", "I need you" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "ready when you are, darling", "ready, gorgeous" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are you, darling?", "where did everyone go, sweetie?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me, gorgeous", "this way, darling" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way, darling", "coming, sweetie" } },
			inc = { mode = "replace", triggers = { "incoming" }, phrases = { "incoming, darling", "company, gorgeous" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "welcome back, gorgeous", "missed you, darling" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, darling", "well, welcome" } },
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "i must go" }, phrases = { "I have to go, darling", "must dash, sweetie" } },
			fight = { mode = "replace", triggers = { "let's fight", "to battle" }, phrases = { "let's fight, gorgeous", "show me, darling" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "why, darling?", "oh, why?", "tell me why, sweetheart" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "what is it, love?", "what now, darling?", "yes, sweetheart?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long, darling?", "how much longer do I have to wait for you?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that, handsome?", "and who might you be, gorgeous?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone there, darling?", "is anybody lonely out there?" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "Tell me, darling:", "Between us:", "Just curious, sweetheart:" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "How about you and I", "Why don't we", "How about we" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "for me, darling?", "if you would, darling" } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "Swoon.", "*wink*", "You're trouble." } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Well hello there.", "*winks*", "Oh, hello darling.", "Mm, hello.", "There you are." } },
		},
	},
})
