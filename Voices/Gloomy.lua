-- Gloomy: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Gloomy.lua - restructured, not
-- reinvented. Resigned, deflated, perpetually expecting the worst - in the spirit of a certain
-- gloomy donkey, but in its own words. Light: a tired sigh under everything. Heavy: fully
-- deflated, exclamation points lose their nerve and trail off into "...".
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone with resigned, deflated
-- phrasing, so it is not picked by default for any channel and the UI nudges players to check
-- the preview before using it.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "gloomy",
		label = "Gloomy",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.04 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.08 },
		},
		disclaimer = "Gloomy rewrites your message with resigned, deflated phrasing as your main voice - check the preview if you want the point to still land. Layered on top of a race/class voice, it only adds sighing leads/tails and trailing punctuation.",
	},

	morphology = {
		-- keeps "going to" (future) from being read as the verb "go" -> "trudging"
		determiners = { ["going to"] = "going to" },
	},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as the other personality voices). Plain
	-- interjections/acknowledgements (yes/no/ok/sure/thanks/sorry/wow/ha...) are NOT repeated
	-- here - they're common enough words that a blanket mid-sentence swap breaks ordinary
	-- sentences (see Voices/context.md), so they live only in `pragmatics.intents` below as
	-- whole-remark replies.
	-- ===================================================================
	semantics = {
		-- the Lexicon pre-renames some words before these rules run (boss -> champion, tank ->
		-- shield-bearer, gold -> coin, group -> band, loot -> spoils, house -> hut, dungeon -> deep
		-- delve, beer -> ale, bar/pub -> tavern); both the raw and renamed forms are mapped.
		verbs = {
			-- movement
			{ root = "go", to = "trudge", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "trudges", ing = "trudging", ed = "trudged" } },
			{ root = "walk", to = "trudge", regular = true },
			{ root = "travel", to = "trudge", regular = true },
			{ root = "run", to = "shuffle", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "shuffles", ing = "shuffling", ed = "shuffled" } },
			{ root = "move", to = "shuffle", regular = true },
			{ root = "wait", to = "linger", regular = true },
			{ root = "stay", to = "linger", regular = true },
			{ root = "die", to = "perish", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "perishes", ing = "perishing", ed = "perished" } },
			-- combat
			{ root = "fight", to = "struggle against", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "struggles against", ing = "struggling against", ed = "struggled against" } },
			{ root = "attack", to = "assail", regular = true },
			{ root = "kill", to = "put {obj} down", obj = true, regular = true, forms = { s = "puts {obj} down", ing = "putting {obj} down", ed = "put {obj} down" } },
			{ root = "slay", to = "put {obj} down", obj = true, sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "puts {obj} down", ing = "putting {obj} down", ed = "put {obj} down" } },
			{ root = "defeat", to = "narrowly outlast", obj = true, regular = true, forms = { s = "narrowly outlasts", ing = "narrowly outlasting", ed = "narrowly outlasted" } },
			{ root = "win", to = "delay the inevitable", sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = "delays the inevitable", ing = "delaying the inevitable", ed = "delayed the inevitable" } },
			-- support / social / trade
			{ root = "help", to = "try to help", regular = true, forms = { s = "tries to help", ing = "trying to help", ed = "tried to help" } },
			{ root = "heal", to = "try to mend", regular = true, forms = { s = "tries to mend", ing = "trying to mend", ed = "tried to mend" } },
			{ root = "give", to = "grudgingly give", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "grudgingly gives", ing = "grudgingly giving", ed = "grudgingly gave" } },
			{ root = "take", to = "grudgingly take", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "grudgingly takes", ing = "grudgingly taking", ed = "grudgingly took" } },
			{ root = "bring", to = "grudgingly bring", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "grudgingly brings", ing = "grudgingly bringing", ed = "grudgingly brought" } },
			{ root = "need", to = "have need of", obj = true, regular = true, forms = { s = "has need of", ing = "having need of", ed = "had need of" } },
			{ root = "want", to = "wish for", obj = true, regular = true, forms = { s = "wishes for", ing = "wishing for", ed = "wished for" } },
		},

		modifiers = {
			good = "passable", great = "less terrible", wonderful = "tolerable", lovely = "tolerable",
			awesome = "less terrible", amazing = "less terrible", excellent = "passable",
			mighty = "less terrible", perfect = "adequate", nice = "tolerable",
			better = "less awful", best = "least bad", fun = "tolerable",
			happy = "less miserable", sad = "miserable", easy = "less hopeless", hard = "punishing",
			dangerous = "doom-laden", danger = "doom", lucky = "briefly lucky", hopeful = "foolishly hopeful",
			tired = "worn through", weary = "worn through", angry = "wrathful, to no end",
			afraid = "resigned to it", scared = "resigned to it",
			safe = "temporarily safe", quickly = "hastily", fast = "hasty",
			eventually = "inevitably", finally = "at long last, inevitably", unfortunately = "alas",
			really = "", very = "",
		},

		phrases = {
			{ "you all", { "all of you", "the rest of you" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "they call me", "I'm", "I suppose I'm", "I go by" } },
			-- people
			{ "friend", "fellow sufferer" }, { "friends", "fellow sufferers" }, { "dear friend", "fellow sufferer" },
			{ "buddy", "fellow sufferer" }, { "pal", "fellow sufferer" }, { "mate", "fellow sufferer" },
			{ "ally", "unfortunate ally" }, { "allies", "unfortunate allies" },
			{ "enemy", "agent of doom" }, { "enemies", "agents of doom" },
			{ "everyone", "everyone, apparently" }, { "people", "everyone, apparently" },
			{ "champion", "looming dread" }, { "champions", "looming dreads" },
			{ "boss", "looming dread" }, { "bosses", "looming dreads" },
			{ "shield-bearer", "shield-bearer" }, { "shield-bearers", "shield-bearers" },
			{ "band", "doomed band" }, { "group", "doomed band" }, { "groups", "doomed bands" },
			{ "party", "doomed party" }, { "team", "doomed band" }, { "guild", "doomed guild" },
			-- things
			{ "coin", "meager coin" }, { "coins", "meager coins" }, { "gold", "meager coin" },
			{ "money", "meager coin" }, { "gold coins", "meager coin" },
			{ "spoils", "meager spoils" }, { "loot", "meager spoils" }, { "reward", "small mercy" }, { "rewards", "small mercies" },
			{ "weapon", "rusting weapon" }, { "weapons", "rusting weapons" }, { "sword", "rusting sword" }, { "swords", "rusting swords" },
			{ "food", "stale food" }, { "ale", "flat ale" }, { "an ale", "a flat ale" }, { "beer", "flat ale" }, { "a drink", "a bitter drink" },
			{ "hut", "leaky hut" }, { "an inn", "a damp inn" }, { "the inn", "the damp inn" }, { "tavern", "dingy tavern" },
			{ "town", "dreary town" }, { "village", "dreary village" }, { "city", "grey city" },
			{ "deep delve", "doomed delve" }, { "deep delves", "doomed delves" },
			{ "quest", "doomed errand" }, { "quests", "doomed errands" },
			{ "problem", "calamity" }, { "problems", "calamities" }, { "mistake", "disaster" }, { "mistakes", "disasters" },
			{ "a plan", "a doomed plan" }, { "the plan", "the doomed plan" }, { "our plan", "our doomed plan" },
			{ "my plan", "my doomed plan" }, { "your plan", "your doomed plan" }, { "this plan", "this doomed plan" }, { "that plan", "that doomed plan" },
			{ "a raid", "a doomed raid" }, { "the raid", "the doomed raid" },
			{ "victory", "brief reprieve" }, { "success", "brief success" },
			{ "my home", "my drafty home" }, { "your home", "your drafty home" }, { "our home", "our drafty home" }, { "the home", "the drafty home" },
			-- battle nouns (the verb forms live in semantics.verbs)
			{ "a fight", "a doomed struggle" }, { "the fight", "the doomed struggle" }, { "this fight", "this doomed struggle" },
			{ "that fight", "that doomed struggle" }, { "fights", "doomed struggles" },
			{ "good fight", "passable struggle" }, { "fine fight", "fine struggle" }, { "great fight", "less terrible struggle" },
			{ "hard fight", "punishing struggle" }, { "long fight", "long struggle" }, { "tough fight", "punishing struggle" },
			{ "epic fight", "grim struggle" }, { "big fight", "grim struggle" }, { "close fight", "close struggle" },
			{ "loot the", "pick over the" },
			{ "well fought", "grimly endured" }, { "fought well", "endured grimly" },
			{ "fight back", "struggle uselessly" }, { "fight on", "struggle on" }, { "fight now", "struggle now" },
			{ "fight together", "struggle together" }, { "fight again", "struggle again" }, { "fight here", "struggle here" },
			{ "fight yet", "struggle yet" }, { "fight alone", "struggle alone" }, { "spoils the", "pick over the" },
			{ "a battle", "a doomed battle" }, { "the battle", "the doomed battle" }, { "this battle", "this doomed battle" },
			{ "battles", "doomed battles" },
			{ "win the", "narrowly avoid losing the" }, { "won the", "narrowly avoided losing the" },
			{ "winning the", "narrowly avoiding losing the" }, { "wins the", "narrowly avoids losing the" },
			{ "to the death", "to the inevitable end" },
			-- going home / leaving
			{ "go home", "trudge home" }, { "going home", "trudging home" }, { "went home", "trudged home" }, { "goes home", "trudges home" },
			{ "go ahead", "go ahead" }, { "go on", "go on" }, { "go for it", "go for it" },
			{ "give up", "surrender to the inevitable" }, { "gave up", "surrendered to the inevitable" },
			{ "run away", "slink away" }, { "ran away", "slunk away" }, { "running away", "slinking away" },
			{ "stay alive", "stay alive" }, { "take care", "try to stay alive" },
			-- help as a noun must stay a noun
			{ "need help", "need aid" }, { "needs help", "needs aid" }, { "needed help", "needed aid" },
			{ "some help", "some futile aid" }, { "your help", "your futile aid" }, { "my help", "my futile aid" },
			{ "the help", "the futile aid" }, { "any help", "any aid at all" }, { "for help", "for aid" },
			-- need / want before an infinitive
			{ "do not need to", "do not have to" }, { "does not need to", "does not have to" }, { "did not need to", "did not have to" },
			{ "need to", "must" }, { "needs to", "must" }, { "needed to", "had to" },
			{ "want to", "wish to" }, { "wants to", "wishes to" }, { "wanted to", "wished to" },
			-- time and hope
			{ "today", "this grey day" }, { "how are you today", "how are you holding up under this grey sky" },
			{ "see you tomorrow", "see you on another grey day" }, { "until tomorrow", "until another grey day" },
			{ "tomorrow", "tomorrow, if it comes" },
			{ "i hope", "I foolishly hope" }, { "we hope", "we foolishly hope" },
			{ "some hope", "some false hope" }, { "any hope", "any hope at all" }, { "no hope", "no hope" },
			{ "good luck", "what luck there is" }, { "bad luck", "the usual luck" },
			{ "is good", "is passable, for now" }, { "are good", "are passable, for now" },
			{ "was good", "was passable, for once" }, { "looks good", "looks passable, for now" },
			{ "feels good", "feels passable, for now" }, { "sounds good", "sounds passable, for now" },
			{ "is great", "is less terrible than most" }, { "are great", "are less terrible than most" },
			{ "sooner or later", "inevitably" }, { "soon", "all too soon" },
			{ "i am tired", "I am worn through" }, { "i am hungry", "I am hungry, naturally" },
			{ "of course", "naturally" }, { "by the way", "for what it's worth" },
		},

		guards = {
			-- "tank" arrives un-renamed as a verb ("tank the boss") and renamed as a noun
			{ word = "tank", to = "shield-bearer", after = { "a", "the", "our", "my", "your", "no", "any", "another", "one", "good", "great", "proper" } },
			{ word = "tank", to = "take the blows from", before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "him", "her", "you" } },
			{ word = "tank", to = "take the blows", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "him", "her", "you" } },
			{ word = "run", to = "endure", before = { "the", "this", "that" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- the old heavy-only "thick" table (clause asides) plus the heavy-only exclamation
	-- -> "..." punctuation shift the old applyTone() did (deflated energy losing its nerve).
	-- ===================================================================
	syntax = {
		{ pattern = "([^!?])!$", replace = "%1...", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] am%f[%A]", replace = "I am, for what it's worth,", minLevel = "heavy", chance = 0.3 },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I suppose I will", minLevel = "heavy", chance = 0.4 },
		{ pattern = "%f[%a][Ii] would%f[%A]", replace = "I suppose I would", minLevel = "heavy", chance = 0.4 },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that is, I guess,", minLevel = "heavy", chance = 0.3 },
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "I fear", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] believe%f[%A]", replace = "I fear", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers table).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 20,
		cooldownSeconds = 600,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "oh. hello", "hi, if you must", "greetings, for what it's worth", "oh. it's you" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "goodbye, I guess", "farewell, not that it changes much", "bye, I suppose" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning. allegedly", "morning. another one" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening. it got dark again" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night. not that I'll sleep", "night. whatever" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "nothing good, probably", "not much, as usual", "the same gray sky, I suppose", "oh, nothing worth mentioning", "just getting through it" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "nice to meet you too, I suppose", "well, that's something, I guess", "hope it works out better than usual", "nice of you to say, anyway", "a pleasure, for now" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "oh, the usual", "could be worse, probably", "still here, somehow", "about as well as can be expected", "same as always, unfortunately" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "yes, unfortunately", "aye, for what little it's worth", "indeed, apparently", "If we must", "Yes... sigh" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "fine, so be it" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "if you insist" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course", "Naturally" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "no, probably for the best", "No, as expected", "Of course not" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "oh, thanks, I suppose", "Many thanks, I suppose." } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "thanks, for what it's worth", "Thanks, I suppose." } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "sorry, as usual", "Sorry, as always", "My fault, naturally" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "good luck, for all the good it'll do", "Good luck, you'll need it", "Luck. Ha" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "by the spirits", "great spirits" }, phrases = { "huh. figures", "Huh", "Well. That happened" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Of course", "Typical", "Ugh" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh no. Naturally", "Of course this happens" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "hah, sure", "Heh", "Ha, I suppose", "*sighs, almost smiles*" } },
			-- raw "awesome" is always pre-rewritten by the shared lexicon to "mighty".
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "How nice, I suppose", "Good, for now", "That's... something" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Careful, not that it helps", "Watch out, for all the good it does", "Careful" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you, naturally" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Heal me, if you care to", "I'm dying, as usual", "Healing would be nice, I suppose" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "Out of mana, of course", "Empty, like everything" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm back, sadly", "Back. Did anyone notice" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Back shortly, probably", "Stepping away, not that it matters" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait", "Hold on, a moment", "One moment, sigh" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Away a moment", "Gone a while, you won't miss me" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Well done, I suppose", "Good work, for once", "It could have been worse" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Don't mention it", "It was nothing, like most things" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I don't know. I rarely do", "No idea, as always" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Agreed, sadly", "Same, unfortunately", "I suppose so" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Maybe. Probably not", "Perhaps, but I doubt it" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "No way", "Never, obviously" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Really?", "Oh, really" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Stop", "Stop, please" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Let's go, I suppose", "Come on, if we must", "Fine, let's move" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Attack, for all the good it does", "Get them, I suppose" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Run, as usual", "Flee, we always do" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever", "Does it matter" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please", "Please, if it's not too much" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Help, if anyone cares", "Help me, I suppose" } },
			ready = { mode = "replace", triggers = { "i'm ready", "i am ready" }, phrases = { "Ready, I suppose", "As ready as I'll ever be" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where are you?", "Where did everyone go? Typical" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, if you like", "This way, I think" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "On my way, slowly", "Coming, I suppose" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "Incoming, of course", "Here they come. Wonderful" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back, I suppose", "You're back. Good, I think" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome, for what it's worth", "Welcome" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "I must be off".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "I have to go", "Leaving now, not that it matters" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice ever sees it
			-- (same trap the shared "let's go" group already defends against with "let us go").
			-- bare "fight" is covered by the `semantics.phrases` swap above, which also fires for
			-- a standalone "fight" (whole-remark replies are checked first and short-circuit, so
			-- both can coexist without conflict).
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Fight, I suppose", "Let's get this over with" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why? Does it matter?", "Why indeed", "Why? It won't help" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What now?", "What is it this time?", "What? More bad news?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long? Forever, probably", "How much longer? Not that it matters" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who's that? Probably bad news", "Who? Oh. Someone" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Anyone there? No, of course not", "Anyone? Didn't think so" } },

			-- rare, context-triggered gloom (the cooldown and flavor chance keep these occasional)
			fightTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "fight", phrases = { "It will end badly.", "Doom, as ever." } },
			deathTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "die", phrases = { "Inevitably.", "It was always going to." } },
		},
	},
})
