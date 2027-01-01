local _, ns = ...

-- Stormwind Human voice, rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua).
-- Mined from the old hand-written Human.lua: "By the Light", "good sir"/"m'lady", "aye"/"nay",
-- courtly/knightly diction, the Stormwind-guardsman "heavy" register (halt citizen, the King's,
-- ser) -- restructured, not reinvented. Humans have no strong phonological accent in this addon
-- (plain, courteous speech, a little knightly), so phonology stays thin on purpose rather than
-- forcing a fake sound-shift that doesn't belong.
ns.RegisterVoiceV2({
	meta = {
		id = "human",
		label = "Human",
		kind = "race",
		raceTokens = { "Human", "KulTiran" },
		faction = "Alliance",
		allLower = false,
		-- The old voice's own rules never targeted contracted forms directly (its "i don't know"
		-- entry always paired an uncontracted twin, implying contractions weren't guaranteed
		-- uncontracted yet); let the automatic stage 15 uncontract pass handle that instead, so
		-- every rule below only has to spell out the uncontracted form once.
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.30, randomFlavorChance = 0 },
			heavy = { densityCap = 0.55, randomFlavorChance = 0.02 },
		},
	},

	-- ===================================================================
	-- MORPHOLOGY -- function words. Humans don't shift pronouns/auxiliaries/modals the way
	-- Dwarf or Troll do; a Stormwind knight's grammar is plain Common, just more courteous and
	-- (at "heavy") more clipped and formal, like a city guardsman. Left thin on purpose.
	-- ===================================================================
	morphology = {
		pronouns = {},
		auxiliaries = {},
		modals = {},
		negatives = {},
		articles = {},
		prepositions = {},
		determiners = {},
	},

	-- ===================================================================
	-- SEMANTICS: VERBS -- movement, combat, healing, social, trade, callouts. Courtly/knightly
	-- register throughout; "heavy" occasionally tightens a verb into guardsman-formal wording.
	-- Guard words (run/pull/tank/roll/drop/stack/split/wipe/kite/mark/sap/check/need/pass/
	-- focus/spot/cover/hold/call/order/right/well/like/back) are deliberately absent here --
	-- they only ever transform through semantics.guards below, never unconditionally.
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = { light = "go", heavy = "proceed" }, sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = { light = "goes", heavy = "proceeds" }, ing = { light = "going", heavy = "proceeding" }, ed = { light = "went", heavy = "proceeded" } } },
			{ root = "walk", to = { light = "walk", heavy = "stride" }, regular = true, forms = { ed = { light = "walked", heavy = "strode" } } },
			{ root = "climb", to = { light = "climb", heavy = "scale" }, regular = true },
			{ root = "jump", to = { light = "jump", heavy = "leap" }, sourceForms = { s = "jumps", ing = "jumping", ed = "jumped" }, forms = { s = { light = "jumps", heavy = "leaps" }, ing = { light = "jumping", heavy = "leaping" }, ed = { light = "jumped", heavy = "leapt" } } },
			{ root = "move", to = "move", regular = true },
			{ root = "follow", to = "follow", regular = true },
			{ root = "wait", to = "wait", regular = true },
			{ root = "stop", to = { light = "stop", heavy = "halt" }, regular = true },
			-- "leave" is guarded (leaving a place vs. leaving a thing behind); see semantics.guards.
			{ root = "join", to = "join", obj = true, regular = true },
			{ root = "stay", to = { light = "stay", heavy = "remain" }, regular = true, forms = { s = { light = "stays", heavy = "remains" }, ing = { light = "staying", heavy = "remaining" }, ed = { light = "stayed", heavy = "remained" } } },
			{ root = "hurry", to = "make haste", forms = { s = "makes haste", ing = "making haste", ed = "made haste" } },
			{ root = "arrive", to = "arrive", regular = true },
			{ root = "return", to = "return", regular = true },
			{ root = "enter", to = "enter", regular = true },
			{ root = "hide", to = "hide", sourceForms = { s = "hides", ing = "hiding", ed = "hid" } },
			{ root = "sneak", to = "sneak", sourceForms = { s = "sneaks", ing = "sneaking", ed = "sneaked" } },
			{ root = "mount", to = "mount", regular = true },
			{ root = "dismount", to = "dismount", regular = true },
			{ root = "swim", to = "swim", regular = true },
			{ root = "fly", to = "fly", sourceForms = { s = "flies", ing = "flying", ed = "flew" } },
			{ root = "turn", to = "turn", regular = true },
			{ root = "lead", to = "lead", sourceForms = { s = "leads", ing = "leading", ed = "led" } },

			-- combat
			{ root = "fight", to = { light = "fight", heavy = "battle" }, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = { light = "fights", heavy = "battles" }, ing = { light = "fighting", heavy = "battling" }, ed = { light = "fought", heavy = "battled" } } },
			{ root = "attack", to = { light = "attack", heavy = "strike" }, regular = true, forms = { ed = { light = "attacked", heavy = "struck" } } },
			{ root = "kill", to = { light = "kill", heavy = "slay" }, regular = true, forms = { s = { light = "kills", heavy = "slays" }, ing = { light = "killing", heavy = "slaying" }, ed = { light = "killed", heavy = "slew" } } },
			{ root = "die", to = { light = "die", heavy = "fall" }, regular = true, forms = { s = { light = "dies", heavy = "falls" }, ing = { light = "dying", heavy = "falling" }, ed = { light = "died", heavy = "fell" } } },
			{ root = "block", to = "block", regular = true },
			{ root = "dodge", to = { light = "dodge", heavy = "sidestep" }, regular = true },
			{ root = "parry", to = "parry", regular = true },
			{ root = "charge", to = "charge", regular = true },
			{ root = "retreat", to = { light = "retreat", heavy = "fall back" }, regular = true, forms = { s = { light = "retreats", heavy = "falls back" }, ing = { light = "retreating", heavy = "falling back" }, ed = { light = "retreated", heavy = "fell back" } } },
			{ root = "defend", to = { light = "defend", heavy = "guard" }, regular = true },
			{ root = "shoot", to = "shoot", sourceForms = { s = "shoots", ing = "shooting", ed = "shot" } },
			{ root = "throw", to = { light = "throw", heavy = "hurl" }, sourceForms = { s = "throws", ing = "throwing", ed = "threw" }, forms = { s = { light = "throws", heavy = "hurls" }, ing = { light = "throwing", heavy = "hurling" }, ed = { light = "threw", heavy = "hurled" } } },
			{ root = "hit", to = { light = "hit", heavy = "strike" }, sourceForms = { s = "hits", ing = "hitting", ed = "hit" }, forms = { s = { light = "hits", heavy = "strikes" }, ing = { light = "hitting", heavy = "striking" }, ed = { light = "hit", heavy = "struck" } } },
			{ root = "punch", to = "punch", regular = true },
			{ root = "smash", to = { light = "smash", heavy = "shatter" }, regular = true },
			{ root = "crush", to = "crush", regular = true },
			{ root = "stab", to = { light = "stab", heavy = "run through" }, regular = true, forms = { s = { light = "stabs", heavy = "runs through" }, ing = { light = "stabbing", heavy = "running through" }, ed = { light = "stabbed", heavy = "ran through" } } },
			{ root = "ambush", to = "ambush", regular = true },
			{ root = "surrender", to = { light = "surrender", heavy = "yield" }, regular = true },
			{ root = "win", to = "win", sourceForms = { s = "wins", ing = "winning", ed = "won" } },
			{ root = "lose", to = "lose", sourceForms = { s = "loses", ing = "losing", ed = "lost" } },
			{ root = "provoke", to = "provoke", regular = true }, -- shared Lexicon normalizes taunt -> provoke upstream
			{ root = "silence", to = "quell", regular = true }, -- shared Lexicon normalizes interrupt -> silence upstream
			{ root = "revive", to = "revive", regular = true }, -- shared Lexicon normalizes rez/resurrect -> revive upstream
			{ root = "weaken", to = "weaken", regular = true },
			{ root = "explode", to = "burst", regular = true },

			-- healing / support
			{ root = "heal", to = { light = "heal", heavy = "mend" }, regular = true },
			{ root = "cure", to = { light = "cure", heavy = "remedy" }, regular = true },
			{ root = "bandage", to = "bandage", regular = true },
			{ root = "protect", to = { light = "protect", heavy = "shield" }, regular = true },
			{ root = "rescue", to = { light = "rescue", heavy = "deliver" }, regular = true },
			{ root = "save", to = "save", regular = true },
			{ root = "comfort", to = "comfort", regular = true },
			{ root = "calm", to = { light = "calm", heavy = "soothe" }, regular = true },
			{ root = "rest", to = "rest", regular = true },

			-- social
			{ root = "talk", to = { light = "talk", heavy = "speak" }, regular = true },
			{ root = "chat", to = "chat", regular = true },
			{ root = "say", to = "say", sourceForms = { s = "says", ing = "saying", ed = "said" } },
			{ root = "tell", to = "tell", sourceForms = { s = "tells", ing = "telling", ed = "told" } },
			{ root = "ask", to = "ask", regular = true },
			{ root = "shout", to = { light = "shout", heavy = "cry out" }, regular = true, forms = { s = { light = "shouts", heavy = "cries out" }, ing = { light = "shouting", heavy = "crying out" }, ed = { light = "shouted", heavy = "cried out" } } },
			{ root = "whisper", to = { light = "whisper", heavy = "murmur" }, regular = true },
			{ root = "laugh", to = "laugh", regular = true },
			{ root = "cry", to = { light = "cry", heavy = "weep" }, sourceForms = { s = "cries", ing = "crying", ed = "cried" }, forms = { s = { light = "cries", heavy = "weeps" }, ing = { light = "crying", heavy = "weeping" }, ed = { light = "cried", heavy = "wept" } } },
			{ root = "smile", to = "smile", regular = true },
			{ root = "greet", to = "greet", regular = true },
			{ root = "thank", to = "thank", regular = true },
			{ root = "apologize", to = "apologize", regular = true },
			{ root = "warn", to = "warn", regular = true },
			{ root = "agree", to = "agree", regular = true },
			{ root = "disagree", to = "disagree", regular = true },
			{ root = "argue", to = "argue", regular = true },
			{ root = "joke", to = "jest", regular = true },
			{ root = "trust", to = "trust", regular = true },
			{ root = "promise", to = "vow", regular = true },
			{ root = "lie", to = "lie", sourceForms = { s = "lies", ing = "lying", ed = "lied" } },
			{ root = "boast", to = "boast", regular = true },
			{ root = "complain", to = "complain", regular = true },
			{ root = "invite", to = "invite", regular = true }, -- shared Lexicon leaves invite as-is in some paths
			{ root = "welcome", to = "welcome", regular = true },
			{ root = "hug", to = { light = "hug", heavy = "embrace" }, regular = true },
			{ root = "kiss", to = "kiss", regular = true },
			{ root = "wave", to = "wave", regular = true },
			{ root = "remember", to = { light = "remember", heavy = "recall" }, regular = true },
			{ root = "forget", to = "forget", sourceForms = { s = "forgets", ing = "forgetting", ed = "forgot" } },

			-- trade / crafting
			{ root = "buy", to = { light = "buy", heavy = "purchase" }, sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = { light = "buys", heavy = "purchases" }, ing = { light = "buying", heavy = "purchasing" }, ed = { light = "bought", heavy = "purchased" } } },
			{ root = "sell", to = "sell", sourceForms = { s = "sells", ing = "selling", ed = "sold" } },
			{ root = "trade", to = { light = "trade", heavy = "barter" }, regular = true },
			{ root = "forge", to = "forge", regular = true },
			{ root = "build", to = { light = "build", heavy = "raise" }, sourceForms = { s = "builds", ing = "building", ed = "built" }, forms = { s = { light = "builds", heavy = "raises" }, ing = { light = "building", heavy = "raising" }, ed = { light = "built", heavy = "raised" } } },
			{ root = "repair", to = "repair", regular = true },
			{ root = "brew", to = "brew", regular = true },
			{ root = "cook", to = "cook", regular = true },
			{ root = "collect", to = "collect", regular = true },
			{ root = "carry", to = "carry", regular = true },
			{ root = "lift", to = { light = "lift", heavy = "hoist" }, regular = true },
			{ root = "pay", to = "pay", sourceForms = { s = "pays", ing = "paying", ed = "paid" } },
			{ root = "cheat", to = "cheat", regular = true },
			{ root = "steal", to = { light = "steal", heavy = "pilfer" }, sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, forms = { s = { light = "steals", heavy = "pilfers" }, ing = { light = "stealing", heavy = "pilfering" }, ed = { light = "stole", heavy = "pilfered" } } },

			-- dungeon / raid callouts
			{ root = "gather", to = "gather", regular = true },
			{ root = "spread", to = "spread", sourceForms = { s = "spreads", ing = "spreading", ed = "spread" } },
			{ root = "position", to = "position", regular = true },
			{ root = "loot", to = "loot", regular = true },
			{ root = "queue", to = "queue", regular = true },
			{ root = "interrupt", to = "interrupt", regular = true },
			{ root = "count", to = "count", regular = true },
			{ root = "signal", to = "signal", regular = true },

			-- miscellaneous useful
			{ root = "think", to = "think", sourceForms = { s = "thinks", ing = "thinking", ed = "thought" } },
			{ root = "know", to = "know", sourceForms = { s = "knows", ing = "knowing", ed = "knew" } },
			{ root = "believe", to = "believe", regular = true },
			{ root = "understand", to = "understand", sourceForms = { s = "understands", ing = "understanding", ed = "understood" } },
			{ root = "learn", to = "learn", regular = true },
			{ root = "teach", to = "teach", sourceForms = { s = "teaches", ing = "teaching", ed = "taught" } },
			{ root = "want", to = "want", regular = true },
			{ root = "love", to = "love", regular = true },
			{ root = "hate", to = { light = "hate", heavy = "despise" }, regular = true },
			{ root = "hope", to = "hope", regular = true },
			{ root = "try", to = "try", sourceForms = { s = "tries", ing = "trying", ed = "tried" } },
			{ root = "help", to = { light = "help", heavy = "aid" }, regular = true },
			{ root = "work", to = "work", regular = true },
			{ root = "sing", to = "sing", sourceForms = { s = "sings", ing = "singing", ed = "sang" } },
			{ root = "dance", to = "dance", regular = true },
			{ root = "sleep", to = { light = "sleep", heavy = "rest" }, sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = { light = "sleeps", heavy = "rests" }, ing = { light = "sleeping", heavy = "resting" }, ed = { light = "slept", heavy = "rested" } } },
			{ root = "wake", to = { light = "wake", heavy = "rouse" }, sourceForms = { s = "wakes", ing = "waking", ed = "woke" }, forms = { s = { light = "wakes", heavy = "rouses" }, ing = { light = "waking", heavy = "rousing" }, ed = { light = "woke", heavy = "roused" } } },
			{ root = "see", to = "see", sourceForms = { s = "sees", ing = "seeing", ed = "saw" } },
			{ root = "look", to = "look", regular = true },
			{ root = "find", to = { light = "find", heavy = "discover" }, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = { light = "finds", heavy = "discovers" }, ing = { light = "finding", heavy = "discovering" }, ed = { light = "found", heavy = "discovered" } } },
			{ root = "start", to = { light = "start", heavy = "begin" }, regular = true, forms = { ed = { light = "started", heavy = "began" } } },
			{ root = "finish", to = { light = "finish", heavy = "conclude" }, regular = true },
			{ root = "worry", to = "worry", sourceForms = { s = "worries", ing = "worrying", ed = "worried" } },
			{ root = "decide", to = { light = "decide", heavy = "resolve" }, regular = true },
			{ root = "plan", to = "plan", regular = true },
			{ root = "change", to = "change", regular = true },
			{ root = "break", to = "break", sourceForms = { s = "breaks", ing = "breaking", ed = "broke" } },
			{ root = "fix", to = { light = "fix", heavy = "set right" }, regular = true, forms = { s = { light = "fixes", heavy = "sets right" }, ing = { light = "fixing", heavy = "setting right" }, ed = { light = "fixed", heavy = "set right" } } },
			{ root = "open", to = "open", regular = true },
			{ root = "close", to = "close", regular = true },
			{ root = "push", to = "push", regular = true },
			{ root = "pick", to = "pick", regular = true },
			{ root = "give", to = { light = "give", heavy = "grant" }, sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = { light = "gives", heavy = "grants" }, ing = { light = "giving", heavy = "granting" }, ed = { light = "gave", heavy = "granted" } } },
			{ root = "take", to = "take", sourceForms = { s = "takes", ing = "taking", ed = "took" } },
			{ root = "bring", to = "bring", sourceForms = { s = "brings", ing = "bringing", ed = "brought" } },
			{ root = "send", to = "send", sourceForms = { s = "sends", ing = "sending", ed = "sent" } },
			{ root = "listen", to = "listen", regular = true },
			{ root = "read", to = "read", sourceForms = { s = "reads", ing = "reading", ed = "read" } },
			{ root = "write", to = "write", sourceForms = { s = "writes", ing = "writing", ed = "wrote" } },
			{ root = "guess", to = "guess", regular = true },
			{ root = "explain", to = { light = "explain", heavy = "clarify" }, regular = true },
			{ root = "suggest", to = { light = "suggest", heavy = "propose" }, regular = true },
			{ root = "suppose", to = "suppose", regular = true },
			{ root = "mean", to = "mean", sourceForms = { s = "means", ing = "meaning", ed = "meant" } },
			{ root = "matter", to = "matter", regular = true },
			{ root = "deserve", to = "deserve", regular = true },
			{ root = "respect", to = "respect", regular = true },
			{ root = "insult", to = "insult", regular = true },
			{ root = "forgive", to = { light = "forgive", heavy = "pardon" }, sourceForms = { s = "forgives", ing = "forgiving", ed = "forgave" }, forms = { s = { light = "forgives", heavy = "pardons" }, ing = { light = "forgiving", heavy = "pardoning" }, ed = { light = "forgave", heavy = "pardoned" } } },

			-- exploration, law & order, commerce (added to round out the vocabulary floor)
			{ root = "travel", to = { light = "travel", heavy = "journey" }, regular = true },
			{ root = "wander", to = { light = "wander", heavy = "roam" }, regular = true },
			{ root = "explore", to = "explore", regular = true },
			{ root = "search", to = "search", regular = true },
			{ root = "hunt", to = "hunt", regular = true },
			{ root = "track", to = "track", regular = true },
			{ root = "scout", to = "scout", regular = true },
			{ root = "patrol", to = "patrol", regular = true },
			{ root = "march", to = "march", regular = true },
			{ root = "assemble", to = { light = "assemble", heavy = "muster" }, regular = true },
			{ root = "disperse", to = { light = "disperse", heavy = "scatter" }, regular = true },
			{ root = "escape", to = "escape", regular = true },
			{ root = "pursue", to = "pursue", regular = true },
			{ root = "chase", to = "chase", regular = true },
			{ root = "surround", to = { light = "surround", heavy = "encircle" }, regular = true },
			{ root = "negotiate", to = { light = "negotiate", heavy = "parley" }, regular = true },
			{ root = "haggle", to = "haggle", regular = true },
			{ root = "inspect", to = { light = "inspect", heavy = "examine" }, regular = true },
			{ root = "observe", to = "observe", regular = true },
			{ root = "accuse", to = "accuse", regular = true },
			{ root = "confess", to = "confess", regular = true },
			{ root = "swear", to = "swear", sourceForms = { s = "swears", ing = "swearing", ed = "swore" } },
			{ root = "curse", to = "curse", regular = true },
			{ root = "bless", to = "bless", regular = true },
			{ root = "celebrate", to = "celebrate", regular = true },
			{ root = "mourn", to = { light = "mourn", heavy = "grieve" }, regular = true },
			{ root = "admire", to = "admire", regular = true },
			{ root = "tease", to = "tease", regular = true },
			{ root = "scold", to = { light = "scold", heavy = "rebuke" }, regular = true },
			{ root = "praise", to = "praise", regular = true },
			{ root = "reward", to = "reward", regular = true },
			{ root = "punish", to = "punish", regular = true },
			{ root = "obey", to = { light = "obey", heavy = "heed" }, regular = true },
			{ root = "refuse", to = { light = "refuse", heavy = "decline" }, regular = true },
			{ root = "accept", to = "accept", regular = true },
			{ root = "reject", to = "reject", regular = true },
			{ root = "offer", to = "offer", regular = true },
			{ root = "demand", to = "demand", regular = true },
			{ root = "request", to = "request", regular = true },
			{ root = "borrow", to = "borrow", regular = true },
			{ root = "lend", to = "lend", sourceForms = { s = "lends", ing = "lending", ed = "lent" } },
			{ root = "owe", to = "owe", regular = true },
			{ root = "earn", to = "earn", regular = true },
			{ root = "spend", to = "spend", sourceForms = { s = "spends", ing = "spending", ed = "spent" } },
			{ root = "share", to = "share", regular = true },
			{ root = "prepare", to = "prepare", regular = true },
		},

		-- ===================================================================
		-- MODIFIERS -- adjectives/adverbs. Plain courtly diction; "heavy" leans more archaic.
		-- ===================================================================
		modifiers = {
			little = { light = "little", heavy = "small" },
			small = "small",
			tiny = "tiny",
			old = "old",
			great = "excellent",
			good = "good",
			awesome = "splendid",
			cool = "splendid",
			nice = "fine",
			beautiful = "fair",
			pretty = "fair",
			ugly = { light = "ugly", heavy = "unlovely" },
			strong = { light = "strong", heavy = "stout" },
			tough = "sturdy",
			brave = { light = "brave", heavy = "valiant" },
			weak = "weak",
			coward = "craven",
			stupid = "foolish",
			crazy = { light = "crazy", heavy = "mad" },
			angry = { light = "angry", heavy = "wrathful" },
			tired = { light = "tired", heavy = "weary" },
			cold = "cold",
			freezing = "bitter cold",
			hot = "hot",
			warm = "warm",
			fast = { light = "fast", heavy = "swift" },
			slow = "slow",
			very = "most",
			really = "truly",
			happy = "glad",
			sad = { light = "sad", heavy = "sorrowful" },
			excited = "eager",
			hungry = "hungry",
			thirsty = "thirsty",
			sober = "clear-headed",
			rich = "wealthy",
			big = { light = "big", heavy = "great" },
			dirty = "soiled",
			filthy = "filthy",
			clean = "clean",
			proud = "proud",
			afraid = { light = "afraid", heavy = "afeared" },
			scared = { light = "scared", heavy = "afeared" },
			quiet = "quiet",
			loud = "loud",
			noisy = { light = "noisy", heavy = "clamorous" },
			dangerous = { light = "dangerous", heavy = "perilous" },
			safe = "safe",
			easy = "simple",
			smart = "sharp-witted",
			clever = "clever",
			dumb = "foolish",
			silly = "foolish",
			serious = "grave",
			honest = "honest",
			loyal = "loyal",
			funny = "amusing",
			boring = "tiresome",
			interesting = "noteworthy",
			lucky = "fortunate",
			unlucky = "ill-fated",
			strange = "peculiar",
			weird = "peculiar",
			wild = "wild",
			gentle = "gentle",
			kind = "kind",
			cruel = "cold-hearted",
			generous = "open-handed",
			greedy = "grasping",
			wise = "wise",
			foolish = "foolish",
			early = "early",
			late = "late",
			far = "far",
			near = "near",
			close = "close",
			shiny = "gleaming",
			sharp = "keen",
			blunt = "dull",
			ancient = "ancient",
			rare = "rare",
			common = "common",
			expensive = { light = "expensive", heavy = "dear" },
			cheap = "cheap",
			valuable = "precious",
			full = "full",
			broken = "broken",
			sturdy = "well built",
			healthy = "hale",
			sick = "ill",
			wounded = "wounded",
			alive = "alive",
			dead = { light = "dead", heavy = "slain" },
			friendly = "friendly",
			hostile = "hostile",
			suspicious = "suspicious",
			polite = "well-mannered",
			rude = "ill-mannered",
			fake = "false",
			real = "true",
			ready = "ready",
			eager = "eager",
			reluctant = "unwilling",
			annoying = "vexing",
			pleasant = "pleasant",
			comfortable = "comfortable",
			uncomfortable = "ill at ease",
			peaceful = "peaceful",
			stubborn = "stubborn",
			patient = "patient",
			impatient = "impatient",
			scary = { light = "frightening", heavy = "fearsome" },
			terrible = { light = "terrible", heavy = "dreadful" },
			amazing = { light = "amazing", heavy = "remarkable" },
			wrong = { light = "wrong", heavy = "amiss" },
		},

		-- ===================================================================
		-- PHRASES -- idioms and multi-word (or single standout noun) swaps. Courtesy, address
		-- terms, Stormwind life, and common idioms/figures of speech.
		-- ===================================================================
		phrases = {
			{ "the horde", { light = "the horde", heavy = "the Horde" } },
			{ "horde", { light = "horde", heavy = "the Horde" } },

			-- address
			{ "dude", "friend" }, { "bro", "brother" }, { "guys", "friends" },
			{ "guy", "fellow" }, { "girl", "young lady" }, { "boy", "young man" },
			{ "everybody", "good people" }, { "everyone", "good folk" },
			{ "buddy", "friend" }, { "mate", "friend" }, { "stranger", "stranger to these parts" },

			-- Stormwind life
			{ "priest", "priest of the Light" },
			{ "king", "King" }, { "castle", "keep" }, { "soldier", "footman" }, { "soldiers", "footmen" },
			{ "guards", "guardsmen" }, { "army", "host" },
			{ "chapel", "chapel of the Light" },
			{ "money", "coin" }, { "food", "fare" }, { "beer", "ale" },
			{ "forest", "woods" }, { "farmer", "farmhand" },
			{ "ship", "vessel" }, { "sword", "blade" },
			{ "weapons", "arms" }, { "armor", "mail" }, { "rumor", "tale" },
			{ "enemy", "foe" }, { "enemies", "foes" },
			{ "group", "company" }, { "party", "company" }, { "team", "company" },
			{ "champion", { light = "foe", heavy = "champion" } }, { "champions", { light = "foes", heavy = "champions" } },
			{ "shield-bearer", { light = "shield-bearer", heavy = "shieldman" } }, { "shield-bearers", { light = "shield-bearers", heavy = "shieldmen" } },
			{ "monster", { light = "monster", heavy = "beast" } },
			{ "monsters", { light = "monsters", heavy = "beasts" } }, { "thief", { light = "thief", heavy = "cutpurse" } },
			{ "thieves", { light = "thieves", heavy = "cutpurses" } }, { "defias", { light = "defias", heavy = "Defias scum" } },
			{ "citizen", { light = "citizen", heavy = "good citizen" } },

			-- Lexicon pre-renames mapped back to Stormwind wording (city/house/guild/raid/youngling...)
			{ "huts", "houses" }, { "hut", "house" },
			{ "younglings", "children" }, { "youngling", "child" },
			{ "band", "company" }, { "bands", "companies" },
			{ "war party", { light = "war party", heavy = "host" } },
			{ "warbands", "guilds" }, { "warband", "guild" },
			{ "we war party", "we march to war" }, { "they war party", "they march to war" },
			{ "i war party", "I march to war" }, { "to war party", "to march to war" },
			{ "us war party", "us march to war" }, { "will war party", "will march to war" },
			{ "in town", "in the city" }, { "to town", "to the city" }, { "into town", "into the city" },
			{ "from town", "from the city" }, { "around town", "about the city" },
			{ "leader", "captain" }, { "leaders", "captains" },
			{ "people", { light = "people", heavy = "folk" } },
			{ "task", { light = "task", heavy = "quest" } }, { "tasks", { light = "tasks", heavy = "quests" } },
			{ "at home", { light = "at home", heavy = "by the hearth" } },
			{ "armour", "mail" },

			-- verb collocations (particle/object senses that a bare verb swap would miss)
			{ "run away", "flee" }, { "runs away", "flees" }, { "running away", "fleeing" }, { "ran away", "fled" },
			{ "go back", "return" }, { "goes back", "returns" }, { "going back", "returning" }, { "went back", "returned" },
			{ "come back", "return" }, { "comes back", "returns" }, { "coming back", "returning" }, { "came back", "returned" },
			{ "go home", "return home" }, { "goes home", "returns home" }, { "going home", "returning home" }, { "went home", "returned home" },
			{ "go in", "enter" }, { "goes in", "enters" }, { "going in", "entering" }, { "went in", "entered" },
			{ "go first", "take the lead" }, { "went first", "took the lead" },
			{ "come here", { light = "come here", heavy = "come hither" } },
			{ "going to", "going to" }, { "gonna", "going to" },
			{ "keep going", "press on" }, { "keep moving", "press on" },
			{ "give up", "yield" }, { "gives up", "yields" }, { "giving up", "yielding" }, { "gave up", "yielded" },
			{ "get ready", "make ready" }, { "gets ready", "makes ready" }, { "getting ready", "making ready" }, { "got ready", "made ready" },
			{ "get up", "rise" }, { "gets up", "rises" }, { "getting up", "rising" }, { "got up", "rose" },
			{ "get killed", "be slain" }, { "gets killed", "is slain" }, { "getting killed", "being slain" }, { "got killed", "was slain" },
			{ "get hurt", "be wounded" }, { "gets hurt", "is wounded" }, { "getting hurt", "being wounded" }, { "got hurt", "was wounded" },
			{ "make sure", "make certain" }, { "makes sure", "makes certain" }, { "making sure", "making certain" }, { "made sure", "made certain" },
			{ "make money", "earn coin" }, { "makes money", "earns coin" }, { "making money", "earning coin" }, { "made money", "earned coin" },
			{ "wait for", { light = "wait for", heavy = "await" } }, { "waits for", { light = "waits for", heavy = "awaits" } },
			{ "waiting for", { light = "waiting for", heavy = "awaiting" } }, { "waited for", { light = "waited for", heavy = "awaited" } },
			{ "look for", "seek" }, { "looks for", "seeks" }, { "looking for", "seeking" }, { "looked for", "sought" },
			{ "hurry up", "hurry up" }, { "hurried up", "hurried up" }, { "hurrying up", "hurrying up" },
			{ "in a hurry", "in a hurry" }, { "no hurry", "no hurry" },
			{ "meet up with", "rendezvous with" }, { "meet up", "gather" }, { "met up", "gathered" },
			{ "watch out", "have a care" }, { "watch your back", "guard your back" }, { "watch my back", "guard my back" },
			{ "call for", "appeal for" }, { "calls for", "appeals for" }, { "calling for", "appealing for" }, { "called for", "appealed for" },
			{ "make indeed", "make certain" }, { "makes indeed", "makes certain" }, { "making indeed", "making certain" }, { "made indeed", "made certain" },
			{ "very well", "very well" },

			-- "an <adjective>" where the swapped adjective starts with a consonant (the engine only repairs a -> an)
			{ "an easy", "a simple" }, { "an awesome", "a splendid" }, { "an mighty", "a mighty" },
			{ "an wrathful", { light = "a wrathful", heavy = "a wrathful" } }, { "an noteworthy", "a noteworthy" },
			{ "an vexing", "a vexing" }, { "an dear", "a dear" }, { "an remarkable", "a remarkable" }, { "an simple", "a simple" },
			{ "an amazing", { light = "an amazing", heavy = "a remarkable" } }, { "an interesting", "a noteworthy" },
			{ "an expensive", { light = "an expensive", heavy = "a dear" } }, { "an annoying", "a vexing" },
			{ "an angry", { light = "an angry", heavy = "a wrathful" } },

			-- discourse particles (mid-sentence, not whole-remark)
			{ "yes", "aye" }, { "yeah", "aye" }, { "yep", "aye" },

			-- idioms
			{ "you all", { "all of you", "you good people", "friends" } },
			{ "my name is", { "I am called", "my name is", "they call me", "I am", "you may call me" } },
			{ "i do not know", "I could not say" },
			{ "come on", "come, friends" }, { "calm down", "steady yourself" }, { "relax", "be at ease" },
			{ "take it easy", "take your ease" }, { "go easy on", "go gently on" },
			{ "be careful", "have a care" }, { "take care", "Light keep you" },
			{ "right now", "at once" }, { "soon", { light = "soon", heavy = "ere long" } }, { "tomorrow", { light = "tomorrow", heavy = "on the morrow" } },
			{ "tonight", { light = "tonight", heavy = "this night" } }, { "later", "later" },
			{ "a little bit", "a touch" },
			{ "by the way", "by the by" }, { "in my opinion", "as I see it" },
			{ "to be honest", "in truth" }, { "honestly", "in truth" },
			{ "oh no", "ah, no" }, { "oh well", "ah, well" },
			{ "the fight", "the battle" }, { "a fight", "a battle" }, { "this fight", "this battle" },
			{ "good fight", "fine fight" },
			{ "gg", "well fought" },
			{ "my fault", "my mistake" }, { "not my fault", "no fault of mine" },
			{ "long story short", "in short" }, { "to make a long story short", "in short" },
			{ "at the end of the day", "when all is said and done" },
			{ "from now on", "from this day forward" },
			{ "once in a while", "now and then" }, { "every now and then", "now and then" },
			{ "most of the time", "most often" },
			{ "the whole time", "the entire while" }, { "right away", "at once" },
			{ "as soon as possible", "with all due haste" },
			{ "little by little", "bit by bit" }, { "step by step", "bit by bit" },
			{ "piece of cake", "no trouble at all" }, { "easy as pie", "simple as can be" },
			{ "hard as a rock", "hard as stone" }, { "once upon a time", "long ago in days past" },
			{ "the whole thing", "the whole of it" }, { "the whole world", "all the world" },
			{ "the best", "the finest" },
			{ "thank goodness", "thank the Light" }, { "thank god", "thank the Light" },
			{ "oh my god", "by the Light" }, { "oh my goodness", "by the Light" },
			{ "for goodness sake", "for the Light's sake" }, { "good grief", "by the Light" },
			{ "gut feeling", "a feeling in my bones" }, { "sixth sense", "a knight's instinct" },
			{ "rule of thumb", "a good rule" }, { "hit the nail on the head", "struck it true" },
			{ "break a leg", "good luck" }, { "cross your fingers", "keep your fingers crossed" },
			{ "knock on wood", "touch iron for luck" },
			{ "better safe than sorry", "better cautious than sorry" },
			{ "actions speak louder than words", "deeds count more than words" },
			{ "where there's a will there's a way", "a steadfast heart finds a way" },
			{ "when in rome", "when among strangers, do as they do" },
			{ "out of the blue", "without warning" }, { "one more time", "once again" },
			{ "lots of", { light = "lots of", heavy = "a great many" } },
			{ "a lot of", { light = "a lot of", heavy = "a great many" } },
		},

		-- ===================================================================
		-- GUARDS -- single ambiguous words, resolved by immediate neighbor. Left untouched
		-- whenever the neighbor doesn't resolve it, rather than guessing with a catch-all.
		-- ===================================================================
		guards = {
			{ word = "right", to = "correct", after = { "is", "are", "was", "were" } },
			{ word = "like", to = "fancy", before = { "that", "this", "it" } },
			{ word = "back", to = "returned", after = { "am", "is", "are", "was", "were" } },
			{ word = "run", to = "oversee", before = { "the", "this", "that" } },
			{ word = "pull", to = "draw their attention to", before = { "the", "it", "them" } },
			{ word = "roll", to = "cast lots", after = { "will", "just" } },
			{ word = "drop", to = "relinquish", before = { "it", "that" } },
			{ word = "stack", to = "gather close", before = { "up", "on" } },
			{ word = "split", to = "divide the spoils", before = { "loot", "it" } },
			{ word = "wipe", to = "fall in defeat", after = { "we" } },
			{ word = "kite", to = "lure about", before = { "it", "them" } },
			{ word = "mark", to = "signal", before = { "it", "them", "the" } },
			{ word = "sap", to = "render senseless", before = { "it", "them" } },
			{ word = "check", to = "inspect", before = { "it", "this", "that" } },
			{ word = "need", to = "require", before = { "it", "that", "this" } },
			{ word = "pass", to = "forgo", before = { "it", "that", "on" } },
			{ word = "focus", to = "fix your aim upon", before = { "it", "them", "target" } },
			{ word = "spot", to = "catch sight of", after = { "i", "you", "we" } },
			{ word = "cover", to = "give covering fire for", before = { "me", "him", "her", "them" } },
			{ word = "hold", to = "stand firm at", before = { "the", "this", "position", "line" } },
			{ word = "call", to = "summon", before = { "them", "him", "her", "the", "a", "an", "your", "his", "their", "our" } },
			{ word = "order", to = "command", after = { "i", "we" } },
			{ word = "mind", to = "have a care about", before = { "your", "yourself" } },
			{ word = "spare", to = "grant", before = { "a", "me", "us" } },

			-- leave: depart only when it clearly means going away (never "leave it/my sword")
			{ word = "leave", to = "depart", before = { "here", "now", "soon", "early", "tomorrow", "tonight", "without", "for", "at" } },
			{ word = "leaves", to = "departs", before = { "here", "now", "soon", "early", "tomorrow", "tonight", "without", "for", "at" } },
			{ word = "leaving", to = "departing", before = { "here", "now", "soon", "early", "tomorrow", "tonight", "without", "for", "at" } },
			{ word = "left", to = "departed", before = { "here", "early", "without", "for", "already" }, after = { "i", "we", "they", "he", "she", "you" } },
			{ word = "leave", to = "depart", atEnd = true, after = { "to", "will", "shall", "must", "may", "can", "should", "would", "not" } },

			-- run (movement senses only; "run away" and "run a dungeon" are handled elsewhere)
			{ word = "run", to = "make haste", before = { "to", "back", "ahead", "across", "through", "past" } },
			{ word = "ran", to = "made haste", before = { "to", "back", "ahead", "across", "through", "past" } },
			{ word = "run", to = "flee", atEnd = true, after = { "to", "will", "shall", "must", "should", "would", "cannot", "not" } },

			-- verbs with a noun twin, swapped only when an object or modal makes the verb sense clear
			{ word = "need", to = { light = "need", heavy = "require" }, before = { "a", "an", "some", "more", "your", "my", "help", "aid", "mana", "you", "him", "her", "them", "us", "all", "any", "another", "the" } },
			{ word = "needs", to = { light = "needs", heavy = "requires" }, before = { "a", "an", "some", "more", "your", "my", "help", "aid", "mana", "you", "him", "her", "them", "us", "all", "any", "another", "the" } },
			{ word = "use", to = { light = "use", heavy = "employ" }, before = { "the", "your", "my", "his", "her", "their", "our", "them", "it", "these", "those", "a", "an" } },
			{ word = "uses", to = { light = "uses", heavy = "employs" }, before = { "the", "your", "my", "his", "her", "their", "our", "them", "it", "these", "those", "a", "an" } },
			{ word = "using", to = { light = "using", heavy = "employing" }, before = { "the", "your", "my", "his", "her", "their", "our", "them", "it", "these", "those", "a", "an" } },
			{ word = "cast", to = { light = "cast", heavy = "weave" }, before = { "a", "an", "the", "your", "my", "spell", "spells" }, after = { "will", "shall", "can", "could", "to", "must", "should", "would", "may", "not", "cannot" } },
			{ word = "casting", to = { light = "casting", heavy = "weaving" }, before = { "a", "an", "the", "your", "my", "spell", "spells" } },
			{ word = "casts", to = { light = "casts", heavy = "weaves" }, before = { "a", "an", "the", "your", "my", "spell", "spells" } },
			{ word = "drink", to = { light = "drink", heavy = "quaff" }, after = { "will", "shall", "to", "can", "should", "would", "may", "must", "we", "i", "you", "they" } },
			{ word = "drinks", to = { light = "drinks", heavy = "quaffs" }, after = { "he", "she", "who" } },
			{ word = "drinking", to = { light = "drinking", heavy = "quaffing" }, after = { "am", "are", "is", "was", "were", "been" } },
			{ word = "drank", to = { light = "drank", heavy = "quaffed" }, after = { "i", "we", "you", "they", "he", "she" } },
			{ word = "eat", to = "break bread", atEnd = true },
			{ word = "eat", to = "break bread", before = { "now", "soon", "first", "later", "tonight", "together", "here", "at", "before", "after" } },
			{ word = "ate", to = "broke bread", before = { "now", "first", "together", "here", "at", "before", "after" } },
			{ word = "eating", to = "breaking bread", before = { "now", "together", "here", "at", "before", "after" } },
			{ word = "watch", to = { light = "watch", heavy = "keep watch over" }, before = { "the", "my", "your", "his", "her", "their", "our", "them", "him", "it", "us", "me", "you" } },
			{ word = "watching", to = { light = "watching", heavy = "keeping watch over" }, before = { "the", "my", "your", "his", "her", "their", "our", "them", "him", "it", "us", "me", "you" } },
			{ word = "weapon", to = "steel", after = { "my", "your", "his", "her", "their", "our" } },
			{ word = "town", to = "city", after = { "the", "a", "this", "that", "our", "my", "your", "every", "whole", "entire", "another", "any", "old" } },
			{ word = "bad", to = "ill", before = { "news", "luck", "omen", "omens", "tidings" } },

			-- The shared Lexicon's own gaming-slang normalization pass (ns.Azerothize) runs
			-- before this voice's own semantics.verbs ever sees the text, and it already
			-- renames "mount"/"mounts"/"mounted" -> "steed"/"steeds"/"astride" and bare
			-- "loot" -> "spoils" as flavor nouns, so this voice's own mount/loot verb entries
			-- above never get a chance to fire on those forms ("I will mount my horse." comes
			-- out "I will steed my steed." before it even reaches our rules). These guards
			-- catch the verb-context occurrence by its neighbor (a modal/subject pronoun
			-- immediately before it, never seen before a genuine noun use of the word) and
			-- restore the verb reading, letting whatever object already follows (a pronoun, a
			-- full noun phrase, or nothing) attach exactly as it would have to the real verb.
			{ word = "steed", to = "mount", after = { "will", "shall" } },
			{ word = "steeds", to = "mounts", after = { "he", "she", "it" } },
			{ word = "astride", to = "mounted", after = { "i", "you", "he", "she", "it", "we", "they" } },
			{ word = "spoils", to = "loot", after = { "i", "you", "we", "they", "will", "shall", "to" } },

			-- Same upstream-collision shape, but for "carried": the shared Lexicon's own
			-- "carry" -> "bear the burden for" (obj = true) handles present tense fine, but its
			-- separate "carried" -> "bore the burden" entry has no connecting preposition and
			-- no obj = true, so a trailing object runs straight into the bare noun ("I carried
			-- the bags." -> "I bore the burden the packs."). A noun phrase or pronoun object
			-- immediately after "burden" with nothing in between is otherwise vanishingly rare
			-- in ordinary English, so this is a safe signal to splice "for" back in.
			{ word = "burden", to = "burden for", before = {
				"the", "a", "an", "my", "your", "his", "her", "their", "our", "its",
				"this", "that", "these", "those", "him", "them", "me", "us", "you", "it",
			} },

			-- "hard" is adjective ("a hard task") and adverb ("fight hard") alike; only the
			-- old modifier swap to "difficult" worked for the former ("I shall labor difficult."
			-- for "I will work hard." is ungrammatical). Only swap it ahead of a noun that makes
			-- the adjective reading unambiguous; leave the adverbial use as plain "hard", which
			-- already reads fine untouched ("strike hard", "try hard").
			{ word = "hard", to = "difficult", before = {
				"task", "time", "times", "day", "days", "fight", "battle", "choice", "decision",
				"life", "truth", "year", "week", "road", "path", "journey", "question", "problem",
				"situation", "part", "thing", "way", "work",
			} },

			-- "work" moved here from the old unconditioned phrase swap (it clashed with the
			-- root = "work" verb entry above: "I work." came out "I duty." since this fired
			-- first as a bare noun swap). Only swap the clear noun use (preceded by a
			-- possessive/determiner/intensifying adjective, or "at"), leaving bare subject+verb
			-- "I work"/"I will work"/"I worked" alone so the verb rule above gets a turn.
			{ word = "work", to = "duty", chance = 0.5, after = {
				"my", "your", "his", "her", "our", "their", "its", "this", "that",
				"hard", "good", "nice", "fine", "great", "much", "at", "such", "some", "more", "less",
			} },
		},
	},

	-- ===================================================================
	-- SYNTAX -- clause / sentence-structure reshaping. Courtly hedges and archaic shall/ought
	-- substitutions, tightened at "heavy" to clipped guardsman imperatives.
	-- ===================================================================
	syntax = {
		{ pattern = "^Thanks for (.+)", replace = "Cheers for %1" },
		{ pattern = "^Thank you for (.+)", replace = "Cheers for %1" },
		{ pattern = "^I am going to (.+)", replace = "I intend to %1", minLevel = "heavy" },
		{ pattern = "^I think (.+)", replace = "I believe %1", chance = 0.5 },
		{ pattern = "^I guess (.+)", replace = "I daresay %1", chance = 0.4 },
		{ pattern = "^I suppose (.+)", replace = "I daresay %1", chance = 0.3 },
		{ pattern = "^I do not know (.+)", replace = "I could not say %1" },
		{ pattern = "^do you know (.+)%?$", replace = "do you know %1, friend?", sentenceType = "question", chance = 0.08 },
		{ pattern = "^do you want to (.+)%?$", replace = "would you care to %1?", sentenceType = "question" },
		{ pattern = "^do you want (.+)%?$", replace = "would you care for %1?", sentenceType = "question", chance = 0.5 },
		{ pattern = "^would you like to (.+)%?$", replace = "would you care to %1?", sentenceType = "question" },
		{ pattern = "^would you like (.+)%?$", replace = "would you care for %1?", sentenceType = "question", chance = 0.5 },
		{ pattern = "^can you (.+)%?$", replace = "might you %1?", sentenceType = "question" },
		{ pattern = "^could you (.+)%?$", replace = "might you %1?", sentenceType = "question" },
		{ pattern = "^will you (.+)%?$", replace = "will you %1, friend?", sentenceType = "question", chance = 0.08 },
		{ pattern = "^are you (.+)%?$", replace = "are you %1, friend?", sentenceType = "question", chance = 0.05 },
		{ pattern = "^why don't we (.+)%?$", replace = "why do we not %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^why don't you (.+)%?$", replace = "why do you not %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^what do you think about (.+)%?$", replace = "what say you of %1?", sentenceType = "question" },
		{ pattern = "^how about we (.+)%?$", replace = "how say you we %1?", sentenceType = "suggestive" },
		{ pattern = "^how about (.+)%?$", replace = "how about %1, friend?", sentenceType = "suggestive", chance = 0.08 },
		{ pattern = "^maybe we should (.+)", replace = "perhaps we ought to %1", sentenceType = "suggestive", chance = 0.4 },
		{ pattern = "^we should (.+)", replace = "we ought to %1", sentenceType = "suggestive", chance = 0.3 },
		{ pattern = "^you should (.+)", replace = "you ought to %1", sentenceType = "suggestive", chance = 0.3 },
		{ pattern = "^let us (.+)", replace = "let us %1, friend", sentenceType = "suggestive", chance = 0.08 },
		{ pattern = "^please (.+)", replace = "%1, please", sentenceType = "imperative", chance = 0.3 },
		{ pattern = "^can you please (.+)%?$", replace = "could you %1, please?", sentenceType = "question" },
		{ pattern = "^go (.+)!$", replace = "onward, %1!", sentenceType = "exclamation", chance = 0.4 },
		{ pattern = "^stop (.+)!$", replace = "halt, %1!", sentenceType = "exclamation", chance = 0.4 },
		{ pattern = "^look out!?$", replace = "have a care!", sentenceType = "exclamation" },
		{ pattern = "^watch out!?$", replace = "have a care!", sentenceType = "exclamation" },
		{ pattern = "^if you (.+), I will (.+)", replace = "if you %1, I will %2", minLevel = "heavy" },
		{ pattern = "^even if (.+)", replace = "even if %1, come what may", chance = 0.3 },
		{ pattern = "^unless (.+)", replace = "unless %1, mind you", chance = 0.3 },
		{ pattern = "^kind of (.+)", replace = "somewhat %1", chance = 0.4 },
		{ pattern = "^sort of (.+)", replace = "somewhat %1", chance = 0.4 },
		{ pattern = "^this is ridiculous", replace = "this is utter madness", chance = 0.5 },
		{ pattern = "^this is unfair", replace = "this is scarcely fair", chance = 0.5 },
		{ pattern = "^in the morning", replace = "come morning", chance = 0.3 },
		{ pattern = "^at night", replace = "come nightfall", chance = 0.3 },
		{ pattern = "^right now, (.+)", replace = "at once, %1" },
		{ pattern = "^focus the healer!?$", replace = "fix your aim upon the healer!", sentenceType = "imperative" },
		{ pattern = "^save your cooldowns", replace = "hold your strength in reserve", chance = 0.4 },
		{ pattern = "^we need a shield%-bearer", replace = "we have need of a shield-bearer", minLevel = "heavy", chance = 0.4 },
		{ pattern = "^we need a healer", replace = "we have need of a healer", minLevel = "heavy", chance = 0.4 },
		{ pattern = "^does anyone need (.+)%?$", replace = "does anyone require %1?", sentenceType = "question" },
	},

	-- ===================================================================
	-- PHONOLOGY -- deliberately thin. Humans speak plain Common in this addon, not a dialect
	-- with systematic sound-shifts, so there's nothing honest to put here.
	-- ===================================================================
	phonology = {
		rules = {},
		exclude = {},
	},

	-- ===================================================================
	-- CADENCE -- courtly speech is measured, not clipped; Humans keep "please"/"kindly" rather
	-- than stripping softeners the way a blunter race would.
	-- ===================================================================
	cadence = {
		stripSofteners = {},
		punctuation = {
			stripTrailingFiller = { "you know%??$", "right%??$", "okay%??$" },
			exclamationChance = 0.15,
		},
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (migrated from the old voice's "everyday" table,
	-- which leaned heavily on E.Everyday's shared trigger groups) and cooldown-gated flavor.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = {
				mode = "replace",
				triggers = { "hi", "hello", "hiya", "hey", "yo", "howdy", "greetings", "hail", "ho", "well met", "hello there", "hi there", "hey there", "hey everyone", "hello everyone", "hi all", "hi guys", "hey guys", "hello all" },
				phrases = { "Hey there", "Hello there", "Hi, friend", "Well met", "Hey, good to see you", "Hello, friend", "Hi there, how goes it", "Hey, friend", "Well met, friend", "Hello, good to see you", "Evening, friend", "Hey, what's the word" },
			},
			parting = {
				mode = "replace",
				triggers = { "bye", "goodbye", "farewell", "see you later", "see you", "until next time", "cya", "bye bye", "later", "see ya", "see you soon", "see you tomorrow", "take care", "anon", "see you around", "catch you later", "see you later, bye", "bye, see you later", "talk later", "ttyl" },
				phrases = { "See you later", "Take care of yourself", "Safe travels, friend", "Bye for now", "Until next time", "Light keep you", "Take care out there", "See you around", "Watch your back out there", "Till we meet again", "Stay safe, friend", "Farewell, friend", "Mind the road, friend", "Catch you later" },
			},
			morningGreeting = {
				mode = "replace",
				triggers = { "good morning", "good day", "morning", "gm", "morning all", "good morning everyone" },
				phrases = { "Good morning, friend", "Morning", "Good morning, hope you slept well", "Morning, friend, fine day for it", "Good morning, did you sleep well", "Morning, all", "A fine morning to you", "Good morning, good to see you", "Morning, ready for the day" },
			},
			eveningGreeting = {
				mode = "replace",
				triggers = { "good evening", "good afternoon", "evening", "afternoon", "good evening everyone" },
				phrases = { "Good evening, friend", "Evening", "Good afternoon, friend", "Good evening, good to see you", "Evening, all", "Afternoon, friend", "Good evening, how was your day", "A good evening to you" },
			},
			nightGreeting = {
				mode = "replace",
				triggers = { "good night", "night", "gn", "night all", "goodnight", "nighty night", "sleep well", "nite", "night night" },
				phrases = { "Good night, friend", "Night, sleep well", "Good night, see you tomorrow", "Rest well, friend", "Sleep tight", "Good night, the Light keep you", "Night, get some rest", "Good night, all", "Sleep well, see you in the morning" },
			},
			smalltalk = {
				mode = "replace",
				triggers = { "what news", "how fare you", "what's up", "what is up", "whats up", "how are you", "how are you today", "how are you doing", "how's it going", "hows it going", "sup" },
				phrases = { "What news", "What word from the city", "How goes it", "What tidings do you carry", "I am well, and you", "Quite well, thank you", "The Light keeps me, and you", "I fare well, friend" },
			},
			pleasedToMeet = {
				mode = "replace",
				triggers = { "nice to meet you", "pleased to meet you" },
				phrases = { "Well met, friend", "A pleasure to make your acquaintance", "An honor, friend", "Good to meet you", "Welcome, friend" },
			},
			agreement = {
				mode = "replace",
				triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed", "i agree", "agreed", "me too", "same", "same here", "exactly", "true", "right", "good point", "i think so too", "sounds good", "fair enough" },
				phrases = { "Aye", "Yes", "Aye, friend", "I agree", "Same here", "Me too", "Fair point", "That's right", "Exactly", "You're right about that", "Sounds good to me", "Couldn't agree more" },
			},
			disagreement = {
				mode = "replace",
				triggers = { "no", "nope", "nah", "i disagree", "disagree", "not really", "i don't think so", "i do not think so", "don't think so", "not so", "i doubt it", "wrong" },
				phrases = { "No", "I don't think so", "I don't agree", "Not so", "I see it differently", "That's not how I see it", "I'd say no", "I doubt it", "That's not right", "Afraid not", "I can't agree with that" },
			},
			acknowledge = {
				mode = "replace",
				triggers = { "okay", "ok", "alright", "all right", "very well" },
				phrases = { "All right", "Fair enough", "Sounds good", "Okay, then", "Understood", "Got it", "As you say" },
			},
			praise = {
				mode = "replace",
				triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" },
				phrases = { "That's good", "Well, that's fine", "By the Light, that's good", "That's great", "Not bad at all", "Now that's something" },
			},
			laugh = {
				mode = "replace",
				triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" },
				phrases = { "Ha", "Ha ha", "*laughs heartily*", "Well said" },
			},
			warning = {
				mode = "replace",
				triggers = { "careful", "watch out", "be careful", "look out", "incoming", "inc", "they approach" },
				phrases = { "Have a care", "Careful, friend", "Mind yourself", "Incoming", "Enemies approach", "They come" },
			},
			behindYou = {
				mode = "replace",
				triggers = { "behind you" },
				phrases = { "Behind you, friend" },
			},
			heal = {
				mode = "replace",
				triggers = { "heal me", "need healing", "need heals", "need a heal" },
				phrases = { "I need the Light's mercy, heal me", "Healer, to me", "I am wounded, mend me" },
			},
			resources = {
				mode = "replace",
				triggers = { "need mana", "out of mana", "oom", "low on mana" },
				phrases = { "My reserves run dry", "I need a moment for mana", "Out of mana" },
			},
			waiting = {
				mode = "replace",
				-- the global lexicon normalizes brb/bbl/bbs/afk to these neutral phrases before this
				-- voice ever sees the remark, so all of them must be listed as triggers too.
				triggers = {
					"wait", "hold on", "one moment", "hang on", "wait for me", "one sec", "give me a sec",
					"brb", "bbl", "bbs", "afk",
					"back shortly", "back in a moment", "back later", "back soon",
					"i will return shortly", "i will return later", "i will return soon",
					"away for a moment", "stepping away a moment", "stepping away", "away from my post",
				},
				phrases = { "Hold on a moment", "Wait, friend", "One moment, please", "A moment, I'll be right back", "Back in a moment", "I'll be back shortly", "Away from my post a moment", "Stepping away for a bit" },
			},
			backNow = {
				mode = "replace",
				triggers = { "i am back", "back now" },
				phrases = { "I have returned", "Back at my post" },
			},
			victory = {
				mode = "replace",
				triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight", "wp" },
				phrases = { "Well fought", "Honor to you", "Stormwind would be proud", "Bravely done" },
			},
			yourWelcome = {
				mode = "replace",
				triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries", "yw", "np", "anytime", "any time", "my pleasure", "don't mention it", "not at all", "happy to help" },
				phrases = { "You're welcome", "Think nothing of it", "Any time, friend", "Happy to help", "Glad to help", "Don't mention it", "No trouble at all", "It was no trouble", "Anytime", "My pleasure", "Glad I could help", "Of course, friend" },
			},
			idk = {
				mode = "replace",
				triggers = { "i do not know", "i don't know", "no idea", "not sure" },
				phrases = { "I could not say", "I do not know", "The Light only knows" },
			},
			maybe = {
				mode = "replace",
				triggers = { "maybe", "perhaps" },
				phrases = { "Perhaps", "It may be so", "Possibly" },
			},
			ofcourse = {
				mode = "replace",
				triggers = { "of course", "sure", "certainly" },
				phrases = { "Of course", "Certainly", "Without question" },
			},
			noway = {
				mode = "replace",
				triggers = { "no way" },
				phrases = { "Surely not", "Never" },
			},
			really = {
				mode = "replace",
				triggers = { "really", "seriously" },
				phrases = { "Truly?", "Is that so?", "You jest" },
			},
			wow = {
				mode = "replace",
				triggers = { "wow", "whoa", "woah", "omg", "by the ancestors", "by the spirits", "great spirits" },
				phrases = { "By the Light", "Light preserve us", "Heavens", "Remarkable" },
			},
			damn = {
				mode = "replace",
				triggers = { "damn", "dammit", "ugh", "bah", "curse it" },
				phrases = { "Blast", "Curse it", "Light give me patience" },
			},
			ohno = {
				mode = "replace",
				triggers = { "oh no", "uh oh" },
				phrases = { "Oh no", "Light help us", "That is ill news" },
			},
			stop = {
				mode = "replace",
				triggers = { "stop", "halt" },
				phrases = { "Halt", "Hold there", "Stay your hand" },
			},
			go = {
				mode = "replace",
				triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" },
				phrases = { "Onward", "Let us go", "Make haste", "With me" },
			},
			battlecry = {
				mode = "replace",
				triggers = { "attack", "kill it", "get them", "let's fight", "to battle", "fight" },
				phrases = { "For Stormwind", "Charge", "Have at them", "For the Alliance", "To battle", "Let us fight", "Steel yourselves" },
			},
			retreat = {
				mode = "replace",
				triggers = { "run", "flee", "run away", "get out" },
				phrases = { "Fall back", "Retreat", "Run" },
			},
			whatever = {
				mode = "replace",
				triggers = { "whatever", "i don't care", "i do not care" },
				phrases = { "As you like", "It matters not to me" },
			},
			politeRequest = {
				mode = "replace",
				triggers = { "please", "i beg you", "pretty please" },
				phrases = { "Please", "Please, friend", "If you could", "Would you, please", "I'd appreciate it" },
			},
			help = {
				mode = "replace",
				triggers = { "help", "help me" },
				phrases = { "Help", "I need aid", "To me, friends" },
			},
			readyCheck = {
				mode = "replace",
				triggers = { "i'm ready", "i am ready", "are we ready", "ready check" },
				phrases = { "Ready", "I stand ready", "At your command" },
			},
			where = {
				mode = "replace",
				triggers = { "where are you", "where is everyone", "where are you all" },
				phrases = { "Where are you, friend?", "Where has everyone gone?" },
			},
			follow = {
				mode = "replace",
				triggers = { "follow me" },
				phrases = { "Follow me", "With me, friends", "This way" },
			},
			omw = {
				mode = "replace",
				triggers = { "on my way", "on the way", "omw" },
				phrases = { "On my way", "I am coming", "I ride to you" },
			},
			apology = {
				mode = "replace",
				triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "sry", "so sorry", "i'm so sorry", "sorry, my bad", "sorry about that", "sorry for that", "sorry guys", "my fault", "oops", "whoops", "pardon me", "excuse me" },
				phrases = { "Sorry about that", "I'm sorry", "My mistake", "Sorry, friend", "That was my fault", "My bad", "I'm sorry, I didn't mean that", "Sorry, that's on me", "I apologize", "Forgive me, I slipped", "Sorry, won't happen again", "Sorry, I got that wrong" },
			},
			welcomeBack = {
				mode = "replace",
				triggers = { "welcome back", "wb" },
				phrases = { "Welcome back, friend", "Good to have you back", "Welcome back, we missed you", "Good to see you again", "There you are, welcome back", "Glad you're back", "Welcome back, friend, pull up a chair" },
			},
			welcome = {
				mode = "replace",
				triggers = { "welcome", "welcome everyone", "welcome all", "welcome aboard" },
				phrases = { "Welcome", "Welcome, friend", "Welcome, make yourself at home", "Glad to have you here", "Welcome, come on in", "Good to have you with us", "Welcome, pull up a chair", "Welcome, friend, glad you came" },
			},
			thanks = {
				mode = "replace",
				triggers = { "thanks", "thank you", "many thanks", "thx", "ty", "thankyou", "tysm", "tyvm", "thanks a lot for the help", "thanks for the help everyone", "thank you for the help", "thank you for your help", "thanks a lot", "thank you so much", "thanks so much", "thank you very much", "thanks for the help", "thanks for your help", "thanks everyone", "thanks all", "thanks a bunch", "cheers", "much appreciated", "thank you all" },
				phrases = { "Thanks", "Thank you, friend", "Thanks, I appreciate it", "Thanks a lot, friend", "I owe you one", "Much appreciated", "Thank you, that means a lot", "Thanks, you've been a great help", "I'm grateful, friend", "Thanks for that", "Thanks, I won't forget it", "Thank you kindly" },
			},
			congrats = {
				mode = "replace",
				triggers = { "congratulations", "congrats", "gz", "grats", "gratz", "well deserved", "congratulations on the win", "congrats on the win", "gz on the win", "grats on the win", "nice one" },
				phrases = { "Congratulations", "Well done, friend", "Good on you", "Congratulations, you earned it", "Great work, friend", "Well deserved", "Nice work, congratulations", "That's a fine win", "Well done, I'm proud of you", "Congratulations, that's great news", "Good for you, friend", "You earned that one" },
			},
			goodluck = {
				mode = "replace",
				triggers = { "good luck", "good fortune", "gl", "gl hf", "good luck everyone", "good luck all", "good luck everybody", "good luck to you", "best of luck", "good luck out there", "good luck and have fun", "good luck and good fortune", "good fortune, and may your blades stay keen", "good fortune, and may your blades remain keen", "good fortune and good fighting" },
				phrases = { "Good luck", "Good luck, friend", "Best of luck", "Light be with you", "Good luck out there", "May fortune favor you", "Good luck, you'll do fine", "Good fortune, friend", "Watch yourself out there, and good luck", "Good luck, we're counting on you", "Good luck, go get them", "Luck be with you" },
			},
			gtg = {
				mode = "replace",
				triggers = { "i must be off", "i have to go", "gotta go", "i must go", "gtg" },
				phrases = { "I must take my leave", "Duty calls, I must go", "I must be off" },
			},
			why = {
				mode = "replace",
				triggers = { "why", "why not", "but why" },
				phrases = { "Why?", "And why is that?", "For what reason?" },
			},
			what = {
				mode = "replace",
				triggers = { "what", "what now", "what happened", "what is it" },
				phrases = { "What is it?", "What now?", "What has happened?" },
			},
			howLong = {
				mode = "replace",
				triggers = { "how long", "how much longer", "how long will this take" },
				phrases = { "How long?", "How much longer must we wait?" },
			},
			who = {
				mode = "replace",
				triggers = { "who", "who is that", "who was that", "who are you" },
				phrases = { "Who goes there?", "And who might you be?" },
			},
			anyone = {
				mode = "replace",
				triggers = { "anyone", "anybody", "anyone there", "anybody there" },
				phrases = { "Is anyone there?", "Anyone about?" },
			},
			annoyed = {
				mode = "prefix",
				triggers = { "ugh", "argh", "grr" },
				phrases = { "Ugh,", "Honestly," },
			},
			flavorCloser = {
				mode = "suffix",
				sentenceTypes = { exclamation = true },
				requiresCombatVerb = true,
				combatPattern = "fight",
				phrases = { "For the Alliance!", "For Stormwind!", "Hold the line!", "By the Light!" },
			},
		},
	},
})
