-- Noble: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Condescending, overly formal aristocratic disdain: one born to rank
-- addressing the lower orders. Haughty and witty, never cruel.
-- Light: mild formality and a few swaps. Heavy: dense disdain and asides.
local _, ns = ...
ns.RegisterVoiceV2({
	meta = {
		id = "noble",
		label = "Noble",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.2 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.35 },
		},
		disclaimer = "Noble rewrites your message in haughty, condescending aristocratic speech as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds disdainful leads/tails and formal punctuation.",
	},

	morphology = {},

	semantics = {
		phrases = {
			{ "you all", { "the lot of you", "you rabble" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "I am styled", "I am known as", "one is called" } },
			{ "friend", "associate" }, { "friends", "associates" },
			{ "enemy", { "ruffian", "brigand" } }, { "enemies", { "ruffians", "brigands" } },
			{ "gold", "coin" }, { "money", "vulgar coin" },
			{ "everyone", "the lot of you" }, { "people", "commoners" },
			{ "quickly", "with some haste" },
			{ "kill", { "dispatch", "see off" } },
			{ "happy", "pleased" },
			{ "go home", "return to the manor" }, { "going home", "returning to the manor" },
			{ "at home", "at the manor" },
			{ "angry", "vexed" },
			{ "tired", "frightfully weary" },
			{ "afraid", "unnerved" }, { "scared", "unnerved" },
			{ "the best", "the finest" },
			{ "my guild", "my house" }, { "the guild", "the house" },
			{ "party", "retinue" }, { "group", "retinue" },
			{ "treasure", "the family silver" }, { "rich", "well-born" },
			{ "ugly", "unfortunate" },
			{ "food", "fare" },
			{ "help", "assist" },
			{ "spoils", "rightful due" },
			{ "stupid", "tiresome" },
			{ "boring", "tedious" },
		},
	},

	-- Heavy-only effects; each rule's output cannot re-match its own pattern.
	syntax = {
		{ pattern = "%f[%a]very%f[%A]", replace = "frightfully", minLevel = "heavy" },
		{ pattern = "%f[%a]Very%f[%A]", replace = "Frightfully", minLevel = "heavy" },
		{ pattern = "%.$", replace = ", I dare say.", minLevel = "heavy" },
	},

	pragmatics = {
		cooldownMessages = 5,
		cooldownSeconds = 45,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "Good day to you, I suppose", "Ah, you. Greetings", "One acknowledges your presence", "Well met, my good fellow" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "You are dismissed", "Farewell; one has matters of consequence", "Do run along, then", "Until we are forced to meet again" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "A tolerable morning to you", "Good morning; do not dawdle", "Morning, and mind the carpets" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "A pleasant evening, if one must", "Good evening; one dines shortly", "Evening, and do keep to the servants' stair" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Good night; one retires", "Sleep well, commoner", "One bids you goodnight, and not a sound" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice sees them, and "sup"/"wassup" to "how fare you" - list every raw
			-- and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "One is well, naturally; and you", "Splendid, as ever; do you have anything to report", "One endures; and you, my good fellow", "Tolerable, thank you; and the rabble", "Magnificent, naturally; you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "Charmed, I am sure; do try to keep up", "A pleasure; one rarely meets new faces", "How delightful; you may approach", "Charmed, truly; mind the silver", "Splendid; one is gracious to newcomers" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "One is quite well; and you", "Impeccable, naturally; you", "Perfectly composed, thank you; and you", "One endures, as one must; you", "Splendid, as always; and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Quite so", "Indeed, naturally", "Precisely" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Very well", "Granted", "So be it" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Certainly, naturally", "But of course", "Most assuredly" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "Certainly not", "I think not", "Out of the question" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "One is obliged to you", "Most gracious of you; do not let it go to your head", "Your service is noted" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Obliged", "Noted, with gratitude", "Most kind, my good fellow" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "One regrets the inconvenience; it will not recur", "A lapse, and one's own; most irregular", "My apologies; one is not accustomed to offering them" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "Do try not to disgrace yourselves", "Fortune favors the well-bred; you shall need it", "Good fortune, and do not embarrass the house" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "Good heavens", "Remarkable, for once", "One is almost impressed" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "How tiresome", "Most vexing", "Tut; how irregular" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh, how unfortunate", "Alas, a complication", "Good heavens, what now" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "*chuckles, politely*", "Ha; quite droll", "*a restrained titter*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "Splendid", "Quite acceptable", "Tolerably fine, I dare say", "Rather good" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Mind yourselves, commoners", "Have a care, my good fellow", "Do take care; one cannot be everywhere" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "One is behind you, naturally", "Behind you, you fool; do turn about", "Behind you, my good fellow" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "See to my wounds at once", "One requires mending, this instant", "Healer, attend me; one is bleeding on the carpet" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "One's reserves are spent; a moment, if you please", "One requires a pause to restore one's power", "Out of power; how very inconvenient" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "One has returned; you may rejoice", "I am back; did you miss me", "One returns, and not a moment too soon" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "One shall return shortly; do not touch anything", "A brief absence; keep the household in order", "One withdraws momentarily" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "One moment; you shall wait", "Do be patient, commoner", "Hold, one is not finished" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "One steps away; carry on without me", "A brief absence; do behave", "One is indisposed a moment" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Adequate; do not let it go to your heads", "Satisfactory, for the help", "Tolerable work; one is nearly pleased" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "You are welcome, naturally", "It was nothing; to one of my station", "Think nothing of it" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "One is not informed on the matter", "No notion; such details are for servants", "One has no idea, and has no interest" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "One concurs", "Quite right, and so say I", "Precisely my view" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Perhaps, if one must", "It may be so; one shall consider it", "Possibly; one shall see" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "But of course", "Naturally, my good fellow", "Obviously; need one say it" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "Out of the question", "Preposterous; no way", "Absolutely not" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Truly?", "Is that so?", "One is astonished; truly?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Cease at once", "Desist, this instant", "Halt, you wretches" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Come along, do keep up", "Make haste, commoners", "Let us proceed; one's patience wanes" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Dispatch them", "See them off, the vermin", "At them; one has no time to waste" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "A strategic withdrawal, at once", "Withdraw, this instant; it is not fleeing", "Retire in good order; do not look back" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "How tiresome; whatever you like", "One does not care in the least", "Do as you please; one is above it" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "If you would be so good", "One asks it of you, as a courtesy", "If one must ask, then do oblige" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Assist me, at once", "One requires assistance; the help had best attend", "Someone, assist; one is not accustomed to this" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "One is ready; are you", "Prepared, naturally; are the help", "Ready, and not a moment late" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where have you got to, you wretches?", "Where is the help?", "Where is everyone? How tiresome" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, and keep a respectful distance", "Attend me, commoners", "Follow, and do not trample the hedges" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "One is en route; do not fret", "On my way, naturally", "One approaches, and shall be worth the wait" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "The rabble approaches", "Brigands approach; how tiresome", "Vermin approach; stand ready" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back; you were scarcely missed", "You have returned; how nice", "Back already, my good fellow" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome; do wipe your feet", "You are welcome here, for now", "Welcome to the house; touch nothing" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "One must away; matters of rank", "I must depart; do carry on", "One is expected elsewhere" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Let us dispatch them", "To arms; the vermin await", "Into battle, and do not embarrass me" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why, pray?", "Why ever not?", "And what, precisely, is the reason?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What is it, pray?", "What now? How tiresome", "What, precisely, has occurred?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long must one wait?", "How much longer? One's patience thins", "How long, pray; one has engagements" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who is that, pray?", "And who might you be?", "Who goes there, commoner?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Is anyone attending?", "Is there no one of use about?", "Anybody? How very tiresome" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "Pray tell:", "I must ask:", "One wonders:" } },
			questionTail = { mode = "suffix", sentenceTypes = { question = true }, phrases = { "pray?", "my good fellow?", "if one may ask?" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "One proposes:", "Hear me, commoners:", "I dare say:" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "at once!", "do hurry!", "and no dawdling!" } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "how tiresome!", "I dare say!", "most irregular!" } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "I dare say,", "One feels,", "Frankly,", "If one must say," } },
		},
	},
})
