-- Actor: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Over-the-top theatrical Shakespearean ham: every trash pull is a
-- five-act tragedy. Light: occasional flourishes and a few swaps. Heavy: dense theatrics/asides.
local _, ns = ...
ns.RegisterVoiceV2({
	meta = {
		id = "actor",
		label = "Actor",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.04 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.1 },
		},
		disclaimer = "Actor rewrites your message in grandly theatrical, Shakespearean speech as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds dramatic leads/tails and asides.",
	},

	morphology = {},

	-- Swap outputs are article-free ("the plan" -> "the script") so a preceding article never
	-- doubles up, and no output contains its own trigger word.
	semantics = {
		verbs = {
			{ root = "go", to = { light = "go", heavy = "venture forth" }, sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = { light = "goes", heavy = "ventures forth" }, ing = "going", ed = { light = "went", heavy = "ventured forth" } } }, -- "going" stays: "I am going to heal" must not become "venturing to"
			{ root = "kill", to = "slay", sourceForms = { s = "kills", ing = "killing", ed = "killed" }, forms = { s = "slays", ing = "slaying", ed = "slew" } },
			{ root = "fight", to = "duel", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "duels", ing = "dueling", ed = "dueled" } },
			{ root = "help", to = { light = "help", heavy = "aid" }, regular = true },
			{ root = "run", to = "dash", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "dashes", ing = "dashing", ed = "dashed" } },
			{ root = "wait", to = "tarry", sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "tarries", ing = "tarrying", ed = "tarried" } },
			{ root = "heal", to = "mend", regular = true },
			{ root = "attack", to = "assail", regular = true },
			{ root = "find", to = { light = "find", heavy = "discover" }, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = { light = "finds", heavy = "discovers" }, ing = { light = "finding", heavy = "discovering" }, ed = { light = "found", heavy = "discovered" } } },
			{ root = "bring", to = "fetch", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "fetches", ing = "fetching", ed = "fetched" } },
			{ root = "want", to = { light = "want", heavy = "desire" }, regular = true },
			{ root = "say", to = { light = "say", heavy = "proclaim" }, sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = { light = "says", heavy = "proclaims" }, ing = { light = "saying", heavy = "proclaiming" }, ed = { light = "said", heavy = "proclaimed" } } },
			{ root = "die", to = { light = "die", heavy = "meet the final curtain" }, sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = { light = "dies", heavy = "meets the final curtain" }, ing = { light = "dying", heavy = "meeting the final curtain" }, ed = { light = "died", heavy = "met the final curtain" } } },
			{ root = "drink", to = "imbibe", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "imbibes", ing = "imbibing", ed = "imbibed" } },
		},
		guards = {
			{ word = "give", to = "grant", before = { "me", "us", "him", "her", "them", "you" } },
			{ word = "gave", to = "granted", before = { "me", "us", "him", "her", "them", "you" } },
			{ word = "take", to = "seize", before = { "it", "them", "the", "that", "this" } },
			{ word = "took", to = "seized", before = { "it", "them", "the", "that", "this" } },
			{ word = "need", to = "require", before = { "a", "an", "the", "more", "some", "your", "my" } },
			{ word = "leave", to = "exit", before = { "the", "this", "here", "now", "soon" } },
			{ word = "tank", to = "bear the brunt of", before = { "it", "this", "them", "the", "that", "these", "champion", "villain", "boss" } },
			{ word = "tank", to = "bear the brunt", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "villain", "boss" } },
			{ word = "home", to = "hearth", after = { "the", "your", "our", "his", "her", "their" } },
		},
		phrases = {
			{ "very", "most", chance = 0.6 }, { "not very", "not so" }, { "really", "truly", chance = 0.5 },
			{ "tell you", { light = "tell you", heavy = "declare unto you" } },
			{ "tell me", { light = "tell me", heavy = "declare unto me" } },
			{ "tell us", { light = "tell us", heavy = "declare unto us" } },
			{ "a drink", "a libation" }, { "some drink", "some libation" }, { "the drink", "the libation" },
			{ "food", "fare" }, { "weapon", "blade" }, { "weapons", "blades" },
			{ "battle", { light = "melee", heavy = "grand melee" } }, { "battles", { light = "melees", heavy = "grand melees" } },
			{ "town", "township" }, { "hero", "leading player" }, { "leader", "director" },
			{ "story", "tale" }, { "band", "company" }, { "bands", "companies" },
			{ "spoils", "plunder" }, { "hut", "humble abode" },
			{ "shield-bearer", { light = "shield-bearer", heavy = "stalwart of the stage" } },
			{ "shield-bearers", { light = "shield-bearers", heavy = "stalwarts of the stage" } },
			{ "dear friend", "dear companion" }, { "dear friends", "dear companions" },
			{ "you all", { "good people", "my audience" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "I am named", "I am called", "mine own name is" } },
			{ "friend", { light = "companion", heavy = "dear companion" } }, { "friends", { light = "companions", heavy = "dear companions" } },
			{ "enemy", "villainous knave" }, { "enemies", "villainous knaves" },
			{ "gold", { light = "silver", heavy = "silver for the players" } }, { "coin", { light = "silver", heavy = "silver for the players" } },
			{ "money", { light = "silver", heavy = "silver for the players" } },
			{ "death", "final curtain" }, { "dead", "gone to the final curtain" },
			{ "dungeon", "stage" }, { "deep delve", "stage" },
			{ "party", "company" }, { "group", "company" },
			{ "plan", "script" },
			{ "everyone", "all the players" },
			{ "champion", { light = "antagonist", heavy = "villain of the piece" } },
			{ "champions", { light = "antagonists", heavy = "villains of the piece" } },
			{ "treasure", "hoard" },
			{ "happy", "joyous" },
			{ "angry", "wrathful" },
			{ "sad", "melancholy" },
			{ "afraid", "trembling" }, { "scared", "trembling" },
			{ "tired", "weary unto death" },
			{ "my guild", "mine own troupe" }, { "the guild", "the troupe" },
			{ "go home", "quit the stage" }, { "going home", "quitting the stage" },
			{ "stupid", "most foolish" },
			{ "boring", "tedious as a bad third act" },
			{ "quickly", "with all haste" },
			{ "my", { light = "my", heavy = "mine own" } },
		},
	},

	-- Heavy-only archaic "thy"; a vowel-initial noun takes "thine".
	syntax = {
		{ pattern = "%f[%a]your%f[%A] ([aeiou])", replace = "thine %1", minLevel = "heavy", chance = 0.5 },
		{ pattern = "%f[%a]Your%f[%A] ([aeiou])", replace = "Thine %1", minLevel = "heavy", chance = 0.5 },
		{ pattern = "%f[%a]your%f[%A] ", replace = "thy ", minLevel = "heavy", chance = 0.5 },
		{ pattern = "%f[%a]Your%f[%A] ", replace = "Thy ", minLevel = "heavy", chance = 0.5 },
	},

	-- Stock openers/closers are rare and cooldown-gated (see levels' randomFlavorChance).
	pragmatics = {
		cooldownMessages = 25,
		cooldownSeconds = 900,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "Hark! Greetings, gentle friend", "Well met, and welcome to the stage", "Behold, the company assembles", "All hail, good people" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "Parting is such sweet sorrow", "Exit, stage left; farewell", "Farewell; the curtain falls", "Adieu, adieu; remember me" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "Hark, the morn breaks upon the stage", "A glorious morn to the company", "Good morrow, gentle friends" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "Good even, gentle friends; the evening show awaits", "A fair eventide to the company", "The lamps are lit; good even" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Good night, good night; parting is such sweet sorrow", "The curtain falls; sleep well, gentle friend", "To sleep, perchance to dream; good night" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice sees them, and "sup"/"wassup" to "how fare you" - list every raw
			-- and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "Hark! I fare well upon the stage; and you", "A fine performance thus far; and you, gentle friend", "The show goes on, and I with it; and you", "Brimming with drama, as ever; and you", "Splendidly, as the lead should; you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "Well met, a new face in the company", "Enchanted; a fresh player joins the cast", "Behold, a new friend; well met", "A delight, gentle friend; take your mark", "Well met indeed; the stage welcomes you" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "I fare well, gentle friend; and you", "Dramatically fine, as ever; and you", "The show goes on; and you", "In fine voice, thank you; and you", "Splendidly, as the lead should; you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Aye, and so it shall be", "Verily, it is so", "Even so, gentle friend" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Very well; so be it", "Done, and done", "It shall be as you say" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Assuredly, gentle friend", "Verily, I shall", "With all my heart" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "Nay, never!", "Nay; I say nay!", "Never, by the stage" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "A thousand thanks, gentle friend", "My gratitude, from the depths of my heart", "Bravo; I am forever in your debt" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "My thanks, gentle friend", "I am in your debt", "Bravo, and thanks" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "Forgive me, I have flubbed my line", "O, the shame; mine is the fault", "A thousand pardons; mine was the misstep" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "Break a leg, gentle friends", "May fortune smile upon the company", "Go forth, and let the audience weep" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "Behold! Marvelous", "O, wonder of wonders", "Gads, what a spectacle" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "O cruel fate", "A pox upon it", "Fie, fie upon it" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Alas, poor company", "O woe, a tragedy looms", "Alas, the plot thickens" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "*a hearty, theatrical guffaw*", "Ha ha! Ha, I say", "*laughs, hand upon brow*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "Marvelous", "Splendid, a fine turn", "Bravo", "Most excellent, gentle friend" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Beware, gentle friends", "Have a care; danger lurks in the wings", "Beware! The villain lurks" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you! Turn, and behold", "Look behind, gentle friend; a villain lurks", "He is behind you; the pantomime is real" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "O, a healer! My kingdom for a heal", "Healer, I am slain; mend me ere the final curtain", "A heal, a heal; I pray thee" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "Mine own well runs dry; a moment's pause, I pray", "O, my power wanes like a dying candle", "Spent, quite spent; the mana is gone" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "Behold, I return to the stage", "I am back; the star has returned", "Enter, the hero once more" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Exit, but only for an intermission", "I shall return ere the second act", "A brief intermission; await me" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Hold! A moment, gentle friends", "Stay, the scene is not yet set", "Pause, for the cue is not yet come" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "I step into the wings a moment", "An intermission; carry on without me", "Away to the wings, but a moment" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Bravo! A performance for the ages", "Bravo, bravo; encore", "A triumph, gentle friends; take a bow" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Think nothing of it, gentle friend", "The pleasure was mine; I merely played my part", "It was my honor; take a bow" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "Alas, the script is silent on this", "That I know not; the page is blank", "I know not, gentle friend" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Verily, I concur", "Well spoken; I say the same", "Mine own heart says likewise" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Perchance, perchance", "It may be so; the plot will tell", "Mayhap; the fates shall decide" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course, of course", "Naturally; it is written", "Verily, as the script demands" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "Nay, never; no way", "Impossible; the very notion", "By no means, gentle friend" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "In truth?", "Is it so, in truth?", "Verily? In earnest?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Hold! Stay thy hand", "Halt, I say; cut the scene", "Cease, I pray thee" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Come, the stage awaits", "Make haste; the curtain rises", "Let us away, the next scene calls" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Once more unto the breach", "Charge! The villains await", "At them, gentle friends; to the breach" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Exeunt, pursued by foes", "Flee, ere the final curtain falls", "Exit, pursued by a bear" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "As you wish; the show goes on", "I care not, for the drama is spent", "Have it as you will" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "I beg thee, gentle friend", "If thou wouldst, I pray", "On bended knee, I implore thee" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Help! O, help a poor player", "A rescue, I pray; the stage is aflame", "Aid me, gentle friends" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "The stage is set; I am ready", "Ready, and in costume", "Places, everyone; are we ready" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where art thou, gentle friends?", "Wherefore have you vanished from the stage?", "Where is the company?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, upon the stage", "Come, follow where I lead", "Attend me, gentle friends" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "I make my entrance anon", "Enter, stage left; I am coming", "On my way; I shall arrive anon" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "Hark! The villains approach", "Behold, they approach; Act the First", "Enter the villains; stand ready" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back to the stage", "The hero returns; welcome back", "Enter, the prodigal player" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome to the stage", "Welcome, gentle friend; take a seat", "A warm welcome from the company" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "I must away; exit, stage left", "The curtain calls me hence", "Alas, I must depart the stage" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Once more unto the breach", "To arms; Act the First begins", "Let the drama begin" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Wherefore?", "Why, pray tell?", "What is the motive, gentle friend?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What say you?", "What now, in this tale?", "What act is this?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long must the audience wait?", "How long until the next act?", "How long, I pray; the show drags" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who goes there?", "Who is this player?", "Who enters the stage?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Is any player present?", "Is no one in the wings?", "Anybody? Speak, I pray" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "Pray tell:", "Hark, I ask:", "Speak, gentle friend:" } },
			questionTail = { mode = "suffix", sentenceTypes = { question = true }, phrases = { "pray?", "good player?", "I wonder?" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "Hark, I propose:", "The stage is set:", "Mark me:" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "anon!", "ere the curtain falls!", "and let the drama begin!" } },
			-- battle cries only attach to a sentence that actually mentions a duel
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "duel", phrases = { "O cruel fate!", "bravo!", "behold!" } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Behold,", "Alas,", "Mark me,", "Forsooth," } },
		},
	},
})
