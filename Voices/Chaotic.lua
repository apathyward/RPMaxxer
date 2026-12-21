-- Chaotic: a personality voice, selectable instead of a race/class/form on any channel.
-- Gleeful, unhinged, treats everything like a joke it's dying to tell you the punchline of.
-- Normal: a giggle here and there. Thick: cackles everywhere, nothing is taken seriously.
local _, ns = ...
--
-- Rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua). `meta.kind ==
-- "personality"` makes it derive `.everyday` and `.overlay` from `pragmatics.intents`.
ns.RegisterVoiceV2({
	meta = {
		id = "chaotic",
		label = "Chaotic",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.25 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.4 },
		},
		disclaimer = "Chaotic rewrites your message with manic glee and bursts of laughter as your main voice - check the preview, since it can come across as unhinged or threatening out of context, and group chat is not the place to find out the hard way. Layered on top of a race/class voice, it only adds the occasional laugh, lead/tail and giddy opener.",
	},

	morphology = {},

	semantics = {
		phrases = {
			{ "you all", { "all of you", "you beautiful disasters", "the whole circus" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "they call me", "the name's", "you can call me", "folks know me as", "it's" } },
			{ "friend", "partner in crime" }, { "friends", "partners in crime" },
			{ "enemy", "the best part of the joke" }, { "enemies", "the best parts of the joke" },
			{ "everyone", "the whole audience" }, { "people", "the audience" },
			{ "home", "my little hideout" }, { "house", "my little hideout" },
			{ "fast", "faster than the punchline" }, { "quickly", "faster than the punchline" },
			{ "run", "scramble" }, { "fight", "the fun part" }, { "kill", "finish the bit" },
			{ "angry", "delightfully cross" }, { "mad", "delightfully cross" }, { "happy", "giddy" },
			{ "tired", "worn out from all the fun" }, { "weary", "worn out from all the fun" },
			{ "gold", "chips for the game" }, { "money", "chips for the game" }, { "hurry", "chop chop, show's starting" },
			{ "afraid", "deliciously on edge" }, { "scared", "deliciously on edge" },
			{ "plan", "little scheme" }, { "plans", "little schemes" }, { "boss", "punchline" }, { "champion", "punchline" },
		},
	},

	-- Heavy only: the old "thick" table.
	syntax = {
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "oh, I am,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "oh, I will,", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that is, truly,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ss]erious%f[%A]", replace = "hilarious", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii]mportant%f[%A]", replace = "hilarious, frankly", minLevel = "heavy" },
	},

	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "well helloooo", "heyyy", "oh look who it is", "HELLO hello hello" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "ta-ta", "toodle-oo", "byyyee", "poof, gone" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "GOOD morning, is it though", "mooorning, chaos awaits" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good eeevening, the fun hour" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "nighty night, don't let the bedbugs win", "good night, sleep is optional" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "oh, just stirring the pot", "plotting something delightful", "nothing, yet", "the usual mayhem", "a little chaos, nothing major" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "ooh, fresh blood", "a new playmate, how fun", "delighted, truly", "oh, this'll be good", "wonderful, a new audience" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you doing", "how's it going", "hows it going" }, phrases = { "oh, I'm a riot", "never better, truly", "feeling delightfully unhinged", "fantastic, chaos agrees with me", "wonderful, who's laughing now" } },
			smalltalkToday = { mode = "replace", triggers = { "how are you today" }, phrases = { "oh, I'm a riot today", "never better today, truly", "feeling delightfully unhinged today", "fantastic today, chaos agrees with me", "wonderful today, who's laughing now" } },
			-- raw yes/yep/yup are pre-rewritten by the lexicon to "aye", and sure to "indeed".
			-- The old mid-sentence overrides beat the old everyday replies, so their text wins.
			agreement = { mode = "replace", triggers = { "yes", "aye" }, phrases = { "ohhh yes" } },
			agreementCasual = { mode = "replace", triggers = { "yeah", "yep", "yup" }, phrases = { "Yes! Or no! Yes", "YES, probably", "Yep, yep, yes" } },
			ok = { mode = "replace", triggers = { "ok", "okay" }, phrases = { "sure, why not, let's go" } },
			veryWell = { mode = "replace", triggers = { "very well" }, phrases = { "oh, very well then" } },
			alright = { mode = "replace", triggers = { "alright", "all right" }, phrases = { "alright, alright" } },
			sure = { mode = "replace", triggers = { "sure", "indeed" }, phrases = { "but of course" } },
			ofcourse = { mode = "replace", triggers = { "of course", "certainly" }, phrases = { "Of course, obviously, duh", "Sure, why not" } },
			disagreement = { mode = "replace", triggers = { "no" }, phrases = { "no? wrong answer" } },
			disagreementCasual = { mode = "replace", triggers = { "nope", "nah", "nay" }, phrases = { "No! Wait, no", "Nope, nuh uh, nope", "No, no, a thousand times, maybe" } },
			thanksFormal = { mode = "replace", triggers = { "thank you" }, phrases = { "oh, you flatter me" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "much obliged", "Thanks! Chaos approves." } },
			thanksMany = { mode = "replace", triggers = { "many thanks" }, phrases = { "Thanks! The chaos approves." } },
			-- raw "sorry"/"my bad" are pre-rewritten by the lexicon to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "my apologies" }, phrases = { "oops, my mistake, truly" } },
			apologyCasual = { mode = "replace", triggers = { "my bad", "my fault", "i'm sorry", "i am sorry", "apologies" }, phrases = { "Oops, sorry, not sorry, sorry", "My bad, probably" } },
			goodluck = { mode = "replace", triggers = { "good luck" }, phrases = { "you'll need it" } },
			goodFortune = { mode = "replace", triggers = { "good fortune" }, phrases = { "Luck! Chaos! Both" } },
			wow = { mode = "replace", triggers = { "wow" }, phrases = { "oh, delightful" } },
			wowCasual = { mode = "replace", triggers = { "whoa", "by the ancestors", "by the spirits", "great spirits", "omg" }, phrases = { "WOW", "Whoa, whoa, whoa" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" -> "curse it"/"bah"/"dung" in the lexicon.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Oops", "Well, THAT happened", "Drat" } },
			-- raw "oh no" -> "alas" in the lexicon; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh no, oh yes, oh no", "Uh oh, fun" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "hehe", "lmao", "hah" }, phrases = { "AHAHAHA", "Hehehehe", "*cackles*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" }, phrases = { "OOH shiny", "Nice, nice, nice", "Wheee", "Spicy" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Careful! Or don't", "Watch out, or do, surprise", "Eyes everywhere" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "BEHIND YOU, or in front, who knows" } },
			-- "need healing" is pre-rewritten by the lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Heal me, I'm leaking", "Ouch, ouch, heal, heal", "Fix me, please, fast" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "Out of sparkly juice", "No mana, tragic" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'M BACK, did you miss the chaos", "Back, what did I miss, everything?" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Back in a flash, or a bang", "Be right back, don't touch the explosives" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Away a sec, don't blow anything up without me", "Stepping away, chaos pauses" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Nicely chaotic", "Well done, surprisingly", "Good job, nobody died, right?" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Welcome, welcome, welcome", "Any time, any place, any dimension" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "No idea, isn't it great", "Who knows! Not me" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Same, same, same", "Agreed, chaotically", "Yes, exactly, probably" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Maybe, maybe not, maybe both", "Perhaps, flip a coin" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "No way, way, no way", "Never, unless" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Really? REALLY?", "Wait, what, really?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Stop! Or go! Stop", "Halt, maybe" } },
			-- bare "hurry"/"run"/"fight" stay vocabulary swaps (they won over the old replies).
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry up", "move out", "let's move" }, phrases = { "GO, GO, GO", "Let's gooo, this way, no that way", "Hurry, chaos waits for no one" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "ATTACK EVERYTHING", "Get them, get them all", "Charge, randomly" } },
			run = { mode = "replace", triggers = { "flee", "run away", "get out" }, phrases = { "RUN, scatter, run", "Flee! In all directions" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever, wheee", "Eh, chaos" } },
			-- raw "please" is pre-rewritten by the lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please, please, please", "Pretty please with chaos on top" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait, wait, no, wait", "Hold on, hold on", "One sec, or two, or ten" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "HELP, fun kind", "Help me, help me, help" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Ready, so ready, too ready", "Ready! Probably" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where are you? Where am I?", "Where did everyone go? Hide and seek?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, I have no plan", "This way, trust me, don't" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "On my way, somehow", "Coming, zig zag style" } },
			-- raw "incoming" is pre-rewritten by the lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "INCOMING, surprise", "Here they come, party time" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back to the chaos", "You're back, things got weird" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome to the madness", "Welcome, welcome" } },
			-- raw "gotta go" is pre-rewritten by the lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "Gotta go, bye, bye, bye", "Poof, I'm gone" } },
			-- "let's fight" is uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "FIGHT, yay", "Let's fight, randomly" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why? Why not?", "WHY? Hahaha", "Why? Because, hehe" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What? WHAT? Hehe", "What happened? Tell me everything", "What? Something exploded?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long? Who cares, hehe", "How long? Forever and a day" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who's that? Ooh, new friend", "Who? WHO? Hehe" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Anyone there? Hehe, hello", "Anybody? Hellooo? Hehe" } },

			questionTail = { mode = "suffix", sentenceTypes = { question = true }, phrases = { "hehehe?", "isn't that funny?" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "Ooh, here's an idea, let's", "Why not, let's" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "or else it's not funny anymore.", "HAHA, go on!" } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "HAHAHA!", "best joke all day!" } },
			laughTail = { mode = "suffix", sentenceTypes = { statement = true }, phrases = { "HAHAHA!", "hehehe!", "ahahaha!", "*cackles*" } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Oh, this is good.", "Ladies and gentlemen.", "*giggles*", "Plot twist.", "Surprise!" } },
		},
	},
})
