local _, ns = ...

-- Cutesy: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Cutesy.lua - restructured, not
-- reinvented. Bubbly, diminutive, giggly: "light" is a light sprinkle of cute, "heavy" is full
-- baby-talk energy with more "~" tacked on and heavier flavor chance.
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone with giggly baby-talk, so it
-- is not picked by default for any channel and the UI nudges players to check the preview.
local def = {
	meta = {
		id = "cutesy",
		label = "Cutesy",
		kind = "personality",
		raceTokens = {},
		allLower = true,
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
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
			-- "go" is guard-based so "went well"/"going to" keep their meaning
			{ root = "walk", to = "toddle", regular = true, forms = { s = "toddles", ing = "toddling", ed = "toddled" } },
			{ root = "wait", to = "stay put", sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "stays put", ing = "staying put", ed = "stayed put" } },
			{ root = "hurry", to = "scoot", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "scoots", ing = "scooting", ed = "scooted" } },
			{ root = "sleep", to = "snooze", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "snoozes", ing = "snoozing", ed = "snoozed" } },

			-- combat, kept soft
			{ root = "destroy", to = "squish", regular = true, forms = { s = "squishes", ing = "squishing", ed = "squished" } },
			{ root = "attack", to = "pounce on", obj = true, regular = true, forms = { s = "pounces on", ing = "pouncing on", ed = "pounced on" } },

			-- healing / support

			-- trade / food
			{ root = "give", to = "gift", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "gifts", ing = "gifting", ed = "gifted" } },
			{ root = "find", to = { light = "find", heavy = "spot" }, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = { light = "finds", heavy = "spots" }, ing = { light = "finding", heavy = "spotting" }, ed = { light = "found", heavy = "spotted" } } },
			{ root = "eat", to = "nibble", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "nibbles", ing = "nibbling", ed = "nibbled" } },
			{ root = "drink", to = "sip", regular = true, forms = { s = "sips", ing = "sipping", ed = "sipped" } },
			{ root = "buy", to = "snag", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "snags", ing = "snagging", ed = "snagged" } },

			-- guarding and following
			{ root = "defend", to = "guard", regular = true, obj = true, forms = { s = "guards", ing = "guarding", ed = "guarded" } },
			{ root = "protect", to = "watch over", obj = true, regular = true, forms = { s = "watches over", ing = "watching over", ed = "watched over" } },
			{ root = "join", to = "hop in with", obj = true, regular = true, forms = { s = "hops in with", ing = "hopping in with", ed = "hopped in with" } },

			-- "dieing" is never typed, so the adjective "dying" is left alone
			{ root = "bring", to = "fetch", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "fetches", ing = "fetching", ed = "fetched" } },
		},

		modifiers = {
			good = { light = "sparkly", heavy = "yummy" },
			great = "super duper", awesome = "sparkly", amazing = "sparkly", excellent = "sparkly", wonderful = "sparkly", fantastic = "sparkly",
			nice = "cute", bad = "icky", terrible = "icky", awful = "icky",
			very = { light = "super", heavy = "vewy" }, extremely = "super duper", quite = "pretty", really = { light = "really", heavy = "weawwy" },
			little = "wittle", small = "teeny", tiny = "teeny-tiny",
			happy = "happy", sad = "sniffly", angry = "grumpy", wrathful = "grumpy", mad = "grumpy",
			tired = "sleepy", weary = "sleepy", afraid = "scared", scared = "scared",
			dangerous = "scary", hard = "tricky", easy = "easy peasy",
			fast = "zippy", quick = "zippy", quickly = "zippy-quick", stupid = "silly", crazy = "wacky", weird = "wacky",
			strange = "wacky", boring = "snoozy", funny = "giggly", beautiful = "pretty", cold = "chilly",
			ready = "all set", prepared = "all set", dead = "knocked out",
			big = "humongous", bigger = "more humongous", biggest = "most humongous", large = "humongous", huge = "humongous",
			strong = "muscly", stronger = "more muscly", strongest = "most muscly",
			weak = "wobbly", weaker = "wobblier", weakest = "wobbliest",
			slow = "slooow", slowly = "slooowly", new = "shiny new",
			simple = "easy peasy", mighty = "sparkly", exhausted = "sleepy", perhaps = "maybe",
			maybe = { light = "maybe", heavy = "mayyybe" },
			think = { light = "think", heavy = "fink" }, thinking = { light = "thinking", heavy = "finking" },
			-- "cast" past/present are identical, so the base form lives in guards
			casts = "sprinkles", casting = "sprinkling",
			said = "squeaked", says = "squeaks",
			lol = "hehe", lmao = "hehehe", wtf = "whaaat",
		},

		phrases = {
			{ "herbs", { light = "herbs", heavy = "yummy herbies" } },
			{ "inn", { light = "cozy inn", heavy = "cozy inn" } },
			{ "cave", { light = "cave", heavy = "cozy cave" } },
			{ "chest", { light = "chest", heavy = "treasure box" } },
			{ "blade", { light = "blade", heavy = "wittle blade" } },
			{ "group", { light = "group", heavy = "cozy gwoup" } },
			{ "help", { light = "wittle help", heavy = "pwease help" } },
			{ "sell", { light = "sell", heavy = "sell for yummies" } },
			{ "hour", { light = "hour", heavy = "wittle hour" } },
			{ "minute", { light = "minute", heavy = "wittle minute" } },
			{ "minutes", { light = "minutes", heavy = "wittle minutes" } },
			{ "gate", { light = "gate", heavy = "wittle gate" } },
			{ "tonight", { light = "tonight", heavy = "tonight~" } },
			{ "love", { light = "love", heavy = "wuv" } },
			{ "lot", { light = "lot", heavy = "wot" } },
			{ "ready", { light = "ready", heavy = "weady" } },
			{ "another", { light = "another", heavy = "anuvver" } },
			{ "good", { light = "good", heavy = "gud" } },
			{ "should", { light = "should", heavy = "shoud" } },
			{ "cave", { light = "cave", heavy = "cozy cave" } },
			{ "chest", { light = "chest", heavy = "treasure box" } },
			{ "herbs", { light = "herbs", heavy = "yummy herbs" } },
			{ "damage", { light = "damage", heavy = "owwies" } },
			{ "you all", { "all of you", "everybody", "you cuties" } },
			{ "my name is", { "you can call me", "it's", "people call me", "my name's" } },

			-- people
			{ "friend", { "bestie", "friendo" } }, { "friends", { "besties", "friendos" } },
			{ "dear friend", "bestie" }, { "buddy", "bestie" }, { "pal", "bestie" }, { "mate", "bestie" },
			{ "enemy", "meanie" }, { "enemies", "meanies" }, { "an enemy", "a meanie" },
			{ "bad", { light = "bad", heavy = "icky" } },
			{ "fast", { light = "fast", heavy = "zoomy" } },
			{ "quick", { light = "quick", heavy = "zoomy" } },
			{ "hard", { light = "hard", heavy = "tricky" } },
			{ "easy", { light = "easy", heavy = "easy-peasy" } },
			{ "hurt", { light = "hurt", heavy = "owwie" } },
			{ "angry", { light = "angry", heavy = "grumpy-wumpy" } },
			{ "danger", { light = "danger", heavy = "big oopsie" } },
			{ "tired", { light = "tired", heavy = "sweepy" } },
			{ "strong", { light = "strong", heavy = "super strong" } },
			{ "night", { light = "night", heavy = "nighty-night" } },
			{ "monster", "wittle monster" }, { "monsters", "wittle monsters" }, { "mobs", "meanies" }, { "mob", "meanie" },
			{ "a monster", "a wittle monster" },
			-- the shared Lexicon renders a boss as "champion"/"taskmaster" and a tank as "shield-bearer"
			{ "champion", { light = "meanie", heavy = "mega meanie" } }, { "champions", { light = "meanies", heavy = "mega meanies" } }, { "a champion", { light = "a meanie", heavy = "a mega meanie" } },
			{ "boss", { light = "meanie", heavy = "mega meanie" } }, { "bosses", { light = "meanies", heavy = "mega meanies" } }, { "a boss", { light = "a meanie", heavy = "a mega meanie" } },
			{ "taskmaster", { light = "meanie", heavy = "mega meanie" } }, { "an overseer", { light = "a meanie", heavy = "a mega meanie" } }, { "overseer", { light = "meanie", heavy = "mega meanie" } },
			{ "shield-bearer", "shieldy" }, { "shield-bearers", "shieldies" }, { "a shield-bearer", "a shieldy" },
			{ "the tank", "the shieldy" }, { "a tank", "a shieldy" }, { "tanks", "shieldies" }, { "shield-bearing", "shield duty" },
			{ "healer", "healy friend" }, { "healers", "healy friends" }, { "a healer", "a healy friend" },
			{ "youngling", "wittle one" }, { "younglings", "wittle ones" }, { "a youngling", "a wittle one" },
			{ "guards", "guardies" }, { "dog", "doggo" }, { "cat", "kitty" }, { "fowl", "birdie" }, { "steed", "pony" }, { "a steed", "a pony" },
			-- the shared Lexicon renders group as "band"
			{ "band", "wittle gang" }, { "bands", "wittle gangs" }, { "a band", "a wittle gang" },
			{ "party", { light = "party", heavy = "wittle party" } }, { "team", { light = "team", heavy = "wittle team" } },

			-- money and loot (the Lexicon renders gold as "coin")
			{ "gold", "shinies" }, { "coin", "shinies" }, { "coins", "shinies" }, { "gold coins", "shinies" },
			{ "a coin", "a shiny" }, { "money", "shinies" }, { "cash", "shinies" },
			{ "spoils", "goodies" }, { "reward", "wittle prize" }, { "rewards", "wittle prizes" }, { "a reward", "a wittle prize" },
			{ "treasure", { light = "treasure", heavy = "shiny treasure" } }, { "price", { light = "price", heavy = "wittle price" } },

			-- places and things
			{ "home", "cozy home" }, { "go home", "skip along home" }, { "going home", "skipping along home" },
			{ "went home", "skipped along home" }, { "goes home", "skips along home" },
			{ "hut", { light = "hut", heavy = "wittle hut" } }, { "a hut", "a wittle hut" },
			{ "town", { light = "town", heavy = "wittle town" } }, { "a town", "a wittle town" }, { "village", { light = "village", heavy = "wittle village" } }, { "a village", "a wittle village" },
			{ "tavern", "cozy tavern" }, { "a tavern", "a cozy tavern" }, { "inn", "cozy inn" }, { "an inn", "a cozy inn" },
			{ "weapon", "pokey thing" }, { "weapons", "pokey things" }, { "a weapon", "a pokey thing" }, { "sword", "swordie" },
			{ "battle", { light = "battle", heavy = "wittle battle" } }, { "battles", { light = "battles", heavy = "wittle battles" } }, { "a battle", "a wittle battle" },
			{ "a fight", "a wittle scuffle" }, { "the fight", "the wittle scuffle" }, { "this fight", "this wittle scuffle" },
			{ "that fight", "that wittle scuffle" }, { "fights", "wittle scuffles" },
			{ "a good fight", "a sparkly wittle scuffle" }, { "good fight", "sparkly wittle scuffle" },
			{ "a great fight", "a super duper wittle scuffle" }, { "a fine fight", "a sparkly wittle scuffle" },
			{ "a hard fight", "a tricky wittle scuffle" }, { "well fought", "well done" }, { "greetings", "hewwo" },
			{ "food", "yummies" }, { "ale", "bubbly sippy" }, { "an ale", "a bubbly sippy" }, { "a drink", "a sippy" },
			{ "deep delve", { light = "cave", heavy = "spooky cave" } }, { "a deep delve", { light = "a cave", heavy = "a spooky cave" } }, { "the deep delve", { light = "the cave", heavy = "the spooky cave" } },
			{ "deep delves", { light = "caves", heavy = "spooky caves" } },
			{ "dungeon", { light = "cave", heavy = "spooky cave" } }, { "a dungeon", { light = "a cave", heavy = "a spooky cave" } },

			-- frames
			{ "need help", "need a wittle hand" }, { "needs help", "needs a wittle hand" },
			{ "some help", "some wittle help" }, { "your help", "your wittle help" }, { "my help", "my wittle help" },
			{ "the help", "the wittle help" }, { "for help", "for a wittle hand" }, { "any help", "any wittle help" },
			{ "help me", "help me" }, { "help us", "help us" },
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
			{ "an wrathful", "a grumpy" }, { "an mighty", "a sparkly" }, { "an simple", "an easy peasy" },
			{ "an old", "a wrinkly" }, { "brand new", "shiny new" },
			{ "dead tired", "super sleepy" }, { "dead end", "dead end" },

			-- more nouns (people, places, gear)
			{ "armor", "cozy armor" }, { "an armor", "a cozy armor" }, { "gear", "shiny gear" },
			{ "city", "wittle city" }, { "cities", "wittle cities" }, { "a city", "a wittle city" },
			{ "road", "wittle path" }, { "roads", "wittle paths" },
			{ "mount up", "hop on up" }, { "a mount", "a wittle ride" }, { "the mount", "the wittle ride" },
			{ "my mount", "my wittle ride" }, { "your mount", "your wittle ride" }, { "mounts", "wittle rides" },
			{ "companion", "wittle buddy" }, { "companions", "wittle buddies" }, { "a companion", "a wittle buddy" },
			{ "task", "wittle errand" }, { "tasks", "wittle errands" }, { "a task", "a wittle errand" },
			{ "warband", "wittle club" }, { "warbands", "wittle clubs" }, { "a warband", "a wittle club" },
			{ "leader", "head cutie" }, { "leaders", "head cuties" }, { "a leader", "a head cutie" },
			{ "player", "wittle player" }, { "players", "wittle players" }, { "a player", "a wittle player" },
			{ "people", "folks" }, { "a man", "a wittle fella" }, { "the man", "the wittle fella" },
			{ "that man", "that wittle fella" }, { "this man", "this wittle fella" }, { "men", "fellas" },
			{ "woman", "lady" }, { "women", "ladies" }, { "a woman", "a wittle lady" },
			{ "kid", "kiddo" }, { "kids", "kiddos" }, { "a kid", "a kiddo" },
			{ "the king", "the wittle king" }, { "a king", "a wittle king" }, { "the queen", "the wittle queen" },
			{ "the night", "the starry night" }, { "a night", "a starry night" }, { "every night", "every starry night" },
			{ "at night", "at nighty-night time" }, { "chapel", "wittle chapel" },
			{ "day", "wittle day" }, { "days", "wittle days" },
			{ "fall as one", "flop over together" },

			-- verb collocations
			{ "come back", "scamper back" }, { "came back", "scampered back" }, { "coming back", "scampering back" }, { "comes back", "scampers back" },
			{ "come in", "pop in" }, { "came in", "popped in" }, { "join in", "hop in" }, { "joined in", "hopped in" },
			{ "followed by", "followed by" }, { "as follows", "as follows" },
			{ "meet up", "hang out" }, { "meet me", "come find me" },
			{ "war party", { light = "wittle gang", heavy = "mega wittle gang" } }, { "war parties", { light = "wittle gangs", heavy = "mega wittle gangs" } }, { "a war party", { light = "a wittle gang", heavy = "a mega wittle gang" } },
			{ "call forth me", "poof me over" }, { "call forth you", "poof you over" }, { "call forth him", "poof him over" },
			{ "call forth her", "poof her over" }, { "call forth them", "poof them over" }, { "call forth us", "poof us over" },
			{ "call forth", "poof up" },
			{ "call for", "holler for" }, { "called for", "hollered for" }, { "calling for", "hollering for" },
			{ "tell me", "whisper to me" }, { "tell you", "whisper to you" }, { "tell him", "whisper to him" },
			{ "tell her", "whisper to her" }, { "tell them", "whisper to them" }, { "tell us", "whisper to us" },
			{ "told me", "whispered to me" }, { "told you", "whispered to you" }, { "told him", "whispered to him" },
			{ "told her", "whispered to her" }, { "told them", "whispered to them" }, { "told us", "whispered to us" },
			{ "aye", "yesss" }, { "farewell", "bye bye" },
			{ "what in the nether", "what the fudge" },
			{ "mender", "healy friend" }, { "menders", "healy friends" }, { "a mender", "a healy friend" },
			{ "what the hell", "what the fudge" }, { "what the heck", "what the fudge" },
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
			{ word = "follow", to = "tag along with", before = { "me", "you", "him", "her", "them", "us", "the", "my", "your", "our", "his", "their", "a", "this", "that", "it" } },
			{ word = "followed", to = "tagged along with", before = { "me", "you", "him", "her", "them", "us", "the", "my", "your", "our", "his", "their", "a", "this", "that", "it" } },
			{ word = "following", to = "tagging along with", before = { "me", "you", "him", "her", "them", "us", "my", "your", "our", "his", "their", "it" } },
			{ word = "helped", to = "lent a wittle hand to", before = { "the", "my", "our", "your", "everyone", "everybody", "him", "her", "them", "you", "his", "their", "us", "me" } },
			{ word = "helping", to = "lending a wittle hand to", before = { "the", "my", "our", "your", "everyone", "everybody", "him", "her", "them", "you", "his", "their", "us", "me" } },
			{ word = "come", to = "scamper over", before = { "to", "here", "with", "over", "along", "see", "help", "join", "meet", "find", "and", "too" } },
			{ word = "comes", to = "scampers over", before = { "to", "here", "with", "over", "along", "see", "help", "join", "meet", "find", "and", "too" } },
			{ word = "came", to = "scampered over", before = { "to", "here", "with", "over", "along", "see", "help", "join", "meet", "find", "and", "too" } },
			{ word = "coming", to = "scampering over", before = { "to", "here", "with", "over", "along", "see", "help", "join", "meet", "find", "and", "too" } },
			{ word = "ran", to = "scampered", after = { "i", "we", "he", "she", "they", "you", "just" }, notBefore = { "out", "into", "the", "a", "an", "it" } },
			{ word = "running", to = "scampering", notBefore = { "a", "an", "the", "this", "that", "out", "low", "late", "it", "them", "an" }, notAfter = { "the", "a", "an", "is", "was", "are", "were", "of" } },

			{ word = "an", to = "a", before = { "bone" } },
			{ word = "go", to = "skip along", before = { "to", "home", "there", "here", "with", "away", "outside", "inside", "back", "and", "now" } },
			{ word = "go", to = "skip along", atEnd = true },
			{ word = "goes", to = "skips along", before = { "to", "home", "there", "here", "with", "away", "outside", "inside", "back", "and", "now" } },
			{ word = "went", to = "skipped along", before = { "to", "home", "there", "here", "with", "away", "outside", "inside", "back", "and", "now" } },
			{ word = "went", to = "skipped along", atEnd = true },
			{ word = "going", to = "skipping along", before = { "home", "there", "here", "with", "away", "outside", "inside", "back", "and", "now" } },

			-- cast: base form after a modal/pronoun, past after an auxiliary
			{ word = "cast", to = "sprinkle", after = { "to", "will", "can", "should", "must", "would", "could", "let", "let's", "please", "gonna", "wanna", "i", "we", "you", "they" } },
			{ word = "cast", to = "sprinkled", after = { "just", "already", "had", "has", "have", "was", "were", "been" } },

			{ word = "take", to = "grab", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "it", "these", "those", "some", "any" } },
			{ word = "takes", to = "grabs", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "it", "these", "those", "some", "any" } },
			{ word = "took", to = "grabbed", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "it", "these", "those", "some", "any" } },
			{ word = "taking", to = "grabbing", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "it", "these", "those", "some", "any" } },
			{ word = "use", to = "play with", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "it", "them", "these", "those", "some", "any" } },
			{ word = "used", to = "played with", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "it", "them", "these", "those", "some", "any" } },
			{ word = "using", to = "playing with", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "it", "them", "these", "those", "some", "any" } },
			{ word = "trade", to = "swap", before = { "with", "me", "you", "it", "them", "us", "him", "her", "the", "a", "my", "your", "items", "item", "gold", "coin" } },
			{ word = "traded", to = "swapped", before = { "with", "me", "you", "it", "them", "us", "him", "her", "the", "a", "my", "your", "items", "item", "gold", "coin" } },
			{ word = "trading", to = "swapping", before = { "with", "me", "you", "it", "them", "us", "him", "her", "the", "a", "my", "your", "items", "item", "gold", "coin" } },

			-- sight and speech
			{ word = "look", to = "peek", before = { "at", "around", "inside", "behind", "over" } },
			{ word = "looked", to = "peeked", before = { "at", "around", "inside", "behind", "over" } },
			{ word = "looking", to = "peeking", before = { "at", "around", "inside", "behind", "over" } },
			{ word = "look", to = "hunt", before = { "for" } },
			{ word = "looked", to = "hunted", before = { "for" } },
			{ word = "looking", to = "hunting", before = { "for" } },
			{ word = "watch", to = "keep an eye on", before = { "the", "my", "our", "your", "his", "her", "their", "him", "them", "us", "me", "you" } },
			{ word = "watched", to = "kept an eye on", before = { "the", "my", "our", "your", "his", "her", "their", "him", "them", "us", "me", "you" } },
			{ word = "watching", to = "keeping an eye on", before = { "the", "my", "our", "your", "his", "her", "their", "him", "them", "us", "me", "you" } },
			{ word = "see", to = "spy", before = { "the", "a", "an", "him", "her", "them", "it", "that", "this", "my", "your", "his", "their", "our", "something", "anything", "nothing", "anyone", "everything" } },
			{ word = "saw", to = "spied", before = { "the", "a", "an", "him", "her", "them", "it", "that", "this", "my", "your", "his", "their", "our", "something", "anything", "nothing", "anyone", "everything" } },
			{ word = "seeing", to = "spying", before = { "the", "a", "an", "him", "her", "them", "it", "that", "this", "my", "your", "his", "their", "our", "something", "anything", "nothing", "anyone", "everything" } },
			{ word = "say", to = "squeak", after = { "to", "will", "can", "should", "would", "could", "must", "gonna", "wanna", "just", "never" } },

			-- old: "an old" is a phrase rule, the rest is a guard so "ten years old" stays intact
			{ word = "old", to = "wrinkly", after = { "the", "a", "this", "that", "my", "your", "our", "his", "her", "their", "some", "very", "so", "too", "really", "super" } },
		},
	},

	syntax = {
		-- the Lexicon renders "wtf" as a capitalised "what in the Nether", which this all-lowercase voice cannot match as a phrase
		{ pattern = "%f[%a][Ww]hat in the \1%d+\2", replace = "what the fudge" },
		{ pattern = "%f[%a][Ww]hat in the [Nn]ether%f[%A]", replace = "what the fudge" },
		-- light: the odd tilde
		{ pattern = "([%a%d])%.$", replace = "%1~", chance = 0.3 },
		{ pattern = "([%a%d])!$", replace = "%1!~", chance = 0.3 },
		-- heavy: tildes and the odd uwu on line ends
		{ pattern = "([%a%d])%.$", replace = "%1~", minLevel = "heavy", chance = 0.6 },
		{ pattern = "([%a%d])!$", replace = "%1!~", minLevel = "heavy", chance = 0.6 },
		{ pattern = "([%a%d])$", replace = "%1~", minLevel = "heavy", chance = 0.45 },
		{ pattern = "([%a%d])~$", replace = "%1~ uwu", minLevel = "heavy", chance = 0.12 },
		-- hyphenated Lexicon words can't be matched by phrase rules
		{ pattern = "%f[%a]war%-bands%f[%A]", replace = "mega wittle gangs" },
		{ pattern = "%f[%a]war%-band%f[%A]", replace = "mega wittle gang" },
		{ pattern = "%f[%a]shield%-bearers%f[%A]", replace = "shieldies" },
		{ pattern = "%f[%a]shield%-bearer%f[%A]", replace = "shieldy" },
	},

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
			greeting = { mode = "replace", triggers = { "hi", "hello", "hiya", "hey", "yo", "greetings", "ho", "sup", "howdy", "hello there", "hi there", "hey there", "well met" }, phrases = { "hiiii", "hewwo", "hiiii everyone", "hai hai~", "hi hi~", "hewwo, friend", "heya~", "hiya, hiya", "hello hello~", "yay, hi", "hewwo everyone~", "hi, cutie" } },
			parting = { mode = "replace", triggers = { "bye", "goodbye", "see you", "see ya", "cya", "later", "farewell", "night", "gn", "see you later", "until next time" }, phrases = { "byeee", "see ya~", "bye bye~", "bye for now~", "see you soon, hugs", "toodles~", "catch you later~", "byeee, take care", "until next time~", "bye bye, friends", "later, gator~", "bai bai~" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning~", "morning sunshine~", "good morning, sleepyhead", "mornin', everyone~", "rise and shine~", "good morning, hugs", "a happy morning to you~", "morning, cutie", "good morning, friends~", "have a bright morning~" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening~", "good afternoon~", "happy evening, friends", "evening, cutie~", "good evening, everyone", "happy afternoon~", "good afternoon, hugs", "have a cozy evening~", "evening, friends~", "good afternoon, sunshine" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "nini~", "good night~ sweet dreams", "sleepy time~", "sleep tight~", "good night, hugs", "sweet dreams, friend", "nighty night~", "good night, sleep well", "sleepy time, good night~", "good night, cutie" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "super duper good, teehee", "feeling bubbly today", "great, thanks for asking~", "just peachy", "all smiles today" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "whats up", "what is up", "sup" }, phrases = { "just vibing~", "nothing much, hehe", "just being cute, obviously", "what's good~", "just here being adorable" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "yay, new friend", "eeee, hi", "so happy to meet you~", "yay, so happy", "new buddy, hooray" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "yesss~", "yep, yep", "mhm", "yup yup", "yes yes~", "yessir~", "uh-huh", "yay, yes", "yep yep yep", "of course~", "yes, please~", "totes" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "alright", "all right", "very well" }, phrases = { "okie dokie", "okie", "alrighty", "okie~", "okay okay~", "kk~", "sounds good~", "got it~", "okey dokey", "alrighty then~" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "sure thing~", "sure, sure~", "of course~", "surely~", "yup, sure", "sure thing, friend", "for sure~", "certainly~", "you got it~" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "i disagree", "not really" }, phrases = { "nooo", "nope, nope", "no thank you", "nuh-uh", "hmm, not really", "nah, sorry~", "I don't think so~", "eh, I disagree", "nooo, sorry~", "I see it differently~", "nope, sorry~", "um, no~" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks", "thank you very much", "thank you so much", "thanks a lot", "thanks so much" }, phrases = { "thank you sooo much~", "thank youuu!", "thank you, so much~", "you're the best, thank you", "thank you, friend~", "thank you a bunch~", "thank you, hugs", "so thankful~", "thank you, thank you~", "big thank you~", "thank you sooo very much" } },
			thanksCasual = { mode = "replace", triggers = { "thanks" }, phrases = { "thanks~", "Thankies!", "thanks, friend~", "thankiesss", "thanks a bunch~", "thanks, hugs", "ty, ty~", "thanks, cutie", "thanks a ton~", "much thanks~", "thanks so much~" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "gz", "grats", "gratz" }, phrases = { "congrats~", "yay, congratulations", "congratulations, hugs", "woohoo, congrats", "you did it, congrats~", "so proud of you~", "congrats, you star", "yay, well deserved~", "congratulations, friend~", "hooray, congrats", "congrats, congrats~" } },
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies" }, phrases = { "sowwy", "oopsie, sorry~", "so sorry", "sorry, sorry~", "oops, my bad~", "I'm so sowwy", "sorry, friend~", "my apologies~", "oopsie, I'm sorry", "sorry about that~", "I'm sorry, hugs" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "best of luck", "break a leg" }, phrases = { "good luck, hugs", "luck, luck", "good luck, you got this~", "best of luck~", "good luck, friend~", "you'll do great, good luck~", "good luck, cheering for you~", "fingers crossed, good luck~", "good luck, you can do it", "all the luck~", "lots of luck, friend" } },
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
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "yay, good job", "so well done", "you did it", "great job, friend~", "yay, nice work~", "so proud of you~", "woohoo, well done", "amazing job~", "you're so good at this~", "good job, star" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "you're welcome, hugs", "aww, any time", "you're welcome~", "anytime, friend~", "aww, no problem~", "happy to help~", "my pleasure~", "no worries, hehe", "always here for you~", "welcome welcome~", "of course, friend~" } },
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
			wtf = { mode = "replace", triggers = { "wtf", "what the hell", "what the heck", "what in the world", "what in the nether" }, phrases = { "whaaat", "wait, whaaat", "what the fudge" } },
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
}

-- Light stays a mild sample: these everyday nouns/adjectives turn cute at heavy only.
local HEAVY_ONLY = {}
for w in ("people,leader,leaders,player,players,kid,kids,road,roads,city,cities,gear,armor,weapon,weapons,sword,task,tasks,"
	.. "companion,companions,day,days,woman,women,men,dog,cat,guards,steed,home,tavern,food,price,reward,rewards,monster,monsters,"
	.. "friend,friends,buddy,pal,mate,healer,healers,a healer,mender,menders,a mender,band,bands,a band,a tank,the tank,tanks,youngling,younglings,a youngling"):gmatch("[^,]+") do
	HEAVY_ONLY[w] = true
end
for i, p in ipairs(def.semantics.phrases) do
	if type(p[2]) == "string" and HEAVY_ONLY[p[1]] then def.semantics.phrases[i] = { p[1], { light = p[1], heavy = p[2] } } end
end
ns.RegisterVoiceV2(def)
