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
		levels = {
			light = { densityCap = 0.30, randomFlavorChance = 0 },
			heavy = { densityCap = 0.55, randomFlavorChance = 0.05 },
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
			{ root = "walk", to = "stride", regular = true, forms = { ed = "strode" } },
			{ root = "climb", to = "scale", regular = true },
			{ root = "jump", to = "leap", sourceForms = { s = "jumps", ing = "jumping", ed = "jumped" }, forms = { ed = "leapt" } },
			{ root = "move", to = "advance", regular = true },
			{ root = "follow", to = "attend", regular = true },
			{ root = "wait", to = "abide", regular = true },
			{ root = "stop", to = "halt", regular = true },
			{ root = "leave", to = "take my leave", sourceForms = { s = "leaves", ing = "leaving", ed = "left" }, forms = { s = "takes my leave", ing = "taking my leave", ed = "took my leave" } },
			{ root = "arrive", to = "arrive", regular = true },
			{ root = "return", to = "return", regular = true },
			{ root = "enter", to = "pass within", regular = true, forms = { s = "passes within", ing = "passing within", ed = "passed within" } },
			{ root = "hide", to = "take cover", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "takes cover", ing = "taking cover", ed = "took cover" } },
			{ root = "sneak", to = "slip past unseen", regular = true, forms = { s = "slips past unseen", ing = "slipping past unseen", ed = "slipped past unseen" } },
			{ root = "mount", to = "mount my steed", regular = true, forms = { s = "mounts my steed", ing = "mounting my steed", ed = "mounted" } },
			{ root = "dismount", to = "step down from the saddle", regular = true, forms = { s = "steps down from the saddle", ing = "stepping down from the saddle", ed = "stepped down from the saddle" } },
			{ root = "swim", to = "swim", regular = true },
			{ root = "fly", to = "take wing", sourceForms = { s = "flies", ing = "flying", ed = "flew" }, forms = { s = "takes wing", ing = "taking wing", ed = "took wing" } },
			{ root = "turn", to = "turn", regular = true },
			{ root = "lead", to = "lead the way for", obj = true, sourceForms = { s = "leads", ing = "leading", ed = "led" }, forms = { s = "leads the way for", ing = "leading the way for", ed = "led the way for" } },

			-- combat
			{ root = "fight", to = "fight", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "does battle", ing = "doing battle", ed = "did battle" } },
			{ root = "attack", to = "strike", regular = true },
			{ root = "kill", to = "slay", regular = true, forms = { s = "slays", ing = "slaying", ed = "slew" } },
			{ root = "die", to = "fall", regular = true, forms = { s = "falls", ing = "falling", ed = "fell" } },
			{ root = "block", to = "turn aside the blow from", obj = true, regular = true, forms = { s = "turns aside the blow from", ing = "turning aside the blow from", ed = "turned aside the blow from" } },
			{ root = "dodge", to = "sidestep", regular = true },
			{ root = "parry", to = "turn the blade from", obj = true, regular = true, forms = { s = "turns the blade from", ing = "turning the blade from", ed = "turned the blade from" } },
			{ root = "charge", to = "charge", regular = true },
			{ root = "retreat", to = "fall back", regular = true, forms = { s = "falls back", ing = "falling back", ed = "fell back" } },
			{ root = "defend", to = "ward", regular = true },
			{ root = "shoot", to = "loose an arrow at", obj = true, sourceForms = { s = "shoots", ing = "shooting", ed = "shot" }, forms = { s = "looses an arrow at", ing = "loosing an arrow at", ed = "loosed an arrow at" } },
			{ root = "throw", to = "hurl", sourceForms = { s = "throws", ing = "throwing", ed = "threw" }, regular = true },
			{ root = "hit", to = "strike", sourceForms = { s = "hits", ing = "hitting", ed = "hit" }, forms = { s = "strikes", ing = "striking", ed = "struck" } },
			{ root = "punch", to = "deliver a fist to", obj = true, regular = true, forms = { s = "delivers a fist to", ing = "delivering a fist to", ed = "delivered a fist to" } },
			{ root = "smash", to = "shatter", regular = true },
			{ root = "crush", to = "grind down", regular = true, forms = { ed = "ground down" } },
			{ root = "stab", to = "run through", regular = true, forms = { s = "runs through", ing = "running through", ed = "ran through" } },
			{ root = "ambush", to = "lay in wait for", obj = true, regular = true, forms = { s = "lays in wait for", ing = "laying in wait for", ed = "laid in wait for" } },
			{ root = "surrender", to = "yield", regular = true },
			{ root = "win", to = "carry the day against", obj = true, sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = "carries the day against", ing = "carrying the day against", ed = "carried the day against" } },
			{ root = "lose", to = "suffer defeat", sourceForms = { s = "loses", ing = "losing", ed = "lost" }, forms = { s = "suffers defeat", ing = "suffering defeat", ed = "suffered defeat" } },
			{ root = "provoke", to = "provoke", regular = true }, -- shared Lexicon normalizes taunt -> provoke upstream
			{ root = "silence", to = "quell", regular = true }, -- shared Lexicon normalizes interrupt -> silence upstream
			{ root = "revive", to = "revive", regular = true }, -- shared Lexicon normalizes rez/resurrect -> revive upstream
			{ root = "weaken", to = "weaken", regular = true },
			{ root = "explode", to = "burst", regular = true },

			-- healing / support
			{ root = "heal", to = "mend", regular = true },
			{ root = "cure", to = "remedy", regular = true },
			{ root = "bandage", to = "bind", regular = true, forms = { ed = "bound" } },
			{ root = "protect", to = "shield", regular = true },
			{ root = "rescue", to = "deliver", regular = true },
			{ root = "save", to = "preserve", regular = true },
			{ root = "comfort", to = "give comfort to", obj = true, regular = true, forms = { s = "gives comfort to", ing = "giving comfort to", ed = "gave comfort to" } },
			{ root = "calm", to = "soothe", regular = true },
			{ root = "rest", to = "take my rest", regular = true, forms = { s = "takes my rest", ing = "taking my rest", ed = "took my rest" } },

			-- social
			{ root = "talk", to = "speak", regular = true },
			{ root = "chat", to = "converse", regular = true },
			{ root = "say", to = { light = "say", heavy = "declare" }, sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = { light = "says", heavy = "declares" }, ing = { light = "saying", heavy = "declaring" }, ed = { light = "said", heavy = "declared" } } },
			{ root = "tell", to = { light = "tell", heavy = "inform" }, sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = { light = "tells", heavy = "informs" }, ing = { light = "telling", heavy = "informing" }, ed = { light = "told", heavy = "informed" } } },
			{ root = "ask", to = { light = "ask", heavy = "entreat" }, regular = true },
			{ root = "shout", to = "call out", regular = true, forms = { s = "calls out", ing = "calling out", ed = "called out" } },
			{ root = "whisper", to = "murmur", regular = true },
			{ root = "laugh", to = "laugh heartily", regular = true, forms = { s = "laughs heartily", ing = "laughing heartily", ed = "laughed heartily" } },
			{ root = "cry", to = "weep", sourceForms = { s = "cries", ing = "crying", ed = "cried" }, forms = { s = "weeps", ing = "weeping", ed = "wept" } },
			{ root = "smile", to = "offer a smile to", obj = true, regular = true, forms = { s = "offers a smile to", ing = "offering a smile to", ed = "offered a smile to" } },
			{ root = "greet", to = "greet", regular = true },
			{ root = "thank", to = "give thanks to", obj = true, regular = true, forms = { s = "gives thanks to", ing = "giving thanks to", ed = "gave thanks to" } },
			{ root = "apologize", to = "beg pardon", regular = true, forms = { s = "begs pardon", ing = "begging pardon", ed = "begged pardon" } },
			{ root = "warn", to = "give warning to", obj = true, regular = true, forms = { s = "gives warning to", ing = "giving warning to", ed = "gave warning to" } },
			{ root = "agree", to = "stand in agreement", regular = true, forms = { s = "stands in agreement", ing = "standing in agreement", ed = "stood in agreement" } },
			{ root = "disagree", to = "beg to differ", regular = true, forms = { s = "begs to differ", ing = "begging to differ", ed = "begged to differ" } },
			{ root = "argue", to = "dispute the matter with", obj = true, regular = true, forms = { s = "disputes the matter with", ing = "disputing the matter with", ed = "disputed the matter with" } },
			{ root = "joke", to = "jest", regular = true },
			{ root = "trust", to = "trust", regular = true },
			{ root = "promise", to = "vow", regular = true },
			{ root = "lie", to = "speak falsely", sourceForms = { s = "lies", ing = "lying", ed = "lied" }, forms = { s = "speaks falsely", ing = "speaking falsely", ed = "spoke falsely" } },
			{ root = "boast", to = "sing my own praises", regular = true, forms = { s = "sings my own praises", ing = "singing my own praises", ed = "sang my own praises" } },
			{ root = "complain", to = "voice my complaint", regular = true, forms = { s = "voices my complaint", ing = "voicing my complaint", ed = "voiced my complaint" } },
			{ root = "invite", to = "invite", regular = true }, -- shared Lexicon leaves invite as-is in some paths
			{ root = "welcome", to = "bid welcome", regular = true, forms = { s = "bids welcome", ing = "bidding welcome", ed = "bade welcome" } },
			{ root = "hug", to = "embrace", regular = true },
			{ root = "kiss", to = "kiss", regular = true },
			{ root = "wave", to = "offer a wave to", obj = true, regular = true, forms = { s = "offers a wave to", ing = "offering a wave to", ed = "offered a wave to" } },
			{ root = "remember", to = "recall", regular = true },
			{ root = "forget", to = "let slip my mind", sourceForms = { s = "forgets", ing = "forgetting", ed = "forgot" }, forms = { s = "lets slip my mind", ing = "letting slip my mind", ed = "let slip my mind" } },

			-- trade / crafting
			{ root = "buy", to = "purchase", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, regular = true },
			{ root = "sell", to = "sell", sourceForms = { s = "sells", ing = "selling", ed = "sold" } },
			{ root = "trade", to = "barter", regular = true },
			{ root = "mine", to = "delve for ore", regular = true, forms = { s = "delves for ore", ing = "delving for ore", ed = "delved for ore" } },
			{ root = "smith", to = "forge at the anvil", regular = true, forms = { s = "forges at the anvil", ing = "forging at the anvil", ed = "forged at the anvil" } },
			{ root = "forge", to = "forge", regular = true },
			{ root = "build", to = "raise", sourceForms = { s = "builds", ing = "building", ed = "built" }, regular = true },
			{ root = "repair", to = "set to rights", regular = true, forms = { s = "sets to rights", ing = "setting to rights", ed = "set to rights" } },
			{ root = "brew", to = "brew", regular = true },
			{ root = "cook", to = "prepare a meal for", obj = true, regular = true, forms = { s = "prepares a meal for", ing = "preparing a meal for", ed = "prepared a meal for" } },
			{ root = "collect", to = "gather up", regular = true, forms = { s = "gathers up", ing = "gathering up", ed = "gathered up" } },
			{ root = "carry", to = "bear", regular = true, forms = { s = "bears", ing = "bearing", ed = "bore" } },
			{ root = "lift", to = "hoist", regular = true },
			{ root = "pay", to = "render payment", sourceForms = { s = "pays", ing = "paying", ed = "paid" }, forms = { s = "renders payment", ing = "rendering payment", ed = "rendered payment" } },
			{ root = "cheat", to = "deal falsely", regular = true, forms = { s = "deals falsely", ing = "dealing falsely", ed = "dealt falsely" } },
			{ root = "steal", to = "pilfer", sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, regular = true },

			-- dungeon / raid callouts
			{ root = "gather", to = "rally", regular = true },
			{ root = "spread", to = "spread", sourceForms = { s = "spreads", ing = "spreading", ed = "spread" } },
			{ root = "position", to = "take up position", regular = true, forms = { s = "takes up position", ing = "taking up position", ed = "took up position" } },
			{ root = "loot", to = "claim the spoils", regular = true, forms = { s = "claims the spoils", ing = "claiming the spoils", ed = "claimed the spoils" } },
			{ root = "queue", to = "take my place in line", regular = true, forms = { s = "takes my place in line", ing = "taking my place in line", ed = "took my place in line" } },
			{ root = "interrupt", to = "cut them short", regular = true, forms = { s = "cuts them short", ing = "cutting them short", ed = "cut them short" } },
			{ root = "count", to = "count down", regular = true, forms = { s = "counts down", ing = "counting down", ed = "counted down" } },
			{ root = "signal", to = "give the signal to", obj = true, regular = true, forms = { s = "gives the signal to", ing = "giving the signal to", ed = "gave the signal to" } },

			-- miscellaneous useful
			{ root = "think", to = "deem", sourceForms = { s = "thinks", ing = "thinking", ed = "thought" }, regular = true },
			{ root = "know", to = "know", sourceForms = { s = "knows", ing = "knowing", ed = "knew" } },
			{ root = "believe", to = "believe", regular = true },
			{ root = "understand", to = "comprehend", sourceForms = { s = "understands", ing = "understanding", ed = "understood" }, regular = true },
			{ root = "learn", to = "come to know", regular = true, forms = { s = "comes to know", ing = "coming to know", ed = "came to know" } },
			{ root = "teach", to = "impart my knowledge of", obj = true, sourceForms = { s = "teaches", ing = "teaching", ed = "taught" }, forms = { s = "imparts knowledge of", ing = "imparting knowledge of", ed = "imparted knowledge of" } },
			{ root = "want", to = "desire", regular = true },
			{ root = "love", to = "hold dear", regular = true, forms = { s = "holds dear", ing = "holding dear", ed = "held dear" } },
			{ root = "hate", to = "despise", regular = true },
			{ root = "hope", to = "hope", regular = true },
			{ root = "try", to = "endeavor", sourceForms = { s = "tries", ing = "trying", ed = "tried" }, regular = true },
			{ root = "help", to = "aid", regular = true },
			{ root = "work", to = "labor", regular = true },
			{ root = "sing", to = "raise a song to", obj = true, sourceForms = { s = "sings", ing = "singing", ed = "sang" }, forms = { s = "raises a song to", ing = "raising a song to", ed = "raised a song to" } },
			{ root = "dance", to = "dance", regular = true },
			{ root = "sleep", to = "seek my bed", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "seeks my bed", ing = "seeking my bed", ed = "sought my bed" } },
			{ root = "wake", to = "rouse", sourceForms = { s = "wakes", ing = "waking", ed = "woke" }, regular = true },
			{ root = "see", to = "behold", sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = { ed = "beheld" } },
			{ root = "look", to = "gaze", regular = true },
			{ root = "find", to = "discover", sourceForms = { s = "finds", ing = "finding", ed = "found" }, regular = true },
			{ root = "start", to = "begin", regular = true, forms = { ed = "began" } },
			{ root = "finish", to = "conclude", regular = true },
			{ root = "worry", to = "trouble myself", sourceForms = { s = "worries", ing = "worrying", ed = "worried" }, forms = { s = "troubles myself", ing = "troubling myself", ed = "troubled myself" } },
			{ root = "decide", to = "resolve", regular = true },
			{ root = "plan", to = "devise a plan for", obj = true, regular = true, forms = { s = "devises a plan for", ing = "devising a plan for", ed = "devised a plan for" } },
			{ root = "change", to = "change", regular = true },
			{ root = "break", to = "break", sourceForms = { s = "breaks", ing = "breaking", ed = "broke" } },
			{ root = "fix", to = "set right", regular = true, forms = { s = "sets right", ing = "setting right", ed = "set right" } },
			{ root = "open", to = "open", regular = true },
			{ root = "close", to = "close", regular = true },
			{ root = "push", to = "press forward", regular = true, forms = { s = "presses forward", ing = "pressing forward", ed = "pressed forward" } },
			{ root = "pick", to = "pick", regular = true },
			{ root = "give", to = "give", sourceForms = { s = "gives", ing = "giving", ed = "gave" } },
			{ root = "take", to = "take", sourceForms = { s = "takes", ing = "taking", ed = "took" } },
			{ root = "bring", to = "bring", sourceForms = { s = "brings", ing = "bringing", ed = "brought" } },
			{ root = "send", to = "send", sourceForms = { s = "sends", ing = "sending", ed = "sent" } },
			{ root = "listen", to = "lend an ear", regular = true, forms = { s = "lends an ear", ing = "lending an ear", ed = "lent an ear" } },
			{ root = "read", to = "read", sourceForms = { s = "reads", ing = "reading", ed = "read" } },
			{ root = "write", to = "pen", sourceForms = { s = "writes", ing = "writing", ed = "wrote" } },
			{ root = "measure", to = "size up", regular = true, forms = { s = "sizes up", ing = "sizing up", ed = "sized up" } },
			{ root = "guess", to = "hazard a guess about", obj = true, regular = true, forms = { s = "hazards a guess about", ing = "hazarding a guess about", ed = "hazarded a guess about" } },
			{ root = "explain", to = "clarify", regular = true },
			{ root = "suggest", to = "propose", regular = true },
			{ root = "suppose", to = "daresay", regular = true },
			{ root = "mean", to = "mean", sourceForms = { s = "means", ing = "meaning", ed = "meant" } },
			{ root = "matter", to = "matter", regular = true },
			{ root = "deserve", to = "have earned", regular = true, forms = { s = "has earned", ing = "earning", ed = "earned" } },
			{ root = "respect", to = "give proper respect to", obj = true, regular = true, forms = { s = "gives proper respect to", ing = "giving proper respect to", ed = "gave proper respect to" } },
			{ root = "insult", to = "speak ill of", obj = true, regular = true, forms = { s = "speaks ill of", ing = "speaking ill of", ed = "spoke ill of" } },
			{ root = "forgive", to = "pardon", sourceForms = { s = "forgives", ing = "forgiving", ed = "forgave" }, regular = true },

			-- exploration, law & order, commerce (added to round out the vocabulary floor)
			{ root = "travel", to = "journey", regular = true },
			{ root = "wander", to = "roam", regular = true },
			{ root = "explore", to = "venture through", regular = true, forms = { s = "ventures through", ing = "venturing through", ed = "ventured through" } },
			{ root = "search", to = "search", regular = true },
			{ root = "hunt", to = "hunt", regular = true },
			{ root = "track", to = "track", regular = true },
			{ root = "scout", to = "scout ahead", regular = true, forms = { s = "scouts ahead", ing = "scouting ahead", ed = "scouted ahead" } },
			{ root = "patrol", to = "patrol", regular = true },
			{ root = "march", to = "march", regular = true },
			{ root = "assemble", to = "muster", regular = true },
			{ root = "disperse", to = "scatter", regular = true },
			{ root = "escape", to = "break free of", obj = true, regular = true, forms = { s = "breaks free of", ing = "breaking free of", ed = "broke free of" } },
			{ root = "pursue", to = "give chase to", obj = true, regular = true, forms = { s = "gives chase to", ing = "giving chase to", ed = "gave chase to" } },
			{ root = "chase", to = "chase", regular = true },
			{ root = "surround", to = "encircle", regular = true },
			{ root = "negotiate", to = "parley", regular = true },
			{ root = "haggle", to = "haggle", regular = true },
			{ root = "inspect", to = "examine", regular = true },
			{ root = "observe", to = "take note of", obj = true, regular = true, forms = { s = "takes note of", ing = "taking note of", ed = "took note of" } },
			{ root = "accuse", to = "lay blame upon", obj = true, regular = true, forms = { s = "lays blame upon", ing = "laying blame upon", ed = "laid blame upon" } },
			{ root = "confess", to = "confess", regular = true },
			{ root = "swear", to = "swear an oath", sourceForms = { s = "swears", ing = "swearing", ed = "swore" }, forms = { s = "swears an oath", ing = "swearing an oath", ed = "swore an oath" } },
			{ root = "curse", to = "put a curse upon", obj = true, regular = true, forms = { s = "puts a curse upon", ing = "putting a curse upon", ed = "put a curse upon" } },
			{ root = "bless", to = "give blessing to", obj = true, regular = true, forms = { s = "gives blessing to", ing = "giving blessing to", ed = "gave blessing to" } },
			{ root = "celebrate", to = "honor", regular = true },
			{ root = "mourn", to = "grieve", regular = true },
			{ root = "admire", to = "hold in high regard", regular = true, forms = { s = "holds in high regard", ing = "holding in high regard", ed = "held in high regard" } },
			{ root = "tease", to = "make light sport of", obj = true, regular = true, forms = { s = "makes light sport of", ing = "making light sport of", ed = "made light sport of" } },
			{ root = "scold", to = "rebuke", regular = true },
			{ root = "praise", to = "speak well of", obj = true, regular = true, forms = { s = "speaks well of", ing = "speaking well of", ed = "spoke well of" } },
			{ root = "reward", to = "reward", regular = true },
			{ root = "punish", to = "mete out punishment to", obj = true, regular = true, forms = { s = "metes out punishment to", ing = "meting out punishment to", ed = "meted out punishment to" } },
			{ root = "obey", to = "heed", regular = true },
			{ root = "refuse", to = "decline", regular = true },
			{ root = "accept", to = "accept", regular = true },
			{ root = "reject", to = "turn away", regular = true, forms = { s = "turns away", ing = "turning away", ed = "turned away" } },
			{ root = "offer", to = "extend", regular = true },
			{ root = "demand", to = "insist upon", obj = true, regular = true, forms = { s = "insists upon", ing = "insisting upon", ed = "insisted upon" } },
			{ root = "request", to = "entreat for", obj = true, regular = true, forms = { s = "entreats for", ing = "entreating for", ed = "entreated for" } },
			{ root = "borrow", to = "borrow", regular = true },
			{ root = "lend", to = "lend", sourceForms = { s = "lends", ing = "lending", ed = "lent" } },
			{ root = "owe", to = "owe", regular = true },
			{ root = "earn", to = "earn", regular = true },
			{ root = "spend", to = "spend", sourceForms = { s = "spends", ing = "spending", ed = "spent" } },
			{ root = "share", to = "share", regular = true },
			{ root = "prepare", to = "make ready", regular = true, forms = { s = "makes ready", ing = "making ready", ed = "made ready" } },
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
			handsome = "fair of face",
			ugly = "unlovely",
			strong = "stout",
			tough = "sturdy",
			brave = "valiant",
			weak = "weak",
			coward = "craven",
			stupid = "foolish",
			crazy = "mad",
			angry = "wroth",
			tired = "weary",
			cold = "cold",
			freezing = "bitter cold",
			hot = "hot",
			warm = "warm",
			fast = "swift",
			slow = "slow",
			very = "most",
			really = "truly",
			happy = "glad",
			sad = "sorrowful",
			excited = "eager",
			bored = "weary of it",
			hungry = "hungry",
			thirsty = "thirsty",
			drunk = "deep in his cups",
			sober = "clear-headed",
			rich = "wealthy",
			poor = "of modest means",
			big = { light = "big", heavy = "great" },
			dirty = "soiled",
			filthy = "filthy",
			clean = "clean",
			proud = "proud",
			afraid = { light = "afraid", heavy = "afeared" },
			scared = { light = "scared", heavy = "afeared" },
			quiet = "quiet",
			loud = "loud",
			noisy = "clamorous",
			dangerous = "perilous",
			safe = "safe",
			easy = "simple",
			smart = "sharp-witted",
			clever = "clever",
			dumb = "foolish",
			silly = "foolish",
			serious = "grave",
			honest = "true",
			loyal = "loyal to the crown",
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
			modern = "newly made",
			rare = "rare",
			common = "common",
			expensive = "dear",
			cheap = "inexpensive",
			valuable = "worth a fair sum",
			full = "full",
			empty = "bare",
			broken = "broken",
			sturdy = "well built",
			healthy = "hale",
			sick = "ill",
			wounded = "wounded",
			alive = "alive",
			dead = "slain",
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
			scary = "fearsome",
			terrible = "dreadful",
			amazing = "remarkable",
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
			{ "man", "good sir" }, { "dude", "friend" }, { "bro", "brother" }, { "guys", "friends" },
			{ "guy", "fellow" }, { "lady", "m'lady" }, { "girl", "young lady" }, { "boy", "young man" },
			{ "everybody", "good people" }, { "kid", "child" }, { "kids", "children" },
			{ "buddy", "friend" }, { "mate", "friend" }, { "stranger", "stranger to these parts" },
			{ "friend", { light = "friend", heavy = "citizen" } }, { "friends", { light = "friends", heavy = "citizens" } },
			{ "sir", { light = "sir", heavy = "ser" } }, { "good sir", { light = "good sir", heavy = "good ser" } },

			-- Stormwind life
			{ "god", "the Light" }, { "gods", "the Light" }, { "church", "the Cathedral" },
			{ "priest", "priest of the Light" }, { "pray", "pray to the Light" },
			{ "king", "the King" },
			{ "castle", "the Keep" }, { "soldier", "footman" }, { "soldiers", "footmen" },
			{ "guard", "guardsman" }, { "guards", "guardsmen" }, { "army", "the King's army" },
			{ "horse", "charger" }, { "money", "coin" }, { "food", "a meal" }, { "beer", "ale" },
			{ "drink", "ale" }, { "bar", "the tavern" }, { "pub", "the tavern" },
			{ "forest", "Elwynn's woods" }, { "farmer", "farmhand" },
			{ "ship", "vessel" }, { "road", "the King's road" }, { "sword", "blade" },
			{ "weapon", "arms" }, { "armor", "mail" }, { "rumor", "word on the street" },
			{ "secret", "quiet matter" }, { "journey", "road" },
			{ "ale", { light = "ale", heavy = "a flagon" } }, { "monster", { light = "monster", heavy = "beast" } },
			{ "monsters", { light = "monsters", heavy = "beasts" } }, { "thief", { light = "thief", heavy = "cutpurse" } },
			{ "thieves", { light = "thieves", heavy = "cutpurses" } }, { "defias", { light = "defias", heavy = "the Defias scum" } },
			{ "citizen", { light = "citizen", heavy = "good citizen" } }, { "trouble", { light = "trouble", heavy = "disturbance" } },

			-- discourse particles (mid-sentence, not whole-remark)
			{ "yes", "aye" }, { "yeah", "aye" }, { "yep", "aye" }, { "nope", "nay" },

			-- idioms
			{ "you all", { "all of you", "you good people", "friends" } },
			{ "thank you", "you have my gratitude" },
			{ "my name is", { "I am called", "my name is", "they call me", "I am", "you may call me" } },
			{ "i do not know", "I could not say" },
			{ "come on", "come, friends" }, { "calm down", "steady yourself" }, { "relax", "be at ease" },
			{ "take it easy", "take your ease" }, { "go easy on", "go gently on" },
			{ "be careful", "have a care" }, { "take care", "Light keep you" },
			{ "right now", "at once" }, { "soon", "ere long" }, { "tomorrow", "on the morrow" },
			{ "tonight", "this night" }, { "later", "anon" },
			{ "excuse me", "beg your pardon" },
			{ "a little bit", "a touch" }, { "a little", "a touch" },
			{ "very good", "most excellent" }, { "very bad", "most dreadful" },
			{ "by the way", "mind you" }, { "in my opinion", "as I see it" },
			{ "to be honest", "in truth" }, { "honestly", "in truth" },
			{ "oh no", "ah, no" }, { "oh well", "ah, well" },
			{ "let's go", "let us be off" }, { "well done", "well done indeed" },
			{ "the fight", "the battle" }, { "a fight", "a battle" }, { "this fight", "this battle" },
			{ "you trust", "you trust" }, { "i trust", "I trust" }, { "we trust", "we trust" },
			{ "good fight", "a fine match" }, { "well fought", "bravely fought indeed" },
			{ "my bad", "my mistake, that" }, { "it's my fault", "that falls to me" }, { "not my fault", "no fault of mine" },
			{ "makes sense", "that follows well" }, { "doesn't make sense", "that follows no sense" },
			{ "long story short", "in short" }, { "to make a long story short", "in short" },
			{ "at the end of the day", "when all is said and done" },
			{ "from now on", "from this day forward" },
			{ "once in a while", "now and then" }, { "every now and then", "now and then" },
			{ "all the time", "forever and always" }, { "most of the time", "most often" },
			{ "the whole time", "the entire while" }, { "right away", "at once" },
			{ "as soon as possible", "with all due haste" },
			{ "little by little", "bit by bit" }, { "step by step", "bit by bit" },
			{ "piece of cake", "no trouble at all" }, { "easy as pie", "simple as can be" },
			{ "hard as a rock", "hard as stone" }, { "once upon a time", "long ago in days past" },
			{ "the whole thing", "the whole of it" }, { "the whole world", "all the world" },
			{ "the best", "the finest" }, { "the worst", "the poorest" },
			{ "thank goodness", "thank the Light" }, { "thank god", "thank the Light" },
			{ "oh my god", "by the Light" }, { "oh my goodness", "by the Light" },
			{ "for goodness sake", "for the Light's sake" }, { "good grief", "by the Light" },
			{ "gut feeling", "a feeling in my bones" }, { "sixth sense", "a knight's instinct" },
			{ "rule of thumb", "a good rule" }, { "hit the nail on the head", "struck it true" },
			{ "break a leg", "fare you well" }, { "cross your fingers", "pray for luck" },
			{ "knock on wood", "touch iron for luck" },
			{ "better safe than sorry", "better cautious than sorry" },
			{ "actions speak louder than words", "deeds count more than words" },
			{ "where there's a will there's a way", "a steadfast heart finds a way" },
			{ "when in rome", "when among strangers, do as they do" },
			{ "out of the blue", "without warning" }, { "one more time", "once again" },
			{ "lots of", { light = "lots of", heavy = "a great many" } },
			{ "a lot of", { light = "a lot of", heavy = "a great many" } },
			{ "many", { light = "many", heavy = "a great many" } },
		},

		-- ===================================================================
		-- GUARDS -- single ambiguous words, resolved by immediate neighbor. Left untouched
		-- whenever the neighbor doesn't resolve it, rather than guessing with a catch-all.
		-- ===================================================================
		guards = {
			{ word = "right", to = "correct", after = { "is", "are", "was", "were" } },
			{ word = "well", to = "indeed", atStart = true },
			{ word = "like", to = "fancy", before = { "that", "this", "it" } },
			{ word = "back", to = "returned", after = { "am", "is", "are", "was", "were" } },
			{ word = "run", to = "oversee", before = { "the", "this", "that" } },
			{ word = "pull", to = "draw their attention to", before = { "the", "it", "them" } },
			{ word = "tank", to = "withstand it", before = { "it", "this", "them" } },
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
			{ word = "call", to = "summon", before = { "them", "him", "her", "for" } },
			{ word = "order", to = "command", after = { "i", "we" } },
			{ word = "mind", to = "have a care about", before = { "your", "yourself" } },
			{ word = "spare", to = "grant", before = { "a", "me", "us" } },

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
		{ pattern = "^I am going to (.+)", replace = "I intend to %1", minLevel = "heavy" },
		{ pattern = "^I am not (.+)", replace = "I confess I am not %1", chance = 0.3 },
		{ pattern = "^I am (.+)", replace = "I confess I am %1", chance = 0.25 },
		{ pattern = "^I will not (.+)", replace = "I shall not %1", minLevel = "heavy" },
		{ pattern = "^I will (.+)", replace = "I shall %1", minLevel = "heavy" },
		{ pattern = "^I would (.+)", replace = "I should like to %1", chance = 0.3 },
		{ pattern = "^I think (.+)", replace = "I believe %1", chance = 0.6 },
		{ pattern = "^I guess (.+)", replace = "I daresay %1", chance = 0.5 },
		{ pattern = "^I suppose (.+)", replace = "I daresay %1", chance = 0.4 },
		{ pattern = "^I do not know (.+)", replace = "I could not say %1" },
		{ pattern = "^do you know (.+)%?$", replace = "do you know %1, friend?", sentenceType = "question", chance = 0.3 },
		{ pattern = "^do you want to (.+)%?$", replace = "would you care to %1?", sentenceType = "question" },
		{ pattern = "^do you want (.+)%?$", replace = "would you care for %1?", sentenceType = "question", chance = 0.5 },
		{ pattern = "^would you like to (.+)%?$", replace = "would you care to %1?", sentenceType = "question" },
		{ pattern = "^would you like (.+)%?$", replace = "would you care for %1?", sentenceType = "question", chance = 0.5 },
		{ pattern = "^can you (.+)%?$", replace = "might you %1?", sentenceType = "question" },
		{ pattern = "^could you (.+)%?$", replace = "might you %1?", sentenceType = "question" },
		{ pattern = "^will you (.+)%?$", replace = "will you %1, friend?", sentenceType = "question", chance = 0.3 },
		{ pattern = "^are you (.+)%?$", replace = "are you %1, friend?", sentenceType = "question", chance = 0.2 },
		{ pattern = "^why don't we (.+)%?$", replace = "why do we not %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^why don't you (.+)%?$", replace = "why do you not %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^what do you think about (.+)%?$", replace = "what say you of %1?", sentenceType = "question" },
		{ pattern = "^how about we (.+)%?$", replace = "how say you we %1?", sentenceType = "suggestive" },
		{ pattern = "^how about (.+)%?$", replace = "how about %1, friend?", sentenceType = "suggestive", chance = 0.3 },
		{ pattern = "^maybe we should (.+)", replace = "perhaps we ought to %1", sentenceType = "suggestive", chance = 0.5 },
		{ pattern = "^we should (.+)", replace = "we ought to %1", sentenceType = "suggestive", chance = 0.4 },
		{ pattern = "^you should (.+)", replace = "you ought to %1", sentenceType = "suggestive", chance = 0.4 },
		{ pattern = "^let us (.+)", replace = "let us %1, friend", sentenceType = "suggestive", chance = 0.3 },
		{ pattern = "^please (.+)", replace = "%1, if you would be so kind", sentenceType = "imperative", chance = 0.3 },
		{ pattern = "^can you please (.+)%?$", replace = "might you %1, if you would be so kind?", sentenceType = "question" },
		{ pattern = "^go (.+)!$", replace = "onward, %1!", sentenceType = "exclamation", chance = 0.4 },
		{ pattern = "^stop (.+)!$", replace = "halt, %1!", sentenceType = "exclamation", chance = 0.4 },
		{ pattern = "^look out!?$", replace = "have a care!", sentenceType = "exclamation" },
		{ pattern = "^watch out!?$", replace = "have a care!", sentenceType = "exclamation" },
		{ pattern = "^if you (.+), I will (.+)", replace = "if you %1, I shall %2", minLevel = "heavy" },
		{ pattern = "^even if (.+)", replace = "even if %1, come what may", chance = 0.3 },
		{ pattern = "^unless (.+)", replace = "unless %1, mind you", chance = 0.3 },
		{ pattern = "^kind of (.+)", replace = "somewhat %1", chance = 0.4 },
		{ pattern = "^sort of (.+)", replace = "somewhat %1", chance = 0.4 },
		{ pattern = "^this is so (.+)", replace = "this is most %1", chance = 0.3 },
		{ pattern = "^that is so (.+)", replace = "that is most %1", chance = 0.3 },
		{ pattern = "^this is ridiculous", replace = "this is utter madness", chance = 0.5 },
		{ pattern = "^this is unfair", replace = "this is scarcely fair", chance = 0.5 },
		{ pattern = "^in the morning", replace = "come morning", chance = 0.3 },
		{ pattern = "^at night", replace = "come nightfall", chance = 0.3 },
		{ pattern = "^right now, (.+)", replace = "at once, %1" },
		{ pattern = "^heal me!?$", replace = "mend me, I beg you!", sentenceType = "exclamation" },
		{ pattern = "^focus the healer!?$", replace = "fix your aim upon the healer!", sentenceType = "imperative" },
		{ pattern = "^save your cooldowns", replace = "hold your strength in reserve", chance = 0.4 },
		{ pattern = "^we need a tank", replace = "we are in want of a tank", chance = 0.4 },
		{ pattern = "^we need a healer", replace = "we are in want of a healer", chance = 0.4 },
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
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = {
				mode = "replace",
				triggers = { "hi", "hello", "hiya", "hey", "yo", "howdy", "greetings", "hail", "ho", "well met", "hello there", "hi there", "hey there" },
				phrases = { "Well met", "Greetings, friend", "Good day to you", "Hail, friend", "Light be with you", "Well met, by the Light", "A good day to you, friend" },
			},
			parting = {
				mode = "replace",
				triggers = { "bye", "goodbye", "farewell", "see you later", "see you", "until next time", "cya" },
				phrases = { "Farewell, friend", "Light be with you", "Safe travels", "Until we meet again", "Go with the Light", "The Light watch over you", "Ride safely" },
			},
			morningGreeting = {
				mode = "replace",
				triggers = { "good morning", "good day" },
				phrases = { "Good morning, friend", "A fine morning to you", "The Light's blessing on your morning" },
			},
			eveningGreeting = {
				mode = "replace",
				triggers = { "good evening", "good afternoon" },
				phrases = { "Good evening, friend", "A pleasant evening to you", "A quiet evening to you, friend" },
			},
			nightGreeting = {
				mode = "replace",
				triggers = { "good night" },
				phrases = { "Good night, friend", "Rest well, the Light keeps watch" },
			},
			smalltalk = {
				mode = "replace",
				triggers = { "what news", "how fare you", "what's up", "whats up", "how are you", "how are you today", "how are you doing", "how's it going", "hows it going", "sup" },
				phrases = { "What news", "What word from the city", "How goes it", "What tidings do you carry", "I am well, and you", "Quite well, thank you", "The Light keeps me, and you", "I fare well, friend" },
			},
			pleasedToMeet = {
				mode = "replace",
				triggers = { "nice to meet you", "pleased to meet you" },
				phrases = { "Well met, friend", "A pleasure to make your acquaintance", "An honor, friend", "Good to meet you", "Welcome, friend" },
			},
			agreement = {
				mode = "replace",
				triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed", "i agree", "agreed", "me too", "same", "same here" },
				phrases = { "Aye", "Yes, indeed", "It shall be done", "Aye, friend", "I agree", "As do I", "Just so" },
			},
			disagreement = {
				mode = "replace",
				triggers = { "no", "nope", "nah" },
				phrases = { "No", "I think not", "Nay" },
			},
			acknowledge = {
				mode = "replace",
				triggers = { "okay", "ok", "alright", "all right", "very well" },
				phrases = { "Very well", "As you say", "Fair enough" },
			},
			praise = {
				mode = "replace",
				triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" },
				phrases = { "Splendid", "Well, that is fine indeed", "By the Light, that is good", "Excellent" },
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
				phrases = { "Hold a moment", "Wait, friend", "A moment, please", "A moment, I shall return", "Back shortly, hold the line", "I will return presently", "Away from my post a moment", "Stepping away briefly" },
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
				triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries", "yw" },
				phrases = { "Think nothing of it", "It was my honor", "Any time, friend" },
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
				triggers = { "please", "i beg you" },
				phrases = { "Please", "If you would", "I ask you" },
			},
			help = {
				mode = "replace",
				triggers = { "help", "help me" },
				phrases = { "Help", "I need aid", "To me, friends" },
			},
			readyCheck = {
				mode = "replace",
				triggers = { "ready", "i'm ready", "i am ready", "are we ready", "ready check" },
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
				triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies" },
				phrases = { "Forgive me", "My apologies", "I am sorry" },
			},
			welcomeBack = {
				mode = "replace",
				triggers = { "welcome back", "wb" },
				phrases = { "Welcome back, friend", "Good to have you back" },
			},
			welcome = {
				mode = "replace",
				triggers = { "welcome" },
				phrases = { "Welcome", "Welcome, friend" },
			},
			thanks = {
				mode = "replace",
				triggers = { "thanks", "thank you", "many thanks", "thx", "ty", "thankyou", "tysm" },
				phrases = { "My thanks", "Thank you, friend", "You have my gratitude" },
			},
			goodluck = {
				mode = "replace",
				triggers = { "good luck", "good fortune" },
				phrases = { "Light be with you", "Good fortune, friend", "May the Light guide you" },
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
			flavorOpener = {
				mode = "prefix",
				sentenceTypes = { statement = true },
				phrases = { "By the Light,", "Indeed,", "Mind you," },
			},
			flavorCloser = {
				mode = "suffix",
				sentenceTypes = { statement = true },
				phrases = { "So say I.", "Mind you, friend.", "If you take my meaning." },
			},
		},
	},
})
