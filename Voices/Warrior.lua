local _, ns = ...

-- Warrior voice, rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua). A class
-- voice (not a race): universal martial flavor available to any warrior of any race/faction
-- (see Lexicon/Nicknames.lua's warrior table, which nicknames every playable race).
-- Mined from the old hand-written Warrior.lua: blunt, battle-worn, glory-and-scars speech,
-- shield-brother/sister/sibling address, martial vocabulary, clipped command-speech at heavy
-- (dropped helper verbs, trailing "." -> "!") -- restructured, not reinvented.
-- This voice has no phonological sound-shift (no dialect spelling); its accent is carried by
-- vocabulary/register, clipped syntax and punctuation rather than a sound shift, same design
-- choice as Voices/Paladin.lua and Voices/Hunter.lua.
-- The old file's "thick"-table drop of "please"/"kindly" is reproduced via cadence's
-- stripSofteners, applied at both levels for the same reason Voices/Hunter.lua's migration
-- note gives: Pipeline's cadence config isn't level-gated, so a soldier is simply never very
-- deferential in this voice (light still keeps the softener out, just with less other accent).
-- The old file's heavy-only ". -> !" forcing is instead a `minLevel = "heavy"` syntax rule
-- below, which keeps that part of the accent properly heavy-only.

ns.RegisterVoiceV2({
	meta = {
		id = "warrior",
		label = "Warrior",
		kind = "class",
		allLower = false,
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.30, randomFlavorChance = 0 },
			heavy = { densityCap = 0.55, randomFlavorChance = 0.03 },
		},
	},

	-- ===================================================================
	-- MORPHOLOGY -- lean by design (see header note). The old file's "thick" level dropped
	-- leading pronouns/helper-verbs rather than shifting sounds; that effect is reproduced via
	-- syntax patterns instead, since Pipeline's morphology tables are for per-word substitution,
	-- not for dropping words outright.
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
	-- SEMANTICS: VERBS -- movement, combat, healing, social, trade, callouts, cognition.
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = "march", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "marches", ing = "marching", ed = "marched" } },
			{ root = "walk", to = "march", regular = true, forms = { s = "marches", ing = "marching", ed = "marched" } },
			{ root = "run", to = "run", regular = true },
			{ root = "climb", to = "scale", regular = true },
			{ root = "jump", to = "vault", regular = true },
			{ root = "move", to = "advance", regular = true },
			{ root = "follow", to = "fall in behind", regular = true, forms = { s = "falls in behind", ing = "falling in behind", ed = "fell in behind" } },
			-- NOTE: a plain "wait" -> "hold" verb entry was deliberately dropped: Lexicon/Gaming.lua
			-- normalizes "camp" to "lie in wait" upstream, and this voice would otherwise re-match
			-- the bare word "wait" inside that idiom and mangle it into "lie in hold".
			{ root = "stop", to = "halt", regular = true },
			{ root = "come", to = "advance", sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { s = "advances", ing = "advancing", ed = "advanced" } },
			{ root = "stay", to = "hold fast", regular = true, forms = { s = "holds fast", ing = "holding fast", ed = "held fast" } },
			{ root = "join", to = "fall in with", obj = true, regular = true, forms = { s = "falls in with", ing = "falling in with", ed = "fell in with" } },
			{ root = "hurry", to = "make haste", regular = true, forms = { s = "makes haste", ing = "making haste", ed = "made haste" } },
			-- "leave"/"left" are ambiguous with nouns/objects ("leave me alone", "the left flank"), so
			-- they are handled by neighbor guards below instead of a verb entry.
			{ root = "arrive", to = "report in", regular = true, forms = { s = "reports in", ing = "reporting in", ed = "reported in" } },
			{ root = "return", to = "return", regular = true },
			{ root = "enter", to = "breach", regular = true },
			{ root = "hide", to = "take cover", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "takes cover", ing = "taking cover", ed = "took cover" } },
			{ root = "sneak", to = "move quiet", regular = true, forms = { s = "moves quiet", ing = "moving quiet", ed = "moved quiet" } },
			{ root = "mount", to = "mount up", regular = true, forms = { s = "mounts up", ing = "mounting up", ed = "mounted up" } },
			{ root = "dismount", to = "dismount", regular = true },
			{ root = "swim", to = "wade through", sourceForms = { s = "swims", ing = "swimming", ed = "swam" }, forms = { s = "wades through", ing = "wading through", ed = "waded through" } },
			{ root = "fly", to = "fly", sourceForms = { s = "flies", ing = "flying", ed = "flew" }, forms = { s = "flies", ing = "flying", ed = "flew" } },
			{ root = "fall", to = "go down", sourceForms = { s = "falls", ing = "falling", ed = "fell" }, forms = { s = "goes down", ing = "going down", ed = "went down" } },
			{ root = "lead", to = "take point for", obj = true, sourceForms = { s = "leads", ing = "leading", ed = "led" }, forms = { s = "takes point for", ing = "taking point for", ed = "took point for" } },
			{ root = "scout", to = "scout", regular = true },
			{ root = "patrol", to = "walk the line", regular = true, forms = { s = "walks the line", ing = "walking the line", ed = "walked the line" } },
			{ root = "march", to = "march", regular = true },

			-- combat
			{ root = "fight", to = "fight", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "fights", ing = "fighting", ed = "fought" } },
			{ root = "attack", to = "strike", regular = true },
			{ root = "kill", to = "cut {obj} down", obj = true, regular = true, forms = { s = "cuts {obj} down", ing = "cutting {obj} down", ed = "cut {obj} down" } },
			{ root = "die", to = "fall", forms = { s = "falls", ing = "bleeding out", ed = "fell" }, sourceForms = { s = "dies", ing = "dying", ed = "died" } },
			{ root = "dodge", to = "sidestep", regular = true },
			{ root = "parry", to = "turn the blade aside", regular = true, forms = { s = "turns the blade aside", ing = "turning the blade aside", ed = "turned the blade aside" } },
			{ root = "charge", to = "charge", regular = true },
			{ root = "retreat", to = "fall back", regular = true, forms = { s = "falls back", ing = "falling back", ed = "fell back" } },
			{ root = "defend", to = "hold the line for", regular = true, obj = true, forms = { s = "holds the line for", ing = "holding the line for", ed = "held the line for" } },
			{ root = "shoot", to = "loose a shot at", obj = true, sourceForms = { s = "shoots", ing = "shooting", ed = "shot" }, forms = { s = "looses a shot at", ing = "loosing a shot at", ed = "loosed a shot at" } },
			{ root = "throw", to = "hurl", sourceForms = { s = "throws", ing = "throwing", ed = "threw" }, regular = true },
			-- "hit" (present == past) is handled by neighbor guards below so a past-tense "he hit me"
			-- is never turned into the present-tense "he strike me".
			{ root = "punch", to = "pummel", regular = true },
			{ root = "smash", to = "shatter", regular = true },
			{ root = "crush", to = "crush", regular = true },
			{ root = "chop", to = "hew down", regular = true, forms = { s = "hews down", ing = "hewing down", ed = "hewed down" } },
			{ root = "stab", to = "run through", regular = true, forms = { s = "runs through", ing = "running through", ed = "ran through" } },
			{ root = "shield", to = "shield", regular = true },
			{ root = "daze", to = "rattle", regular = true }, -- shared Lexicon normalizes stun -> daze upstream
			{ root = "silence", to = "choke off", regular = true, forms = { s = "chokes off", ing = "choking off", ed = "choked off" } }, -- shared Lexicon normalizes interrupt -> silence upstream
			{ root = "provoke", to = "goad", regular = true }, -- shared Lexicon normalizes taunt -> provoke upstream
			{ root = "weaken", to = "wear {obj} down", obj = true, regular = true, forms = { s = "wears {obj} down", ing = "wearing {obj} down", ed = "wore {obj} down" } },
			{ root = "revive", to = "rally", regular = true }, -- shared Lexicon normalizes rez/resurrect -> revive upstream
			{ root = "explode", to = "blow", sourceForms = { s = "explodes", ing = "exploding", ed = "exploded" }, forms = { s = "blows", ing = "blowing", ed = "blew" } },
			{ root = "ambush", to = "jump them from cover", regular = true, forms = { s = "jumps them from cover", ing = "jumping them from cover", ed = "jumped them from cover" } },
			{ root = "surrender", to = "yield", regular = true },
			-- "win"/"lose" take objects ("lose my sword"), so only the intransitive ending forms are
			-- themed, via guards below.
			{ root = "wound", to = "wound", regular = true },
			{ root = "bleed", to = "bleed", sourceForms = { s = "bleeds", ing = "bleeding", ed = "bled" }, forms = { s = "bleeds", ing = "bleeding", ed = "bled" } },
			{ root = "scar", to = "scar", regular = true },
			{ root = "flank", to = "flank", regular = true },
			{ root = "press", to = "press", regular = true },
			-- NOTE: a "hold" -> "hold firm" verb entry was dropped: Lexicon/Texting.lua normalizes
			-- "ily" to "I hold you dear" upstream, and this voice would otherwise re-match the bare
			-- word "hold" inside that idiom and break the word order into "I hold firm you dear".
			{ root = "rout", to = "rout", regular = true },
			{ root = "duel", to = "duel", regular = true },
			{ root = "spar", to = "spar", regular = true },
			{ root = "clash", to = "clash", regular = true },

			-- healing / support
			{ root = "heal", to = "patch {obj} up", obj = true, regular = true, forms = { s = "patches {obj} up", ing = "patching {obj} up", ed = "patched {obj} up" } },
			{ root = "cure", to = "mend", regular = true },
			{ root = "bandage", to = "patch {obj} up", obj = true, regular = true, forms = { s = "patches {obj} up", ing = "patching {obj} up", ed = "patched {obj} up" } },
			{ root = "protect", to = "shield", regular = true },
			{ root = "rescue", to = "extract", regular = true },
			{ root = "save", to = "retrieve", regular = true },
			{ root = "comfort", to = "steady", regular = true },
			{ root = "calm", to = "settle", regular = true },

			-- social
			{ root = "talk", to = "talk", regular = true },
			{ root = "chat", to = "trade words", regular = true, forms = { s = "trades words", ing = "trading words", ed = "traded words" } },
			{ root = "say", to = "say", sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = "says", ing = "saying", ed = "said" } },
			{ root = "tell", to = "tell", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = "tells", ing = "telling", ed = "told" } },
			{ root = "ask", to = "ask", regular = true },
			{ root = "shout", to = "roar", regular = true },
			{ root = "whisper", to = "mutter", regular = true },
			{ root = "laugh", to = "bark a laugh", regular = true, forms = { s = "barks a laugh", ing = "barking a laugh", ed = "barked a laugh" } },
			{ root = "cry", to = "weep", regular = true },
			{ root = "smile", to = "grin", regular = true },
			{ root = "greet", to = "hail", regular = true },
			{ root = "thank", to = "thank", regular = true },
			{ root = "apologize", to = "own it", regular = true, forms = { s = "owns it", ing = "owning it", ed = "owned it" } },
			{ root = "warn", to = "warn", regular = true },
			{ root = "agree", to = "stand with that", regular = true, forms = { s = "stands with that", ing = "standing with that", ed = "stood with that" } },
			{ root = "disagree", to = "stand against that", regular = true, forms = { s = "stands against that", ing = "standing against that", ed = "stood against that" } },
			{ root = "argue", to = "clash words", regular = true, forms = { s = "clashes words", ing = "clashing words", ed = "clashed words" } },
			{ root = "joke", to = "jest", regular = true },
			{ root = "trust", to = "trust", regular = true },
			-- NOTE: a plain "lie" (dishonesty sense) -> "spin tales" verb entry was dropped for the
			-- same reason as "wait" above: it would re-match the word "lie" inside the upstream
			-- "lie in wait" idiom (Lexicon/Gaming.lua's rendering of "camp") and garble it.
			{ root = "boast", to = "brag", regular = true },
			{ root = "complain", to = "grumble", regular = true },
			{ root = "invite", to = "call {obj} up", obj = true, regular = true, forms = { s = "calls {obj} up", ing = "calling {obj} up", ed = "called {obj} up" } },
			{ root = "welcome", to = "welcome {obj}", obj = true, regular = true, forms = { s = "welcomes {obj}", ing = "welcoming {obj}", ed = "welcomed {obj}" } },
			{ root = "hug", to = "clasp", regular = true },
			{ root = "remember", to = "remember", regular = true },
			{ root = "forget", to = "lose track of", obj = true, sourceForms = { s = "forgets", ing = "forgetting", ed = "forgot" }, forms = { s = "loses track of", ing = "losing track of", ed = "lost track of" } },
			{ root = "respect", to = "honor", regular = true },
			{ root = "insult", to = "mock", regular = true },
			{ root = "forgive", to = "pardon", regular = true },
			{ root = "scare", to = "shake", regular = true },
			{ root = "annoy", to = "needle", regular = true },
			{ root = "praise", to = "credit", regular = true },
			{ root = "mourn", to = "mourn", regular = true },
			{ root = "celebrate", to = "revel", regular = true },

			-- trade / crafting
			{ root = "buy", to = "pay for", obj = true, sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "pays for", ing = "paying for", ed = "paid for" } },
			{ root = "sell", to = "trade off", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "trades off", ing = "trading off", ed = "traded off" } },
			{ root = "trade", to = "trade", regular = true },
			{ root = "barter", to = "haggle", regular = true },
			{ root = "smith", to = "forge", regular = true },
			{ root = "forge", to = "forge", regular = true },
			{ root = "build", to = "raise", sourceForms = { s = "builds", ing = "building", ed = "built" }, forms = { s = "raises", ing = "raising", ed = "raised" } },
			{ root = "repair", to = "mend", regular = true },
			{ root = "brew", to = "brew", regular = true },
			{ root = "cook", to = "cook up rations", regular = true, forms = { s = "cooks up rations", ing = "cooking up rations", ed = "cooked up rations" } },
			{ root = "collect", to = "gather", regular = true },
			{ root = "carry", to = "haul", regular = true },
			{ root = "drag", to = "haul", regular = true },
			{ root = "lift", to = "hoist", regular = true },
			{ root = "cheat", to = "cheat", regular = true },
			{ root = "steal", to = "pilfer", sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, regular = true },
			{ root = "craft", to = "work up", regular = true, forms = { s = "works up", ing = "working up", ed = "worked up" } },

			-- dungeon / raid callouts
			{ root = "pull", to = "pull", regular = true }, -- plain dungeon sense; "pull" also exists as a guard word for ambiguous cases
			{ root = "mark", to = "mark", regular = true },
			{ root = "focus", to = "focus", regular = true },
			-- plain "gather" stays (resource sense: "gather coin"); the muster sense is in phrases.
			{ root = "loot", to = "pick the field", regular = true, forms = { s = "picks the field", ing = "picking the field", ed = "picked the field" } },
			{ root = "roll", to = "roll", regular = true },
			{ root = "interrupt", to = "cut off", regular = true, forms = { s = "cuts off", ing = "cutting off", ed = "cut off" } },
			{ root = "signal", to = "signal", regular = true },
			{ root = "wipe", to = "break", regular = true, forms = { s = "breaks", ing = "breaking", ed = "broke" } },

			-- miscellaneous / cognition
			{ root = "think", to = "reckon", regular = true },
			{ root = "know", to = "know", sourceForms = { s = "knows", ing = "knowing", ed = "knew" }, forms = { s = "knows", ing = "knowing", ed = "knew" } },
			{ root = "believe", to = "believe", regular = true },
			{ root = "understand", to = "follow", sourceForms = { s = "understands", ing = "understanding", ed = "understood" }, regular = true },
			{ root = "learn", to = "pick up", regular = true, forms = { s = "picks up", ing = "picking up", ed = "picked up" } },
			{ root = "teach", to = "drill it into", obj = true, sourceForms = { s = "teaches", ing = "teaching", ed = "taught" }, forms = { s = "drills it into", ing = "drilling it into", ed = "drilled it into" } },
			{ root = "need", to = "need", regular = true },
			{ root = "want", to = "want", regular = true },
			{ root = "like", to = "like", regular = true },
			{ root = "love", to = "love", regular = true },
			{ root = "hate", to = "despise", regular = true },
			{ root = "hope", to = "hope", regular = true },
			-- NOTE: a "try" -> "give it a go" verb entry was dropped: Lexicon/Slang.lua normalizes
			-- "nt" ("nice try") to "a fine try" upstream, and this voice would otherwise re-match
			-- the bare word "try" inside that idiom and break it into "a fine give it a go".
			{ root = "help", to = "aid", regular = true },
			{ root = "drink", to = "quaff", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "quaffs", ing = "quaffing", ed = "quaffed" } },
			{ root = "try", to = "attempt", sourceForms = { s = "tries", ing = "trying", ed = "tried" }, forms = { s = "attempts", ing = "attempting", ed = "attempted" } },
			{ root = "eat", to = "eat", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "eats", ing = "eating", ed = "ate" } },
			{ root = "sing", to = "chant", sourceForms = { s = "sings", ing = "singing", ed = "sang" }, forms = { s = "chants", ing = "chanting", ed = "chanted" } },
			{ root = "dance", to = "dance", regular = true },
			{ root = "wake", to = "wake", sourceForms = { s = "wakes", ing = "waking", ed = "woke" }, forms = { s = "wakes", ing = "waking", ed = "woke" } },
			-- NOTE: a "find" -> "dig up" verb entry was dropped: Lexicon/Texting.lua normalizes
			-- "hmu" to "find me" upstream, and this voice would otherwise re-match the bare word
			-- "find" inside that idiom and break the word order into "dig up me".
			{ root = "find", to = "track {obj} down", obj = true, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "tracks {obj} down", ing = "tracking {obj} down", ed = "tracked {obj} down" } },
			{ root = "start", to = "kick off", regular = true, forms = { s = "kicks off", ing = "kicking off", ed = "kicked off" } },
			{ root = "finish", to = "finish {obj} off", obj = true, regular = true, forms = { s = "finishes {obj} off", ing = "finishing {obj} off", ed = "finished {obj} off" } },
			{ root = "continue", to = "press on", regular = true, forms = { s = "presses on", ing = "pressing on", ed = "pressed on" } },
			{ root = "quit", to = "lay down arms", regular = true, forms = { s = "lays down arms", ing = "laying down arms", ed = "laid down arms" } },
			{ root = "check", to = "check", regular = true },
			{ root = "worry", to = "fret", regular = true },
			{ root = "decide", to = "make the call", regular = true, forms = { s = "makes the call", ing = "making the call", ed = "made the call" } },
			{ root = "push", to = "shove", regular = true },
			{ root = "give", to = "grant", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "grants", ing = "granting", ed = "granted" } },
			{ root = "take", to = "take", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "takes", ing = "taking", ed = "took" } },
			{ root = "bring", to = "bring", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "brings", ing = "bringing", ed = "brought" } },
			{ root = "send", to = "send", sourceForms = { s = "sends", ing = "sending", ed = "sent" }, forms = { s = "sends", ing = "sending", ed = "sent" } },
			{ root = "listen", to = "hear", sourceForms = { s = "listens", ing = "listening", ed = "listened" }, forms = { s = "hears", ing = "hearing", ed = "heard" } },
			{ root = "read", to = "read", regular = true },
			{ root = "write", to = "scrawl down", sourceForms = { s = "writes", ing = "writing", ed = "wrote" }, forms = { s = "scrawls down", ing = "scrawling down", ed = "scrawled down" } },
			{ root = "measure", to = "size up", regular = true, forms = { s = "sizes up", ing = "sizing up", ed = "sized up" } },
			{ root = "guess", to = "guess", regular = true },
			-- NOTE: an "explain" -> "lay it out plain" verb entry was dropped: Lexicon/Texting.lua
			-- normalizes "eli5" to "explain it plainly" upstream, and this voice would otherwise
			-- re-match the bare word "explain" inside that idiom and garble it with a duplicated
			-- "it ... plain(ly)".
			{ root = "suggest", to = "propose", regular = true },
			{ root = "suppose", to = "reckon", regular = true },
			{ root = "mean", to = "mean", sourceForms = { s = "means", ing = "meaning", ed = "meant" }, forms = { s = "means", ing = "meaning", ed = "meant" } },
			{ root = "matter", to = "matter", regular = true },
			{ root = "deserve", to = "have earned", regular = true, forms = { s = "has earned", ing = "earning", ed = "earned" } },
		},

		-- ===================================================================
		-- MODIFIERS -- adjectives/adverbs, martial register throughout.
		-- ===================================================================
		modifiers = {
			little = "little",
			small = "slight",
			cold = "cold",
			freezing = "bone-cold",
			hot = "scorching",
			warm = "warm",
			fast = "swift",
			quickly = "swiftly",
			slowly = "slow",
			really = "truly",
			happy = "glad",
			sad = "grim",
			excited = "fired up",
			bored = "restless",
			hungry = "famished",
			thirsty = "parched",
			drunk = "drunk",
			sober = "clear-headed",
			rich = "wealthy",
			poor = "coin-poor",
			new = "fresh",			wrathful = "enraged",
			slow = "sluggish",
			dirty = "field-dirty",
			filthy = "filthy",
			clean = "clean",
			proud = "proud",
			brave = "unbroken",
			cowardly = "yellow",
			strong = "stalwart",
			weak = "frail",
			quiet = "quiet",
			loud = "loud",
			noisy = "loud",
			dangerous = "perilous",
			safe = "safe",
			easy = "simple",
			hard = "hard",
			smart = "sharp",
			clever = "sharp",
			dumb = "witless",
			silly = "witless",
			serious = "dead serious",
			honest = "straight-dealing",
			loyal = "steadfast",
			funny = "droll",
			boring = "dull",
			interesting = "curious",
			lucky = "lucky",
			unlucky = "ill-starred",
			strange = "odd",
			weird = "odd",
			wild = "wild",
			gentle = "gentle-handed",
			kind = "kind",
			cruel = "cold-hearted",
			generous = "open-handed",
			greedy = "grasping",
			wise = "battle-wise",
			foolish = "witless",
			early = "early",
			late = "late",
			far = "far",
			near = "near",
			close = "close",
			shiny = "burnished",
			sharp = "honed",
			blunt = "dull",
			ancient = "ancient",
			modern = "newfangled",
			rare = "scarce",
			common = "common",
			expensive = "dear",
			cheap = "cheap",
			valuable = "prized",
			full = "full up",
			empty = "bare",
			broken = "busted",
			sturdy = "stout",
			healthy = "fighting fit",
			sick = "poorly",
			wounded = "bloodied",
			alive = "still standing",
			dead = "slain",
			friendly = "friendly",
			hostile = "hostile",
			suspicious = "wary",
			polite = "mannerly",
			rude = "ill-mannered",
			fake = "false",
			real = "true",
			ready = "ready",
			eager = "eager",
			reluctant = "loath",
			annoying = "vexing",
			pleasant = "pleasant enough",
			comfortable = "settled",
			uncomfortable = "ill at ease",
			peaceful = "calm",
			stubborn = "stubborn",
			patient = "steady",
			impatient = "restless",
			tired = "battle-worn",
			weary = "battle-worn",
			angry = "wrathful",
			mad = "wrathful",
			good = "good",
			bad = "foul",
			great = "mighty",
			terrible = "rotten",
			awesome = "glorious",
			cool = "fine",
			nice = "solid",
			beautiful = "fair",
			pretty = "fair",
			handsome = "fair",
			ugly = "rough",
			tough = "hard as steel",
			stupid = "witless",
			crazy = "daft",
		},

		-- ===================================================================
		-- PHRASES -- idioms and multi-word (or single standout noun) swaps.
		-- ===================================================================
		phrases = {
			-- "listen to" collocations are caught here (stage 50, ahead of the single-word
			-- "listen" -> "hear" verb swap at stage 60) so the trailing "to" gets consumed as
			-- part of the match instead of dangling after "hear" ("hear to you" would otherwise
			-- result, since "hear" -- unlike "listen" -- takes a direct object, no "to" needed).
			{ "listen to", "hear" },
			{ "listens to", "hears" },
			{ "listening to", "hearing" },
			{ "listened to", "heard" },
			-- verb collocations (phrases run ahead of the single-word verb swaps)
			{ "agree with", "stand with" },
			{ "agrees with", "stands with" },
			{ "agreed with", "stood with" },
			{ "agreeing with", "standing with" },
			{ "disagree with", "stand against" },
			{ "disagrees with", "stands against" },
			{ "disagreed with", "stood against" },
			{ "lead the way", "take point" },
			{ "leads the way", "takes point" },
			{ "led the way", "took point" },
			{ "leading the way", "taking point" },
			{ "look at", "eye" },
			{ "looks at", "eyes" },
			{ "looked at", "eyed" },
			{ "looking at", "eyeing" },
			{ "look for", "hunt for" },
			{ "looks for", "hunts for" },
			{ "looked for", "hunted for" },
			{ "looking for", "hunting for" },
			{ "look around", "scout around" },
			{ "think about", "mull over" },
			{ "thinks about", "mulls over" },
			{ "thinking about", "mulling over" },
			{ "think of", "think on" },
			{ "see if", "check if" },
			{ "seeing if", "checking if" },
			{ "nice to see", "good to lay eyes on" },
			{ "good to see", "good to lay eyes on" },
			{ "glad to see", "glad to lay eyes on" },
			{ "get ready", "brace up" },
			{ "got ready", "braced up" },
			{ "getting ready", "bracing up" },
			{ "get up", "rise" },
			{ "got up", "rose" },
			{ "getting up", "rising" },
			{ "get out", "clear out" },
			{ "got it", "understood" },
			{ "make sure", "see to it" },
			{ "make camp", "pitch camp" },
			{ "made camp", "pitched camp" },
			{ "make a plan", "draw up a plan" },
			{ "made a plan", "drew up a plan" },
			{ "hurry up", "double time" },
			{ "in a hurry", "in haste" },
			{ "queue up", "line up" },
			{ "queued up", "lined up" },
			{ "band up", "form up" },
			{ "group up", "form up" },
			{ "gather round", "rally round" },
			{ "gather up", "rally up" },
			{ "gather together", "rally together" },
			{ "gather the", "rally the" },
			{ "take a break", "stand down a while" },
			{ "a break", "a breather" },
			{ "the start of", "the outset of" },
			{ "at the start", "at the outset" },
			{ "stay alive", "stay on your feet" },
			{ "stay safe", "keep your guard up" },
			{ "stay calm", "keep steady" },
			{ "wait a moment", "hold a moment" },
			{ "wait a second", "hold a moment" },
			{ "wait a minute", "hold a moment" },
			{ "afraid of", "wary of" },
			{ "scared of", "wary of" },
			{ "make indeed", "see to it" },
			{ "my apologies", "my mistake" },
			-- nouns
			{ "sword", "blade" },
			{ "swords", "blades" },
			{ "armor", "plate" },
			{ "armour", "plate" },
			{ "gear", "kit" },
			{ "potion", "draught" },
			{ "potions", "draughts" },
			{ "city", "stronghold" },
			{ "cities", "strongholds" },
			{ "town", "stronghold" },
			{ "towns", "strongholds" },
			{ "pet", "beast" },
			{ "pets", "beasts" },
			{ "player", "fighter" },
			{ "players", "fighters" },
			{ "kid", "recruit" },
			{ "kids", "recruits" },
			{ "youngling", "recruit" },
			{ "younglings", "recruits" },
			{ "task", "mission" },
			{ "tasks", "missions" },
			{ "band", "warband" },
			{ "bands", "warbands" },
			{ "steed", "warhorse" },
			{ "steeds", "warhorses" },
			{ "hut", "billet" },
			{ "tavern", "mess hall" },
			{ "taverns", "mess halls" },
			{ "my friend", "my shield-brother" },
			{ "friend", function()
				local g = ns.PlayerGender()
				return g == "female" and "shield-sister" or g == "neutral" and "shield-sibling" or "shield-brother"
			end },
			{ "friends", function()
				local g = ns.PlayerGender()
				return g == "female" and "shield-sisters" or g == "neutral" and "shield-siblings" or "shield-brothers"
			end },
			{ "buddy", function()
				local g = ns.PlayerGender()
				return g == "female" and "shield-sister" or g == "neutral" and "shield-sibling" or "shield-brother"
			end },
			{ "stranger", "stranger to the line" },
			{ "enemy", "foe" },
			{ "enemies", "foes" },
			{ "everyone", "the whole line" },
			{ "people", "folk" },
			{ "my home", "my hold" },
			{ "our home", "our hold" },
			{ "your home", "your hold" },
			{ "at home", "at the hold" },
			{ "money", "coin" },
			{ "gold", "coin" },
			{ "gold coins", "coin" },
			{ "treasure", "plunder" },
			{ "weapon", "blade" },
			{ "weapons", "arms" },
			{ "the battle", "the fray" },
			{ "a battle", "a fray" },
			{ "the fight", "the fray" },
			{ "a fight", "a fray" },
			{ "the fighting", "the fray" },
			{ "food", "rations" },
			{ "a drink", "a swig" },
			{ "ally", "shield-brother" },
			{ "allies", "shield-brothers" },
			{ "group", "warband" },
			{ "groups", "warbands" },
			{ "party", "warband" },
			{ "team", "warband" },
			{ "teammate", "shield-brother" },
			{ "teammates", "shield-brothers" },
			{ "leader", "commander" },
			{ "champion", "warlord" },
			{ "champions", "warlords" },
			{ "find me", "find me" },
			{ "the help", "the aid" },
			{ "your help", "your aid" },
			{ "my help", "my aid" },
			{ "some help", "some aid" },
			{ "any help", "any aid" },
			{ "see you later", "until the next watch" },
			{ "see you", "until we meet again" },
			{ "see ya", "until we meet again" },
			{ "find out", "learn" },
			{ "found out", "learned" },
			{ "wait for", "hold for" },
			{ "waiting for", "holding for" },
			{ "waited for", "held for" },
			{ "waits for", "holds for" },
			{ "wait here", "hold here" },
			{ "wait there", "hold there" },
			{ "wait up", "hold up" },
			{ "give up", "yield" },
			{ "gave up", "yielded" },
			{ "giving up", "yielding" },
			{ "gives up", "yields" },
			{ "shut up", "hold your tongue" },
			{ "calm down", "steady yourself" },
			{ "be quiet", "hold your tongue" },
			{ "good luck", "fight well" },
			{ "bad luck", "ill omen" },
			{ "watch out", "shields up" },
			{ "look out", "shields up" },
			{ "be careful", "mind your guard" },
			{ "take care", "mind your guard" },
			{ "no problem", "no trouble at all" },
			{ "it's fine", "it's nothing" },
			{ "it is fine", "it is nothing" },
			{ "don't worry", "don't fret over it" },
			{ "do not worry", "do not fret over it" },
			{ "no worries", "no trouble" },
			{ "of course", "of course" },
			{ "for sure", "without question" },
			{ "right now", "this very moment" },
			{ "a lot of", "a good deal of" },
			{ "a little bit", "a touch" },
			{ "a little", "a touch" },
			{ "very good", "right fine" },
			{ "very bad", "right terrible" },
			{ "by the way", "mind you" },
			{ "in my opinion", "way I see it" },
			{ "to be honest", "plain truth is" },
			{ "honestly", "plain truth is" },
			{ "oh well", "ah well" },
			{ "come on", "move it" },
			{ "let's go", "to battle then" },
			{ "lets go", "to battle then" },
			{ "let us go", "to battle then" },
			{ "let's do this", "let's end this" },
			{ "lets do this", "let's end this" },
			{ "let us do this", "let us end this" },
			{ "good job", "well fought" },
			{ "well done", "well struck" },
			{ "nice work", "solid work" },
			{ "good game", "good fight" },
			{ "my bad", "my mistake" },
			{ "it's my fault", "that's on me" },
			{ "it is my fault", "that is on me" },
			{ "not my fault", "not my doing" },
			{ "i'm hungry", "my gut's empty" },
			{ "i am hungry", "my gut is empty" },
			{ "i'm starving", "I could eat a whole boar" },
			{ "i am starving", "I could eat a whole boar" },
			{ "i'm tired", "I'm battle-worn" },
			{ "i am tired", "I am battle-worn" },
			{ "i'm cold", "I'm chilled to the bone" },
			{ "i am cold", "I am chilled to the bone" },
			{ "i'm bored", "I'm itching for a fight" },
			{ "i am bored", "I am itching for a fight" },
			{ "long story short", "short of it is" },
			{ "to make a long story short", "short of it is" },
			{ "at the end of the day", "when the dust settles" },
			{ "right away", "at once" },
			{ "as soon as possible", "quick as steel" },
			{ "once and for all", "once and for all" },
			{ "little by little", "inch by inch" },
			{ "step by step", "inch by inch" },
			{ "piece of cake", "no trouble at all" },
			{ "easy as pie", "easy as a practice bout" },
			{ "hard as a rock", "hard as steel" },
			{ "once upon a time", "back in the old wars" },
			{ "the whole thing", "the whole of it" },
			{ "the whole place", "the whole camp" },
			{ "the whole world", "all of Azeroth" },
			{ "the best", "the finest blade" },
			{ "the worst", "the sorriest excuse" },
			{ "thank goodness", "thank the ancestors" },
			{ "thank god", "thank the ancestors" },
			{ "oh my god", "by the blood" },
			{ "oh my goodness", "by the blood" },
			{ "for goodness sake", "for the love of steel" },
			{ "good grief", "by my scars" },
			{ "gut feeling", "battle instinct" },
			{ "sixth sense", "battle instinct" },
			{ "rule of thumb", "rule of the blade" },
			{ "break a leg", "fight well" },
			{ "cross your fingers", "hope your steel holds" },
			{ "knock on wood", "touch steel for luck" },
			{ "better safe than sorry", "better armored than sorry" },
			{ "actions speak louder than words", "steel speaks louder than words" },
			{ "where there's a will there's a way", "a warrior's will finds a way" },
			{ "when in rome", "when among strangers, fight their way" },
			{ "time will tell", "time will tell" },
			{ "only time will tell", "only time will tell" },
			{ "out of nowhere", "out of nowhere" },
			{ "out of the blue", "out of nowhere" },
			{ "once more", "once more" },
			{ "one more time", "one more time" },
			{ "sooner or later", "sooner or later" },
			{ "from now on", "from this day on" },
			{ "once in a while", "now and then" },
			{ "every now and then", "now and then" },
			{ "all the time", "always" },
			{ "most of the time", "most days" },
			{ "the whole time", "the whole fight" },
			{ "my name is", "they call me" },
			{ "nice to meet you", "good, another blade" },
			{ "pleased to meet you", "good, another blade" },
		},

		-- ===================================================================
		-- GUARDS -- single ambiguous words, resolved by immediate neighbor.
		-- Allow-lists (after/before) preferred over block-lists; where the
		-- neighbor window can't resolve it, the word is left untransformed.
		-- Note: "mark"/"focus"/"check"/"need"/"pull"/"roll"/"tank"/"wipe" are deliberately also
		-- `semantics.verbs` roots (identity entries in the plain/dungeon sense) -- the verb
		-- lexicon pass always runs before guards (stage 60: "lexicon then guards"), so the
		-- identity entry is a harmless no-op swap and the guard below still gets first crack at
		-- the ambiguous neighbor-conditioned senses, same pattern as Voices/Dwarf.lua.
		-- ===================================================================
		guards = {
			-- adjectives with fixed idioms ("very well", "big deal", "afraid so") are guarded so the
			-- idiom survives instead of being swapped mid-phrase.
			{ word = "very", to = "right", notBefore = { "well" } },
			{ word = "big", to = "hulking", notBefore = { "deal", "time", "brother", "sister" } },
			{ word = "afraid", to = "shaken", notBefore = { "so", "not", "that", "of" } },
			{ word = "scared", to = "shaken", notBefore = { "so", "not", "that", "of" } },
			-- "hit"/"cast" (identical in the past): themed only after a modal/"to".
			{ word = "hit", to = "strike", after = { "to", "will", "can", "could", "would", "should", "must", "shall", "let", "gonna", "not", "cannot", "never" } },
			{ word = "hits", to = "strikes" },
			{ word = "hitting", to = "striking" },
			{ word = "cast", to = "unleash", after = { "to", "will", "can", "could", "would", "should", "must", "shall", "let", "gonna", "not", "cannot", "dont", "wont", "never" } },
			-- verbs with a common noun/adjective twin, themed only in a clear verb position
			{ word = "guard", to = "ward", after = { "to", "will", "can", "must", "should", "shall", "let", "gonna", "i", "we", "you", "they" }, before = { "the", "this", "that", "my", "your", "our", "his", "her", "their", "him", "them", "us", "me", "it" } },
			{ word = "promise", to = "swear", after = { "i", "we", "you", "they", "he", "she", "to", "will" } },
			{ word = "turn", to = "wheel", after = { "to", "will", "can", "must", "should", "i", "we", "you", "they", "let" } },
			{ word = "change", to = "swap", after = { "to", "will", "can", "must", "should", "i", "we", "you", "they", "let" }, before = { "the", "my", "your", "our", "gear", "to", "it", "them", "weapons", "armor", "plate", "kit", "places", "sides" } },
			{ word = "open", to = "breach", after = { "to", "will", "can", "must", "should", "i", "we", "you", "let", "please", "gonna" }, before = { "the", "that", "this", "it", "a", "up" } },
			{ word = "close", to = "shut", after = { "to", "will", "can", "must", "should", "i", "we", "you", "let", "please", "gonna" }, before = { "the", "that", "this", "it", "a", "up" } },
			{ word = "mine", to = "dig", after = { "to", "will", "can", "i", "we", "you", "they", "let" } },
			{ word = "rest", to = "rest up", after = { "to", "will", "can", "must", "should", "i", "we", "you", "they", "let", "gonna" }, atEnd = true },
			{ word = "work", to = "toil", after = { "to", "will", "can", "must", "should", "i", "we", "you", "they", "let", "gonna" } },
			{ word = "sleep", to = "bed down", after = { "to", "will", "can", "must", "should", "i", "we", "you", "they", "let", "gonna" } },
			{ word = "watch", to = "keep watch on", after = { "to", "will", "can", "must", "should", "i", "we", "you", "they", "let", "gonna" }, before = { "the", "that", "this", "my", "your", "our", "his", "her", "their", "him", "them", "us", "me", "it" } },
			{ word = "see", to = "spot", before = { "the", "a", "an", "him", "her", "them", "my", "your", "his", "their", "our", "any", "some", "many" } },
			{ word = "saw", to = "spotted", before = { "the", "a", "an", "him", "her", "them", "my", "your", "his", "their", "our", "any", "some", "many" } },
			{ word = "use", to = "wield", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "these", "those", "it", "them", "some", "every" } },
			{ word = "using", to = "wielding", before = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "these", "those", "it", "them", "some" } },
			{ word = "open", to = "breach", atStart = true, before = { "the", "that", "this", "it", "a" } },
			{ word = "close", to = "shut", atStart = true, before = { "the", "that", "this", "it", "a" } },
			{ word = "win", to = "prevail", after = { "will", "to", "can", "must", "should", "shall", "gonna", "we", "i", "they", "you" }, atEnd = true },
			{ word = "win", to = "prevail", before = { "this", "today", "again", "easily", "anyway", "if", "or", "and", "but", "because" } },
			{ word = "lose", to = "fall", atEnd = true },
			{ word = "lose", to = "fall", before = { "this", "today", "again", "anyway", "if", "or", "and", "but", "because" } },
			{ word = "lost", to = "fell", atEnd = true },
			{ word = "leave", to = "pull out", atEnd = true },
			{ word = "leave", to = "pull out", before = { "now", "soon", "first", "early", "together", "tonight", "tomorrow", "already", "without", "before", "after", "when", "if", "and", "but", "with", "for" } },
			{ word = "leaving", to = "pulling out", atEnd = true },
			{ word = "leaving", to = "pulling out", before = { "now", "soon", "first", "early", "together", "tonight", "tomorrow", "already", "without", "before", "after", "when", "if", "and", "but", "with", "for" } },
			{ word = "right", to = "aye", after = { "is", "are", "that's", "thats", "you're", "youre" } },
			{ word = "right", to = "right", notAfter = { "is", "are", "that's", "thats", "you're", "youre" }, notBefore = { "turn", "take", "go" } },
			-- Several common chat abbreviations normalize upstream to multi-word "well ..." idioms
			-- before this voice runs (Lexicon/Slang.lua: grats/gz -> "well earned", good job ->
			-- "well done", nice one -> "well struck", hf/gg -> "well fought", geared -> "well
			-- armed", welp -> "well then"); this atStart guard must not eat the word "well" out of
			-- those (leaving a dangling "earned"/"done"/etc. with no subject), so those completions
			-- are excluded here even though the main instances of each are also now short-circuited
			-- earlier via dedicated pragmatics intents.
			{ word = "well", to = "aye", atStart = true, notBefore = { "done", "earned", "struck", "fought", "armed", "then", "played" } },
			{ word = "well", to = "fine", after = { "doing", "feeling", "looking" } },
			{ word = "well", to = "well", notAfter = { "doing", "feeling", "looking" } },
			{ word = "like", to = "fancy", before = { "that", "this", "it" } },
			{ word = "like", to = "like", notBefore = { "that", "this", "it" } },
			{ word = "back", to = "support", after = { "i", "we", "you'll" } },
			-- directional "back" (go/come/fall back) only -- avoid misfiring on the common
			-- "I'm back"/"back shortly" sense, which should stay "back" rather than "the line".
			{ word = "back", to = "to the line", after = { "get", "go", "come", "head", "turn", "step", "fall", "pull", "sit", "stand", "move" } },
			{ word = "run", to = "manage", before = { "the", "this", "that" }, after = { "to", "will", "can", "i", "we", "you" } },
			{ word = "run", to = "charge", before = { "at", "into", "toward", "towards", "to" } },
			{ word = "pull", to = "aggro", before = { "the", "it", "them" } },
			{ word = "pull", to = "haul", notBefore = { "the", "it", "them" } },
			{ word = "tank", to = "hold the line against", before = { "it", "this", "them", "the", "that", "these", "champion", "warlord", "boss" } },
			{ word = "tank", to = "hold the line", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "warlord", "boss" } },
			-- the shared Lexicon pre-renames tank -> "shield-bearer"; used as a verb ("I will tank
			-- the boss") it must read as a martial verb, as a noun it stays.
			{ word = "shield-bearer", to = "hold the line against", after = { "will", "to", "can", "should", "must", "shall", "i'll", "we'll", "gonna", "let", "who" }, before = { "the", "that", "this", "it", "them", "these", "champion", "warlord" } },
			{ word = "shield-bearer", to = "hold the line", after = { "will", "to", "can", "should", "must", "shall", "i'll", "we'll", "gonna", "let", "who" } },
			{ word = "roll", to = "need roll", after = { "i'll", "we'll", "just" } },
			{ word = "roll", to = "tumble", notAfter = { "i'll", "we'll", "just" } },
			{ word = "drop", to = "loot", after = { "boss", "the" } },
			{ word = "drop", to = "fall", notAfter = { "boss", "the" } },
			{ word = "farm", to = "grind", before = { "it", "this", "gold" } },
			{ word = "farm", to = "farmstead", notBefore = { "it", "this", "gold" } },
			{ word = "pop", to = "pop", before = { "it", "cooldown", "trinket" } },
			{ word = "pop", to = "burst", notBefore = { "it", "cooldown", "trinket" } },
			{ word = "stack", to = "group up", before = { "up", "on" } },
			{ word = "stack", to = "pile", notBefore = { "up", "on" } },
			{ word = "split", to = "split loot", before = { "loot", "it" } },
			{ word = "split", to = "divide", notBefore = { "loot", "it" } },
			{ word = "wipe", to = "break", after = { "we", "that's", "thats" } },
			{ word = "wipe", to = "clean", notAfter = { "we", "that's", "thats" } },
			{ word = "kite", to = "kite", before = { "it", "them" } },
			{ word = "kite", to = "fly a kite", notBefore = { "it", "them" } },
			{ word = "mark", to = "mark", before = { "it", "them", "the" } },
			{ word = "mark", to = "notice", notBefore = { "it", "them", "the" } },
			{ word = "sap", to = "sap", before = { "it", "them" } },
			{ word = "sap", to = "drain", notBefore = { "it", "them" } },
			{ word = "check", to = "check", before = { "it", "this", "that" } },
			{ word = "check", to = "mind", notBefore = { "it", "this", "that" } },
			{ word = "need", to = "need roll", before = { "it", "that", "this" } },
			{ word = "need", to = "need", notBefore = { "it", "that", "this" } },
			{ word = "pass", to = "pass loot", before = { "it", "that", "on" } },
			{ word = "pass", to = "go by", notBefore = { "it", "that", "on" }, notAfter = { "the", "a", "this", "that", "mountain", "narrow" } },
			{ word = "fight", to = "do battle", before = { "now", "back", "on", "with", "for", "the", "them", "him", "her", "us", "it", "again", "together", "alongside" }, notAfter = { "the", "a", "this", "that", "my", "your", "our", "his", "her", "their", "big", "good", "hard", "last", "next" } },
			{ word = "focus", to = "focus target", before = { "it", "them", "target" } },
			{ word = "focus", to = "concentrate", notBefore = { "it", "them", "target" } },
			{ word = "spot", to = "spot", before = { "the", "a" } },
			{ word = "spot", to = "notice", after = { "i", "you", "we" } },
			{ word = "line", to = "battle line", after = { "the", "hold", "on" } },
			{ word = "line", to = "line", notAfter = { "the", "hold", "on" } },
			{ word = "cover", to = "take cover", before = { "me", "him", "her", "us" } },
			{ word = "cover", to = "cover", notBefore = { "me", "him", "her", "us" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- clause / sentence-structure reshaping. Warrior does not set
	-- keepContractions, so the uncontract stage runs before syntax; patterns
	-- below target the uncontracted form.
	-- ===================================================================
	syntax = {
		{ pattern = "^I am going to (.+)", replace = "I'm marching to %1", minLevel = "heavy", sentenceType = "statement" },
		{ pattern = "^I am not (.+)", replace = "I'm not %1", minLevel = "heavy" },
		{ pattern = "^I am (.+)", replace = "I'm %1", minLevel = "heavy" },
		{ pattern = "^I will not (.+)", replace = "I will not %1", minLevel = "heavy" },
		{ pattern = "^I will (.+)", replace = "I'll %1", minLevel = "heavy" },
		{ pattern = "^I would (.+)", replace = "I %1", minLevel = "heavy" },
		{ pattern = "^I think (.+)", replace = "%1", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^I think (.+)", replace = "I reckon %1", chance = 0.3 },
		{ pattern = "^I guess (.+)", replace = "I reckon %1", chance = 0.3 },
		{ pattern = "^I suppose (.+)", replace = "I reckon %1", chance = 0.25 },
		{ pattern = "^I believe (.+)", replace = "%1", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^I do not know (.+)", replace = "Couldn't tell you %1", minLevel = "heavy" },
		{ pattern = "^do you know (.+)%?$", replace = "do you know %1?", sentenceType = "question" },
		{ pattern = "^can you (.+)%?$", replace = "can you %1?", sentenceType = "question" },
		{ pattern = "^could you (.+)%?$", replace = "could you %1?", sentenceType = "question" },
		{ pattern = "^will you (.+)%?$", replace = "will you %1?", sentenceType = "question" },
		{ pattern = "^are you (.+)%?$", replace = "are you %1?", sentenceType = "question" },
		{ pattern = "^why don't we (.+)%?$", replace = "why don't we %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^why don't you (.+)%?$", replace = "why don't you %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^what do you think about (.+)%?$", replace = "what's your read on %1?", sentenceType = "question", chance = 0.5 },
		{ pattern = "^how about we (.+)%?$", replace = "how about we %1?", sentenceType = "suggestive" },
		{ pattern = "^how about (.+)%?$", replace = "how about %1?", sentenceType = "suggestive" },
		{ pattern = "^maybe we should (.+)", replace = "maybe the line should %1", sentenceType = "suggestive", chance = 0.25 },
		{ pattern = "^we should (.+)", replace = "the line should %1", sentenceType = "suggestive", chance = 0.2 },
		{ pattern = "^you should (.+)", replace = "you ought to %1", sentenceType = "suggestive", chance = 0.25 },
		{ pattern = "^let's (.+)", replace = "I say we %1", sentenceType = "suggestive", chance = 0.2 },
		{ pattern = "^please (.+)", replace = "%1", sentenceType = "imperative", chance = 0.4 },
		{ pattern = "^can you please (.+)%?$", replace = "can you %1?", sentenceType = "question" },
		{ pattern = "^go (.+)!$", replace = "charge and %1!", sentenceType = "imperative", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^stop (.+)!$", replace = "halt, %1!", sentenceType = "imperative", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^look out!?$", replace = "shields up!", sentenceType = "exclamation" },
		{ pattern = "^watch out!?$", replace = "shields up!", sentenceType = "exclamation" },
		{ pattern = "^if I (.+), then (.+)", replace = "if I %1, then %2", sentenceType = "statement" },
		{ pattern = "^if you (.+), I will (.+)", replace = "if you %1, I'll %2", minLevel = "heavy" },
		{ pattern = "^even if (.+)", replace = "even if %1, come what may", chance = 0.1 },
		{ pattern = "^unless (.+)", replace = "unless %1, mind you", chance = 0.1 },
		{ pattern = "^kind of (.+)", replace = "a touch %1", minLevel = "heavy" },
		{ pattern = "^sort of (.+)", replace = "a touch %1", minLevel = "heavy" },
		{ pattern = "^this is so (.+)", replace = "this is right %1", minLevel = "heavy" },
		{ pattern = "^that is so (.+)", replace = "that's right %1", minLevel = "heavy" },
		{ pattern = "^why is this happening", replace = "why's this all happening", minLevel = "heavy" },
		{ pattern = "^this is ridiculous", replace = "this is madness", minLevel = "heavy" },
		{ pattern = "^this is unfair", replace = "that's no fair fight", minLevel = "heavy" },
		{ pattern = "^in the morning", replace = "come first light", chance = 0.4 },
		{ pattern = "^at night", replace = "come nightfall", chance = 0.4 },
		{ pattern = "^right now, (.+)", replace = "this very moment, %1" },
		{ pattern = "^over here!?$", replace = "over here, to me!", sentenceType = "exclamation", minLevel = "heavy" },
		{ pattern = "^over there!?$", replace = "over there, shields up!", sentenceType = "exclamation", minLevel = "heavy" },
		{ pattern = "^heal me!?$", replace = "healer, I'm bleeding out!", sentenceType = "exclamation" },
		{ pattern = "^focus the healer!?$", replace = "focus target on the healer!", sentenceType = "imperative" },
		{ pattern = "^save your cooldowns", replace = "hold your cooldowns back", minLevel = "heavy" },
		{ pattern = "^we need a tank", replace = "we need a shield-bearer", minLevel = "heavy" },
		{ pattern = "^we need a shield%-bearer", replace = "we need a shield-bearer", minLevel = "heavy" },
		{ pattern = "^does anyone need (.+)%?$", replace = "does anybody need %1?", sentenceType = "question" },
		-- the old file forced a trailing "." into "!" at heavy unconditionally; reproduced here
		-- as a heavy-only statement rule instead of a level-blind cadence punctuation tweak.
		{ pattern = "^(.-[^.])%.$", replace = "%1!", minLevel = "heavy", sentenceType = "statement" },
	},

	-- ===================================================================
	-- PHONOLOGY -- none (see header note: no dialect sound-shift here).
	-- ===================================================================
	phonology = {
		rules = {},
		exclude = {},
	},

	-- ===================================================================
	-- CADENCE -- punctuation / filler shaping. Mirrors the old file's "thick"
	-- pass dropping "please"/"kindly" (see header note on both levels).
	-- ===================================================================
	cadence = {
		stripSofteners = { "please", "kindly" },
		punctuation = {
			exclamationChance = 0.2,
		},
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies and cooldown-gated flavor lines.
	-- Trigger lists below account for the global Lexicon pre-normalizing many short remarks
	-- before this voice ever sees them (e.g. brb/bbl/bbs become "back shortly"/"back in a
	-- moment"/"back later"/"back soon"/"I will return shortly"/"I will return later"/"I will
	-- return soon"; hi/hello/hiya become "greetings"; hey/yo become "ho"; sup/wassup become
	-- "how fare you"; lol/lmao/rofl become "ha"). Raw forms are kept alongside the normalized
	-- ones for resilience, same convention as Voices/Hunter.lua and Voices/Dwarf.lua.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = {
				mode = "replace",
				triggers = { "hi", "hello", "hiya", "hey", "yo", "greetings", "ho", "howdy", "hail", "well met" },
				phrases = { "Well met.", "Well met, blade-kin.", "Hail, warrior.", "Steel and glory to you.", "Hail, steel in hand.", "Scars and all, well met." },
			},
			parting = {
				mode = "replace",
				triggers = { "bye", "goodbye", "see you", "see ya", "see you later", "cya", "later", "farewell", "until next time" },
				phrases = { "To glory.", "Keep your blade sharp.", "Fight well.", "To glory, blade-kin.", "Steel stays sharp.", "Until the next line." },
			},
			greetingMorning = {
				mode = "replace",
				triggers = { "good morning", "good day" },
				phrases = { "A good morning to bleed for.", "Up. The fight waits.", "Up before the horn. Good." },
			},
			greetingEvening = {
				mode = "replace",
				triggers = { "good evening", "good afternoon" },
				phrases = { "Good evening. Rest your sword arm.", "Day's done. Mind your wounds." },
			},
			greetingNight = {
				mode = "replace",
				triggers = { "good night", "night", "gn" },
				phrases = { "Rest. The war is still there tomorrow.", "Sleep with steel close.", "Sheathe it and sleep.", "Rest easy. The camp holds." },
			},
			whatNews = {
				mode = "replace",
				triggers = { "what news", "how fare you" },
				phrases = { "Speak your business.", "What's the fight?", "Name the enemy.", "What needs breaking?", "State it.", "What's the order?" },
			},
			smalltalk = {
				mode = "replace",
				triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "how is it going", "hows it going", "what's up", "what is up", "whats up", "sup" },
				phrases = { "Battle-ready.", "Scarred but standing.", "Fit for another fight.", "Unbroken.", "Ready to bleed for it." },
			},
			niceMeet = {
				mode = "replace",
				triggers = { "nice to meet you", "pleased to meet you" },
				phrases = { "Glad to have another blade.", "Well met, warrior.", "Good, more steel.", "Stand with us then.", "Welcome to the line." },
			},
			agreement = {
				mode = "replace",
				triggers = { "yes", "yeah", "yep", "yup", "aye", "ok", "okay", "alright", "all right", "very well", "indeed", "sure", "got it", "understood", "k", "kk" },
				phrases = { "Aye.", "Yes, to battle.", "Aye, that's right.", "Understood." },
			},
			ofcourse = {
				mode = "replace",
				triggers = { "of course" },
				phrases = { "Of course.", "Naturally, soldier." },
			},
			agree = {
				mode = "replace",
				triggers = { "agreed", "agree", "same" },
				phrases = { "Agreed.", "Aye, same.", "Right you are." },
			},
			disagreement = {
				mode = "replace",
				triggers = { "no", "nope", "nah", "never", "no way" },
				phrases = { "No.", "Not a chance.", "No, soldier." },
			},
			maybe = {
				mode = "replace",
				triggers = { "maybe", "perhaps", "could be", "not sure", "not certain" },
				phrases = { "Maybe.", "Perhaps." },
			},
			really = {
				mode = "replace",
				triggers = { "really", "is that so", "that so" },
				phrases = { "Really?", "Is that so?" },
			},
			wow = {
				mode = "replace",
				triggers = { "wow", "whoa", "woah", "omg", "by the ancestors", "great spirits" },
				phrases = { "By the blade.", "Well, I'll be." },
			},
			damn = {
				mode = "replace",
				triggers = { "damn", "dammit", "curse it" },
				phrases = { "Damn.", "Blast it.", "Bah." },
			},
			ohno = {
				mode = "replace",
				triggers = { "oh no", "alas" },
				phrases = { "Oh, that's bad.", "Brace yourselves." },
			},
			warning = {
				mode = "replace",
				triggers = { "watch out", "look out", "careful", "danger", "incoming", "inc", "they approach" },
				phrases = { "Shields up.", "Watch your guard.", "Careful, soldier." },
			},
			go = {
				mode = "replace",
				triggers = { "go", "lets go", "let's go", "let us go", "come on" },
				phrases = { "Charge.", "Forward, soldiers.", "Move, move." },
			},
			battlecry = {
				mode = "replace",
				triggers = { "attack", "charge", "fight" },
				phrases = { "Attack.", "Cut them down.", "Charge." },
			},
			run = {
				mode = "replace",
				triggers = { "run", "fall back", "retreat" },
				phrases = { "Fall back.", "Retreat.", "Regroup." },
			},
			whatever = {
				mode = "replace",
				triggers = { "whatever", "dont care", "don't care", "do not care" },
				phrases = { "Whatever.", "Doesn't matter." },
			},
			thanks = {
				mode = "replace",
				triggers = { "thanks", "thank you", "thx", "ty", "thankyou", "tysm" },
				phrases = { "Much obliged.", "Appreciated.", "Owe you one, soldier." },
			},
			apology = {
				mode = "replace",
				triggers = { "sorry", "my bad", "my apologies", "apologies", "my fault" },
				phrases = { "My mistake.", "Sorry, soldier.", "My fault." },
			},
			wait = {
				mode = "replace",
				triggers = { "wait", "hold on", "hold up", "one sec", "give me a sec" },
				phrases = { "Hold.", "Hold position.", "One moment." },
			},
			brb = {
				mode = "replace",
				triggers = {
					"brb", "afk",
					"back shortly", "back in a moment", "back later", "back soon",
					"i will return shortly", "i will return later", "i will return soon",
				},
				phrases = { "Back shortly, hold the line.", "A moment, hold position." },
			},
			resources = {
				mode = "replace",
				triggers = { "low on mana", "oom", "no mana", "out of mana", "running low" },
				phrases = { "My rage is spent.", "Running on empty." },
			},
			heal = {
				mode = "replace",
				triggers = { "heal me", "need healing", "i'm hurt", "i am hurt" },
				phrases = { "Healer, I'm bleeding out.", "Patch me up.", "Need a healer here." },
			},
			readyCheck = {
				mode = "replace",
				triggers = { "im ready", "i am ready", "ready check" },
				phrases = { "Ready.", "Steel's ready.", "Ready for battle." },
			},
			idk = {
				mode = "replace",
				-- "afaik" normalizes to "as far as I know" upstream (Lexicon/Texting.lua); listed
				-- here so this voice's "far" -> "a long march off" modifier doesn't re-match inside
				-- that idiom and break it into "as a long march off as I know".
				triggers = { "idk", "i dont know", "i don't know", "i do not know", "dunno", "afaik", "as far as i know" },
				phrases = { "Couldn't say.", "No idea, soldier." },
			},
			lol = {
				mode = "replace",
				triggers = { "lol", "lmao", "haha", "hahaha", "rofl", "ha", "heh" },
				phrases = { "HAH!", "Ha, good one.", "*barks a laugh*" },
			},
			wp = {
				mode = "replace",
				-- "gg"/"hf"/"gj" are Lexicon-normalized upstream (see Lexicon/Slang.lua: gg -> "well
				-- fought"/"a fine fight", hf -> "fight well", gj -> "good work") before this voice
				-- ever sees them, so the normalized forms must be triggers too, not just the raw
				-- abbreviations -- otherwise this voice's own "fight"/"work" verb entries would
				-- re-match and mangle them (e.g. "a fine fight" -> "a fine do battle").
				triggers = { "wp", "well played", "good game", "gg", "hf", "gj", "fight well", "a fine fight", "well fought", "good work" },
				phrases = { "Well fought.", "Good steel, soldier.", "Fine work on the field." },
			},
			nice = {
				mode = "replace",
				-- "nice one" normalizes to "well struck" upstream (Lexicon/Slang.lua); listed here so
				-- this voice's atStart "well" guard doesn't fire on it and mangle it into "Aye struck".
				triggers = { "nice", "nice shot", "good shot", "well struck" },
				phrases = { "Well struck.", "Solid.", "Good steel.", "That'll do." },
			},
			where = {
				mode = "replace",
				triggers = { "where", "where are you", "where is everyone", "where'd everyone go", "wheres everyone" },
				phrases = { "Where are you?", "Where's the line?" },
			},
			follow = {
				mode = "replace",
				triggers = { "follow me", "follow", "this way" },
				phrases = { "Follow me.", "On me.", "Form up on me." },
			},
			omw = {
				mode = "replace",
				triggers = { "omw", "on my way" },
				phrases = { "On my way.", "Coming." },
			},
			wb = {
				mode = "replace",
				triggers = { "wb", "welcome back" },
				phrases = { "Welcome back to the line.", "Good, you're back." },
			},
			welcome = {
				mode = "replace",
				triggers = { "welcome", "np", "no problem" },
				phrases = { "Welcome.", "Welcome to the ranks." },
			},
			youAreWelcome = {
				mode = "replace",
				-- "yw" normalizes to "you are welcome" upstream (Lexicon/Slang.lua); without this
				-- dedicated intent the "welcome" phrase entry above (greeting sense) would mangle the
				-- "you're welcome" reply-to-thanks sense into "you are welcome to the ranks".
				triggers = { "yw", "you are welcome", "you're welcome", "youre welcome" },
				phrases = { "You are welcome.", "Don't mention it.", "No need for thanks." },
			},
			congratulations = {
				mode = "replace",
				-- "grats"/"gz"/"gratz"/"congrats" all normalize to "well earned" upstream
				-- (Lexicon/Slang.lua); a dedicated intent avoids the atStart "well" guard leaving a
				-- dangling "earned" with no subject.
				triggers = { "grats", "gz", "gratz", "congrats", "congratulations", "well earned" },
				phrases = { "Well earned.", "Hard fought, hard earned.", "You've earned that, soldier." },
			},
			kite = {
				mode = "replace",
				-- "kite" normalizes to "lead away"/"lead the foe in circles" upstream
				-- (Lexicon/Gaming.lua); a dedicated intent avoids this voice's "lead" -> "take point"
				-- verb re-matching inside that idiom and breaking it into "take point away".
				triggers = { "kite", "lead away", "lead the foe in circles" },
				phrases = { "Lead them on a chase.", "Draw them off and keep moving.", "Keep them running." },
			},
			goodluck = {
				mode = "replace",
				triggers = { "good luck", "goodluck" },
				phrases = { "Good luck.", "Fight well." },
			},
			gtg = {
				mode = "replace",
				triggers = { "gtg", "got to go", "gotta go" },
				phrases = { "I must go.", "Duty calls." },
			},
			why = {
				mode = "replace",
				triggers = { "why", "why's that", "whys that", "what for" },
				phrases = { "Why?", "Speak plainly, why?", "For what reason?" },
			},
			what = {
				mode = "replace",
				triggers = { "what", "what now" },
				phrases = { "What?", "What now?", "Report." },
			},
			howlong = {
				mode = "replace",
				triggers = { "how long", "how much longer" },
				phrases = { "How long?", "How long must we stand here?" },
			},
			who = {
				mode = "replace",
				triggers = { "who", "who's that", "who is that", "whos that" },
				phrases = { "Who goes there?", "Name yourself." },
			},
			anyone = {
				mode = "replace",
				triggers = { "anyone", "anyone out there", "anyone there" },
				phrases = { "Anyone there?", "Sound off, anyone?" },
			},
			careful = {
				mode = "replace",
				triggers = { "behind", "behind you" },
				phrases = { "Behind you, shield up." },
			},
			annoyed = {
				mode = "prefix",
				triggers = { "ugh", "argh", "grr", "bah" },
				phrases = { "Bah, " },
			},
			-- Rare, heavy-only, and only on exclamations/orders (the rally-cry moments). The
			-- opener/question/suggestive wrappers were dropped: they fired on ordinary speech.
			flavorExclaim = {
				mode = "suffix",
				sentenceTypes = { exclamation = true },
				phrases = { " By my scars!", " To battle!", " For the line!", " Hold fast!", " Blood and steel!" },
			},
			flavorImperative = {
				mode = "suffix",
				sentenceTypes = { imperative = true },
				phrases = { " Now!", " Move!", " At once!", " On my word!", " Do not tarry!" },
			},
		},
	},
})
