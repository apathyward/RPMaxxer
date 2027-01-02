-- Aggressive: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Aggressive.lua - restructured, not
-- reinvented. Blunt, confrontational, short on patience. Light: terse and a little sharp.
-- Heavy: dialed up to full confrontation, with softeners stripped and exclamation everywhere.
-- DISCLAIMER (shown in the settings UI): this voice dramatically rewrites tone and can make a
-- harmless line read like a threat or a challenge, so it is not picked by default for any
-- channel and the UI nudges players to check the preview before using it.
local _, ns = ...
-- neighbor lists shared by the guards below (words that signal a verb / a following noun phrase)
local VERBAL = { "to", "will", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "and", "gotta", "wanna", "shall", "might", "just", "not" }
local DET = { "the", "a", "an", "my", "your", "his", "her", "their", "our", "this", "that", "these", "those", "some", "any", "more", "another", "all" }
local SUBJ = { "i", "we", "they", "you", "he", "she", "who", "it" }

local bp = {
	meta = {
		id = "aggressive",
		label = "Aggressive",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.11 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.5 },
		},
		disclaimer = "Aggressive rewrites your message with a sharp, confrontational edge as your main voice - check the preview before sending anything you don't want to sound like a threat. Layered on top of a race/class voice, it only adds blunt leads/tails and sharper punctuation.",
	},

	-- "going to" must stay a future marker, not turn into "moving to".
	morphology = {
		determiners = {
			["going to"] = { light = "going to", heavy = "going to" },
		},
	},

	-- ===================================================================
	-- VOCABULARY -- the voice lives in the word choices: commands, clipped threats, contempt for
	-- the situation (never the listener), and no slurs. Mid-sentence swaps are always applied.
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = "move", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "moves", ing = "moving", ed = "moved" } },
			{ root = "walk", to = "march", regular = true },

			-- combat
			{ root = "kill", to = "crush", regular = true },
			{ root = "slay", to = "wreck", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "wrecks", ing = "wrecking", ed = "wrecked" } },
			{ root = "destroy", to = "wreck", regular = true },
			{ root = "defeat", to = "flatten", regular = true },
			{ root = "fight", to = "brawl with", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "brawls with", ing = "brawling with", ed = "brawled with" } },
			{ root = "attack", to = "assault", regular = true },
			{ root = "ambush", to = "jump", regular = true },
			{ root = "protect", to = "guard", regular = true },
			{ root = "die", to = "drop dead", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "drops dead", ing = "dropping dead", ed = "dropped dead" } },
			{ root = "eat", to = "devour", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "devours", ing = "devouring", ed = "devoured" } },

			-- give / take / find / bring
			{ root = "heal", to = "stitch {obj} up", obj = true, regular = true, forms = { s = "stitches {obj} up", ing = "stitching {obj} up", ed = "stitched {obj} up" } },
			{ root = "bandage", to = "stitch {obj} up", obj = true, regular = true, forms = { s = "stitches {obj} up", ing = "stitching {obj} up", ed = "stitched {obj} up" } },

			-- give / take / find / bring
		},

		modifiers = {
			["almost"] = { light = "almost", heavy = "damn near" },
			["whole"] = { light = "whole", heavy = "entire" },
			["anyone"] = { light = "anyone", heavy = "anybody" },
			["someone"] = { light = "someone", heavy = "somebody" },
			good = { light = "decent", heavy = "not garbage" },
			great = { light = "decent", heavy = "not bad" },
			awesome = "not bad", amazing = "not bad", excellent = "not bad", wonderful = "not bad", fantastic = "not bad",
			bad = "garbage", terrible = "garbage", awful = "garbage", worst = "most pathetic",
			angry = "furious", wrathful = "enraged", mad = "furious", happy = "fired up",
			tired = "worn out", weary = "worn out", afraid = "spooked", scared = "spooked",
			prepared = "ready", quickly = "fast",
			-- "an awesome/epic" arrives from the Lexicon as "an mighty"; the phrases below fix the article
			mighty = "brutal", easy = "trivial", simple = "trivial", difficult = "brutal",
			big = "massive", huge = "colossal", small = "puny", tiny = "puny",
			strong = "brutal", stronger = "more brutal", strongest = "most brutal",
			weak = "pathetic", weaker = "more pathetic", weakest = "most pathetic",
			slowly = "at a crawl", coward = "weakling", cowards = "weaklings", cowardly = "spineless",
			useless = "worthless", boring = "dull", dangerous = "lethal", deadly = "lethal",
		},

		phrases = {
			{ "coin", { light = "cash", heavy = "damn cash" } },
			{ "run, run, run", "move, move, move" }, { "any tips", { light = "any tips, now", heavy = "any tips, damn it" } },
			{ "stack up", "stack up now" }, { "portal me", "portal me now" },
			{ "teacher", { light = "teacher", heavy = "damn teacher" } }, { "blacksmithing", { light = "blacksmithing", heavy = "damn blacksmithing" } },
			{ "repeat that", { light = "repeat that", heavy = "repeat that, damn it" } }, { "the cast", { light = "the cast", heavy = "the damn cast" } },
			{ "flasks", { light = "flasks", heavy = "damn flasks" } }, { "bandages", { light = "bandages", heavy = "damn bandages" } }, { "help me", { light = "help me now", heavy = "help me, damn it" } },
			{ "auction hall", { light = "auction hall", heavy = "damn auction hall" } }, { "battleground", { light = "battleground", heavy = "blasted battleground" } },
			{ "health", { light = "health", heavy = "damn health" } }, { "water", { light = "water", heavy = "damn water" } },
			{ "blessing", { light = "blessing", heavy = "damn blessing" } }, { "hound", { light = "hound", heavy = "damn hound" } },
			{ "dragon", { light = "dragon", heavy = "blasted dragon" } }, { "recipe", { light = "recipe", heavy = "damn recipe" } },
			{ "rank", { light = "rank", heavy = "damn rank" } }, { "herb", { light = "herb", heavy = "damn herb" } },
			{ "key", { light = "key", heavy = "damn key" } }, { "bridge", { light = "bridge", heavy = "damn bridge" } },
			{ "lag", { light = "garbage lag", heavy = "garbage lag" } }, { "bug", { light = "garbage bug", heavy = "garbage bug" } },
			{ "stone", { light = "stone", heavy = "damn stone" } }, { "flag", { light = "flag", heavy = "damn flag" } },
			{ "stuck", { light = "stuck", heavy = "damn stuck" } }, { "tips", { light = "tips", heavy = "damn tips" } },
			{ "creature", { light = "blasted creature", heavy = "blasted creature" } }, { "creatures", { light = "blasted creatures", heavy = "blasted creatures" } },
			{ "thief", { light = "thief", heavy = "worthless thief" } }, { "graveyard", { light = "blasted graveyard", heavy = "blasted graveyard" } },
			{ "cave", { light = "cave", heavy = "damn cave" } }, { "pack", { light = "pack", heavy = "damn pack" } },
			{ "map", { light = "garbage map", heavy = "garbage map" } }, { "junk", { light = "worthless junk", heavy = "worthless junk" } },
			{ "prices", { light = "pathetic prices", heavy = "pathetic prices" } }, { "connection", { light = "garbage connection", heavy = "garbage connection" } },
			{ "helmet", { light = "helmet", heavy = "damn helmet" } }, { "elite", { light = "elite", heavy = "blasted elite" } },
			{ "stack", { light = "stack", heavy = "damn stack" } }, { "flasks", { light = "flasks", heavy = "damn flasks" } },
			{ "waste", { light = "waste", heavy = "worthless waste" } }, { "mother", { light = "mother", heavy = "damn mother" } },
			{ "tonight", { light = "tonight", heavy = "tonight, now" } }, { "kicked", { light = "kicked", heavy = "kicked out" } },
			{ "lagged", { light = "lagged", heavy = "lagged like hell" } }, { "later", { light = "later", heavy = "later, now" } },
			{ "loot", { light = "loot", heavy = "damn loot" } },
			{ "inn", { light = "dive", heavy = "blasted dive" } },
			{ "town", { light = "dump", heavy = "hellhole" } },
			{ "road", { light = "dirt track", heavy = "damn road" } },
			{ "mount", { light = "beast", heavy = "damn nag" } },
			{ "gate", { light = "gate", heavy = "damn gate" } },
			{ "chest", { light = "chest", heavy = "damn chest" } },
			{ "cleaver", { light = "cleaver", heavy = "blasted cleaver" } },
			{ "mage", { light = "useless mage", heavy = "useless mage" } },
			{ "stitcher", { light = "useless stitcher", heavy = "worthless stitcher" } },
			{ "nobody", { light = "nobody", heavy = "not one useless idiot" } },
			{ "merchant", { light = "pathetic merchant", heavy = "pathetic merchant" } },
			{ "drop", { light = "drop", heavy = "damn drop" } },
			{ "plan", { light = "garbage plan", heavy = "idiotic plan" } },
			{ "cash", { light = "cash", heavy = "damn cash" } },
			{ "herbs", { light = "garbage herbs", heavy = "blasted herbs" } },
			{ "nag", { light = "worthless nag", heavy = "pathetic nag" } },
			{ "dump", { light = "dump", heavy = "hellhole" } },
			{ "dive", { light = "dive", heavy = "blasted dive" } },
			{ "pit", { light = "pit", heavy = "hellhole of a pit" } },
			{ "sorry", { light = "sorry", heavy = "sorry, damn it" } },
			{ "please", { light = "the", heavy = "now" } },
			{ "wait", { light = "wait", heavy = "wait, damn it" } },
			{ "you all", { "all of you", "the lot of you", "every one of you" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "name's", "the name's", "remember it:", "they call me" } },

			-- people
			{ "dear friend", "pal" }, { "friend", { "pal", "buddy" } }, { "friends", { "pals", "buddies" } },
			{ "enemy", "punk" }, { "enemies", { "punks", "idiots" } },
			{ "monster", "brute" }, { "monsters", "brutes" }, { "mob", "thug" }, { "mobs", "thugs" },
			-- the shared Lexicon renders a boss as "champion" and a tank as "shield-bearer"
			{ "champion", { light = "big brute", heavy = "blasted brute" } }, { "champions", { light = "big brutes", heavy = "blasted brutes" } },
			{ "boss", { light = "big brute", heavy = "blasted brute" } }, { "bosses", { light = "big brutes", heavy = "blasted brutes" } },
			{ "shield-bearer", { light = "meat shield", heavy = "damn meat shield" } }, { "shield-bearers", { light = "meat shields", heavy = "damn meat shields" } },
			{ "everyone else", "the rest of them" }, { "everyone", "the whole lot" }, { "everybody", "the whole lot" },
			{ "guild", { light = "outfit", heavy = "damn outfit" } },
			-- the shared Lexicon renders group as "band"
			{ "band", { light = "gang", heavy = "damn gang" } }, { "bands", { light = "gangs", heavy = "damn gangs" } }, { "group", { light = "gang", heavy = "damn gang" } }, { "groups", { light = "gangs", heavy = "damn gangs" } },

			-- money and loot (the Lexicon renders gold as "coin")
			{ "gold", { light = "cash", heavy = "damn cash" } }, { "coin", { light = "cash", heavy = "damn cash" } }, { "coins", "cash" }, { "money", { light = "cash", heavy = "damn cash" } },
			{ "spoils", "haul" }, { "treasure", "haul" }, { "reward", { light = "payout", heavy = "damn payout" } }, { "rewards", { light = "payouts", heavy = "damn payouts" } },

			-- places and things
			{ "go home", "get home" }, { "going home", "getting home" }, { "went home", "got home" },
			{ "my home", "my turf" }, { "our home", "our base" }, { "your home", "your place" },
			{ "town", "dump" }, { "towns", "dumps" }, { "village", "dump" }, { "villages", "dumps" },
			{ "inn", "dive" }, { "inns", "dives" }, { "tavern", "dive" }, { "taverns", "dives" },
			{ "deep delve", "pit" }, { "deep delves", "pits" }, { "dungeon", "pit" }, { "dungeons", "pits" },
			{ "weapon", "blade" }, { "weapons", "blades" },
			{ "battle", "brawl" }, { "battles", "brawls" }, { "fights", "brawls" },
			{ "food", "grub" }, { "ale", "booze" }, { "an ale", "some booze" },

			-- frames
			
			{ "waited for", "stood around for" }, { "waits for", "stands around for" },
			{ "find out", "figure out" }, { "found out", "figured out" }, { "finding out", "figuring out" },
			{ "bring it on", "bring it on" }, { "well fought", "nicely done" }, { "a fine fight", "a decent brawl" },
			{ "come here", "get over here" }, { "come back", "get back here" }, { "come with me", "move with me" },
			{ "give up", "quit" }, { "gave up", "quit" }, { "giving up", "quitting" }, { "gives up", "quits" },
			{ "take care", "watch yourself" }, { "take it easy", "cool it" },
			{ "run away", "clear out" }, { "ran away", "cleared out" }, { "running away", "clearing out" },
			{ "need to", "have to" }, { "needs to", "has to" }, { "needed to", "had to" },
			{ "hurry up", "move it" }, { "hurry", "move it" },
			{ "thanks for the help", "thanks for the backup" }, { "thank you for the help", "thanks for the backup" },

			-- a/an repairs: the engine fixes a -> an after a swap but never an -> a
			{ "an enemy", "a punk" }, { "an inn", "a dive" }, { "an armor", "a plate" }, { "an armour", "a plate" },
			{ "an mighty", "a brutal" }, { "an simple", "a trivial" }, { "an easy", "a trivial" }, { "an ambush", "a sneak attack" },

			-- more people and things
			{ "sword", "cleaver" }, { "swords", "cleavers" }, { "dagger", "shiv" }, { "daggers", "shivs" },
			{ "armor", "plate" }, { "armour", "plate" },
			{ "warband", "outfit" }, { "warbands", "outfits" }, { "war party", "assault" }, { "war parties", "assaults" },
			{ "city", "hole" }, { "cities", "holes" }, { "road", "dirt track" }, { "roads", "dirt tracks" },
			{ "steed", "nag" }, { "steeds", "nags" }, { "companion", "mutt" }, { "companions", "mutts" },
			{ "task", { light = "chore", heavy = "damn chore" } }, { "tasks", { light = "chores", heavy = "damn chores" } }, { "wine", "rotgut" },
			{ "leader", "warlord" }, { "leaders", "warlords" },
			{ "healer", { light = "stitcher", heavy = "useless stitcher" } }, { "healers", { light = "stitchers", heavy = "useless stitchers" } }, { "mender", { light = "stitcher", heavy = "useless stitcher" } }, { "menders", { light = "stitchers", heavy = "useless stitchers" } },
			{ "player", "combatant" }, { "players", "combatants" },
			{ "youngling", "brat" }, { "younglings", "brats" }, { "kid", "brat" }, { "kids", "brats" },
			{ "the people", "the rabble" }, { "these people", "these wretches" }, { "those people", "those wretches" },
			{ "the men", "the brutes" }, { "those men", "those brutes" }, { "these men", "these brutes" },
			{ "the king", "the tyrant" }, { "our king", "our tyrant" }, { "the queen", "the tyrant" },
			{ "all day", "all damn day" }, { "every day", "every damn day" }, { "all night", "all damn night" }, { "every night", "every damn night" },
			{ "the dead", "the carrion" }, { "is dead", "is finished" }, { "are dead", "are finished" }, { "was dead", "was finished" }, { "were dead", "were finished" },
			{ "too hard", "too brutal" }, { "so hard", "so brutal" }, { "very hard", "very brutal" }, { "really hard", "really brutal" }, { "is hard", "is brutal" }, { "was hard", "was brutal" }, { "a hard", "a brutal" },
			{ "slow down", "ease off" }, { "calm down", "cool off" },

			-- smalltalk words that survive mid-sentence after the Lexicon renames them
			{ "very well", "fine" }, { "aye", "yeah" }, { "greetings", "oi" }, { "ho", "oi" }, { "farewell", "later" },
			{ "never mind", "forget it" }, { "nevermind", "forget it" }, { "nvm", "forget it" },

			-- verb frames
			{ "come on", "move it" }, { "comes to", "boils down to" }, { "come along", "fall in" },
			{ "come from", "hail from" }, { "comes from", "hails from" }, { "came from", "hailed from" }, { "coming from", "hailing from" },
			{ "come up with", "cook up" }, { "came up with", "cooked up" },
			{ "make sure", "make damn sure" }, { "made sure", "made damn sure" }, { "making sure", "making damn sure" },
			{ "want you to", "expect you to" }, { "want him to", "expect him to" }, { "want her to", "expect her to" },
			{ "want them to", "expect them to" }, { "want us to", "expect us to" },
			{ "do you know", "do you even know" }, { "did you know", "did you even know" },
			
			{ "look at", "glare at" }, { "looked at", "glared at" }, { "looking at", "glaring at" }, { "looks at", "glares at" },
			{ "look for", "hunt for" }, { "looked for", "hunted for" }, { "looking for", "hunting for" }, { "looks for", "hunts for" },
			{ "watch for", "keep your eyes peeled for" }, { "watched for", "kept eyes peeled for" }, { "watching for", "keeping eyes peeled for" },
			{ "call for", "bellow for" }, { "called for", "bellowed for" }, { "calling for", "bellowing for" }, { "calls for", "bellows for" },
			{ "meet up at", "converge at" }, { "meet up", "converge" }, { "meet at", "converge at" }, { "meet in", "converge in" },
			{ "met at", "converged at" }, { "meeting at", "converging at" },
			{ "go to sleep", "pass out" }, { "went to sleep", "passed out" }, { "going to sleep", "passing out" }, { "fall asleep", "pass out" }, { "fell asleep", "passed out" },
			{ "stay here", "stand fast here" }, { "stay there", "stand fast there" }, { "stay put", "stand fast" },
			{ "stay behind", "hang back" }, { "stay back", "stand back" }, { "stay close", "stick close" }, { "stay together", "stick together" },
			{ "stay away", "keep away" }, { "stay out", "keep out" }, { "stayed behind", "hung back" }, { "staying behind", "hanging back" },
			{ "leave now", "clear out now" }, { "leaving now", "clearing out now" }, { "leave here", "clear out of here" },
			{ "we won", "we crushed them" }, { "i won", "I came out on top" }, { "they won", "they came out on top" },

			-- "heals" as a noun (the verb form is "stitches {obj} up")
			{ "my heals", "my patching" }, { "your heals", "your patching" }, { "more heals", "more patching" }, { "no heals", "no patching" }, { "some heals", "some patching" }, { "the heals", "the patching" },
		},

		guards = {
			-- "tank" the verb (the noun is pre-renamed by the Lexicon)
			{ word = "tank", to = "take the hits from", before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "big" } },
			{ word = "tank", to = "soak up hits", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "big" } },
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "grab", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please", "just" } },
			{ word = "help", to = "backup", after = { "the", "some", "your", "my", "any", "more", "for", "need", "needs", "needed", "a", "no", "their", "our", "his", "her", "of", "with" } },
			{ word = "help", to = "get over here and help", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "and", "gotta", "wanna", "shall", "might", "just" } },
			{ word = "run", to = "move", after = { "to", "will", "should", "must", "can", "we", "i", "they", "you", "would", "could", "let", "and", "gotta", "wanna", "just" }, notBefore = { "the", "this", "that", "a", "it", "them" } },
			{ word = "fight", to = "brawl", after = { "a", "the", "that", "this", "good", "great", "big", "hard", "epic", "fine", "our", "my", "your", "no" } },
			{ word = "slow", to = "sluggish", after = { "is", "are", "was", "were", "be", "so", "too", "very", "really", "pretty", "quite", "a", "the", "that", "this", "not", "always", "how" } },
			{ word = "hard", to = "brutal", after = { "is", "are", "was", "were", "be", "so", "too", "very", "really", "pretty", "quite", "not", "or", "how", "bit" }, notBefore = { "to", "on", "as", "for", "at" } },
			{ word = "old", to = "decrepit", after = { "is", "are", "was", "were", "so", "too", "very", "really", "pretty", "quite", "such" }, notBefore = { "enough", "as", "are", "is", "do", "was" } },
			{ word = "dead", to = "finished", after = { "he", "she", "it", "they", "we", "i", "you", "is", "are", "was", "were", "be", "already", "not", "almost" } },
			{ word = "mount", to = "beast", after = { "my", "your", "his", "her", "our", "their", "the", "a", "new", "fast", "this", "that" } },
			{ word = "mounts", to = "beasts", after = { "my", "your", "his", "her", "our", "their", "the", "all", "new", "fast", "these", "those" } },
			{ word = "drink", to = "swig", after = { "a", "the", "that", "this", "one", "another" } },
			{ word = "drink", to = "chug", after = VERBAL },
			{ word = "get", to = "grab", before = DET },
			{ word = "gets", to = "grabs", before = DET },
			{ word = "getting", to = "grabbing", before = DET },
			{ word = "got", to = "grabbed", before = { "the", "my", "your", "his", "her", "our", "their", "some", "another" } },
			{ word = "think", to = "figure", after = { "i", "we", "you", "they", "he", "she", "who", "do", "not" }, before = { "that", "it", "so", "the", "we", "you", "he", "she", "they", "this", "there", "i" } },
			{ word = "thought", to = "figured", after = SUBJ, before = { "that", "it", "so", "the", "we", "you", "he", "she", "they", "this", "there", "i" } },
			{ word = "see", to = "spot", before = { "the", "a", "an", "them", "him", "her", "that", "this", "my", "your", "his", "their", "those", "these" } },
			{ word = "sees", to = "spots", before = { "the", "a", "an", "them", "him", "her", "that", "this", "my", "your", "his", "their", "those", "these" } },
			{ word = "saw", to = "spotted", before = { "the", "a", "an", "them", "him", "her", "that", "this", "my", "your", "his", "their", "those", "these" } },
			{ word = "seen", to = "spotted", before = { "the", "a", "an", "them", "him", "her", "that", "this", "my", "your", "his", "their", "those", "these" } },
			{ word = "say", to = "bark", after = VERBAL, before = { "that", "the", "i", "we", "you", "he", "she", "they", "it", "so", "this", "there", "nothing", "something", "no", "yes" } },
			{ word = "says", to = "barks", before = { "that", "the", "i", "we", "you", "he", "she", "they", "it", "so", "this", "there", "nothing", "something", "no", "yes" } },
			{ word = "said", to = "barked", after = SUBJ, before = { "that", "the", "i", "we", "you", "he", "she", "they", "it", "so", "this", "there", "nothing", "something", "no", "yes" } },
			{ word = "leave", to = "ditch", after = VERBAL, before = DET },
			{ word = "left", to = "ditched", after = SUBJ, before = DET },
			{ word = "leaves", to = "ditches", before = DET },
			{ word = "stay", to = "hold", after = { "will", "can", "should", "must", "would", "could", "let", "and", "gotta", "wanna", "just" }, before = { "calm", "strong", "sharp", "focused", "tight", "low" } },
			{ word = "use", to = "unleash", after = VERBAL, before = DET },
			{ word = "using", to = "unleashing", before = DET },
			{ word = "cast", to = "hurl", after = VERBAL },
			{ word = "casting", to = "hurling", before = DET },
			{ word = "trade", to = "swap", after = VERBAL, before = DET },
			{ word = "traded", to = "swapped", after = SUBJ, before = DET },
			{ word = "win", to = "come out on top", after = VERBAL, notBefore = DET },
			{ word = "lose", to = "blow", after = VERBAL, before = DET },
			{ word = "lost", to = "blew", after = { "i", "we", "they", "you", "he", "she", "who" }, before = DET },
			{ word = "sleep", to = "pass out", after = VERBAL },
			{ word = "stop", to = "quit", before = { "talking", "doing", "that", "this", "it", "fighting", "moving", "running", "whining", "being", "pulling", "standing", "complaining", "arguing", "wasting" } },
			{ word = "stop", to = "shut down", before = DET },
			{ word = "stop", to = "halt", before = { "him", "her", "them", "us", "me" } },
			{ word = "stopped", to = "quit", before = { "talking", "doing", "fighting", "moving", "running", "whining", "being", "pulling", "standing", "complaining", "arguing" } },
			{ word = "stopped", to = "shut down", before = DET },
			{ word = "start", to = "kick off", after = VERBAL, before = DET },
			{ word = "started", to = "kicked off", after = SUBJ, before = DET },
			{ word = "starting", to = "kicking off", before = DET },
		},
	},

	-- ===================================================================
	-- SYNTAX -- punctuation gets sharper at heavy (period forced to an exclamation), and the
	-- old heavy-only "thick" table (softeners stripped, hedges and modals bluntly shortened).
	-- ===================================================================
	syntax = {
		{ pattern = "^(.-[^.])%.$", replace = "%1!", minLevel = "heavy" },
		{ pattern = "%f[%a]([Ww])ould you kindly%f[%A]", replace = "can you just" },
		{ pattern = "%f[%a][Ii]f you would,?%s*", replace = "" },
		{ pattern = "%f[%a][Pp]lease,?%s*", replace = "" },
		{ pattern = "%f[%a][Kk]indly%s*", replace = "" },
		{ pattern = "%f[%a][Cc]ould you%f[%A]", replace = "can you just" },
		{ pattern = "%f[%a][Cc]an you%f[%A]", replace = "can you just" },
		{ pattern = "%f[%a]just just%f[%A]", replace = "just" },
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I'm", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers table).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 12,
		cooldownSeconds = 240,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "yeah", "what do you want", "what", "yeah, what", "oh, it's you", "yeah, hi", "you again", "hey. make it quick", "yeah, yeah, hi", "what's the problem", "well? what", "hey, keep up", "what now", "hi. what" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya", "later", "laters", "gn", "ttyl", "bb", "l8r", "bai", "adios", "so long" }, phrases = { "get lost then", "whatever, I'm out", "later", "finally, I'm leaving", "see you, if you keep up", "I'm out", "don't call me", "move it, I'm gone", "yeah, bye", "bye. try not to screw up", "out of my way, I'm gone", "later, don't mess it up", "done here, bye" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "morning. don't talk to me yet", "morning. I need coffee", "it's early, what", "morning, try to keep up", "yeah, morning", "morning. what's the plan", "you're up early, morning", "morning. let's get moving", "morning, don't slow me down", "yeah, yeah, morning", "morning. make it a good one" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "evening. what", "evening, make it quick", "yeah, evening", "afternoon. what now", "good evening, I guess", "evening. about time you showed", "afternoon. keep up", "evening, what's the plan", "yeah, afternoon", "evening. don't waste it", "afternoon, make it count" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "night. finally", "go to bed already", "night, don't wake me", "yeah, night", "get some sleep, you need it", "night. be ready tomorrow", "sleep. we move at dawn", "night, don't be late tomorrow", "yeah, night. get lost", "good night, try not to snore", "night. I'm done for today" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "what do you want", "what now", "what is it this time", "what's it to you", "what do you need" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "don't waste my time", "we'll see if you're worth it", "hmph, fine", "try not to disappoint me", "good, now prove it" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "why do you care", "what's it to you", "how do I look, pal", "does it matter", "why are you asking" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed", "yea", "ya", "yas", "yessir", "affirmative", "correct", "exactly" }, phrases = { "obviously", "yeah, obviously", "yes. finally", "damn right", "yeah, duh", "you bet", "yep, and?", "no kidding", "that's right", "correct, for once", "yeah, yeah", "yes, now move" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right", "k", "kk", "okey", "okie", "oki", "okey dokey", "fine" }, phrases = { "fine, whatever" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "fine" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "no, end of discussion", "no way", "not happening", "wrong", "nope, drop it", "absolutely not", "forget it", "no, and stop asking", "are you deaf? no", "no. next", "not a chance", "you're wrong" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks", "thank you so much", "thank you very much", "thanks a lot", "thanks so much", "thanks very much" }, phrases = { "yeah, whatever, thanks", "yeah, thanks", "fine, thank you", "thanks. don't make it weird", "thanks. I owe you one", "thanks, that helped", "okay, thanks", "not bad. thanks", "thanks, I guess", "thanks, I mean it. don't tell anyone" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "yeah, thanks", "thanks, I guess", "fine, thanks", "thx, now move", "yeah, cheers", "thanks. got it", "alright, thanks", "thanks, you did okay", "thanks, about time", "thanks, don't get used to it" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault", "sry", "soz", "sorry about that", "pardon me", "forgive me" }, phrases = { "tch, my bad", "fine, my fault", "yeah, I messed up", "sorry. happy now", "my bad, drop it", "ugh, sorry", "okay, okay, sorry", "sorry, it won't happen again", "my mistake, moving on", "yeah, sorry, whatever", "I screwed up, sorry" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "gl", "gl hf", "glhf", "gl and hf", "gl, hf", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "decent fortune and decent fighting", "not garbage fortune and not garbage fighting", "decent fortune, and may your blades stay sharp", "not garbage fortune, and may your blades stay sharp", "good hunting", "fortune favor you", "good luck have fun" }, phrases = { "don't screw it up", "go win it", "don't blow it", "you'll need it. go", "go crush them", "win, or don't come back", "make it count", "try not to die", "show them what you've got", "go get them", "luck. not that you need it", "get it done" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "omfg", "oh my god", "oh my gosh", "holy crap", "holy cow" }, phrases = { "huh" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "damn it", "ugh", "blast" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "great, just great", "oh, perfect" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh", "rofl", "lel", "kek", "hahaha", "lolol", "xd" }, phrases = { "ha", "hah, pathetic", "*snorts*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" }, phrases = { "finally", "about time", "not bad, for once" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "watch it", "don't screw this up", "careful, idiot" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "behind you, move" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "heal me, now", "where are my heals", "heal me, damn it" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "out of mana, hold on", "need mana, wait" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "back. miss me?", "I'm back, move" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly", "brb", "bbl", "be back later", "back in a bit", "right back" }, phrases = { "back in a sec, don't die", "hold on, back shortly" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "wait", "hold on", "hang on, damn it" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post", "afk", "away from keyboard", "afk a sec", "afk brb" }, phrases = { "stepping away, don't touch anything", "away a sec" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "good. finally", "about damn time", "not bad" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries", "np", "np at all", "anytime" }, phrases = { "yeah, yeah", "don't mention it. ever", "yeah, whatever", "don't make it weird", "sure, no big deal", "you owe me", "relax, it's nothing", "yeah, don't mention it", "whatever, forget it", "no sweat", "fine. anytime", "you're welcome, now move" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure", "idk", "dunno", "i dunno", "no clue", "who knows" }, phrases = { "how should I know", "no idea, figure it out" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "obviously", "yeah, same", "for once, agreed", "damn right", "exactly", "finally, someone gets it", "yeah, me too", "you got that right", "no argument here", "same, I'm with you", "agreed. now move", "can't argue with that" } },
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
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would", "pls", "plz", "plox", "pretty please", "please please" }, phrases = { "oh, manners. there, I said it", "just do it", "do it. now." } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help, now", "need a hand here", "help me, come on" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready" }, phrases = { "ready", "ready now" } },
			areready = { mode = "replace", triggers = { "are we ready" }, phrases = { "are we ready or what", "are we ready yet" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where the hell are you", "where is everyone" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me", "on me, now", "keep up" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way", "coming, hold on" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "incoming", "here they come" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "back already?", "about time you're back", "you're back. good", "finally, welcome back", "took you long enough", "back. don't wander off again", "welcome back, keep up", "yeah, welcome back", "oh, you're back", "welcome back. now move" } },
			wtf = { mode = "replace", triggers = { "wtf", "what the hell", "what the heck", "what in the world", "what the" }, phrases = { "what the hell is this", "what is this garbage", "are you kidding me" } },
			gg = { mode = "replace", triggers = { "gg", "good game", "gg wp", "ggwp", "gj" }, phrases = { "good. barely", "about time that was over", "not bad, for you lot" } },
			congrats = { mode = "replace", triggers = { "congrats", "congratulations", "grats", "gz", "well met friend" }, phrases = { "about time", "good. don't get cocky", "nice. finally", "not bad", "about damn time", "congrats. now keep going", "yeah, good job", "don't let it go to your head", "you earned it", "fine, congrats", "well, that's something", "impressive. for you" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, don't slow us down", "welcome", "yeah, welcome", "welcome. keep up", "welcome, try not to screw up", "you're here, good", "finally, welcome", "welcome, now get to work", "glad you showed", "welcome, stay out of the way" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "gotta go", "I'm out" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice ever sees it
			-- (same trap the shared "let's go" group already defends against with "let us go").
			-- bare "fight" is left alone: it's just vocabulary, not a whole-remark reply.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "let's fight", "bring it" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "why", "why, exactly", "what's your reason" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "what", "what now", "what do you want" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long", "how long are we going to stand around" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that", "who wants to know" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone there", "anyone, speak up" } },

			-- Rare, context-triggered tags only (no stock openers/closers); the pattern may be tested
			-- against the source or the translated text, so each trigger lists both wordings.
			fightTail = { mode = "suffix", sentenceTypes = { exclamation = true, statement = true }, requiresCombatVerb = true, combatPattern = "brawl", phrases = { "Bring it!", "Don't test me!" } },
			fightTail2 = { mode = "suffix", sentenceTypes = { exclamation = true, statement = true }, requiresCombatVerb = true, combatPattern = "crush", phrases = { "Enough talk!", "Bring it!" } },
			fightTail3 = { mode = "suffix", sentenceTypes = { exclamation = true, statement = true }, requiresCombatVerb = true, combatPattern = "brute", phrases = { "Enough!", "Wreck it!" } },
			moveTail = { mode = "suffix", sentenceTypes = { imperative = true }, requiresCombatVerb = true, combatPattern = "move", phrases = { "Now!", "No excuses!" } },
			waitTail = { mode = "suffix", sentenceTypes = { imperative = true, statement = true }, requiresCombatVerb = true, combatPattern = "hold it", phrases = { "Damn it!", "Enough!" } },
		},
	},
}

-- "tell/ask <pronoun> to ..." becomes an order, with every pronoun and tense spelled out
for _, p in ipairs({ "him", "her", "them", "you", "me", "us" }) do
	for _, f in ipairs({ { "tell", "order" }, { "told", "ordered" }, { "tells", "orders" }, { "telling", "ordering" }, { "ask", "order" }, { "asked", "ordered" }, { "asks", "orders" }, { "asking", "ordering" } }) do
		local ph = bp.semantics.phrases
		ph[#ph + 1] = { f[1] .. " " .. p .. " to", f[2] .. " " .. p .. " to" }
	end
end

ns.RegisterVoiceV2(bp)
