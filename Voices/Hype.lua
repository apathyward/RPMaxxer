-- Hype Teammate: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Hype.lua - restructured, not
-- reinvented. Relentlessly positive and encouraging, like the best cheerleader in the raid.
-- Light: upbeat. Heavy: full hype-squad energy, more exclamation and rallying cries.
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone dramatically, so it is not
-- picked by default for any channel and the UI nudges players to check the preview before using it.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "hype",
		label = "Hype Teammate",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.04 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.08 },
		},
		disclaimer = "Hype Teammate rewrites your message with relentless cheerleader energy as your main voice - check the preview before anything serious goes out. Layered on top of a race/class voice, it only adds hype leads/tails and exclamation points.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as the animal-form voices).
	-- ===================================================================
	semantics = {
		phrases = {
			{ "you all", { "the squad", "all of you legends", "team" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "you can call me", "I'm", "name's", "it's", "glad to say I'm" } },

			-- people
			{ "friend", { "legend", "champ" } }, { "friends", { "legends", "champs" } },
			{ "dear friend", "legend" }, { "buddy", "champ" }, { "pal", "champ" }, { "mate", "champ" },
			{ "ally", "squadmate" }, { "an ally", "a squadmate" }, { "allies", "squadmates" },
			{ "enemy", "challenger" }, { "an enemy", "a challenger" }, { "enemies", "challengers" },
			{ "monster", "big bad" }, { "monsters", "big bads" }, { "mob", "pack" }, { "mobs", "packs" },
			{ "everyone", "the whole squad" }, { "everybody", "the whole squad" }, { "people", "legends" },
			{ "youngling", "rookie" }, { "younglings", "rookies" },
			-- the shared Lexicon renders a raid/dungeon boss as "champion", a tank as "shield-bearer"
			-- and a group as "band"
			{ "champion", { light = "boss", heavy = "FINAL BOSS" } }, { "champions", { light = "bosses", heavy = "FINAL BOSSES" } },
			{ "a champion", { light = "a boss", heavy = "a FINAL BOSS" } },
			{ "boss", { light = "boss", heavy = "FINAL BOSS" } }, { "bosses", { light = "bosses", heavy = "FINAL BOSSES" } },
			{ "a boss", { light = "a boss", heavy = "a FINAL BOSS" } },
			{ "shield-bearer", "tank" }, { "shield-bearers", "tanks" }, { "a shield-bearer", "a tank" },
			{ "healer", "healer" }, { "mender", "healer" }, { "menders", "healers" },
			{ "band", "squad" }, { "bands", "squads" }, { "a band", "a squad" }, { "group", "squad" }, { "groups", "squads" },
			{ "a group", "a squad" }, { "party", "squad" }, { "the party", "the squad" },

			-- money and loot (the Lexicon renders gold as "coin" and the noun/verb loot as "spoils")
			{ "coin", "gold" }, { "coins", "gold" }, { "gold coins", "gold" },
			{ "money", "bank" }, { "spoils", "loot" }, { "treasure", "loot" }, { "reward", "drop" }, { "rewards", "drops" },
			{ "price", "cost" },

			-- places and things
			{ "home", "home base" }, { "go home", "head home" }, { "going home", "heading home" }, { "at home", "at home base" },
			{ "hut", "base" }, { "a hut", "a base" }, { "house", "base" },
			{ "the town", "the hub" }, { "in town", "in the hub" }, { "to town", "to the hub" }, { "a town", "a hub" }, { "town", "hub" },
			{ "weapon", "loadout" }, { "weapons", "loadouts" }, { "sword", "blade" }, { "swords", "blades" },
			{ "battle", "showdown" }, { "battles", "showdowns" }, { "a battle", "a showdown" }, { "the battle", "the showdown" },
			{ "a fight", "a showdown" }, { "the fight", "the showdown" }, { "this fight", "this showdown" },
			{ "that fight", "that showdown" }, { "great fight", "legendary showdown" }, { "big fight", "huge showdown" },
			{ "good fight", { light = "sick showdown", heavy = "GOATED showdown" } },
			{ "a good fight", { light = "a sick showdown", heavy = "a GOATED showdown" } },
			{ "a great fight", { light = "a legendary showdown", heavy = "an ABSOLUTELY LEGENDARY showdown" } },
			{ "a fine fight", "a clean showdown" }, { "fine fight", "clean showdown" }, { "well fought", "well played" }, { "good fortune", "good luck" }, { "good fighting", "good showdowns" },
			{ "first fight", "first showdown" }, { "next fight", "next showdown" }, { "last fight", "last showdown" },
			{ "amazing fight", "unreal showdown" }, { "awesome fight", "unreal showdown" }, { "epic fight", "epic showdown" },
			{ "hard fight", "sweaty showdown" }, { "tough fight", "sweaty showdown" }, { "long fight", "long showdown" },
			{ "brutal fight", "brutal showdown" }, { "final fight", "final showdown" }, { "boss fight", "boss showdown" },
			{ "mighty fight", "legendary showdown" }, { "our fight", "our showdown" }, { "my fight", "my showdown" },
			{ "your fight", "your showdown" }, { "their fight", "their showdown" }, { "no fight", "no showdown" },
			{ "run it", "run it" },
			{ "the fights", "the showdowns" }, { "all fights", "all showdowns" },
			{ "food", "fuel" }, { "a drink", "a refill" }, { "the drink", "the refill" },
			{ "deep delve", "dungeon" }, { "deep delves", "dungeons" }, { "the deep delve", "the dungeon" },
			{ "a deep delve", "a dungeon" }, { "steed", "mount" }, { "chapel", "church" }, { "fowl", "bird" },
			{ "call forth", "summon" }, { "calls forth", "summons" }, { "called forth", "summoned" }, { "calling forth", "summoning" },

			-- frames
			{ "need help", "need backup" }, { "needs help", "needs backup" }, { "some help", "some backup" },
			{ "your help", "your clutch backup" }, { "my help", "my backup" }, { "the help", "the backup" },
			{ "for help", "for backup" }, { "any help", "any backup" }, { "more help", "more backup" },
			{ "help me", "back me up" }, { "help you", "back you up" }, { "help us", "back us up" },
			{ "help them", "back them up" }, { "help him", "back him up" }, { "help her", "back her up" },
			{ "meet me", "squad up with me" }, { "meet us", "squad up with us" }, { "meet you", "squad up with you" },
			{ "meet up", "squad up" }, { "meet at", "squad up at" }, { "meet in", "squad up in" },
			{ "meet here", "squad up here" }, { "meet there", "squad up there" },
			{ "give up", "tap out" }, { "gave up", "tapped out" }, { "giving up", "tapping out" }, { "gives up", "taps out" },
			{ "take care", "stay locked in" }, { "take down", "take down" }, { "take on", "take on" },
			{ "bring it", "BRING IT" },
			{ "go now", "charge in now" }, { "go first", "charge in first" }, { "go ahead", "charge in" },
			{ "let us go", "let's run it" }, { "let us run it", "let's run it" },
			{ "to be honest", "no cap" }, { "honestly", "no cap" },
			{ "we are back", "we're so back" }, { "we're back", "we're so back" },
			{ "a victory", "a massive W" }, { "victory", "the W" }, { "well played", "well played" }, { "good game", "good game" },
			{ "almost dead", "almost cooked" },
			-- raw "sure" is always pre-rewritten by the shared lexicon to "indeed" before this
			-- voice ever sees it, so both arrive here together.
			{ "indeed", "for sure" },
			{ "good luck", "go get 'em" }, { "congratulations", "HUGE congrats" }, { "congrats", "HUGE congrats" },
		},

		verbs = {
			-- combat
			{ root = "kill", to = { light = "delete", heavy = "OBLITERATE" }, sourceForms = { s = "kills", ing = "killing", ed = "killed" }, forms = { s = { light = "deletes", heavy = "OBLITERATES" }, ing = { light = "deleting", heavy = "OBLITERATING" }, ed = { light = "deleted", heavy = "OBLITERATED" } } },
			{ root = "slay", to = { light = "delete", heavy = "OBLITERATE" }, sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = { light = "deletes", heavy = "OBLITERATES" }, ing = { light = "deleting", heavy = "OBLITERATING" }, ed = { light = "deleted", heavy = "OBLITERATED" } } },
			{ root = "destroy", to = { light = "demolish", heavy = "OBLITERATE" }, regular = true, forms = { s = { light = "demolishes", heavy = "OBLITERATES" }, ing = { light = "demolishing", heavy = "OBLITERATING" }, ed = { light = "demolished", heavy = "OBLITERATED" } } },
			{ root = "defeat", to = "demolish", regular = true, forms = { s = "demolishes", ing = "demolishing", ed = "demolished" } },
			{ root = "fight", to = "throw down with", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "throws down with", ing = "throwing down with", ed = "threw down with" } },
			{ root = "attack", to = "go all-in on", obj = true, sourceForms = { s = "attacks", ing = "attacking", ed = "attacked" }, forms = { s = "goes all-in on", ing = "going all-in on", ed = "went all-in on" } },
			{ root = "win", to = { light = "win", heavy = "clutch" }, sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = { light = "wins", heavy = "clutches" }, ing = { light = "winning", heavy = "clutching" }, ed = { light = "won", heavy = "clutched" } } },
			{ root = "defend", to = "lock down", sourceForms = { s = "defends", ing = "defending", ed = "defended" }, forms = { s = "locks down", ing = "locking down", ed = "locked down" } },
			{ root = "protect", to = "shield", regular = true },
			{ root = "die", to = "get deleted", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "gets deleted", ing = "getting deleted", ed = "got deleted" } },

			-- movement
			{ root = "run", to = "sprint", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "sprints", ing = "sprinting", ed = "sprinted" } },
			{ root = "hurry", to = "sprint", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "sprints", ing = "sprinting", ed = "sprinted" } },
			{ root = "flee", to = "bail", regular = true, sourceForms = { s = "flees", ing = "fleeing", ed = "fled" } },
			{ root = "wait", to = "hold up", sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "holds up", ing = "holding up", ed = "held up" } },

			-- support / trade
			{ root = "heal", to = { light = "super-heal", heavy = "MEGA-heal" }, regular = true, forms = { s = { light = "super-heals", heavy = "MEGA-heals" }, ing = { light = "super-healing", heavy = "MEGA-healing" }, ed = { light = "super-healed", heavy = "MEGA-healed" } } },
			{ root = "give", to = "toss", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "tosses", ing = "tossing", ed = "tossed" } },
			{ root = "take", to = "grab", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "grabs", ing = "grabbing", ed = "grabbed" } },
			{ root = "find", to = { light = "find", heavy = "scout out" }, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = { light = "finds", heavy = "scouts out" }, ing = { light = "finding", heavy = "scouting out" }, ed = { light = "found", heavy = "scouted out" } } },
			{ root = "need", to = { light = "need", heavy = "NEED" }, sourceForms = { s = "needs", ing = "needing", ed = "needed" }, forms = { s = { light = "needs", heavy = "NEEDS" }, ing = { light = "needing", heavy = "NEEDING" }, ed = { light = "needed", heavy = "NEEDED" } } },
			{ root = "want", to = { light = "want", heavy = "WANT" }, sourceForms = { s = "wants", ing = "wanting", ed = "wanted" }, forms = { s = { light = "wants", heavy = "WANTS" }, ing = { light = "wanting", heavy = "WANTING" }, ed = { light = "wanted", heavy = "WANTED" } } },
		},

		modifiers = {
			good = { light = "sick", heavy = "GOATED" },
			great = { light = "legendary", heavy = "ABSOLUTELY LEGENDARY" },
			nice = "clean", mighty = "legendary", awesome = "unreal", amazing = "unreal", excellent = "elite",
			wonderful = "unreal", fantastic = "unreal", perfect = "flawless", best = { light = "best", heavy = "BEST" },
			big = { light = "huge", heavy = "MASSIVE" },
			very = { light = "very", heavy = "SO" }, really = { light = "really", heavy = "REALLY" }, extremely = "absolutely",
			angry = "fired up", wrathful = "fired up", mad = "fired up", happy = "pumped", tired = "gassed",
			weary = "gassed", afraid = "shook", scared = "shook", rich = "loaded", lucky = "blessed",
			fast = "lightning fast", quickly = "lightning fast", dangerous = "spicy", crazy = "wild",
			strong = "jacked", weak = "nerfed", boring = "mid", dead = "cooked", brave = "fearless",
			ready = { light = "primed", heavy = "PRIMED" }, prepared = { light = "primed", heavy = "PRIMED" },
		},

		guards = {
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "snag", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			{ word = "coin", to = "bank", after = { "the", "some", "more", "my", "your", "our", "enough", "any", "that", "this", "no" } },
			{ word = "help", to = "back up", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "please" }, notBefore = { "me", "you", "us", "him", "her", "them", "with", "out", "up" } },
			{ word = "fight", to = "showdown", after = { "a", "the", "that", "this", "good", "big", "hard", "epic", "fine", "great", "last", "first", "next", "our", "your", "my" } },
			{ word = "fights", to = "showdowns", after = { "the", "these", "those", "many", "some", "all", "big", "hard", "epic" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- punctuation gets more excited at heavy (period forced to an exclamation), and
	-- the old heavy-only "thick" table (a couple of asides, plus "good"/"nice" dialed up).
	-- ===================================================================
	syntax = {
		{ pattern = "^(.-[^.])%.$", replace = "%1!", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will not%f[%A]", replace = "I won't", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I'll", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e will not%f[%A]", replace = "we won't", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e will%f[%A]", replace = "we'll", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that's", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers table).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 20,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "hey team", "hey hey", "hey legend", "what's good, champ" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "you've got this, bye", "stay awesome, bye", "later, champ" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "GOOD MORNING TEAM", "rise and grind" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening, let's finish strong" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night, champ, rest up", "sleep hard, win harder" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "what is up" }, phrases = { "what's the play, champ?", "what's the vibe, squad?", "what are we running?", "you locked in, legend?", "what's the move, team?" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "awesome to have you", "let's do great things together", "so glad you're here", "welcome to the team", "this is gonna be great" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going" }, phrases = { "how's it going, champ?", "how we feeling, legend?", "you doing great, squad?", "how's the energy, team?", "you feeling unstoppable, champ?" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye" }, phrases = { "absolutely" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "alright", "very well", "all right" }, phrases = { "you got it" } },
			ofcourse = { mode = "replace", triggers = { "of course", "certainly" }, phrases = { "of course", "obviously" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah" }, phrases = { "not this time, but good effort" } },
			thanksCasual = { mode = "replace", triggers = { "thanks" }, phrases = { "appreciate you", "thanks, team!" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "thank YOU, team", "thanks, team!" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "my fault", "i'm sorry", "i am sorry", "apologies", "my apologies" }, phrases = { "my bad, let's keep going" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "you've got this" } },
			-- raw "wow" is always pre-rewritten by the shared lexicon to "by the ancestors"/"by
			-- the spirits" before this voice ever sees it.
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "by the spirits", "great spirits" }, phrases = { "WOW", "oh my gosh" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "ugh", "dang", "come on" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "oh no", "oh no no no" } },
			-- "hah" is the only one of these forms the shared lexicon leaves untouched; lol/ha/
			-- lmao/ha ha all funnel to "haha, love it" and hehe/heh to "haha" via other explicit
			-- vocabulary in the old voice, so they're split into their own intents below.
			laugh = { mode = "replace", triggers = { "hah" }, phrases = { "HAHA", "hahaha, no way", "*loses it*" } },
			laughHaha = { mode = "replace", triggers = { "lol", "haha", "ha", "lmao", "ha ha" }, phrases = { "haha, love it" } },
			laughHeh = { mode = "replace", triggers = { "hehe", "heh" }, phrases = { "haha" } },
			-- raw "awesome" is always pre-rewritten by the shared lexicon to "mighty".
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat", "mighty" }, phrases = { "LET'S GO", "huge", "that's insane", "sick" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "watch out", "careful, careful", "heads up" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "behind you, GO" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "heals, heals", "heal me, let's go", "need healing, now" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "out of mana, hold up", "need mana, one sec" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "i'm BACK", "back, let's go" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "back in a sec", "be right back, hold the hype" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "wait", "hold up", "one sec" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "away a sec", "stepping away, keep the energy up" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "LET'S GO", "huge, well done", "massive" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "any time", "you got it" } },
			-- "not sure" is always pre-rewritten by the shared lexicon to "not certain".
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure", "not certain" }, phrases = { "no idea", "who knows, let's find out" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "maybe", "could be, could be" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no way", "NO WAY" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "really?", "wait, really?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "stop", "hold up" } },
			-- bare "hurry" is just vocabulary (see semantics.phrases); "let's move" gets
			-- uncontracted to "let us move" before this voice ever sees it (same trap the
			-- shared "let's go" group already defends against with "let us go").
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry up", "move out", "let's move", "let us move" }, phrases = { "LET'S GO", "come on, come on", "move, move" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "GET THEM", "attack, go, go", "hit it" } },
			-- bare "run" is just vocabulary (see semantics.phrases).
			run = { mode = "replace", triggers = { "flee", "run away", "get out" }, phrases = { "RUN", "go, go, go, out" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatever", "eh" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "please", "come on, please" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help", "help, help", "need help here" } },
			ready = { mode = "replace", triggers = { "i'm ready", "i am ready" }, phrases = { "PRIMED", "locked in", "so ready" } },
			readyQ = { mode = "replace", triggers = { "are we ready", "you ready", "are you ready" }, phrases = { "we locked in?", "everyone primed?" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are you?", "where's everyone?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me", "on me, go" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way", "coming, coming" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "INCOMING", "here they come" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "WELCOME BACK", "you're back, let's go" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome", "welcome, let's go" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "i must go", "gotta go", "got to go" }, phrases = { "gotta go", "i'm out, peace" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice ever sees it
			-- (same trap the shared "let's go" group already defends against with "let us go").
			-- bare "fight" is left alone: it's just vocabulary, not a whole-remark reply.
			fight = { mode = "replace", triggers = { "let us fight", "to battle" }, phrases = { "LET'S FIGHT", "fight, fight" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "WHY?", "why though?", "why, champ?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "WHAT?", "what happened?", "what's the play?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long?", "how long till we run it?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that, legend?", "who is THAT?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone down to run it?", "anybody there?" } },

			-- Rare, context-triggered tags only (no stock openers/closers); each trigger lists the
			-- source and the translated wording since the pattern may match either.
			fightTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "fight", phrases = { "LET'S GO!", "no cap!" } },
			fightTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "showdown", phrases = { "LET'S GO!", "no cap!" } },
			winTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "clutch", phrases = { "we're so back!", "NO WAY!" } },
			winTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "victory", phrases = { "we're so back!", "NO WAY!" } },
		},
	},
})
