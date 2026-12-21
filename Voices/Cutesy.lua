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
			light = { densityCap = 0.45, randomFlavorChance = 0.03 },
			heavy = { densityCap = 0.80, randomFlavorChance = 0.07 },
		},
		disclaimer = "Cutesy rewrites your message with giggly baby-talk as your main voice - check the preview if you want to stay readable. Layered on top of a race/class voice, it only adds the odd giggle, tilde and soft tail.",
	},

	-- The voice comes from swapped words, not wrappers: light keeps readable "pwease"/"wittle"
	-- style swaps, heavy adds "kinda" and the odd w-for-l/r baby-talk.
	morphology = {
		determiners = {
			["going to"] = "going to",
			["kind of"] = { light = "kind of", heavy = "kinda" },
			["sort of"] = { light = "sort of", heavy = "kinda" },
		},
	},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as Flirty/the animal-form voices).
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = "skip along", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "skips along", ing = "skipping along", ed = "skipped along" } },
			{ root = "walk", to = "toddle", regular = true, forms = { s = "toddles", ing = "toddling", ed = "toddled" } },
			{ root = "wait", to = "stay put", sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "stays put", ing = "staying put", ed = "stayed put" } },
			{ root = "hurry", to = "scoot", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "scoots", ing = "scooting", ed = "scooted" } },
			{ root = "sleep", to = "snooze", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "snoozes", ing = "snoozing", ed = "snoozed" } },

			-- combat, kept soft
			{ root = "kill", to = "boop {obj} away", obj = true, regular = true, forms = { s = "boops {obj} away", ing = "booping {obj} away", ed = "booped {obj} away" } },
			{ root = "slay", to = "boop {obj} away", obj = true, sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "boops {obj} away", ing = "booping {obj} away", ed = "booped {obj} away" } },
			{ root = "defeat", to = "boop {obj} away", obj = true, regular = true, forms = { s = "boops {obj} away", ing = "booping {obj} away", ed = "booped {obj} away" } },
			{ root = "destroy", to = "squish", regular = true, forms = { s = "squishes", ing = "squishing", ed = "squished" } },
			{ root = "fight", to = "have a wittle scuffle with", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "has a wittle scuffle with", ing = "having a wittle scuffle with", ed = "had a wittle scuffle with" } },
			{ root = "attack", to = "pounce on", obj = true, regular = true, forms = { s = "pounces on", ing = "pouncing on", ed = "pounced on" } },

			-- healing / support
			{ root = "heal", to = "kiss {obj} better", obj = true, regular = true, forms = { s = "kisses {obj} better", ing = "kissing {obj} better", ed = "kissed {obj} better" } },
			{ root = "revive", to = "tickle {obj} awake", obj = true, regular = true, forms = { s = "tickles {obj} awake", ing = "tickling {obj} awake", ed = "tickled {obj} awake" } },

			-- trade / food
			{ root = "give", to = "gift", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "gifts", ing = "gifting", ed = "gifted" } },
			{ root = "find", to = { light = "find", heavy = "spot" }, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = { light = "finds", heavy = "spots" }, ing = { light = "finding", heavy = "spotting" }, ed = { light = "found", heavy = "spotted" } } },
			{ root = "eat", to = "nibble", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "nibbles", ing = "nibbling", ed = "nibbled" } },
			{ root = "drink", to = "sip", regular = true, forms = { s = "sips", ing = "sipping", ed = "sipped" } },
		},

		modifiers = {
			good = { light = "sparkly", heavy = "yummy" },
			great = "super duper", awesome = "sparkly", amazing = "sparkly", excellent = "sparkly", wonderful = "sparkly", fantastic = "sparkly",
			nice = "cute", bad = "icky", terrible = "icky", awful = "icky",
			very = "super", extremely = "super duper", quite = "pretty",
			little = "wittle", small = "teeny", tiny = "teeny-tiny",
			happy = "happy", sad = "sniffly", angry = "grumpy", wrathful = "grumpy", mad = "grumpy",
			tired = "sleepy", weary = "sleepy", afraid = "scared", scared = "scared",
			dangerous = "scary", hard = "tricky", easy = "easy peasy",
			fast = "zippy", quick = "zippy", quickly = "zippy-quick", stupid = "silly", crazy = "wacky", weird = "wacky",
			strange = "wacky", boring = "snoozy", funny = "giggly", beautiful = "pretty", cold = "chilly",
			ready = "all set", prepared = "all set", dead = "dead",
		},

		phrases = {
			{ "you all", { "all of you", "everybody", "you cuties" } },
			{ "my name is", { "you can call me", "it's", "people call me", "my name's" } },

			-- people
			{ "friend", { "bestie", "friendo" } }, { "friends", { "besties", "friendos" } },
			{ "dear friend", "bestie" }, { "buddy", "bestie" }, { "pal", "bestie" }, { "mate", "bestie" },
			{ "enemy", "meanie" }, { "enemies", "meanies" }, { "an enemy", "a meanie" },
			{ "monster", "wittle monster" }, { "monsters", "wittle monsters" }, { "mobs", "meanies" }, { "mob", "meanie" },
			{ "a monster", "a wittle monster" },
			-- the shared Lexicon renders a boss as "champion"/"taskmaster" and a tank as "shield-bearer"
			{ "champion", "big meanie" }, { "champions", "big meanies" }, { "a champion", "a big meanie" },
			{ "boss", "big meanie" }, { "bosses", "big meanies" }, { "a boss", "a big meanie" },
			{ "taskmaster", "big meanie" }, { "an overseer", "a big meanie" }, { "overseer", "big meanie" },
			{ "shield-bearer", "shieldy" }, { "shield-bearers", "shieldies" }, { "a shield-bearer", "a shieldy" },
			{ "the tank", "the shieldy" }, { "a tank", "a shieldy" }, { "tanks", "shieldies" }, { "shield-bearing", "shield duty" },
			{ "healer", "healy friend" }, { "healers", "healy friends" }, { "a healer", "a healy friend" },
			{ "youngling", "wittle one" }, { "younglings", "wittle ones" }, { "a youngling", "a wittle one" },
			{ "guards", "guardies" }, { "dog", "doggo" }, { "cat", "kitty" }, { "fowl", "birdie" }, { "steed", "pony" }, { "a steed", "a pony" },
			-- the shared Lexicon renders group as "band"
			{ "band", "wittle gang" }, { "bands", "wittle gangs" }, { "a band", "a wittle gang" },
			{ "party", "wittle party" }, { "team", "wittle team" },

			-- money and loot (the Lexicon renders gold as "coin")
			{ "gold", "shinies" }, { "coin", "shinies" }, { "coins", "shinies" }, { "gold coins", "shinies" },
			{ "a coin", "a shiny" }, { "money", "shinies" }, { "cash", "shinies" },
			{ "spoils", "goodies" }, { "reward", "wittle prize" }, { "rewards", "wittle prizes" }, { "a reward", "a wittle prize" },
			{ "treasure", "shiny treasure" }, { "price", "wittle price" },

			-- places and things
			{ "home", "cozy home" }, { "go home", "skip along home" }, { "going home", "skipping along home" },
			{ "went home", "skipped along home" }, { "goes home", "skips along home" },
			{ "hut", "wittle hut" }, { "a hut", "a wittle hut" },
			{ "town", "wittle town" }, { "a town", "a wittle town" }, { "village", "wittle village" }, { "a village", "a wittle village" },
			{ "tavern", "cozy tavern" }, { "a tavern", "a cozy tavern" }, { "inn", "cozy inn" }, { "an inn", "a cozy inn" },
			{ "weapon", "pokey thing" }, { "weapons", "pokey things" }, { "a weapon", "a pokey thing" }, { "sword", "swordie" },
			{ "battle", "wittle battle" }, { "battles", "wittle battles" }, { "a battle", "a wittle battle" },
			{ "a fight", "a wittle scuffle" }, { "the fight", "the wittle scuffle" }, { "this fight", "this wittle scuffle" },
			{ "that fight", "that wittle scuffle" }, { "fights", "wittle scuffles" },
			{ "a good fight", "a sparkly wittle scuffle" }, { "good fight", "sparkly wittle scuffle" },
			{ "a great fight", "a super duper wittle scuffle" }, { "a fine fight", "a sparkly wittle scuffle" },
			{ "a hard fight", "a tricky wittle scuffle" }, { "well fought", "well done" }, { "greetings", "hewwo" },
			{ "food", "yummies" }, { "ale", "bubbly sippy" }, { "an ale", "a bubbly sippy" }, { "a drink", "a sippy" },
			{ "deep delve", "spooky cave" }, { "a deep delve", "a spooky cave" }, { "the deep delve", "the spooky cave" },
			{ "deep delves", "spooky caves" },
			{ "dungeon", "spooky cave" }, { "a dungeon", "a spooky cave" },

			-- frames
			{ "need help", "need a wittle hand" }, { "needs help", "needs a wittle hand" },
			{ "some help", "some wittle help" }, { "your help", "your wittle help" }, { "my help", "my wittle help" },
			{ "the help", "the wittle help" }, { "for help", "for a wittle hand" }, { "any help", "any wittle help" },
			{ "help me", "lend me a wittle hand" }, { "help us", "lend us a wittle hand" },
			{ "thanks for", "thankies for" }, { "thank you for", "thankies for" }, { "thanks", "thankies" },
			{ "thank you", "thankies" }, { "thanks a lot", "thankies so much" }, { "thank you so much", "thankies so much" },
			{ "if you would", "pwease" }, { "please", "pwease" }, { "would you kindly", "would you pwease" },
			{ "i beg you, do not", "pwease, do not" },
			{ "my apologies", "sowwy" }, { "sorry", "sowwy" }, { "my fault", "my oopsie" },
			{ "hello", "hewwo" }, { "good luck", "good luck, bestie" },
			{ "hurry up", "scoot scoot" }, { "in a hurry", "in a hurry" },
			{ "give up", "tap out" }, { "gave up", "tapped out" }, { "giving up", "tapping out" }, { "gives up", "taps out" },
			{ "can't wait", "can't wait" }, { "cannot wait", "cannot wait" }, { "cant wait", "cant wait" },
			{ "take care", "stay cozy" }, { "almost dead", "almost knocked out" }, { "a lot", "a bunch" },
			{ "an angry", "a grumpy" }, { "an awesome", "a sparkly" }, { "an amazing", "a sparkly" },
			{ "an excellent", "a sparkly" }, { "an awful", "an icky" }, { "an easy", "an easy peasy" },
			{ "an extremely", "a super duper" },
		},

		guards = {
			-- "tank" as a noun (should the Lexicon leave it) or the verb ("I will tank the boss")
			{ word = "tank", to = "shieldy", after = { "the", "a", "our", "my", "your", "their", "his", "her", "this", "that", "one", "no" } },
			{ word = "tank", to = "shield", before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "big", "taskmaster" } },
			{ word = "tank", to = "play shieldy", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "big", "taskmaster" } },
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "scoop up", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			{ word = "run", to = "scamper", after = { "to", "will", "should", "must", "can", "we", "i", "they", "you", "would", "could", "let", "and", "gotta", "wanna" }, notBefore = { "the", "this", "that", "a", "it", "them", "out", "away", "into" } },
			{ word = "fight", to = "wittle scuffle", after = { "a", "the", "that", "this", "good", "great", "big", "hard", "epic", "fine", "sparkly", "yummy" } },
			{ word = "drink", to = "sippy", after = { "a", "the", "that", "this", "one", "another" } },
			{ word = "help", to = "lend a wittle hand to", before = { "the", "my", "our", "your", "everyone", "everybody", "him", "her", "them", "you", "his", "their" } },
			{ word = "help", to = "lend a wittle hand with", before = { "with" } },
		},
	},

	syntax = {},

	phonology = {
		rules = {
			{ match = "^r(%a%a%a+)$", replace = "w%1", minLevel = "heavy", chance = 0.3 },
			{ match = "^l(%a%a%a+)$", replace = "w%1", minLevel = "heavy", chance = 0.3 },
		},
		exclude = { "link", "links", "level", "lfg", "roll", "raid", "rank", "lord", "lore", "loot", "run", "left", "right", "ready", "lol", "lmao" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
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
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "pounce on 'em", "boop them", "boop 'em away" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "ruuun", "eep, run" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatevs", "meh" } },
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "pwease", "pretty pwease", "pleeease" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help, please", "heeelp", "help me, pretty please" } },
			ready = { mode = "replace", triggers = { "i'm ready", "i am ready" }, phrases = { "ready, yay", "all set" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are you?", "where'd everyone go?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me", "this way, c'mon" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way", "coming, coming" } },
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "incoming, eep", "here they come" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "welcome back, yay", "you're back, hi" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, hi hi", "welcome, friend" } },
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "gotta go, bye bye", "off I go" } },
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "wittle scuffle time", "let's gooo" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "why?", "but why though?", "why, why, why?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "what?", "what is it?", "whatcha got?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long?", "how much longer, pretty please?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that?", "ooh, who's that?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone there?", "hello? anyone? yoo-hoo" } },

			-- Rare, context-triggered tags only (no stock openers/closers); the pattern may be tested
			-- against the source or the translated text, so each trigger lists both wordings.
			fightTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "fight", phrases = { "yay!", "teehee!" } },
			fightTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "scuffle", phrases = { "yay!", "teehee!" } },
			shinyTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "shinies", phrases = { "ooh, sparkly~", "uwu" } },
			thanksTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "thankies", phrases = { "uwu", "<3" } },
		},
	},
})
