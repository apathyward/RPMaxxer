-- Veteran: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Grizzled, terse, world-weary: has seen worse, measures every fight
-- against the old wars. Dry and understated, never theatrical. The voice lives in word swaps
-- (verbs, nouns, military vocabulary); "seen worse at..." asides are rare, context-gated and
-- on a long cooldown rather than wrapped around every line.
-- Light: clipped swaps. Heavy: adds "damn" and blunter casualty slang ("buy it").
local _, ns = ...
ns.RegisterVoiceV2({
	meta = {
		id = "veteran",
		label = "Veteran",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.2 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.35 },
		},
		disclaimer = "Veteran rewrites your message in terse, world-weary old-soldier speech as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds gruff leads/tails.",
	},

	morphology = {},

	semantics = {
		verbs = {
			-- movement ("going" stays so "going to <verb>" keeps reading right)
			{ root = "go", to = "move out", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "moves out", ing = "going", ed = "moved out" } },
			{ root = "wait", to = "hold the line", regular = true, forms = { s = "holds the line", ing = "holding the line", ed = "held the line" } },
			{ root = "walk", to = "march", regular = true },
			{ root = "travel", to = "march", regular = true },
			{ root = "stop", to = "halt", regular = true },
			{ root = "retreat", to = "fall back", regular = true, forms = { s = "falls back", ing = "falling back", ed = "fell back" } },
			{ root = "hide", to = "dig in", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "digs in", ing = "digging in", ed = "dug in" } },
			-- combat
			{ root = "fight", to = "scrap", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "scraps", ing = "scrapping", ed = "scrapped" } },
			{ root = "attack", to = "engage", regular = true },
			{ root = "kill", to = "put {obj} down", obj = true, regular = true, forms = { s = "puts {obj} down", ing = "putting {obj} down", ed = "put {obj} down" } },
			{ root = "die", to = { light = "fall", heavy = "buy it" }, regular = true, forms = { s = { light = "falls", heavy = "buys it" }, ing = { light = "falling", heavy = "buying it" }, ed = { light = "fell", heavy = "bought it" } } },
			{ root = "defend", to = "hold", regular = true },
			{ root = "protect", to = "cover", regular = true },
			{ root = "help", to = "back {obj} up", obj = true, regular = true, forms = { s = "backs {obj} up", ing = "backing {obj} up", ed = "backed {obj} up" } },
			{ root = "heal", to = "patch {obj} up", obj = true, regular = true, forms = { s = "patches {obj} up", ing = "patching {obj} up", ed = "patched {obj} up" } },
			{ root = "kite", to = "kite", regular = true },
			-- trade and supply
			{ root = "give", to = "hand", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "hands", ing = "handing", ed = "handed" } },
			{ root = "buy", to = "requisition", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "requisitions", ing = "requisitioning", ed = "requisitioned" } },
			{ root = "sell", to = "unload", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "unloads", ing = "unloading", ed = "unloaded" } },
			{ root = "find", to = "locate", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "locates", ing = "locating", ed = "located" } },
			{ root = "eat", to = "chow down on", obj = true, sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "chows down on", ing = "chowing down on", ed = "chowed down on" } },
			{ root = "complain", to = "gripe", regular = true },
		},

		modifiers = {
			good = "solid", great = "solid", excellent = "first-rate", wonderful = "fine",
			awesome = "damn fine", amazing = "damn good", fantastic = "damn fine",
			bad = "rough", terrible = "rotten", horrible = "rotten", awful = "rotten",
			hard = "rough", difficult = "rough", dangerous = "hot",
			weak = "soft", strong = "tough", brave = "steady",
			stupid = "green", dumb = "green", hungry = "famished", safe = "secure",
			quickly = "double-time",
		},

		phrases = {
			{ "you all", { "the lot of you", "all of you", "the squad" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "name's", "they call me", "the name's" } },
			-- people
			{ "friend", "comrade" }, { "friends", "comrades" },
			{ "buddy", "soldier" }, { "buddies", "comrades" }, { "pal", "soldier" }, { "mate", "soldier" }, { "bro", "soldier" }, { "dude", "soldier" },
			{ "newbie", { "rookie", "greenhorn" } }, { "newbies", { "rookies", "greenhorns" } },
			{ "noob", { "rookie", "greenhorn" } }, { "noobs", { "rookies", "greenhorns" } },
			{ "rookie", "greenhorn" },
			{ "youngling", "kid" }, { "younglings", "kids" },
			{ "everyone", "every soldier" }, { "everybody", "every soldier" }, { "people", "soldiers" },
			{ "party", "squad" }, { "parties", "squads" }, { "group", "squad" }, { "groups", "squads" }, { "band", "squad" }, { "bands", "squads" },
			{ "group up", "form up" }, { "grouping up", "forming up" }, { "grouped up", "formed up" },
			{ "band up", "form up" }, { "banding up", "forming up" }, { "banded up", "formed up" },
			{ "team", "unit" }, { "teams", "units" }, { "teammate", "squadmate" }, { "teammates", "squadmates" },
			{ "the guild", "the company" }, { "my guild", "my company" }, { "our guild", "our company" },
			{ "the leader", "the brass" }, { "our leader", "our brass" }, { "my leader", "my brass" }, { "your leader", "your brass" },
			{ "healer", "medic" }, { "healers", "medics" }, { "mender", "medic" }, { "menders", "medics" },
			-- the lexicon renames tank -> shield-bearer and boss -> champion before voice rules run
			{ "shield-bearer", "point man" }, { "shield-bearers", "point men" },
			{ "champion", "big one" }, { "champions", "big ones" },
			{ "enemy", "hostile" }, { "enemies", "hostiles" }, { "monster", "hostile" }, { "monsters", "hostiles" }, { "mob", "hostile" }, { "mobs", "hostiles" },
			-- feelings
			{ "scared of", "rattled by" }, { "afraid of", "rattled by" }, { "scared", "rattled" },
			{ "tired", "worn down" }, { "weary", "worn down" },
			-- places (the lexicon turns dungeon into "deep delve", house into "hut" and bar/pub into "tavern")
			{ "dungeon", "trench run" }, { "dungeons", "trench runs" }, { "deep delve", "trench run" }, { "deep delves", "trench runs" },
			{ "raid", "campaign" }, { "raids", "campaigns" }, { "quest", "mission" }, { "quests", "missions" },
			{ "go home", "head for the barracks" }, { "goes home", "heads for the barracks" }, { "going home", "heading for the barracks" }, { "went home", "headed for the barracks" },
			{ "get home", "reach the barracks" }, { "got home", "reached the barracks" }, { "come home", "report to the barracks" }, { "back home", "back at the barracks" },
			{ "i am home", "I'm back at the barracks" },
			{ "my home", "my barracks" }, { "your home", "your barracks" }, { "our home", "our barracks" }, { "the home", "the barracks" }, { "at home", "at the barracks" },
			{ "hut", "barracks" }, { "huts", "barracks" },
			{ "tavern", "mess tent" }, { "taverns", "mess tents" }, { "inn", "mess tent" }, { "inns", "mess tents" },
			{ "town", "outpost" }, { "towns", "outposts" }, { "village", "outpost" }, { "villages", "outposts" },
			{ "go away", "clear out" }, { "go out", "move out" }, { "go in", "move in" }, { "go up", "move up" }, { "go down", "move down" },
			{ "go back", "fall back" }, { "go around", "move around" }, { "go ahead", "go ahead" }, { "go on", "go on" },
			{ "run away", "fall back" }, { "ran away", "fell back" },
			-- supplies
			{ "food", "rations" }, { "coin", "pay" }, { "coins", "pay" }, { "gold", "pay" }, { "money", "pay" },
			{ "ale", "rotgut" }, { "gear", "kit" }, { "equipment", "kit" }, { "armor", "kit" }, { "weapon", "sidearm" }, { "weapons", "arms" },
			{ "dirt", "mud" }, { "steed", "mount" }, { "steeds", "mounts" }, { "fowl", "bird" },
			{ "the spoils", "the spoils of war" }, { "our spoils", "our spoils of war" }, { "my spoils", "my spoils of war" }, { "your spoils", "your spoils of war" },
			-- combat nouns, so the verb swaps do not catch them
			{ "battle", "engagement" }, { "battles", "engagements" }, { "the attack", "the assault" }, { "an attack", "an assault" }, { "attacks", "assaults" },
			{ "the kill", "the kill" }, { "a kill", "a kill" }, { "the wait", "the wait" }, { "a wait", "a wait" },
			{ "a heal", "a patch-up" }, { "the heal", "the patch-up" }, { "heals", "patch-ups" },
			{ "we wiped", "we took heavy casualties" }, { "we wipe", "we take heavy casualties" }, { "a wipe", "a rout" }, { "the wipe", "the rout" },
			{ "well fought", "well fought" }, { "give up", "quit" }, { "giving up", "quitting" }, { "gave up", "quit" },
			-- help as a noun
			{ "need help", "need backup" }, { "needs help", "needs backup" }, { "needed help", "needed backup" },
			{ "some help", "some backup" }, { "your help", "your backup" }, { "my help", "my backup" },
			{ "for help", "for backup" }, { "any help", "any backup" }, { "more help", "more backup" }, { "the help", "the backup" },
			{ "the plan", "the orders" }, { "our plan", "our orders" }, { "my plan", "my orders" }, { "your plan", "your orders" },
			-- clipped idiom
			{ "i think", "I reckon" }, { "i believe", "I reckon" }, { "i guess", "I reckon" },
			{ "very much", "much" }, { "very", { light = "", heavy = "damn" } },
			{ "thank goodness", "thank the stars" }, { "oh my god", "good grief" },
		},

		guards = {
			{ word = "tank", to = "hold the line against", before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "him", "her" } },
			{ word = "tank", to = "point man", after = { "a", "the", "our", "my", "your", "main", "off" } },
			{ word = "tank", to = "hold the line", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "him", "her" }, notAfter = { "a", "the", "our", "my", "your", "main", "off" } },
			{ word = "shield-bearer", to = "hold the line against", before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "him", "her" } },
			{ word = "shield-bearer", to = "point man", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "him", "her" } },
		},
	},

	cadence = {
		stripSofteners = { "kindly", "just", "really", "quite", "simply", "basically", "actually", "literally" },
	},

	pragmatics = {
		cooldownMessages = 20,
		cooldownSeconds = 600,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "Soldier", "Kid. Stay sharp", "Well met. Keep your head down", "Greenhorn" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "Watch your back", "Keep your head down, kid", "Stay sharp out there", "If we both live" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "Morning. Another one survived", "Dawn. Stay sharp", "Morning, soldier" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "Evening. Watch the perimeter", "Quiet evening. Don't trust it", "Evening, soldier" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Get some sleep. Sentries stay up", "Night. Sleep light", "Rest while you can" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "Still standing. You", "Seen worse. Report", "Quiet, for now. You", "Same old war. You", "Breathing. That'll do. You" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "Welcome to the squad, kid", "Good. We'll see what you're made of", "Stay alive and we'll talk", "Another greenhorn. Fine", "Pleasure. Don't die on me" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "Still breathing. You", "Seen worse. You", "Worn down, but standing. You", "Can't complain. You", "Another day, another war. You" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Aye", "Affirmative", "Right" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Understood", "Copy that", "Orders received" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Aye, sure", "You got it", "Count on it" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "Negative", "No. Not happening", "Not a chance, kid" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "I owe you one, soldier", "Appreciated. I won't forget it", "Good of you" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Appreciated", "Owe you one", "Good man" } },
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "My mistake. Won't happen twice", "On me. Moving on", "My fault. Noted" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "Keep your head down", "Luck's for rookies. Stay sharp", "Make it back in one piece" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "Huh. Seen better", "Well, I'll be", "Hm. Not bad" } },
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Damn it all", "Hell", "Figures" } },
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Here we go", "Been here before. Never ends well", "Brace yourselves" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "*dry chuckle*", "Ha. Not bad, kid", "*grunts, amused*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "Not bad", "Solid", "Good enough", "Seen worse" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Stay sharp", "Heads up, rookie", "Keep your head down" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you. Move", "Six o'clock, kid", "On your six" } },
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "I'm hit. Patch me up", "Wounded. Need a medic", "Hit bad. Patch me up, now" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "Running dry. Hold the line", "Reserves spent. Give me a minute", "Empty. Cover me while I recover" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "Back on post", "Reporting in. Missed anything", "Back. Miss me" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Back shortly. Hold the line", "Stepping off. Don't die", "Right back. Keep watch" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Hold", "Hold position", "Easy. One moment" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Off post a minute. Cover me", "Stepping away. Keep watch", "Leave of absence. Brief" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Solid work, soldier", "Well fought. Seen worse", "Good work. Now stay sharp" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Don't mention it", "Comrades look out for each other", "Anytime, soldier" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "Couldn't tell you, kid", "No intel on that", "Don't know. Never been here before" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Agreed", "Same here, soldier", "Couldn't say it better" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Maybe. War teaches doubt", "Could be. Could be worse", "Perhaps. We'll see" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course", "Naturally, kid", "Obviously" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "No way. Seen that go wrong", "Not a chance", "Negative. No way" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Really?", "That so?", "Seriously? Huh" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Halt", "Hold it right there", "Stand down" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Move out", "Double-time, soldiers", "On your feet. Move" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Move in", "Engage", "Take them down. Move in" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Fall back", "Fall back, now", "Retreat. Live to fight again" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Fine. Whatever", "Don't care. Seen worse", "Your call, kid" } },
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "If you would, soldier", "Do it. I'm asking", "Humor an old soldier" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Need backup here", "Man down. Need a hand", "Backup. Now" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready" }, phrases = { "Ready", "Squared away", "Good to go" } },
			readyCheck = { mode = "replace", triggers = { "are we ready", "are you ready" }, phrases = { "Squad ready", "Everyone squared away", "Good to go" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where are you", "Where's the squad", "Position" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "On me. Stay close", "Follow me. Keep low", "Stay behind me, kid" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "On my way", "Moving up", "En route. Hold position" } },
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "Contact", "Hostiles inbound. Stay sharp", "Incoming. Brace" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Back from the field. Good", "Welcome back, soldier", "Glad you made it" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome to the squad", "Welcome. Don't get comfortable", "Welcome, rookie" } },
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "Got to move out", "Called away. Hold the line", "Got to go. Stay sharp" } },
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Let's move in", "Time to earn our pay", "This ain't my first siege. Move in" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why", "Reason", "What's the reason" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What", "What now", "Report" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long", "How much longer", "How long we holding" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who goes there", "Who's that", "Identify yourself" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Anyone there", "Anybody", "Anyone alive out there" } },

			-- Rare, context-gated comparisons to the old wars (long cooldown, see above).
			seenWorseScrap = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true }, requiresCombatVerb = true, combatPattern = "scrap", phrases = { "Seen worse at the Dark Portal.", "Seen worse in the Second War.", "Seen worse at Hillsbrad." } },
			seenWorseBig = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true }, requiresCombatVerb = true, combatPattern = "big one", phrases = { "Seen worse at Blackrock.", "Faced bigger in Northrend." } },
			seenWorseHostile = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true }, requiresCombatVerb = true, combatPattern = "hostile", phrases = { "Seen worse at Hellfire.", "Seen worse. Much worse." } },
			seenWorseTrench = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true }, requiresCombatVerb = true, combatPattern = "trench", phrases = { "Seen worse trenches at Arathi.", "Mud's just mud, kid." } },
			seenWorseCasualties = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true }, requiresCombatVerb = true, combatPattern = "casualt", phrases = { "Seen worse tours.", "Count the casualties later." } },
		},
	},
})
