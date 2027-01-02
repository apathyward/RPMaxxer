-- Gangster: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Braggadocio and rhythmic street slang, confident and menacing-but-
-- playful, kept fantasy-flavored: the squad, the crew, the bag, stacks and bread.
-- Light: occasional swagger tags and a few word swaps. Heavy: constant flexing and boasting.
-- DISCLAIMER (shown in the settings UI): this voice swaps in heavy slang and swagger, so it is
-- not picked by default for any channel and the UI nudges players to check the preview first.
local _, ns = ...

-- Light keeps a mild sample of the street vocabulary; every other single-string phrase swap is heavy-only.
local LIGHT_KEEP = {}
for w in ("the town|town|in town|hut|a hut|home|at home|thanks|thank you|many thanks|ok|okay|alright|everyone|everybody|band|a band|bands|"
	.. "group|groups|the guild|my guild|guild|party|team|my friend|my friends|guards|the guards|police|cops|armor|gear|weapon|"
	.. "good luck|thanks for|thank you for|a lot of|a lot|very well|my apologies|greetings|farewell|great spirits|by the ancestors|ho"):gmatch("[^|]+") do LIGHT_KEEP[w] = true end
local function heavyOnlyPhrases(t)
	for i, p in ipairs(t) do
		if type(p[2]) == "string" and not LIGHT_KEEP[p[1]] and p[1] ~= p[2] then t[i] = { p[1], { light = p[1], heavy = p[2] } } end
	end
	return t
end

-- Light answers whole remarks with the shorter half of each reply pool; heavy keeps the full swagger.
local function tierIntents(intents)
	for _, intent in pairs(intents) do
		local ph = intent.phrases
		if intent.mode == "replace" and type(ph) == "table" and #ph >= 6 then
			local sorted = {}
			for i, s in ipairs(ph) do sorted[i] = { s = s, i = i } end
			table.sort(sorted, function(a, b) if #a.s ~= #b.s then return #a.s < #b.s end return a.i < b.i end)
			local light = {}
			for i = 1, math.ceil(#ph / 2) do light[i] = sorted[i].s end
			intent.phrases = { light = light, heavy = ph }
		end
	end
	return intents
end
ns.RegisterVoiceV2({
	meta = {
		id = "gangster",
		label = "Gangster",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.35, randomFlavorChance = 0.02 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.6 },
		},
		disclaimer = "Gangster rewrites your message in boastful street slang as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds swagger leads/tails and punchier punctuation.",
	},

	-- The voice comes from swapped words, not wrappers: heavier = more slang words, "ya",
	-- "ain't", "gonna" and dropped g's.
	morphology = {
		pronouns = {
			you = { light = "you", heavy = { to = "ya", chance = 0.3 } },
		},
		negatives = {},
		determiners = {
			["going to"] = { light = "going to", heavy = "gonna" },
			["want to"] = { light = "want to", heavy = "wanna" },
			["have to"] = { light = "have to", heavy = "gotta" },
			["got to"] = { light = "got to", heavy = "gotta" },
			["kind of"] = { light = "kind of", heavy = "kinda" },
			["sort of"] = { light = "sort of", heavy = "kinda" },
		},
	},

	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = "roll", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "rolls", ing = "rolling", ed = "rolled" } },
			{ root = "walk", to = "cruise", regular = true },
			{ root = "travel", to = "cruise", regular = true },
			{ root = "flee", to = "bounce", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { s = "bounces", ing = "bouncing", ed = "bounced" } },
			{ root = "come", to = "pull up", sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { s = "pulls up", ing = "pulling up", ed = "pulled up" } },
			{ root = "hide", to = "lay low", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "lays low", ing = "laying low", ed = "laid low" } },
			{ root = "sneak", to = "creep", regular = true },
			{ root = "wait", to = "hold up", sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "holds up", ing = "holding up", ed = "held up" } },
			{ root = "hurry", to = "step on it", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "steps on it", ing = "stepping on it", ed = "stepped on it" } },

			-- combat
			{ root = "kill", to = { light = "smoke", heavy = "clap" }, regular = true, forms = { s = { light = "smokes", heavy = "claps" }, ing = { light = "smoking", heavy = "clapping" }, ed = { light = "smoked", heavy = "clapped" } } },
			{ root = "slay", to = "smoke", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "smokes", ing = "smoking", ed = "smoked" } },
			{ root = "defeat", to = "take {obj} down", obj = true, regular = true, forms = { s = "takes {obj} down", ing = "taking {obj} down", ed = "took {obj} down" } },
			{ root = "destroy", to = "wreck", regular = true },
			{ root = "fight", to = "throw down with", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "throws down with", ing = "throwing down with", ed = "threw down with" } },
			{ root = "attack", to = "hit", regular = true },
			{ root = "hit", to = "clap", sourceForms = { s = "hits", ing = "hitting", ed = "hit" }, forms = { s = "claps", ing = "clapping", ed = "clapped" } },
			{ root = "ambush", to = "jump", regular = true },
			{ root = "shoot", to = "pop", obj = true, sourceForms = { s = "shoots", ing = "shooting", ed = "shot" }, forms = { s = "pops", ing = "popping", ed = "popped" } },
			{ root = "surrender", to = "fold", regular = true },
			{ root = "protect", to = "cover", regular = true },
			{ root = "defend", to = "hold down", regular = true, forms = { s = "holds down", ing = "holding down", ed = "held down" } },

			-- healing / support
			{ root = "heal", to = "patch {obj} up", obj = true, regular = true, forms = { s = "patches {obj} up", ing = "patching {obj} up", ed = "patched {obj} up" } },
			{ root = "bandage", to = "patch {obj} up", obj = true, regular = true, forms = { s = "patches {obj} up", ing = "patching {obj} up", ed = "patched {obj} up" } },
			{ root = "revive", to = "bring {obj} back", obj = true, regular = true, forms = { s = "brings {obj} back", ing = "bringing {obj} back", ed = "brought {obj} back" } },
			{ root = "rescue", to = "pull {obj} out", obj = true, regular = true, forms = { s = "pulls {obj} out", ing = "pulling {obj} out", ed = "pulled {obj} out" } },

			-- trade / loot
			{ root = "steal", to = "jack", regular = true, sourceForms = { s = "steals", ing = "stealing", ed = "stole" } },
			{ root = "buy", to = "cop", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "cops", ing = "copping", ed = "copped" } },
			{ root = "sell", to = "flip", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "flips", ing = "flipping", ed = "flipped" } },
			{ root = "take", to = "grab", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "grabs", ing = "grabbing", ed = "grabbed" } },
			{ root = "cheat", to = "hustle", regular = true },
			{ root = "scam", to = "hustle", regular = true },
			{ root = "pay", to = "pay", sourceForms = { s = "pays", ing = "paying", ed = "paid" }, forms = { ed = "paid" } },
			{ root = "loot", to = "score", regular = true },

			-- social / misc
			{ root = "talk", to = { light = "talk", heavy = "rap" }, regular = true, forms = { s = { light = "talks", heavy = "raps" }, ing = { light = "talking", heavy = "rappin'" }, ed = { light = "talked", heavy = "rapped" } } },
			{ root = "see", to = { light = "see", heavy = "peep" }, sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = { s = { light = "sees", heavy = "peeps" }, ing = { light = "seeing", heavy = "peepin'" }, ed = { light = "saw", heavy = "peeped" } } },
			{ root = "find", to = { light = "find", heavy = "scope" }, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = { light = "finds", heavy = "scopes" }, ing = { light = "finding", heavy = "scopin'" }, ed = { light = "found", heavy = "scoped" } } },
			{ root = "gather", to = "round up", sourceForms = { s = "gathers", ing = "gathering", ed = "gathered" }, forms = { s = "rounds up", ing = "rounding up", ed = "rounded up" } },
			{ root = "tell", to = "tell", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { ed = "told" } },
			{ root = "give", to = "slide", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "slides", ing = "sliding", ed = "slid" } },
			{ root = "stay", to = "post up", regular = true, forms = { s = "posts up", ing = "posting up", ed = "posted up" } },
			{ root = "follow", to = "roll with", obj = true, regular = true, forms = { s = "rolls with", ing = "rolling with", ed = "rolled with" } },
			{ root = "join", to = "link up with", obj = true, regular = true, forms = { s = "links up with", ing = "linking up with", ed = "linked up with" } },
			{ root = "eat", to = "chow down on", obj = true, sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "chows down on", ing = "chowing down on", ed = "chowed down on" } },
			{ root = "carry", to = "tote", regular = true },
			{ root = "share", to = "split", regular = true, forms = { s = "splits", ing = "splitting", ed = "split" } },
			{ root = "relax", to = "chill", regular = true },
			{ root = "celebrate", to = "turn up", regular = true, forms = { s = "turns up", ing = "turning up", ed = "turned up" } },
			{ root = "shout", to = "holler", regular = true },
			{ root = "yell", to = "holler", regular = true },
			{ root = "ignore", to = "curve", regular = true },
			{ root = "annoy", to = "bug", regular = true, forms = { s = "bugs", ing = "bugging", ed = "bugged" } },
			{ root = "bother", to = "bug", regular = true, forms = { s = "bugs", ing = "bugging", ed = "bugged" } },
			{ root = "scare", to = "spook", regular = true },
			{ root = "rob", to = "jack", regular = true, forms = { s = "jacks", ing = "jacking", ed = "jacked" } },
			{ root = "bribe", to = "grease", regular = true },
			{ root = "capture", to = "snatch", regular = true },
			{ root = "kidnap", to = "snatch", regular = true },
			{ root = "arrest", to = "bust", regular = true, forms = { s = "busts", ing = "busting", ed = "busted" } },
			{ root = "betray", to = "snitch on", obj = true, regular = true, forms = { s = "snitches on", ing = "snitching on", ed = "snitched on" } },
			{ root = "chase", to = "tail", regular = true },
			{ root = "retreat", to = "bounce", regular = true },
			{ root = "escape", to = "dodge", regular = true },
		},

		modifiers = {
			good = { light = "solid", heavy = "dope" },
			great = "dope", awesome = "fire", amazing = "fire", excellent = "dope", wonderful = "fire", fantastic = "fire",
			nice = "smooth", perfect = "clean", best = "top-tier", worst = "weakest", bad = { light = "bad", heavy = "whack" },
			very = { light = "hella", heavy = "mad" }, really = "straight-up", quite = "pretty", extremely = "hella",
			cool = "cool", happy = "hyped", sad = "down bad", angry = "heated", wrathful = "heated", mad = "mad",
			tired = "beat", afraid = "shook", scared = "shook", rich = "stacked", poor = "broke",
			easy = "smooth", hard = "rough", dangerous = "sketchy", crazy = "wild", strange = "sketchy",
			strong = "tough", weak = "soft", fast = "quick", quick = "quick", slow = "slow",
			boring = "weak", fun = "lit", lucky = "blessed", ready = "set", prepared = "set",
			dead = "dead", stupid = "dumb", brave = "bold", old = "old-school",
			quickly = "quick", honestly = "for real", seriously = "no cap",
			big = { light = "big", heavy = "major" }, small = "lil", little = "lil", new = "fresh",
			smart = "slick", clever = "slick", loyal = "ride-or-die", dirty = "grimy",
			beautiful = "fly", drunk = "wasted", alone = "solo", greedy = "money-hungry", rude = "disrespectful",
			totally = "straight-up", completely = "straight-up", immediately = "right now",
			deadly = "lethal", wounded = "hurt",
		},

		phrases = heavyOnlyPhrases({
			{ "chest", { light = "chest", heavy = "stash" } },
			{ "herbs", { light = "herbs", heavy = "greens" } },
			{ "cave", { light = "cave", heavy = "hideout" } },
			{ "you all", { "the whole crew", "all y'all" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "they call me", "the name's", "you can call me" } },

			-- people
			{ "friend", { "homie", "dawg" } }, { "friends", { "homies", "dawgs" } },
			{ "dear friend", "homie" }, { "buddy", "homie" }, { "pal", "dawg" }, { "mate", "dawg" },
			{ "teammate", "road dog" }, { "teammates", "road dogs" }, { "ally", "ride-or-die" },
			{ "an ally", "a ride-or-die" }, { "allies", "ride-or-dies" },
			{ "enemy", "opp" }, { "enemies", "opps" }, { "an enemy", "an opp" },
			{ "monster", "goon" }, { "monsters", "goons" }, { "mobs", "goons" }, { "mob", "goon" },
			-- the shared Lexicon renders a raid/dungeon boss as "champion" and a tank as "shield-bearer"
			{ "champion", { "kingpin", "big boss", "don" } }, { "champions", { "kingpins", "big bosses", "dons" } },
			{ "a champion", { "a kingpin", "a big boss" } },
			{ "shield-bearer", { "muscle", "bruiser" } }, { "shield-bearers", { "muscle", "bruisers" } },
			{ "a shield-bearer", { "some muscle", "a bruiser" } },
			{ "healer", { "medic", "doc" } }, { "healers", { "medics", "docs" } },
			{ "mender", { "medic", "doc" } }, { "menders", { "medics", "docs" } },
			{ "leader", "head honcho" }, { "leaders", "head honchos" }, { "traitor", "rat" }, { "coward", "punk" },
			{ "cowards", "punks" }, { "thief", "crook" }, { "liar", "snake" }, { "noob", "rookie" }, { "noobs", "rookies" },
			{ "youngling", "youngin'" }, { "younglings", "youngins" }, { "kids", "youngins" }, { "kid", "youngin'" },
			{ "everyone", "the whole crew" }, { "everybody", "the whole crew" }, { "people", "folks" },
			{ "guards", "five-oh" }, { "the guards", "the five-oh" }, { "police", "five-oh" }, { "cops", "five-oh" },
			{ "the guild", "the crew" }, { "my guild", "my crew" }, { "guild", "crew" },
			{ "party", "crew" }, { "team", "crew" }, { "teams", "crews" },
			-- the shared Lexicon renders group as "band"
			{ "band", "crew" }, { "bands", "crews" }, { "a band", "a crew" }, { "group", "crew" }, { "groups", "crews" },

			-- money and loot (the Lexicon renders gold as "coin")
			{ "gold", { "stacks", "paper" } }, { "coin", { "stacks", "paper", "bread" } }, { "coins", "stacks" },
			{ "gold coins", "stacks" }, { "money", { "bread", "paper", "cheddar" } },
			{ "spoils", "score" }, { "reward", "payout" }, { "rewards", "payouts" }, { "treasure", "the bag" },
			{ "loot", "score" }, { "a gift", "a lil something" }, { "price", "tab" }, { "prices", "tabs" },
			{ "bank", "vault" },

			-- places and things
			{ "home", "turf" }, { "go home", "head back to the turf" }, { "going home", "heading back to the turf" },
			{ "at home", "on the turf" }, { "hut", "crib" }, { "a hut", "a crib" },
			{ "the town", "the hood" }, { "in town", "on the streets" }, { "a town", "a neighborhood" },
			{ "town", "the hood" }, { "city", "the city streets" }, { "village", "the block" },
			{ "tavern", "lounge" }, { "a tavern", "a lounge" }, { "the tavern", "the lounge" }, { "inn", "lounge" },
			{ "the inn", "the lounge" }, { "an inn", "a lounge" },
			{ "weapon", "piece" }, { "weapons", { "pieces", "heat" } }, { "sword", "blade" },
			{ "battle", { "throwdown", "beef" } }, { "battles", { "throwdowns", "beefs" } },
			{ "a fight", "a throwdown" }, { "the fight", "the throwdown" }, { "this fight", "this throwdown" },
			{ "that fight", "that throwdown" }, { "good fight", "clean throwdown" }, { "fights", "throwdowns" },
			{ "war", "beef" }, { "the war", "the beef" },
			{ "food", "grub" }, { "ale", "brew" }, { "an ale", "a brew" }, { "a drink", "a cold one" },
			{ "dungeon", "lockup" }, { "dungeons", "lockups" }, { "the dungeon", "the lockup" }, { "a dungeon", "a lockup" },
			{ "the best", "the top dog" }, { "the kill", "the W" },

			-- gaming words
			{ "a fine fight", "a clean job" }, { "well fought", "a clean job" },
			{ "good game", "a clean job" }, { "well played", "a clean job" },
			{ "a victory", "a W" }, { "victory", "the W" }, { "the loss", "the L" },

			-- frames
			{ "need help", "need backup" }, { "needs help", "needs backup" }, { "some help", "some backup" },
			{ "your help", "your backup" }, { "my help", "my backup" }, { "the help", "the backup" },
			{ "for help", "for backup" }, { "any help", "any backup" }, { "more help", "more backup" },
			{ "thanks for the help", "respect for the backup" }, { "thank you for the help", "respect for the backup" },
			{ "thanks for", "respect for" }, { "thank you for", "respect for" },
			{ "meet me", "link up with me" }, { "meet us", "link up with us" }, { "meet you", "link up with you" },
			{ "meet up", "link up" }, { "meet at", "link up at" }, { "meet in", "link up in" }, { "meet here", "link up here" },
			{ "meet there", "link up there" },
			{ "give up", "fold" }, { "gave up", "folded" }, { "giving up", "folding" }, { "gives up", "folds" },
			{ "take care", "stay safe" }, { "take it easy", "chill" }, { "take a break", "take five" },
			{ "how are you", "how ya holdin' up" }, { "how are you doing", "how ya holdin' up" },
			{ "i understand", "I feel you" }, { "got it", "I got you" }, { "i see", "I peep it" },
			{ "of course", "no doubt" }, { "for sure", "no doubt" },
			{ "to be honest", "no cap" }, { "honestly", "for real" }, { "i swear", "word" },
			{ "a lot of", "a ton of" }, { "right now", "right now" },
			{ "yes", { "yeah", "aight" } }, { "ok", "aight" }, { "okay", "aight" }, { "alright", "aight" },
			{ "very well", "aight" },
			{ "almost dead", "almost done for" }, { "a lot", "a ton" },
			{ "no way", "no way" },
			{ "good luck", "go get that bag" },

			-- more people (the Lexicon renders bro/dude/fam/noob as brother/friend/kin/greenhorn)
			{ "brother", "bro" }, { "brothers", "bros" }, { "sister", "sis" }, { "sisters", "sis" },
			{ "kin", "fam" }, { "greenhorn", "rookie" }, { "greenhorns", "rookies" },
			{ "player", "playa" }, { "players", "playas" }, { "a man", "a dude" }, { "the man", "the dude" },
			{ "men", "dudes" }, { "a woman", "a lady" }, { "the woman", "the lady" }, { "women", "ladies" },
			{ "a boy", "a youngin'" }, { "a girl", "a shorty" }, { "the girl", "the shorty" },
			{ "the king", "the don" }, { "a king", "a don" }, { "our king", "our don" }, { "kings", "dons" },
			{ "bandit", "stickup kid" }, { "bandits", "stickup kids" }, { "fool", "clown" }, { "fools", "clowns" },
			{ "idiot", "clown" }, { "idiots", "clowns" }, { "vendor", "dealer" }, { "vendors", "dealers" },
			{ "merchant", "dealer" }, { "merchants", "dealers" }, { "prisoner", "inmate" }, { "prisoners", "inmates" },
			{ "warband", "big crew" }, { "warbands", "big crews" },
			{ "an idiot", "a clown" }, { "an arrow", "a round" }, { "an armor", "a vest" }, { "great spirits", "yo" },
			{ "send for me", "hit me up" }, { "war party", "big crew" }, { "war parties", "big crews" },
			{ "warband-mates", "crew" },

			-- more things (the Lexicon renders raid/quest/horse/house as war-band/task/steed/hut)
			{ "armor", "vest" }, { "gear", "drip" }, { "dagger", "shank" }, { "daggers", "shanks" },
			{ "knife", "shank" }, { "knives", "shanks" }, { "arrow", "round" }, { "arrows", "rounds" },
			{ "inventory", "pockets" }, { "treasure chest", "stash" },
			{ "road", "street" }, { "roads", "streets" }, { "the road", "the street" },
			{ "my mount", "my ride" }, { "your mount", "your ride" }, { "a mount", "a ride" }, { "the mount", "the ride" },
			{ "mounts", "rides" }, { "steed", "ride" }, { "steeds", "rides" },
			{ "my pet", "my sidekick" }, { "your pet", "your sidekick" }, { "a pet", "a sidekick" }, { "the pet", "the sidekick" },
			{ "task", "job" }, { "tasks", "jobs" }, { "a task", "a job" }, { "the task", "the job" },
			{ "the plan", "the play" }, { "a plan", "a play" }, { "my plan", "my play" }, { "our plan", "our play" },
			{ "your plan", "your play" }, { "a problem", "a beef" },
			{ "jail", "lockup" }, { "prison", "lockup" }, { "auction hut", "black market" }, { "auction house", "black market" },
			{ "the auction hut", "the black market" },

			-- sloppy-texting leftovers after the shared Lexicon
			{ "greetings", "what's good" }, { "farewell", "peace" }, { "ho", "yo" },
			{ "by the ancestors", "yo" }, { "what in the nether", "what the hell" },
			{ "thanks", "respect" }, { "thank you", "respect" }, { "many thanks", "much respect" },
			{ "my apologies", "my bad" }, { "my fault", "on me" },
			{ "i think", "I figure" }, { "i thought", "I figured" }, { "we think", "we figure" },
			{ "call me", "hit me up" }, { "call you", "hit you up" }, { "call him", "hit him up" },
			{ "call her", "hit her up" }, { "call us", "hit us up" }, { "call them", "hit them up" },
			{ "called me", "hit me up" }, { "called you", "hit you up" },
			{ "look for", "hunt for" }, { "looking for", "hunting for" }, { "looked for", "hunted for" },
			{ "watch my back", "cover my six" }, { "watch your back", "watch your six" },
			{ "my friend", "my homie" }, { "my friends", "my homies" },
		}),

		guards = {
			-- "tank" the verb (the noun is pre-renamed by the Lexicon)
			{ word = "tank", to = "take the heat from", before = { "it", "this", "them", "the", "that", "these", "champion", "kingpin", "boss" } },
			{ word = "tank", to = "play muscle", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "kingpin", "boss" } },
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "grab", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			{ word = "run", to = "dip", after = { "to", "will", "should", "must", "can", "we", "i", "they", "you", "would", "could", "let", "and", "gotta", "wanna" }, notBefore = { "the", "this", "that", "a", "it", "them" } },
			{ word = "leave", to = "dip", after = { "to", "will", "should", "must", "can", "we", "i", "they", "would", "could" }, notBefore = { "the", "a", "it", "this", "that", "me", "them", "him", "her", "us", "my", "your", "you", "his", "their", "our" } },
			{ word = "fight", to = "beef", after = { "a", "the", "that", "this", "good", "great", "big", "hard", "epic", "fine" } },
			{ word = "fight", to = "throw down", after = { "to", "will", "should", "must", "can", "we", "i", "they", "would", "could", "let", "and" }, notBefore = { "the", "a", "it", "this", "that", "me", "them", "him", "her", "us", "my", "your", "you", "his", "their", "our" } },
			{ word = "drink", to = "toss back", after = { "to", "will", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "and" } },
			{ word = "sleep", to = "crash", after = { "to", "will", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "and" } },
			{ word = "slept", to = "crashed" },
			{ word = "drank", to = "tossed back" },
			{ word = "start", to = "kick off", after = { "to", "will", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "and" } },
			{ word = "started", to = "kicked off" },
			{ word = "drink", to = "cold one", after = { "a", "the", "that", "this", "one", "another" } },
		},
	},

	-- Heavy-only: contractions and dropped g's.
	syntax = {
		{ pattern = "%f[%a][Ii] am not%f[%A]", replace = "I ain't", minLevel = "heavy" },
		{ pattern = "%f[%a]are not%f[%A]", replace = "ain't", minLevel = "heavy" },
		{ pattern = "%f[%a]is not%f[%A]", replace = "ain't", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I'm", minLevel = "heavy" },
		{ pattern = "%f[%a][Yy]ou are%f[%A]", replace = "you're", minLevel = "heavy" },
		{ pattern = "%f[%a][Kk]indly%s*", replace = "", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I'ma", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e will%f[%A]", replace = "we gon'", minLevel = "heavy" },
		{ pattern = "%f[%a]do not%f[%A]", replace = "don't", minLevel = "heavy" },
		{ pattern = "%f[%a]cannot%f[%A]", replace = "can't", minLevel = "heavy" },
		{ pattern = "%f[%a]that is%f[%A]", replace = "that's", minLevel = "heavy" },
		{ pattern = "%f[%a]because%f[%A]", replace = "'cause", minLevel = "heavy" },
		{ pattern = "%f[%a]right now%f[%A]", replace = "right now, no cap", minLevel = "heavy" },
		{ pattern = "%f[%a]did not%f[%A]", replace = "didn't", minLevel = "heavy" },
		{ pattern = "%f[%a]does not%f[%A]", replace = "doesn't", minLevel = "heavy" },
		{ pattern = "%f[%a]was not%f[%A]", replace = "wasn't", minLevel = "heavy" },
		{ pattern = "%f[%a]will not%f[%A]", replace = "won't", minLevel = "heavy" },
		{ pattern = "%f[%a]it is%f[%A]", replace = "it's", minLevel = "heavy" },
		{ pattern = "%f[%a]there is%f[%A]", replace = "there's", minLevel = "heavy" },
		{ pattern = "%f[%a]we are%f[%A]", replace = "we're", minLevel = "heavy" },
		{ pattern = "%f[%a]they are%f[%A]", replace = "they're", minLevel = "heavy" },
		{ pattern = "%f[%a]what is%f[%A]", replace = "what's", minLevel = "heavy" },
		{ pattern = "%f[%a]who is%f[%A]", replace = "who's", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] have%f[%A]", replace = "I got", minLevel = "heavy" },
		{ pattern = "(%a)%?%s*$", replace = "%1, fam?", minLevel = "heavy", sentenceType = "question", unless = ", fam%?" },
		{ pattern = "(%a)!+%s*$", replace = "%1, no cap!", minLevel = "heavy", sentenceType = "exclamation", unless = "no cap!" },
		{ pattern = "(%a)%.%s*$", replace = "%1, real talk.", minLevel = "heavy", sentenceType = "statement", chance = 0.7, unless = "real talk" },
		{ pattern = "%f[%a]please([%.%!%?]?)%s*$", replace = "please, homie%1", minLevel = "heavy" },
	},

	phonology = {
		rules = {
			{ match = "^them$", replace = "'em", chance = 0.6 },
			{ match = "^about$", replace = "'bout", minLevel = "heavy", chance = 0.6 },
			{ match = "^with$", replace = "wit", minLevel = "heavy", chance = 0.5 },
			{ match = "^you$", replace = "ya", minLevel = "heavy", chance = 0.4 },
			{ match = "^nothing$", replace = "nuttin'", minLevel = "heavy" },
			{ match = "^something$", replace = "somethin'", minLevel = "heavy" },
			{ match = "^the$", replace = "da", minLevel = "heavy", chance = 0.2 },
			{ match = "^your$", replace = "yo'", minLevel = "heavy", chance = 0.6 },
			{ match = "^my$", replace = "my", minLevel = "heavy" },
			{ match = "^really$", replace = "straight up", minLevel = "heavy" },
			{ match = "^money$", replace = "bread", minLevel = "heavy" },
			{ match = "^(%a*[aeiouyAEIOUY]%a-)ing$", replace = "%1in'", minWordLen = 4, chance = 0.85 },
		},
		exclude = { "thing", "something", "anything", "nothing", "everything", "king", "bring", "ring", "sing", "wing", "spring", "string", "morning", "evening", "during", "sling", "swing" },
	},

	cadence = {
		stripSofteners = { "kindly" },
	},

	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 300,
		intents = tierIntents({
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "yo, what's good", "what's good, fam", "look who's here, my guy", "yo yo, the squad's here", "ayy, what's poppin'", "what's happenin', homie", "yo, my guy", "ayy, fam, good to see you", "what's up, big dawg", "yo, look who pulled up" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "peace out, fam", "catch you on the flip", "stay stacked, homie", "I'm out, respect", "later, fam", "holla at me, homie", "I'm bouncing, stay up", "catch you later, big dawg", "keep it real, I'm out", "handle your business, see you around" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "morning, fam, time to get that bread", "rise and grind, homie", "mornin', fam, let's get it", "top of the mornin', big dawg", "wake up, squad, money don't sleep", "morning, homie, stay fresh" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "evening, fam, still living large", "good one, homie, keep it smooth", "evenin', fam, what's the move", "good evening, big dawg, stay smooth", "evening, squad, the night's young", "ayy, evening, homie" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "night, fam, dream of stacks", "rest up, homie, we run it tomorrow", "night, big dawg, sleep easy", "good night, fam, stay safe out there", "catch you in the morning, homie", "lights out, squad, see you tomorrow" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice sees them, and "sup"/"wassup" to "how fare you" - list every raw
			-- and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "livin' large, what about you", "just flexing, what's good", "same old, running the town, you", "chillin' with the squad, you", "all gravy, flexing daily, you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "respect, fam, glad we linked up", "good to meet you, homie, stick with the squad", "pleasure's mine, you picked the right crew", "respect, fam, now you're with the squad", "good to meet you, homie, welcome to the crew" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "livin' large, fam, you", "stacked and smooth, you", "all good, running the show, you", "can't complain, the bag's full", "good, fam, the crew's eating" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "for sure, fam", "you know it", "facts", "no doubt", "word", "straight up", "100, fam", "you already know", "true, true", "that's right, homie" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "bet", "say less", "we good, fam" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "for sure, homie", "you got it", "bet" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "nah, fam", "no way, homie", "not happening", "nah, that's a no", "cap", "I'm good, fam", "not on my watch", "hell nah", "nope, not today", "that's a pass, homie" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "respect, fam, I owe you one", "much respect, homie", "appreciate you, the crew remembers", "I owe you big, fam", "you a real one, homie", "that means a lot, respect", "much love, fam", "I won't forget this, homie", "good looking out, I owe you one", "you always come through, respect" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "respect", "preciate it, fam", "good looking out, homie", "thanks, fam", "much love", "appreciate it, big dawg", "you a real one", "I see you, thanks", "preciate you, homie", "thanks, homie, we good" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "my bad, fam, I'll make it right", "that's on me, homie", "my fault, respect for stickin' with me", "sorry, fam, my bad", "I messed up, homie, sorry", "that was on me, sorry", "my bad, big dawg, won't happen again", "sorry about that, fam", "I slipped, my bad", "apologies, homie, I'll fix it" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "solid fortune and solid fighting", "dope fortune and dope fightin'", "solid fortune, and may your blades stay sharp", "dope fortune, and may your blades stay sharp" }, phrases = { "good luck", "solid luck", "go get that bag, fam", "stay lucky, homie", "good luck, you got this", "good luck out there, fam", "run it up, homie", "go hard, you got this", "stay sharp and stay lucky", "may the dice roll your way, fam", "handle your business, good luck", "luck's on your side, big dawg" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "grats", "gz", "gratz" }, phrases = { "congrats, fam", "that's big, homie, congrats", "you earned it, respect", "let's go, congrats", "you did that, big dawg", "much respect, congrats", "that's a W, fam", "proud of you, homie", "clean win, congrats", "you ate that, fam" } },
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
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "I'm tapped out, fam, need mana", "bone dry on mana, give me a sec", "out of mana, give me a sec" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm back, fam, miss me", "back in the building, squad", "yo, I'm back, did we miss the bag" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "be right back, fam, hold it down", "brb, keep the spot warm", "back in a sec, squad" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "hold up, fam", "chill a sec, homie", "hang tight, squad" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "stepping out a sec, fam", "gotta step away, hold it down", "away a minute, don't spend my stacks" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight", "gg", "good game", "well played", "gg wp" }, phrases = { "that was a clean job", "that was a clean job, crew", "that's how we run it", "clean work, squad", "that's how we roll, fam", "respect, flawless" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "anytime, fam", "no sweat, homie", "we got you, that's what the crew's for", "don't sweat it, fam", "all good, homie", "you're welcome, big dawg", "that's nothing, we family", "anything for the squad", "always, fam", "you good, homie" } },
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

			-- Rare, context-triggered tags only (no stock openers/closers); the pattern may be tested
			-- against the source or the translated text, so each trigger lists both wordings.
			realTalk = { mode = "suffix", sentenceTypes = { statement = true }, phrases = { "Real talk.", "No cap.", "Facts.", "On my life.", "Word." } },
			fightTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "fight", phrases = { "that's how we roll!", "that's a clean job!" } },
			fightTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "throw", phrases = { "that's how we roll!", "that's a clean job!" } },
			moneyTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "gold", phrases = { "ya feel me", "know what I'm sayin" } },
			moneyTail2 = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "stacks", phrases = { "ya feel me", "know what I'm sayin" } },
		}),
	},
})
