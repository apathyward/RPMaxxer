-- Aggressive: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Aggressive.lua - restructured, not
-- reinvented. Blunt, confrontational, short on patience. Light: terse and a little sharp.
-- Heavy: dialed up to full confrontation, with softeners stripped and exclamation everywhere.
-- DISCLAIMER (shown in the settings UI): this voice dramatically rewrites tone and can make a
-- harmless line read like a threat or a challenge, so it is not picked by default for any
-- channel and the UI nudges players to check the preview before using it.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "aggressive",
		label = "Aggressive",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.12 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.2 },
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
			{ root = "wait", to = "hold it", sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "stands around", ing = "standing around", ed = "stood around" } },

			-- combat
			{ root = "kill", to = "crush", regular = true },
			{ root = "slay", to = "wreck", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "wrecks", ing = "wrecking", ed = "wrecked" } },
			{ root = "destroy", to = "wreck", regular = true },
			{ root = "defeat", to = "flatten", regular = true },
			{ root = "fight", to = "brawl with", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "brawls with", ing = "brawling with", ed = "brawled with" } },
			{ root = "attack", to = "hit", regular = true },
			{ root = "ambush", to = "jump", regular = true },
			{ root = "defend", to = "hold the line for", obj = true, regular = true, forms = { s = "holds the line for", ing = "holding the line for", ed = "held the line for" } },

			-- healing / support
			{ root = "heal", to = "stitch {obj} up", obj = true, regular = true, forms = { s = "stitches {obj} up", ing = "stitching {obj} up", ed = "stitched {obj} up" } },
			{ root = "bandage", to = "stitch {obj} up", obj = true, regular = true, forms = { s = "stitches {obj} up", ing = "stitching {obj} up", ed = "stitched {obj} up" } },

			-- give / take / find / bring
			{ root = "give", to = "hand", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "hands", ing = "handing", ed = "handed" } },
			{ root = "take", to = "grab", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "grabs", ing = "grabbing", ed = "grabbed" } },
			{ root = "find", to = "track down", obj = true, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "tracks down", ing = "tracking down", ed = "tracked down" } },
			{ root = "bring", to = "fetch", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "fetches", ing = "fetching", ed = "fetched" } },
		},

		modifiers = {
			good = { light = "decent", heavy = "not garbage" },
			great = { light = "decent", heavy = "not bad" },
			awesome = "not bad", amazing = "not bad", excellent = "not bad", wonderful = "not bad", fantastic = "not bad",
			bad = "garbage", terrible = "garbage", awful = "garbage", worst = "most pathetic",
			angry = "furious", wrathful = "furious", mad = "furious", happy = "fired up",
			tired = "worn out", weary = "worn out", afraid = "spooked", scared = "spooked",
			prepared = "ready", quickly = "fast",
		},

		phrases = {
			{ "you all", { "all of you", "the lot of you", "every one of you" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "name's", "the name's", "remember it:", "they call me" } },

			-- people
			{ "dear friend", "pal" }, { "friend", { "pal", "buddy" } }, { "friends", { "pals", "buddies" } },
			{ "enemy", "punk" }, { "enemies", { "punks", "idiots" } },
			{ "monster", "brute" }, { "monsters", "brutes" }, { "mob", "thug" }, { "mobs", "thugs" },
			-- the shared Lexicon renders a boss as "champion" and a tank as "shield-bearer"
			{ "champion", "big brute" }, { "champions", "big brutes" },
			{ "boss", "big brute" }, { "bosses", "big brutes" },
			{ "shield-bearer", "meat shield" }, { "shield-bearers", "meat shields" },
			{ "everyone else", "the rest of them" }, { "everyone", "the whole lot" }, { "everybody", "the whole lot" },
			{ "guild", "outfit" },
			-- the shared Lexicon renders group as "band"
			{ "band", "gang" }, { "bands", "gangs" }, { "group", "gang" }, { "groups", "gangs" },

			-- money and loot (the Lexicon renders gold as "coin")
			{ "gold", "cash" }, { "coin", "cash" }, { "coins", "cash" }, { "money", "cash" },
			{ "spoils", "haul" }, { "treasure", "haul" }, { "reward", "payout" }, { "rewards", "payouts" },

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
			{ "wait for", "stand around for" }, { "waiting for", "standing around for" },
			{ "waited for", "stood around for" }, { "waits for", "stands around for" },
			{ "find out", "figure out" }, { "found out", "figured out" }, { "finding out", "figuring out" },
			{ "bring it on", "bring it on" }, { "well fought", "nicely done" }, { "a fine fight", "a decent brawl" },
			{ "come here", "get over here" }, { "come back", "get back here" }, { "come with me", "move with me" },
			{ "give up", "quit" }, { "gave up", "quit" }, { "giving up", "quitting" }, { "gives up", "quits" },
			{ "take care", "watch yourself" }, { "take it easy", "cool it" },
			{ "run away", "clear out" }, { "ran away", "cleared out" }, { "running away", "clearing out" },
			{ "need to", "have to" }, { "needs to", "has to" }, { "needed to", "had to" },
			{ "hurry up", "move it" }, { "hurry", "move it" },
			{ "i want a", "I demand a" }, { "i want an", "I demand an" }, { "i want the", "I demand the" },
			{ "i want some", "I demand some" }, { "i want more", "I demand more" },
			{ "we want a", "we demand a" }, { "we want the", "we demand the" },
			{ "thanks for the help", "thanks for the backup" }, { "thank you for the help", "thanks for the backup" },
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
			{ word = "drink", to = "swig", after = { "a", "the", "that", "this", "one", "another" } },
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
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "yeah", "what do you want", "what", "yeah, what" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "get lost then", "whatever, I'm out", "later" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "morning. don't talk to me yet" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "evening. what" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "night. finally", "go to bed already" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "what do you want", "what now", "what is it this time", "what's it to you", "what do you need" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "don't waste my time", "we'll see if you're worth it", "hmph, fine", "try not to disappoint me", "good, now prove it" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "why do you care", "what's it to you", "how do I look, pal", "does it matter", "why are you asking" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "obviously" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "fine, whatever" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "fine" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "no, end of discussion" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "yeah, whatever, thanks", "yeah, thanks" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "yeah, thanks" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "tch, my bad" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "don't screw it up" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "huh" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "damn it", "ugh", "blast" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "great, just great", "oh, perfect" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "ha", "hah, pathetic", "*snorts*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" }, phrases = { "finally", "about time", "not bad, for once" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "watch it", "don't screw this up", "careful, idiot" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "behind you, move" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "heal me, now", "where are my heals", "heal me, damn it" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "out of mana, hold on", "need mana, wait" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "back. miss me?", "I'm back, move" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "back in a sec, don't die", "hold on, back shortly" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "wait", "hold on", "hang on, damn it" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "stepping away, don't touch anything", "away a sec" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "good. finally", "about damn time", "not bad" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "yeah, yeah", "don't mention it. ever" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "how should I know", "no idea, figure it out" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "obviously", "yeah, same", "for once, agreed" } },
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
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "oh, manners. there, I said it", "just do it", "do it. now." } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help, now", "need a hand here", "help me, come on" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready" }, phrases = { "ready", "ready now" } },
			areready = { mode = "replace", triggers = { "are we ready" }, phrases = { "are we ready or what", "are we ready yet" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where the hell are you", "where is everyone" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me", "on me, now", "keep up" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way", "coming, hold on" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "incoming", "here they come" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "back already?", "about time you're back" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, don't slow us down", "welcome" } },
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
})
