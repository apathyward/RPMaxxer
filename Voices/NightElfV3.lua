local _, ns = ...

-- Kaldorei Night Elf voice, rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua).
-- Mined from the old hand-written NightElf.lua: ancient, solemn, unhurried; Elune in place of
-- luck and gods; no contractions; the moon and the forest everywhere; Darnassian phrases
-- (ishnu-alah, ande'thoras-ethil, ishnu-dal-dieb, Elune-adore); sentinel/huntress/shan'do
-- vocabulary -- restructured, not reinvented.

ns.RegisterVoiceV2({
	meta = {
		id = "nightelf",
		label = "Night Elf",
		kind = "race",
		register = "formal",
		raceTokens = { "NightElf" },
		faction = "Alliance",
		allLower = false,
		-- Old voice ran E.Uncontract explicitly before anything else ("no contractions" is core
		-- to this voice's solemn register) -- that is now the automatic stage 15 default, so we
		-- simply don't opt out of it (keepContractions left unset/false).
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.30, randomFlavorChance = 0 },
			heavy = { densityCap = 0.55, randomFlavorChance = 0.05 },
		},
	},

	-- ===================================================================
	-- MORPHOLOGY -- function words. The Kaldorei register doesn't shift pronouns or
	-- auxiliaries the way a dialect voice does; its formality comes from vocabulary and
	-- syntax instead, so this stays intentionally sparse (matches the old voice's own
	-- grammar, which was plain, uncontracted English throughout).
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
	-- SEMANTICS: VERBS -- movement, combat, healing, social, trade, nature, callouts.
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = "fare", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "fares", ing = "faring", ed = "fared" } },
			{ root = "walk", to = "wander", regular = true },
			{ root = "run", to = "run", regular = true }, -- plain movement sense only (loot/jargon sense handled by guards)
			{ root = "jump", to = "leap", regular = true },
			{ root = "follow", to = "accompany", regular = true },
			{ root = "wait", to = "tarry", regular = true },
			{ root = "stop", to = "cease", regular = true },
			{ root = "leave", to = "depart", regular = true },
			-- "venture into" (not "pass into"): the WoW loot-jargon "pass" guard below
			-- (notBefore "it"/"that"/"on") would otherwise hijack this bare "pass" into "let
			-- pass into", reading like declining loot rather than entering a place.
			{ root = "enter", to = "venture into", obj = true, sourceForms = { s = "enters", ing = "entering", ed = "entered" }, forms = { s = "ventures into", ing = "venturing into", ed = "ventured into" } },
			{ root = "sneak", to = "creep", regular = true, forms = { ed = "crept" } },
			{ root = "climb", to = "scale", regular = true },
			{ root = "swim", to = "wade", regular = true },
			{ root = "fly", to = "soar", regular = true },
			{ root = "travel", to = "journey", regular = true },
			{ root = "wander", to = "roam", regular = true },
			{ root = "explore", to = "scout", regular = true },
			{ root = "march", to = "advance", regular = true },
			{ root = "chase", to = "pursue", regular = true },
			{ root = "approach", to = "draw near", sourceForms = { s = "approaches", ing = "approaching", ed = "approached" }, forms = { s = "draws near", ing = "drawing near", ed = "drew near" } },
			{ root = "retreat", to = "withdraw", sourceForms = { s = "retreats", ing = "retreating", ed = "retreated" }, forms = { s = "withdraws", ing = "withdrawing", ed = "withdrew" } },
			{ root = "hunt", to = "hunt", regular = true },
			{ root = "stalk", to = "creep upon", obj = true, regular = true, forms = { s = "creeps upon", ing = "creeping upon", ed = "crept upon" } },
			{ root = "glide", to = "glide", regular = true },

			-- combat
			{ root = "attack", to = "strike", regular = true },
			{ root = "fight", to = "fight", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { ed = "fought" } },
			{ root = "defend", to = "guard", regular = true },
			{ root = "protect", to = "shield", regular = true },
			{ root = "kill", to = "slay", regular = true, forms = { ed = "slew" } },
			-- "fade into the Emerald Dream" (not "pass into shadow"): the WoW loot-jargon
			-- "pass" guard below (notBefore "it"/"that"/"on") would otherwise hijack a bare
			-- "pass" that is immediately followed by "into", turning this into the nonsensical
			-- "let pass into shadow".
			{ root = "die", to = "perish", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "perishes", ing = "perishing", ed = "perished" } },
			{ root = "wound", to = "wound", regular = true },
			{ root = "aim", to = "take aim", regular = true, forms = { s = "takes aim", ing = "taking aim", ed = "took aim" } },
			{ root = "parry", to = "turn aside", regular = true, forms = { s = "turns aside", ing = "turning aside", ed = "turned aside" } },
			{ root = "block", to = "ward off", regular = true, forms = { s = "wards off", ing = "warding off", ed = "warded off" } },
			{ root = "dodge", to = "sidestep", regular = true },
			{ root = "charge", to = "charge", regular = true },
			{ root = "ambush", to = "ambush", regular = true },
			{ root = "slash", to = "slash", regular = true },
			{ root = "pierce", to = "pierce", regular = true },
			{ root = "crush", to = "crush", regular = true },
			{ root = "smite", to = "smite", sourceForms = { s = "smites", ing = "smiting", ed = "smote" }, forms = { ed = "smote" } },
			{ root = "vanquish", to = "vanquish", regular = true },
			{ root = "overpower", to = "overpower", regular = true },
			{ root = "surrender", to = "yield", regular = true },
			{ root = "rally", to = "rally", regular = true },
			{ root = "flee", to = "take flight", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { s = "takes flight", ing = "taking flight", ed = "took flight" } },

			-- healing / social
			{ root = "heal", to = "mend", regular = true },
			{ root = "tend", to = "tend", regular = true },
			{ root = "soothe", to = "soothe", regular = true },
			{ root = "comfort", to = "comfort", regular = true },
			{ root = "aid", to = "aid", regular = true },
			{ root = "help", to = "aid", regular = true },
			{ root = "support", to = "support", regular = true },
			{ root = "befriend", to = "befriend", regular = true },
			{ root = "greet", to = "greet", regular = true },
			{ root = "welcome", to = "welcome", regular = true },
			{ root = "apologize", to = "ask forgiveness", regular = true, forms = { s = "asks forgiveness", ing = "asking forgiveness", ed = "asked forgiveness" } },
			{ root = "forgive", to = "forgive", sourceForms = { s = "forgives", ing = "forgiving", ed = "forgave" }, forms = { ed = "forgave" } },
			{ root = "praise", to = "praise", regular = true },
			{ root = "honor", to = "honor", regular = true },
			{ root = "bless", to = "bless", regular = true },
			{ root = "worship", to = "worship", regular = true },
			{ root = "counsel", to = "counsel", regular = true },
			{ root = "advise", to = "counsel", regular = true },
			{ root = "warn", to = "warn", regular = true },
			{ root = "caution", to = "caution", regular = true },
			{ root = "teach", to = "teach", sourceForms = { s = "teaches", ing = "teaching", ed = "taught" }, forms = { ed = "taught" } },
			{ root = "train", to = "train", regular = true },
			{ root = "guide", to = "guide", regular = true },
			{ root = "lead", to = "lead", sourceForms = { s = "leads", ing = "leading", ed = "led" }, forms = { ed = "led" } },
			{ root = "obey", to = "heed", regular = true },
			{ root = "command", to = "command", regular = true },
			{ root = "request", to = "ask", regular = true },
			{ root = "ask", to = "ask", regular = true },
			{ root = "answer", to = "answer", regular = true },
			{ root = "reply", to = "reply", regular = true },
			{ root = "speak", to = "speak", sourceForms = { s = "speaks", ing = "speaking", ed = "spoke" }, forms = { ed = "spoke" } },
			{ root = "whisper", to = "whisper", regular = true },
			{ root = "murmur", to = "murmur", regular = true },
			{ root = "shout", to = "cry out", regular = true, forms = { s = "cries out", ing = "crying out", ed = "cried out" } },
			{ root = "call", to = "call", regular = true },
			{ root = "sing", to = "sing", sourceForms = { s = "sings", ing = "singing", ed = "sang" }, forms = { ed = "sang" } },
			{ root = "chant", to = "chant", regular = true },
			{ root = "recite", to = "recite", regular = true },
			{ root = "tell", to = "tell", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { ed = "told" } },
			{ root = "listen", to = "heed", regular = true },
			{ root = "hear", to = "hear", sourceForms = { s = "hears", ing = "hearing", ed = "heard" }, forms = { ed = "heard" } },
			{ root = "observe", to = "observe", regular = true },
			{ root = "see", to = "behold", sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = { s = "beholds", ing = "beholding", ed = "beheld" }, chance = 0.3 },
			{ root = "look", to = "behold", regular = true, forms = { s = "beholds", ing = "beholding", ed = "beheld" } },
			{ root = "notice", to = "notice", regular = true },
			{ root = "sense", to = "sense", regular = true },
			{ root = "perceive", to = "perceive", regular = true },
			{ root = "feel", to = "feel", sourceForms = { s = "feels", ing = "feeling", ed = "felt" }, forms = { ed = "felt" } },
			{ root = "remember", to = "recall", regular = true },
			{ root = "know", to = "know", sourceForms = { s = "knows", ing = "knowing", ed = "knew" }, forms = { ed = "knew" } },
			{ root = "believe", to = "believe", regular = true },
			{ root = "understand", to = "understand", sourceForms = { s = "understands", ing = "understanding", ed = "understood" }, forms = { ed = "understood" } },
			{ root = "wonder", to = "wonder", regular = true },
			{ root = "ponder", to = "ponder", regular = true },
			{ root = "consider", to = "consider", regular = true },
			{ root = "decide", to = "decide", regular = true },
			{ root = "choose", to = "choose", sourceForms = { s = "chooses", ing = "choosing", ed = "chose" }, forms = { ed = "chose" } },
			{ root = "agree", to = "agree", regular = true },
			{ root = "doubt", to = "doubt", regular = true },
			{ root = "trust", to = "trust", regular = true },
			{ root = "suspect", to = "suspect", regular = true },
			{ root = "fear", to = "fear", regular = true },
			{ root = "dread", to = "dread", regular = true },
			{ root = "hope", to = "hope", regular = true },
			{ root = "want", to = "wish", regular = true },
			{ root = "desire", to = "desire", regular = true },
			{ root = "love", to = "cherish", regular = true },
			{ root = "cherish", to = "cherish", regular = true },
			{ root = "respect", to = "respect", regular = true },
			{ root = "admire", to = "admire", regular = true },
			{ root = "envy", to = "envy", regular = true },
			{ root = "hate", to = "scorn", regular = true },
			{ root = "despise", to = "scorn", regular = true },

			-- trade / craft
			{ root = "buy", to = "purchase", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "purchases", ing = "purchasing", ed = "purchased" } },
			{ root = "sell", to = "sell", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { ed = "sold" } },
			{ root = "trade", to = "trade", regular = true },
			{ root = "barter", to = "barter", regular = true },
			{ root = "craft", to = "craft", regular = true },
			{ root = "forge", to = "forge", regular = true },
			{ root = "carve", to = "carve", regular = true },
			{ root = "weave", to = "weave", sourceForms = { s = "weaves", ing = "weaving", ed = "wove" }, forms = { ed = "wove" } },
			{ root = "gather", to = "gather", regular = true },
			{ root = "harvest", to = "harvest", regular = true },
			{ root = "plant", to = "plant", regular = true },
			{ root = "grow", to = "grow", sourceForms = { s = "grows", ing = "growing", ed = "grew" }, forms = { ed = "grew" } },
			{ root = "cultivate", to = "tend", regular = true },
			{ root = "brew", to = "brew", regular = true },
			{ root = "cook", to = "prepare", regular = true },
			{ root = "build", to = "raise", regular = true },
			{ root = "repair", to = "mend", regular = true },
			{ root = "store", to = "store", regular = true },
			{ root = "hoard", to = "hoard", regular = true },
			{ root = "give", to = "grant", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "grants", ing = "granting", ed = "granted" } },
			{ root = "offer", to = "offer", regular = true },
			{ root = "share", to = "share", regular = true },
			{ root = "lend", to = "lend", sourceForms = { s = "lends", ing = "lending", ed = "lent" }, forms = { ed = "lent" } },
			{ root = "borrow", to = "borrow", regular = true },
			{ root = "owe", to = "owe", regular = true },
			{ root = "pay", to = "pay", regular = true },
			{ root = "reward", to = "reward", regular = true },
			{ root = "earn", to = "earn", regular = true },
			{ root = "deserve", to = "deserve", regular = true },
			{ root = "take", to = "claim", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "claims", ing = "claiming", ed = "claimed" } },
			{ root = "find", to = "find", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { ed = "found" } },
			{ root = "make", to = "make", sourceForms = { s = "makes", ing = "making", ed = "made" }, forms = { ed = "made" } },
			{ root = "bring", to = "bring", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { ed = "brought" } },

			-- nature / moon
			{ root = "bloom", to = "bloom", regular = true },
			{ root = "wither", to = "wither", regular = true },
			{ root = "fade", to = "fade", regular = true },
			{ root = "shine", to = "shine", sourceForms = { s = "shines", ing = "shining", ed = "shone" }, forms = { ed = "shone" } },
			{ root = "glow", to = "glow", regular = true },
			{ root = "gleam", to = "gleam", regular = true },
			{ root = "shimmer", to = "shimmer", regular = true },
			{ root = "rustle", to = "rustle", regular = true },
			{ root = "awaken", to = "awaken", regular = true },
			{ root = "sleep", to = "rest", regular = true },
			{ root = "rest", to = "rest", regular = true },
			{ root = "dream", to = "dream", regular = true },
			{ root = "wake", to = "wake", sourceForms = { s = "wakes", ing = "waking", ed = "woke" }, forms = { ed = "woke" } },
			{ root = "rise", to = "rise", sourceForms = { s = "rises", ing = "rising", ed = "rose" }, forms = { ed = "rose" } },

			-- misc everyday
			{ root = "start", to = "begin", sourceForms = { s = "starts", ing = "starting", ed = "started" }, forms = { s = "begins", ing = "beginning", ed = "began" } },
			{ root = "finish", to = "complete", regular = true },
			{ root = "continue", to = "continue", regular = true },
			{ root = "pause", to = "pause", regular = true },
			{ root = "change", to = "change", regular = true },
			{ root = "remain", to = "remain", regular = true },
			{ root = "stay", to = "remain", regular = true },
			{ root = "come", to = "come", sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { ed = "came" } },
			{ root = "send", to = "send", sourceForms = { s = "sends", ing = "sending", ed = "sent" }, forms = { ed = "sent" } },
			{ root = "keep", to = "keep", sourceForms = { s = "keeps", ing = "keeping", ed = "kept" }, forms = { ed = "kept" } },
			{ root = "lose", to = "lose", sourceForms = { s = "loses", ing = "losing", ed = "lost" }, forms = { ed = "lost" } },
			{ root = "win", to = "triumph", sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = "triumphs", ing = "triumphing", ed = "triumphed" } },
			{ root = "draw", to = "draw", sourceForms = { s = "draws", ing = "drawing", ed = "drew" }, forms = { ed = "drew" } },
			{ root = "throw", to = "cast", sourceForms = { s = "throws", ing = "throwing", ed = "threw" }, forms = { s = "casts", ing = "casting", ed = "cast" } },
			{ root = "hold", to = "hold", sourceForms = { s = "holds", ing = "holding", ed = "held" }, forms = { ed = "held" } },
			{ root = "stand", to = "stand", sourceForms = { s = "stands", ing = "standing", ed = "stood" }, forms = { ed = "stood" } },
			{ root = "sit", to = "sit", regular = true },
			{ root = "turn", to = "turn", regular = true },
			{ root = "touch", to = "touch", regular = true },
			{ root = "open", to = "open", regular = true },
			{ root = "close", to = "close", regular = true },
			{ root = "break", to = "shatter", regular = true },
			{ root = "mourn", to = "mourn", regular = true },
			{ root = "celebrate", to = "celebrate", regular = true },
			{ root = "promise", to = "vow", regular = true },
			{ root = "swear", to = "swear", sourceForms = { s = "swears", ing = "swearing", ed = "swore" }, forms = { ed = "swore" } },
			{ root = "boast", to = "boast", regular = true },
			{ root = "complain", to = "lament", regular = true },
			{ root = "worry", to = "fret", regular = true },

			-- added: everyday action verbs
			{ root = "join", to = "fall in with", obj = true, sourceForms = { s = "joins", ing = "joining", ed = "joined" }, forms = { s = "falls in with", ing = "falling in with", ed = "fell in with" } },
			{ root = "use", to = "employ", regular = true, forms = { s = "employs", ing = "employing", ed = "employed" } },
			{ root = "carry", to = "bear", sourceForms = { s = "carries", ing = "carrying", ed = "carried" }, forms = { s = "bears", ing = "bearing", ed = "bore" } },
			{ root = "steal", to = "pilfer", sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, forms = { s = "pilfers", ing = "pilfering", ed = "pilfered" } },
			{ root = "destroy", to = "unmake", sourceForms = { s = "destroys", ing = "destroying", ed = "destroyed" }, forms = { s = "unmakes", ing = "unmaking", ed = "unmade" } },
			{ root = "defeat", to = "vanquish", regular = true, forms = { s = "vanquishes", ing = "vanquishing", ed = "vanquished" } },
			{ root = "fix", to = "mend", sourceForms = { s = "fixes", ing = "fixing", ed = "fixed" }, forms = { s = "mends", ing = "mending", ed = "mended" } },
			{ root = "burn", to = "scorch", sourceForms = { s = "burns", ing = "burning", ed = "burned" }, forms = { s = "scorches", ing = "scorching", ed = "scorched" } },
			{ root = "beg", to = "entreat", sourceForms = { s = "begs", ing = "begging", ed = "begged" }, forms = { s = "entreats", ing = "entreating", ed = "entreated" } },
			{ root = "visit", to = "call upon", obj = true, sourceForms = { s = "visits", ing = "visiting", ed = "visited" }, forms = { s = "calls upon", ing = "calling upon", ed = "called upon" } },
			{ root = "enjoy", to = "delight in", obj = true, sourceForms = { s = "enjoys", ing = "enjoying", ed = "enjoyed" }, forms = { s = "delights in", ing = "delighting in", ed = "delighted in" } },
			{ root = "hurry", to = "make haste", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "makes haste", ing = "making haste", ed = "made haste" } },
		},

		-- ===================================================================
		-- MODIFIERS -- adjectives/adverbs. The old voice's "manner" vocabulary, expanded.
		-- ===================================================================
		modifiers = {
			cool = "fine",
			awesome = "wondrous",
			amazing = "wondrous",
			nice = "fine",
			beautiful = "radiant",
			pretty = "fair",
			bad = "ill",
			terrible = "grievous",
			scary = "fell",
			weird = "strange",
			crazy = "touched by madness",
			stupid = "foolish",
			angry = "wrathful",
			happy = "glad",
			sad = "sorrowful",
			tired = "weary",
			sick = "ailing",
			hurt = "wounded",
			fast = "swift",
			slow = "unhurried",
			strong = "mighty",
			brave = "valiant",
			evil = "fel",
			very = "most",
			really = "truly",
			probably = "likely",
			new = "young",
			old = "ancient",
			honest = "upright",
			big = "vast",
			small = "slight",
			tiny = "slight",
			huge = "vast",
			quick = "swift",
			quiet = "hushed",
			loud = "clamorous",
			wise = "sage",
			cruel = "merciless",
			generous = "giving",
			greedy = "grasping",
			polite = "courteous",
			rude = "discourteous",
			dishonest = "false of word",
			humble = "humble",
			patient = "steadfast",
			impatient = "restless",
			calm = "tranquil",
			peaceful = "tranquil",
			excited = "eager",
			bored = "wearied",
			hungry = "famished",
			thirsty = "parched",
			drunk = "wine-touched",
			rich = "wealthy",
			poor = "destitute",
			dangerous = "perilous",
			easy = "effortless",
			hard = "arduous",
			smart = "keen-witted",
			clever = "cunning",
			dumb = "witless",
			silly = "frivolous",
			serious = "grave",
			funny = "amusing",
			boring = "tedious",
			interesting = "curious",
			lucky = "favored by Elune",
			unlucky = "forsaken by Elune",
			strange = "peculiar",
			wild = "untamed",
			broken = "shattered",
			sturdy = "sound",
			healthy = "hale",
			wounded = "grievously hurt",
			alive = "living",
			dead = "returned to the earth",
			friendly = "amicable",
			hostile = "baleful",
			suspicious = "wary",
			fake = "false",
			real = "true",
			ready = "prepared",
			eager = "ardent",
			reluctant = "unwilling",
			annoying = "vexing",
			pleasant = "fair",
			comfortable = "at ease",
			uncomfortable = "ill at ease",
			stubborn = "unyielding",
			shiny = "gleaming",
			sharp = "keen",
			blunt = "dull",
			modern = "new-made",
			rare = "scarce",
			common = "commonplace",
			expensive = "costly",
			cheap = "of little cost",
			valuable = "precious",
			full = "brimming",
			empty = "hollow",
			clean = "unspoiled",
			dirty = "sullied",
			filthy = "foul",
			late = "belated",
			far = "distant",
			near = "close by",
			-- "close" is handled as a guard below instead of a blanket modifier mapping -- it
			-- collides with the verb "close" (to shut), and "I will close the door." must not
			-- become "I will close by the door." (see semantics.guards).
			deep = "profound",
			shallow = "scant",
			bright = "luminous",
			dark = "shadowed",
			cold = "chill",
			freezing = "frigid",
			hot = "scorching",
			warm = "mild",
			gentle = "tender",
			unfair = "unjust",
			ridiculous = "folly",
			wrong = "amiss",
			afraid = "fearful",
			scared = "fearful",
			good = "fine",
			great = "grand",
			weak = "frail",
			ready = "prepared",
			boring = "wearisome",
			funny = "amusing",
			annoying = "irksome",
			lucky = "favored",
			unlucky = "ill-starred",
			busy = "occupied",
			lazy = "idle",
			late = "tardy",
		},

		-- ===================================================================
		-- PHRASES -- idioms, Kaldorei culture nouns, and Darnassian (heavy-only) swaps.
		-- ===================================================================
		phrases = {
			{ "cave", { light = "shadowed cave", heavy = "shadowed cave" } },
			{ "gate", { light = "gate of the grove", heavy = "gate of the grove" } },
			{ "herbs", { light = "herbs of the forest", heavy = "herbs of the forest" } },
			{ "merchant", { light = "merchant", heavy = "wandering sentinel of trade" } },
			{ "inn", { light = "inn beneath the moon", heavy = "inn beneath the moon" } },
			{ "mage", { light = "mage", heavy = "mage of ancient wisdom" } },
			{ "sword", { light = "glaive", heavy = "blade blessed by starlight" } },
			{ "glaive", { light = "glaive", heavy = "moonlit glaive" } },
			{ "chest", { light = "chest", heavy = "shadowed chest" } },
			{ "grand foe", { light = "grand foe", heavy = "ancient foe" } },
			{ "dungeon", { light = "dungeon", heavy = "shadowed depths" } },
			{ "village", { light = "village", heavy = "village of the forest" } },
			{ "steed", { light = "nightsaber", heavy = "nightsaber of the hunt" } },
			{ "drop", { light = "yield", heavy = "gift of the hunt" } },
			{ "nobody", { light = "nobody", heavy = "not a soul in the grove" } },
			{ "town", { light = "village", heavy = "village of the forest" } },
			{ "road", { light = "path", heavy = "forest path" } },
			{ "path", { light = "path", heavy = "forest path" } },
			{ "reward", { light = "reward", heavy = "gift of Elune" } },
			{ "gold", { light = "gold", heavy = "silver of the moon" } },
			{ "coin", { light = "coin", heavy = "silver of the moon" } },
			{ "you all", { "all of you", "friends" } },
			{ "my name is", { "I am called", "I am", "I am known as", "the name I carry is", "you may call me" } },
			-- The shared Lexicon's own slang/jargon normalization pass runs before this voice's
			-- own phrase table ever sees the text, and it already renames several of the plain
			-- nouns below into its own generic Azeroth-flavored words, so the Kaldorei-specific
			-- entries further down this table for the same source word would otherwise never
			-- fire ("my horse" comes out "my steed" rather than "my nightsaber" -- see
			-- Voices/HumanV3.lua for the first instance of this fix). These catch the already-
			-- renamed word and carry it the rest of the way into this voice's own flavor.
			{ "hut", "dwelling" }, { "huts", "dwellings" }, -- house/houses -> hut/huts upstream
			{ "youngling", "young one" }, { "younglings", "young ones" }, -- child(ren)/kid(s) -> youngling(s) upstream
			{ "chapel", "the temple" }, -- church -> chapel upstream
			{ "fowl", "hippogryph" }, -- bird(s) -> fowl upstream
			{ "tavern", "the inn" }, -- bar/pub -> tavern upstream
			{ "ale", "moonberry wine" }, -- beer -> ale upstream
			{ "pupil", { light = "student", heavy = "thero'shan" } }, { "pupils", { light = "students", heavy = "thero'shan" } }, -- student(s) -> pupil(s) upstream
			{ "tutor", { light = "teacher", heavy = "shan'do" } }, { "tutors", { light = "teachers", heavy = "shan'do" } }, -- teacher(s) -> tutor(s) upstream
			{ "my fault", "the fault is mine" }, -- "my bad" -> "my fault" upstream
			-- address
			{ "man", "fellow" }, { "dude", "friend" }, { "bro", "brother" }, { "guys", "friends" }, { "guy", "fellow" },
			{ "woman", "lady" }, { "women", "ladies" }, { "men", "folk" }, { "people", "folk" }, { "person", "soul" },
			{ "king", "sovereign" }, { "queen", "sovereign" }, { "player", "wanderer" }, { "players", "wanderers" },
			{ "kid", "young one" }, { "kids", "young ones" }, { "child", "young one" }, { "children", "young ones" },
			{ "girl", "young one" }, { "boy", "young one" }, { "everyone", "all of you" }, { "everybody", "all of you" },
			{ "old man", "elder" }, { "old woman", "elder" },
			{ "my friend", "friend" }, { "buddy", "friend" }, { "mate", "friend" },
			{ "stranger", "one unknown to me" },
			-- Kaldorei life and faith
			{ "god", "Elune" }, { "gods", "Elune" }, { "goddess", "Elune" }, { "church", "the temple" },
			{ "temple", { light = "temple", heavy = "Temple of Elune" } },
			{ "priest", "priestess" }, { "priestess", { light = "priestess", heavy = "Sister of Elune" } },
			{ "moon", "Elune's light" }, { "night sky", { light = "night sky", heavy = "Elune's veil" } },
			{ "luck", "Elune's favor" }, { "good luck", { light = "Elune be with you", heavy = "Elune-adore" } },
			{ "blessing", { light = "blessing", heavy = "Elune's blessing" } },
			{ "stars", "Elune's tears" }, { "star", "Elune's tear" },
			-- home and places
			{ "my home", "my grove" }, { "your home", "your grove" }, { "our home", "our grove" }, { "the town", "the village" },
			{ "town", "village" }, { "house", "dwelling" },
			{ "the forest", { light = "the ancient forest", heavy = "Ashenvale" } },
			{ "forest", { light = "the ancient forest", heavy = "Ashenvale" } },
			{ "tree", "ancient" }, { "trees", "ancients" }, { "woods", "the forest" },
			{ "world", { light = "world", heavy = "Azeroth" } }, { "earth", { light = "earth", heavy = "the world-soul" } },
			{ "ground", "the earth" }, { "sky", "the heavens" },
			-- creatures and gear
			{ "cat", "nightsaber" }, { "horse", "nightsaber" }, { "bird", "hippogryph" }, { "owl", "wise one" }, { "dog", "hound" },
			{ "sword", "glaive" }, { "weapon", "glaive" }, { "knife", "blade" },
			{ "monster", { light = "monster", heavy = "fell beast" } }, { "monsters", { light = "monsters", heavy = "fell beasts" } },
			-- time
			{ "tonight", "this night" }, { "today", "this day" },
			{ "tomorrow", "when the moon next rises" }, { "later", "in time" }, { "soon", "ere long" },
			{ "year", "season" }, { "years", "seasons" }, { "hour", "passing of the moon" },
			{ "minute", "moment" }, { "minutes", "moments" }, { "week", "turning of the moon" },
			-- drink and food
			-- "drink" itself is left alone (not swapped to "moonberry wine") -- it's ambiguous
			-- between the noun ("a drink") and the verb ("to drink"), and swapping it
			-- unconditionally broke the verb usage ("I will drink a beer." -> "I will moonberry
			-- wine a moonberry wine."). "beer"/"alcohol" already carry the Kaldorei flavor for
			-- the noun case without touching the verb.
			{ "beer", "moonberry wine" }, { "alcohol", "moonberry wine" },
			{ "bar", "the inn" }, { "pub", "the inn" }, { "food", "forest fare" },
			{ "i'm hungry", "I am wanting forest fare" }, { "i'm starving", "I could eat my fill and more" },
			{ "i'm tired", "I am sorely weary" }, { "i'm cold", "the chill has found me" },
			-- manner / idiom
			{ "long time", "ages" }, { "a long time", "an age" }, { "forever", "ten thousand years" }, { "ages", "ten thousand years" },
			{ "humans", "the short-lived" }, { "human", "short-lived one" }, { "elf", "kaldorei" }, { "elves", "kaldorei" },
			{ "courage", "valor" }, { "secret", "hidden truth" }, { "rumor", "tale carried on the wind" }, { "journey", "long path" },
			{ "come on", "come" }, { "calm down", "be at peace" }, { "relax", "be at peace" },
			{ "be careful", "tread carefully" }, { "take care", "Elune watch over you" },
			{ "right now", "at once" }, { "hurry", "make haste" },
			{ "shut up", "be still" }, { "be quiet", "be still" },
			{ "no problem", "it is no matter" }, { "it's fine", "it is well" },
			{ "don't worry", "do not fash yourself" }, { "no worries", "think nothing of it" },
			{ "of course", "of course, surely" }, { "for sure", "truly, for certain" },
			{ "a lot of", "a great many" }, { "a little bit", "a small measure" }, { "a little", "a small measure" },
			{ "very good", "most fine" }, { "very bad", "most grievous" },
			{ "by the way", "mind you" }, { "in my opinion", "as I see it" }, { "to be honest", "in truth" }, { "honestly", "in truth" },
			{ "oh well", "so be it" },
			{ "good job", "well done, friend" }, { "well done", "well done indeed" }, { "nice work", "fine work there" },
			{ "my bad", "the fault is mine" }, { "it's my fault", "the fault is mine" }, { "not my fault", "no fault of mine" },
			{ "makes sense", "that follows" }, { "doesn't make sense", "that follows no reason" },
			{ "long story short", "in short" }, { "to make a long story short", "in short" },
			{ "at the end of the day", "when all is said and done" },
			{ "from now on", "from this day on" },
			{ "once in a while", "now and again" }, { "every now and then", "now and again" },
			{ "all the time", "ever and always" }, { "most of the time", "more often than not" }, { "the whole time", "the whole of the time" },
			{ "right away", "at once, without delay" }, { "as soon as possible", "swift as you are able" },
			{ "once and for all", "once and for all time" },
			{ "little by little", "step by step" },
			{ "piece of cake", "no great matter" }, { "easy as pie", "simple as drawing breath" },
			{ "hard as a rock", "unyielding as stone" },
			{ "once upon a time", "long ago" }, { "the whole thing", "all of it" }, { "the whole place", "all of this place" },
			{ "the whole world", "all the world" }, { "the best", "the finest" }, { "the worst", "the sorriest" },
			{ "thank goodness", "thanks be to Elune" }, { "thank god", "thanks be to Elune" },
			{ "oh my god", "by Elune" }, { "oh my goodness", "by Elune" },
			{ "for goodness sake", "for the love of the moon" }, { "good grief", "by the moon" },
			{ "gut feeling", "a feeling in the bones" }, { "sixth sense", "the old instinct" },
			{ "rule of thumb", "a rule long held" },
			{ "hit the nail on the head", "struck it square" },
			{ "break a leg", "may fortune favor you" },
			{ "cross your fingers", "pray to Elune for fortune" }, { "knock on wood", "pray to Elune for fortune" },
			{ "better safe than sorry", "caution serves better than regret" },
			{ "actions speak louder than words", "deeds carry farther than words" },
			{ "where there's a will there's a way", "a steady will finds its path" },
			{ "when in rome", "when among strangers, honor their ways" },
			{ "time will tell", "time will tell" }, { "only time will tell", "only time will tell" },
			{ "out of nowhere", "from nowhere at all" }, { "out of the blue", "from nowhere at all" },
			{ "once more", "once again" }, { "one more time", "once again" },
			-- heavy-only Darnassian swaps
			{ "thank you", { light = "thank you", heavy = "ishnu-dal-dieb" } },
			{ "thanks", { light = "thanks", heavy = "ishnu-dal-dieb" } },
			{ "friend", { light = "friend", heavy = "dalah'surfal" } },
			{ "friends", { light = "friends", heavy = "dalah'surfal" } },
			{ "goodbye", { light = "goodbye", heavy = "ande'thoras-ethil" } },
			{ "farewell", { light = "farewell", heavy = "ande'thoras-ethil" } },
			{ "hello", { light = "hello", heavy = "ishnu-alah" } },
			{ "greetings", { light = "greetings", heavy = "ishnu-alah" } },
			{ "warrior", { light = "warrior", heavy = "sentinel" } }, { "warriors", { light = "warriors", heavy = "sentinels" } },
			{ "soldier", { light = "soldier", heavy = "sentinel" } }, { "soldiers", { light = "soldiers", heavy = "sentinels" } },
			{ "guard", { light = "guard", heavy = "sentinel" } }, { "guards", { light = "guards", heavy = "sentinels" } },
			{ "hunter", { light = "hunter", heavy = "huntress" } },
			{ "druid", { light = "druid", heavy = "shan'do" } }, { "teacher", { light = "teacher", heavy = "shan'do" } }, { "master", { light = "master", heavy = "shan'do" } },
			{ "student", { light = "student", heavy = "thero'shan" } }, { "apprentice", { light = "apprentice", heavy = "thero'shan" } },
			{ "orc", { light = "orc", heavy = "green-skinned despoiler" } }, { "orcs", { light = "orcs", heavy = "green-skinned despoilers" } },
			-- "the horde" is matched first so it wins over the single-word rule below and doesn't
			-- double up into "the the Horde" (see Loom/context.md / Voices/context.md).
			{ "the horde", { light = "the horde", heavy = "the Horde" } },
			{ "horde", { light = "horde", heavy = "the Horde" } },
			{ "watch out", "have a care" }, { "look out", "have a care" },
			-- the shared Lexicon renders a raid/dungeon boss as "champion" and a tank as
			-- "shield-bearer" before voice rules run
			{ "champion", { light = "great foe", heavy = "fell warlord" } }, { "champions", { light = "great foes", heavy = "fell warlords" } },
			{ "shield-bearer", { light = "shield-bearer", heavy = "bulwark" } }, { "shield-bearers", { light = "shield-bearers", heavy = "bulwarks" } },
			{ "band", "company" }, { "enemy", { light = "enemy", heavy = "foe" } }, { "enemies", { light = "enemies", heavy = "foes" } },
			{ "gold", { light = "gold", heavy = "coin" } }, { "money", "coin" },
			{ "need help", "need aid" }, { "your help", "your aid" }, { "my help", "my aid" }, { "some help", "some aid" },
			{ "sorry", "my apologies" }, { "dinner", "the evening meal" }, { "snack", "morsel" },
			-- added nouns
			{ "road", "path" }, { "roads", "paths" }, { "city", "citadel" }, { "cities", "citadels" },
			{ "guild", "fellowship" }, { "guilds", "fellowships" }, { "warband", "fellowship" }, { "warbands", "fellowships" },
			{ "hurry up", "make haste" }, { "an vexing", "a vexing" },
			{ "win the", "triumph in the" }, { "won the", "triumphed in the" }, { "wins the", "triumphs in the" }, { "winning the", "triumphing in the" },
			{ "win a", "triumph in a" }, { "won a", "triumphed in a" }, { "win this", "triumph in this" }, { "won this", "triumphed in this" }, { "guildmates", "fellows" }, { "guildies", "fellows" },
			{ "armor", "raiment" }, { "armour", "raiment" }, { "bow", "longbow" },
			{ "go home", "fare to the grove" }, { "going home", "faring to the grove" }, { "went home", "fared to the grove" },
			{ "head home", "fare to the grove" }, { "heading home", "faring to the grove" }, { "headed home", "fared to the grove" },
			-- added smalltalk / sloppy words (mid-sentence; whole-remark ones are intents)
			{ "maybe", "perhaps" },
			{ "yeah", "yes" }, { "yep", "yes" }, { "yup", "yes" }, { "nope", "no" }, { "nah", "no" },
			{ "okay", "well" }, { "ok", "well" }, { "alright", "well" },
			{ "hi", "well met" }, { "hey", "hail" }, { "bye", "farewell" },
			-- "a/an" repairs: the engine does not turn "an" back into "a" after a swap
			{ "an hour", "a passing of the moon" }, { "an owl", "a wise one" }, { "an elf", "a kaldorei" },
			{ "an enemy", { light = "an enemy", heavy = "a foe" } },
			{ "an orc", { light = "an orc", heavy = "a green-skinned despoiler" } },
			{ "an apprentice", { light = "an apprentice", heavy = "a thero'shan" } },
			{ "an evil", "a fel" }, { "an wrathful", "a wrathful" }, { "an mighty", "a mighty" },
			{ "an amazing", "a wondrous" }, { "an awesome", "a wondrous" },
			{ "an old man", "an elder" }, { "an old woman", "an elder" },
		},

		-- ===================================================================
		-- GUARDS -- single ambiguous words, resolved by immediate neighbor. Allow-lists
		-- preferred over catch-all block-lists wherever the "everything else" case can't be
		-- bounded safely (see update.md's gotcha notes); the WoW-jargon pairs below mirror
		-- Dwarf/Troll's established (already-reviewed) fallback pattern.
		-- ===================================================================
		guards = {
			{ word = "right", to = "truly so", after = { "is", "are", "that's", "thats", "you're", "youre" } },
			{ word = "like", to = "like", after = { "i", "we", "you", "they", "he", "she", "do", "does", "did", "don't", "not", "really", "truly", "just", "also", "would", "will", "to", "still", "always", "never", "also", "kinda", "sorta" } },
			{ word = "back", to = "into the shadows", after = { "get", "go", "come", "head", "turn", "step", "fall", "pull", "sit", "stand", "move" } },
			{ word = "run", to = "guide", before = { "the", "this", "that" } },
			{ word = "pull", to = "draw forth", before = { "the", "it", "them" } },
			{ word = "pull", to = "haul", notBefore = { "the", "it", "them" } },
			{ word = "tank", to = "hold the line against", before = { "it", "this", "them", "the", "that", "these", "champion", "boss" } },
			{ word = "tank", to = "hold the line", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss" } },
			{ word = "roll", to = "cast the bones", after = { "i'll", "we'll", "just" } },
			{ word = "roll", to = "tumble", notAfter = { "i'll", "we'll", "just" } },
			{ word = "drop", to = "yield", after = { "boss", "the" } },
			{ word = "drop", to = "fall", notAfter = { "boss", "the" } },
			{ word = "farm", to = "harvest", before = { "it", "this", "gold" } },
			{ word = "farm", to = "tend the grove", notBefore = { "it", "this", "gold" } },
			{ word = "pop", to = "unleash", before = { "it", "cooldown", "trinket" } },
			{ word = "pop", to = "burst forth", notBefore = { "it", "cooldown", "trinket" } },
			{ word = "stack", to = "gather as one", before = { "up", "on" } },
			{ word = "stack", to = "pile", notBefore = { "up", "on" } },
			{ word = "split", to = "divide the spoils", before = { "loot", "it" } },
			{ word = "split", to = "part", notBefore = { "loot", "it" } },
			{ word = "wipe", to = "have fallen", after = { "we", "that's", "thats" } },
			{ word = "wipe", to = "cleanse", notAfter = { "we", "that's", "thats" } },
			{ word = "kite", to = "lead a merry chase", before = { "it", "them" } },
			{ word = "kite", to = "fly a kite", notBefore = { "it", "them" } },
			{ word = "mark", to = "mark the foe", before = { "it", "them", "the" } },
			{ word = "mark", to = "take note of", notBefore = { "it", "them", "the" } },
			{ word = "sap", to = "still their mind", before = { "it", "them" } },
			{ word = "sap", to = "drain", notBefore = { "it", "them" } },
			{ word = "check", to = "take heed of", before = { "it", "this", "that" } },
			{ word = "check", to = "see to", notBefore = { "it", "this", "that" } },
			{ word = "pass", to = "pass the spoils", before = { "it", "that", "on" } },
			{ word = "pass", to = "let pass", notBefore = { "it", "that", "on" } },
			{ word = "focus", to = "turn our sight upon", before = { "it", "them", "target" } },
			{ word = "focus", to = "attend closely", notBefore = { "it", "them", "target" } },
			{ word = "spot", to = "mark", before = { "the", "a" } },
			{ word = "spot", to = "notice", after = { "i", "you", "we" } },
			{ word = "aggro", to = "draw their wrath", before = { "the", "it", "them" } },
			{ word = "queue", to = "take your place in line", before = { "for", "up" } },
			{ word = "invite", to = "bid welcome", before = { "me", "us", "to" } },
			{ word = "tag", to = "mark", before = { "it", "them" } },
			-- adjective "close" ("nearby"), not the verb "close" (to shut) -- only swap when a
			-- linking verb/predicate context precedes it (see semantics.modifiers' note above).
			-- notBefore also blocks the word "by" so "close by the gate" (already carrying its
			-- own "by") doesn't double into "close by by the gate".
			{ word = "close", to = "close by", after = { "is", "are", "am", "was", "were", "stay", "staying", "remain", "remains", "keep", "keeping", "get", "gets", "getting", "came", "come", "comes", "too", "so", "very", "quite" }, notBefore = { "to", "by" } },

			-- The shared Lexicon's own gaming-slang normalization pass runs before this voice's
			-- own semantics.verbs ever sees the text, and it already renames
			-- "mount"/"mounts"/"mounted" -> "steed"/"steeds"/"astride" and bare "loot" -> "spoils"
			-- as flavor nouns, so this voice's own "mount"/"dismount" verb entries above never
			-- get a chance to fire on those forms ("I will mount my nightsaber." comes out
			-- "I will steed my steed." before it even reaches our rules; see Voices/HumanV3.lua for
			-- the first instance of this fix). These guards catch the verb-context occurrence by
			-- its neighbor (a modal/subject pronoun immediately before it, never seen before a
			-- genuine noun use of the word) and restore the verb reading in this voice's own
			-- flavor, letting whatever object already follows attach exactly as it would have to
			-- the real verb.
			{ word = "steed", to = "mount the nightsaber", after = { "will", "shall" }, atEnd = true },
			{ word = "steed", to = "mount", after = { "will", "shall" } },
			{ word = "steeds", to = "mounts the nightsaber", after = { "he", "she", "it" }, atEnd = true },
			{ word = "steeds", to = "mounts", after = { "he", "she", "it" } },
			{ word = "astride", to = "mounted the nightsaber", after = { "i", "you", "he", "she", "it", "we", "they" }, atEnd = true },
			{ word = "astride", to = "mounted", after = { "i", "you", "he", "she", "it", "we", "they" } },
			{ word = "spoils", to = "loot", after = { "i", "you", "we", "they", "will", "shall", "to", "and", "then", "can", "must", "should", "let" } },
			-- Same upstream collision, but for the noun: "horse"/"horses" are *also* renamed to
			-- "steed"/"steeds" by the shared Lexicon, so this voice's own "horse" -> "nightsaber"
			-- phrase entry is equally dead. Anything that isn't the verb-context match above
			-- (i.e. not immediately after "will"/"shall"/"he"/"she"/"it") is the noun sense.
			{ word = "steed", to = "nightsaber", notAfter = { "will", "shall" } },
			{ word = "steeds", to = "nightsabers", notAfter = { "he", "she", "it" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- clause / sentence-structure reshaping into the solemn, formal register.
	-- ===================================================================
	syntax = {
		{ pattern = "^I think (.+)", replace = "I believe %1", chance = 0.6 },
		{ pattern = "^I guess (.+)", replace = "I believe %1", chance = 0.5 },
		{ pattern = "^I suppose (.+)", replace = "I believe %1", chance = 0.5 },
		{ pattern = "^I am going to (.+)", replace = "I go now to %1", minLevel = "light", sentenceType = "statement" },
		{ pattern = "^I do not know (.+)", replace = "I know not %1", minLevel = "heavy" },
		{ pattern = "^do you know (.+)%?$", replace = "do you know %1, friend?", sentenceType = "question" },
		{ pattern = "^do you want (.+)%?$", replace = "do you wish %1?", sentenceType = "question", chance = 0.6 },
		{ pattern = "^would you like (.+)%?$", replace = "would you wish %1?", sentenceType = "question", chance = 0.6 },
		{ pattern = "^can you (.+)%?$", replace = "will you %1?", sentenceType = "question" },
		{ pattern = "^could you (.+)%?$", replace = "would you %1?", sentenceType = "question" },
		{ pattern = "^are you (.+)%?$", replace = "are you %1, friend?", sentenceType = "question", chance = 0.5 },
		{ pattern = "^why don't we (.+)%?$", replace = "why do we not %1?", sentenceType = "question" },
		{ pattern = "^why don't you (.+)%?$", replace = "why do you not %1?", sentenceType = "question" },
		{ pattern = "^what do you think about (.+)%?$", replace = "what say you of %1?", sentenceType = "question" },
		{ pattern = "^how about we (.+)%?$", replace = "shall we %1?", sentenceType = "suggestive" },
		{ pattern = "^how about (.+)%?$", replace = "what of %1?", sentenceType = "suggestive" },
		{ pattern = "^maybe we should (.+)", replace = "perhaps we ought to %1", sentenceType = "suggestive", chance = 0.6 },
		{ pattern = "^we should (.+)", replace = "we ought to %1", sentenceType = "suggestive", chance = 0.5 },
		{ pattern = "^you should (.+)", replace = "you ought to %1", sentenceType = "suggestive", chance = 0.5 },
		{ pattern = "^let's (.+)", replace = "let us %1", sentenceType = "suggestive", chance = 0.5 },
		{ pattern = "^please (.+)", replace = "I ask that you %1", sentenceType = "imperative", chance = 0.4 },
		{ pattern = "^can you please (.+)%?$", replace = "would you %1?", sentenceType = "question" },
		{ pattern = "^go (.+)!$", replace = "go now, %1!", sentenceType = "imperative", chance = 0.5 },
		{ pattern = "^stop (.+)!$", replace = "cease %1!", sentenceType = "imperative", chance = 0.5 },
		{ pattern = "^look out!?$", replace = "have a care!", sentenceType = "exclamation" },
		{ pattern = "^watch out!?$", replace = "have a care!", sentenceType = "exclamation" },
		{ pattern = "^if I (.+), then (.+)", replace = "if I %1, then %2", sentenceType = "statement" },
		{ pattern = "^even if (.+)", replace = "even if %1, come what may", chance = 0.3 },
		{ pattern = "^unless (.+)", replace = "unless %1, mind you", chance = 0.3 },
		{ pattern = "^kind of (.+)", replace = "somewhat %1", minLevel = "heavy" },
		{ pattern = "^sort of (.+)", replace = "somewhat %1", minLevel = "heavy" },
		{ pattern = "^this is so (.+)", replace = "this is truly %1", minLevel = "heavy" },
		{ pattern = "^that is so (.+)", replace = "that is truly %1", minLevel = "heavy" },
		{ pattern = "^why is this happening", replace = "why does this come to pass", minLevel = "heavy" },
		{ pattern = "^this is ridiculous", replace = "this is folly", minLevel = "heavy" },
		{ pattern = "^this is unfair", replace = "this is unjust", minLevel = "heavy" },
		{ pattern = "^in the morning", replace = "with the sunrise", chance = 0.4 },
		{ pattern = "^at night", replace = "beneath Elune's light", chance = 0.4 },
		{ pattern = "^right now, (.+)", replace = "even now, %1" },
		{ pattern = "^over here!?$", replace = "to me!", sentenceType = "exclamation" },
		{ pattern = "^over there!?$", replace = "yonder!", sentenceType = "exclamation" },
		{ pattern = "^heal me!?$", replace = "I have need of Elune's mercy!", sentenceType = "exclamation" },
		{ pattern = "^focus the healer!?$", replace = "strike the healer first!", sentenceType = "imperative" },
		{ pattern = "^save your cooldowns", replace = "hold your power in reserve", minLevel = "heavy" },
		{ pattern = "^we need a tank", replace = "we have need of one to bear the blows", minLevel = "heavy" },
		{ pattern = "^we need a healer", replace = "we have need of a healer's hand", minLevel = "heavy" },
		{ pattern = "^does anyone need (.+)%?$", replace = "does anyone have need of %1?", sentenceType = "question" },
	},

	-- ===================================================================
	-- PHONOLOGY -- the Kaldorei register has no sound-shift accent; it is carried entirely
	-- by vocabulary and syntax, so there are no phonology rules (matches the old voice,
	-- which never altered spelling/pronunciation).
	-- ===================================================================
	phonology = {
		rules = {},
		exclude = {},
	},

	-- ===================================================================
	-- CADENCE -- slow, unhurried rhythm; softeners are kept (this voice is gentle, not terse).
	-- ===================================================================
	cadence = {
		stripSofteners = {},
		punctuation = {},
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies and cooldown-gated flavor lines.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = {
				mode = "replace",
				triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" },
				phrases = { "Ishnu-alah", "Ishnu-alah, friend", "Greetings, friend", "Well met, friend", "Well met, young one", "Greetings to you", "Welcome, friend", "Elune's light upon you", "Be welcome here", "Good to see you, friend", "Greetings, and well met" },
			},
			parting = {
				mode = "replace",
				triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" },
				phrases = { "Elune-adore", "Elune-adore, friend", "Elune be with you", "Farewell, friend", "Farewell, and safe travels", "Until we meet again", "Until the next moonrise", "Walk in Elune's light", "Walk gently, friend", "Go safely, friend", "May we meet again soon", "Farewell for now" },
			},
			agreement = {
				mode = "replace",
				triggers = { "yes", "yeah", "yep", "yup", "sure", "ok", "okay", "alright", "indeed", "agreed" },
				phrases = { "It is so", "Yes", "Indeed", "Agreed", "I agree", "Just so", "Of course", "Certainly", "Very well", "I think the same", "We are of one mind", "You speak truly", "Elune wills it" },
			},
			disagreement = {
				mode = "replace",
				triggers = { "no", "nope", "nah", "never", "no way" },
				phrases = { "No", "It is not so", "That cannot be", "I think not", "I disagree", "I cannot agree", "Surely not", "I do not think so", "That is not how I see it", "I must refuse", "Not so, friend" },
			},
			thanks = {
				mode = "replace",
				triggers = { "thanks", "thank you", "thx", "ty", "thankyou", "tysm" },
				phrases = { "My thanks", "My thanks, friend", "Thank you", "Thank you, friend", "Many thanks", "I thank you", "You have my thanks", "I am grateful", "I am in your debt", "That is kind of you", "Elune bless you for it" },
			},
			apology = {
				mode = "replace",
				triggers = { "sorry", "my bad", "apologies", "my apologies" },
				phrases = { "Forgive me", "I am sorry", "My apologies", "I apologize", "Please forgive me", "I beg your pardon", "I am sorry, friend", "That was my fault", "The fault is mine", "I regret that", "Pardon me" },
			},
			warning = {
				mode = "replace",
				triggers = { "watch out", "look out", "careful", "danger", "incoming", "behind" },
				phrases = { "Tread carefully", "Be watchful", "Caution, friend", "Behind you, the shadows move" },
			},
			battlecry = {
				mode = "replace",
				triggers = { "charge", "attack", "for the alliance", "lets go", "let's go" },
				phrases = { "For Kalimdor", "Ande'thoras-ethil", "Strike now", "For the Kaldorei" },
			},
			rally = {
				mode = "replace",
				triggers = { "go", "move", "come" },
				phrases = { "Let us go", "Onward", "Move swiftly", "Come" },
			},
			victory = {
				mode = "replace",
				triggers = { "we won", "victory", "gg", "good game", "well played", "well fought", "wp" },
				phrases = { "Well fought", "Elune honors you", "The ancients would be proud", "A worthy hunt" },
			},
			waiting = {
				mode = "replace",
				-- the global lexicon normalizes brb/bbl/bbs to these neutral phrases before this
				-- voice ever sees the remark, so all of them must be listed as triggers too.
				triggers = {
					"wait", "hold on", "one sec", "give me a sec", "brb",
					"back shortly", "back in a moment", "back later", "back soon",
					"i will return shortly", "i will return later", "i will return soon",
				},
				phrases = { "I will return with the next moonrise", "A moment, I must step into the shadows", "I return shortly" },
			},
			afk = {
				mode = "replace",
				triggers = { "afk" },
				phrases = { "I step away, the forest calls", "Away a moment" },
			},
			resources = {
				mode = "replace",
				triggers = { "low on mana", "oom", "no mana", "out of mana" },
				phrases = { "My power wanes", "I need a moment under the moon, I am drained" },
			},
			readyCheck = {
				mode = "replace",
				triggers = { "ready", "im ready", "i am ready", "ready check" },
				phrases = { "I am ready", "Ready", "The moon is high, I am ready" },
			},
			notReady = {
				mode = "replace",
				triggers = { "not ready", "one moment", "not yet" },
				phrases = { "A moment, I am not yet ready", "Patience, I am not prepared" },
			},
			idk = {
				mode = "replace",
				triggers = { "idk", "i dont know", "i don't know", "dunno", "not sure" },
				phrases = { "I do not know", "That is hidden from me", "Even the ancients cannot say" },
			},
			lol = {
				mode = "replace",
				triggers = { "lol", "lmao", "haha", "hahaha", "rofl" },
				phrases = { "*soft laugh*", "Ha, you amuse me", "*smiles faintly*", "Heh" },
			},
			wow = {
				mode = "replace",
				triggers = { "wow", "whoa", "woah", "omg" },
				phrases = { "By Elune", "Elune be praised", "Goddess", "Astonishing" },
			},
			frustration = {
				mode = "replace",
				triggers = { "damn" },
				phrases = { "Curse this", "Elune give me patience", "A shadow on this day" },
			},
			dismay = {
				mode = "replace",
				triggers = { "oh no" },
				phrases = { "No", "Elune protect us", "This is ill" },
			},
			stop = {
				mode = "replace",
				triggers = { "stop" },
				phrases = { "Hold", "Be still", "Stay your hand" },
			},
			whatever = {
				mode = "replace",
				triggers = { "whatever" },
				phrases = { "As you wish", "It is of no matter" },
			},
			please = {
				mode = "replace",
				triggers = { "please" },
				phrases = { "Please", "I ask this of you", "If you would" },
			},
			help = {
				mode = "replace",
				triggers = { "help" },
				phrases = { "I need aid", "Help me", "To my side" },
			},
			where = {
				mode = "replace",
				triggers = { "where" },
				phrases = { "Where are you, friend?", "Where has everyone gone?" },
			},
			followMe = {
				mode = "replace",
				triggers = { "follow" },
				phrases = { "Follow me", "Walk with me", "This way" },
			},
			omw = {
				mode = "replace",
				triggers = { "omw" },
				phrases = { "I am coming", "I come", "On my way" },
			},
			inc = {
				mode = "replace",
				triggers = { "inc" },
				phrases = { "They come", "Enemies approach", "Incoming" },
			},
			wb = {
				mode = "replace",
				triggers = { "wb" },
				phrases = { "Welcome back, friend", "You return" },
			},
			welcome = {
				mode = "replace",
				triggers = { "welcome" },
				phrases = { "Welcome", "Ishnu-alah, welcome", "Welcome, friend", "Be welcome", "You are most welcome", "Welcome here" },
			},
			youreWelcome = {
				mode = "replace",
				triggers = { "yw", "you are welcome", "you're welcome", "np", "no problem", "no trouble", "no worries" },
				phrases = { "You are welcome", "You are most welcome", "It was no trouble", "Think nothing of it", "Gladly done", "It was my pleasure", "Happy to help", "Of course, friend", "It was freely given", "There is no debt between friends" },
			},
			congrats = {
				mode = "replace",
				triggers = { "congrats", "congratulations", "grats", "gratz", "gz", "well done", "nice job", "good job" },
				phrases = { "Congratulations", "Congratulations, friend", "Well done", "Well done indeed", "A fine achievement", "You have earned it", "I am glad for you", "Elune smiles on you", "My congratulations", "Truly well done" },
			},
			goodluck = {
				mode = "replace",
				-- the shared lexicon rewrites gl/glhf into these variants before this voice sees them
				triggers = { "good luck", "gl", "glhf", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "good fortune" },
				phrases = { "Good fortune", "Good luck, friend", "Elune be with you", "May the moon light your path", "May Elune guide you", "Fortune favor you", "Fight well, friend", "May your blades stay sharp", "Go with Elune's light", "I wish you good fortune", "Good fortune and a steady hand" },
			},
			gtg = {
				mode = "replace",
				triggers = { "gtg", "got to go", "gotta go" },
				phrases = { "I must go", "The forest calls me away", "I take my leave" },
			},
			fight = {
				mode = "replace",
				triggers = { "fight" },
				phrases = { "To battle", "Let us fight", "Draw your blades" },
			},
			why = {
				mode = "replace",
				triggers = { "why" },
				phrases = { "Why?", "For what purpose?", "And why is that?" },
			},
			what = {
				mode = "replace",
				triggers = { "what" },
				phrases = { "What is it?", "What has happened?", "Speak" },
			},
			howlong = {
				mode = "replace",
				triggers = { "how long" },
				phrases = { "How long?", "How much longer must we wait?" },
			},
			who = {
				mode = "replace",
				triggers = { "who" },
				phrases = { "Who walks there?", "And who are you?" },
			},
			anyone = {
				mode = "replace",
				triggers = { "anyone" },
				phrases = { "Is anyone there?", "Does anyone hear me?" },
			},
			meet = {
				mode = "replace",
				triggers = { "nice to meet you", "pleased to meet you" },
				phrases = { "Ishnu-alah, friend", "It is good to meet you", "Well met, friend", "Elune smiles on our meeting", "Welcome, friend" },
			},
			news = {
				mode = "replace",
				triggers = { "what news", "how fare you", "what is up" },
				phrases = { "What news from the forest", "What word do you bring", "What has the moon shown you", "What news", "How fares the world", "What does the forest whisper to you" },
			},
			smalltalk = {
				mode = "replace",
				triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going", "whats up", "what's up", "sup" },
				phrases = { "How do you fare", "I am well, and you", "Elune keeps me, and you", "I fare well, friend", "Well enough, young one" },
			},
			niceExclaim = {
				mode = "replace",
				triggers = { "nice" },
				phrases = { "Elune smiles on this", "How fine", "That is well", "A blessing" },
			},
			timeOfDay = {
				mode = "replace",
				triggers = { "good morning", "good day" },
				phrases = { "Good morning", "Good morning, friend", "A good morning to you", "Good morning to you", "Good day, friend", "The sun rises, good morning", "Good day to you", "A fine morning, friend", "Good morning, and well met" },
			},
			eveningGreet = {
				mode = "replace",
				triggers = { "good evening", "good afternoon" },
				phrases = { "Good evening", "Good evening, friend", "A good evening to you", "Good evening to you", "The moon rises, good evening", "Good evening, and well met", "A fine evening, friend", "Good afternoon, friend" },
			},
			nightGreet = {
				mode = "replace",
				triggers = { "good night" },
				phrases = { "Good night", "Good night, friend", "Elune watch over your rest", "Rest well, friend", "Sleep well", "Good night, and rest well", "May Elune guard your sleep", "Peaceful dreams, friend" },
			},
			-- Only on exclamations that speak of a fight: no stock openers or leads (the voice
			-- comes from word choice, see docs/VOICE_THEMES.md rule 1).
			exclaimTail = {
				mode = "suffix",
				sentenceTypes = { exclamation = true },
				requiresCombatVerb = true,
				combatPattern = "fight",
				phrases = { "Elune guide our blades!", "For Kalimdor!", "The ancients stir!", "Let none pass the vigil!" },
			},
		},
	},

	hooks = {
		addressForTarget = {
			female = { brother = "sister" },
			male = { sister = "brother" },
		},
	},
})
