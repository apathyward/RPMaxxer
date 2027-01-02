-- Noble: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Condescending, overly formal aristocratic disdain: one born to rank
-- addressing the lower orders. Haughty and witty, never cruel.
-- The voice is carried by word swaps (assistance, acquaintance, coin, affray, dispatch, depart),
-- not by stock openers/closers. Light: mild formality and a few swaps. Heavy: denser disdain.
local _, ns = ...

-- The shared Lexicon renders a tank as "shield-bearer" (verb too) and a boss as "champion", so
-- "I will tank the boss" arrives as "I will shield-bearer the champion"; the verb needs a
-- grammatical form after every modal or pronoun. Both the renamed and raw wordings are covered.
local tankPhrases = {}
for _, lead in ipairs({ "will", "shall", "can", "could", "would", "should", "must", "to", "let us", "i", "we", "you", "they", "please", "if you would" }) do
	tankPhrases[#tankPhrases + 1] = { lead .. " shield-bearer", lead .. " face" }
	tankPhrases[#tankPhrases + 1] = { lead .. " tank", lead .. " face" }
end
local tankProgressive = {}
for _, lead in ipairs({ "am", "are", "is", "was", "were", "be", "been", "not" }) do
	tankProgressive[#tankProgressive + 1] = { lead .. " shield-bearing", lead .. " facing" }
	tankProgressive[#tankProgressive + 1] = { lead .. " tanking", lead .. " facing" }
end
local function extend(dst, src) for _, v in ipairs(src) do dst[#dst + 1] = v end end

-- "need" becomes "require" only before an object; "need to" (a modal use) is left alone, since
-- "require to" and "do not require to" are ungrammatical.
local needPhrases = {}
for _, det in ipairs({ "a", "an", "the", "some", "more", "your", "my", "our", "this", "that", "these", "those", "it", "you", "me", "us", "him", "her", "them", "no", "any", "another", "all", "much", "many", "healing", "mending", "help", "mana", "food", "water", "gold", "coin" }) do
	needPhrases[#needPhrases + 1] = { "need " .. det, "require " .. det }
	needPhrases[#needPhrases + 1] = { "needs " .. det, "requires " .. det }
	needPhrases[#needPhrases + 1] = { "needed " .. det, "required " .. det }
	needPhrases[#needPhrases + 1] = { "needing " .. det, "requiring " .. det }
end

-- Expands "verb + determiner" frames so the swap only fires when an object follows
-- ("get a sword" -> "obtain a sword", while "get lost"/"get to" stay untouched).
local function verbFrames(dst, forms, dets)
	for _, f in ipairs(forms) do
		for _, d in ipairs(dets) do dst[#dst + 1] = { f[1] .. " " .. d, f[2] .. " " .. d } end
	end
end
local OBJ_DETS = { "a", "an", "the", "some", "more", "another", "my", "your", "our", "this", "that", "these", "those", "any", "extra" }

-- Nouns that are also verbs or interjections ("mount", "task", "spell") are swapped only after a
-- determiner. An "an" source is rewritten to a/an for the new word (the engine fixes a -> an but not
-- an -> a, so these frames carry the article themselves).
local function nounFrames(dst, from, to, plFrom, plTo)
	local art = to:match("^[aeiou]") and "an" or "a"
	local srcArt = from:match("^[aeiou]") and "an" or "a"
	dst[#dst + 1] = { srcArt .. " " .. from, art .. " " .. to }
	for _, d in ipairs({ "the", "my", "your", "our", "his", "her", "their", "this", "that", "another", "any", "every", "each", "no", "some" }) do
		dst[#dst + 1] = { d .. " " .. from, d .. " " .. to }
	end
	for _, d in ipairs({ "the", "my", "your", "our", "his", "her", "their", "these", "those", "some", "many", "more", "all", "any", "few", "no", "two", "three", "other" }) do
		dst[#dst + 1] = { d .. " " .. plFrom, d .. " " .. plTo }
	end
end

-- everyday words the light level leaves plain; heavy swaps them for the courtly term
local HEAVY_ONLY = {}
for w in ("friend friends buddy pal mate enemy enemies monster monsters mob mobs boss bosses healer healers mender menders "
	.. "people guys party group band team gold money treasure price prices hut town tavern sword battle war food weapon weapons "
	.. "city road dungeon problem problems idea ideas potion bag reward rewards spoils attack drink meal heal affray home break hurry village stuff mistake"):gmatch("%S+") do HEAVY_ONLY[w] = true end
local function heavyOnlyPhrases(t)
	for i, p in ipairs(t) do
		if HEAVY_ONLY[p[1]:match("(%S+)$")] and not p[1]:find("^go") then t[i] = { p[1], { light = p[1], heavy = p[2] } } end
	end
	return t
end

local framePhrases = {}
local nounPhrases = {}
-- Swapped only before an object (as guards, so the determiner stays free for noun phrases like "the fight").
local guardFrames = {}
local function verbGuards(forms, before, heavyOnly)
	for _, f in ipairs(forms) do guardFrames[#guardFrames + 1] = { word = f[1], to = heavyOnly and { light = f[1], heavy = f[2] } or f[2], before = before } end
end
verbGuards({ { "get", "obtain" }, { "got", "obtained" }, { "gets", "obtains" }, { "getting", "obtaining" }, { "gotten", "obtained" } }, OBJ_DETS, true)
verbGuards({ { "make", "fashion" }, { "made", "fashioned" }, { "makes", "fashions" }, { "making", "fashioning" } }, { "a", "an", "some", "more", "another", "this", "that", "my", "your", "our" })
verbGuards({ { "win", "claim" }, { "won", "claimed" }, { "wins", "claims" }, { "winning", "claiming" } }, { "the", "this", "that", "my", "our", "your" })
verbGuards({ { "win", "secure" }, { "won", "secured" }, { "wins", "secures" }, { "winning", "securing" } }, { "a", "an", "some", "more", "another" })
-- a bare "win" (no object) means prevail
for _, f in ipairs({ { "win", "prevail" }, { "won", "prevailed" }, { "wins", "prevails" } }) do
	guardFrames[#guardFrames + 1] = { word = f[1], to = f[2], after = { "i", "we", "you", "they", "he", "she", "to", "will", "can", "shall", "would", "could", "should", "must", "who", "never", "always", "also", "just", "finally", "have", "has", "had", "not" }, notBefore = { "the", "this", "that", "my", "our", "your", "a", "an", "some", "more", "another" } }
end
for _, p in ipairs({ "me", "you", "him", "her", "them", "us" }) do
	for _, f in ipairs({ { "tell", "relate to", "inform" }, { "told", "related to", "informed" }, { "tells", "relates to", "informs" }, { "telling", "relating to", "informing" } }) do
		framePhrases[#framePhrases + 1] = { f[1] .. " " .. p .. " a", f[2] .. " " .. p .. " a" }
		framePhrases[#framePhrases + 1] = { f[1] .. " " .. p .. " the", f[3] .. " " .. p .. " of the" }
		framePhrases[#framePhrases + 1] = { f[1] .. " " .. p .. " about", f[3] .. " " .. p .. " of" }
	end
end
for _, g in ipairs({ { "simple", "elementary" }, { "easy", "elementary" }, { "hard", "arduous" }, { "tough", "arduous" }, { "long", "lengthy" }, { "big", "considerable" }, { "short", "brief" }, { "epic", "epic" }, { "final", "final" }, { "first", "first" }, { "next", "next" }, { "last", "last" }, { "quick", "swift" }, { "bad", "dreadful" }, { "close", "close" }, { "fair", "fair" }, { "real", "genuine" }, { "boss", "brute" }, { "champion", "brute" } }) do
	local art = g[2]:match("^[aeiou]") and "an" or "a"
	nounPhrases[#nounPhrases + 1] = { g[1] .. " fight", g[2] .. " affray" }
	nounPhrases[#nounPhrases + 1] = { g[1] .. " fights", g[2] .. " affrays" }
	nounPhrases[#nounPhrases + 1] = { "a " .. g[1] .. " fight", art .. " " .. g[2] .. " affray" }
	nounPhrases[#nounPhrases + 1] = { "an " .. g[1] .. " fight", art .. " " .. g[2] .. " affray" }
end
-- "tell him to ..." is an instruction, not information.
verbFrames(framePhrases, { { "tell", "instruct" }, { "told", "instructed" }, { "tells", "instructs" }, { "telling", "instructing" } }, { "me to", "you to", "him to", "her to", "them to", "us to", "everyone to", "everybody to" })
verbFrames(framePhrases, { { "ask", "request" }, { "asked", "requested" }, { "asks", "requests" }, { "asking", "requesting" } }, { "me to", "you to", "him to", "her to", "them to", "us to" })
verbFrames(framePhrases, { { "ask", "enquire" }, { "asked", "enquired" }, { "asks", "enquires" }, { "asking", "enquiring" } }, { "where", "what", "why", "how", "when", "who", "if", "whether" })
verbFrames(framePhrases, { { "pay", "remunerate" }, { "paid", "remunerated" }, { "pays", "remunerates" }, { "paying", "remunerating" } }, { "me", "you", "him", "her", "them", "us" })
for _, subj in ipairs({ "i", "he", "she", "it", "who" }) do framePhrases[#framePhrases + 1] = { subj .. " used to", subj .. " was wont to" } end
for _, subj in ipairs({ "we", "you", "they" }) do framePhrases[#framePhrases + 1] = { subj .. " used to", subj .. " were wont to" } end
for _, subj in ipairs({ "i", "he", "she", "it", "who", "we", "you", "they" }) do
	framePhrases[#framePhrases + 1] = { subj .. " thought", subj .. " supposed" }
end
for _, subj in ipairs({ "i", "we", "you", "they" }) do
	for _, f in ipairs({ "that", "where", "what", "who", "why", "when", "if", "whether" }) do
		framePhrases[#framePhrases + 1] = { subj .. " know " .. f, (subj == "i" and "I am" or subj .. " are") .. " aware " .. f }
	end
	framePhrases[#framePhrases + 1] = { subj .. " know it", (subj == "i" and "I am" or subj .. " are") .. " aware of it" }
	framePhrases[#framePhrases + 1] = { subj .. " know this", (subj == "i" and "I am" or subj .. " are") .. " aware of this" }
end
for _, f in ipairs({ "that", "where", "what", "who", "why", "when", "if", "whether" }) do
	framePhrases[#framePhrases + 1] = { "do you know " .. f, "are you aware " .. f }
end
for _, f in ipairs({ "afraid", "scared" }) do
	for _, nxt in ipairs({ "i", "we", "that", "it", "you", "they", "he", "she", "there" }) do
		framePhrases[#framePhrases + 1] = { "i am " .. f .. " " .. nxt, "I fear " .. (nxt == "i" and "I" or nxt) }
	end
end

nounFrames(nounPhrases, "mount", "steed", "mounts", "steeds")
nounFrames(nounPhrases, "task", "commission", "tasks", "commissions")
nounFrames(nounPhrases, "spell", "incantation", "spells", "incantations")
nounFrames(nounPhrases, "man", "gentleman", "men", "gentlemen")
nounFrames(nounPhrases, "boy", "lad", "boys", "lads")
nounFrames(nounPhrases, "girl", "maiden", "girls", "maidens")
nounFrames(nounPhrases, "king", "monarch", "kings", "monarchs")
nounFrames(nounPhrases, "drop", "windfall", "drops", "windfalls")
nounFrames(nounPhrases, "win", "triumph", "wins", "triumphs")
nounFrames(nounPhrases, "start", "outset", "starts", "outsets")
nounFrames(nounPhrases, "try", "attempt", "tries", "attempts")
nounFrames(nounPhrases, "sleep", "slumber", "sleeps", "slumbers")
nounFrames(nounPhrases, "drink", "libation", "drinks", "libations")
nounPhrases[#nounPhrases + 1] = { "food and drink", "victuals and libations" }

local voice = {
	meta = {
		id = "noble",
		label = "Noble",
		kind = "personality",
		register = "formal",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.55, randomFlavorChance = 0.03 },
			heavy = { densityCap = 0.85, randomFlavorChance = 0.08 },
		},
		disclaimer = "Noble rewrites your message in haughty, condescending aristocratic speech as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds disdainful leads/tails and formal punctuation.",
	},

	morphology = {},

	semantics = {
		verbs = {
			-- movement
			-- "going" is left to guards/phrases below: "going to" is usually the future tense ("going to attack")
			{ root = "go", to = { light = "go", heavy = "depart" }, sourceForms = { s = "goes", ing = "goingx", ed = "went" }, forms = { s = { light = "goes", heavy = "departs" }, ing = { light = "going", heavy = "departing" }, ed = { light = "went", heavy = "departed" } } },
			{ root = "come", to = { light = "come", heavy = "arrive" }, sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { s = { light = "comes", heavy = "arrives" }, ing = { light = "coming", heavy = "arriving" }, ed = { light = "came", heavy = "arrived" } } },
			{ root = "wait", to = "tarry", regular = true, forms = { s = "tarries", ing = "tarrying", ed = "tarried" } },
			{ root = "hurry", to = "make haste", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "makes haste", ing = "making haste", ed = "made haste" } },
			{ root = "flee", to = "withdraw", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { s = "withdraws", ing = "withdrawing", ed = "withdrew" } },
			{ root = "walk", to = { light = "walk", heavy = "stroll" }, regular = true },
			{ root = "travel", to = "journey", regular = true },
			{ root = "hide", to = "take cover", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "takes cover", ing = "taking cover", ed = "took cover" } },

			-- combat
			{ root = "kill", to = { light = "kill", heavy = "dispatch" }, regular = true, forms = { s = { light = "kills", heavy = "dispatches" }, ing = { light = "killing", heavy = "dispatching" }, ed = { light = "killed", heavy = "dispatched" } } },
			{ root = "slay", to = "dispatch", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "dispatches", ing = "dispatching", ed = "dispatched" } },
			{ root = "defeat", to = "vanquish", regular = true, forms = { s = "vanquishes", ing = "vanquishing", ed = "vanquished" } },
			{ root = "destroy", to = "demolish", regular = true, forms = { s = "demolishes", ing = "demolishing", ed = "demolished" } },
			{ root = "fight", to = "engage", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "engages", ing = "engaging", ed = "engaged" } },
			{ root = "attack", to = "assail", regular = true },
			{ root = "ambush", to = "waylay", regular = true },
			{ root = "die", to = "perish", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "perishes", ing = "perishing", ed = "perished" } },
			{ root = "protect", to = "shield", regular = true },
			{ root = "defend", to = "guard", regular = true },
			{ root = "use", to = { light = "use", heavy = "employ" }, regular = true },

			-- healing / support
			{ root = "heal", to = "tend to", obj = true, regular = true, forms = { s = "tends to", ing = "tending to", ed = "tended to" } },
			{ root = "help", to = "assist", regular = true },
			{ root = "rescue", to = "extricate", regular = true },

			-- trade / loot / needs
			{ root = "give", to = "grant", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "grants", ing = "granting", ed = "granted" } },
			{ root = "bring", to = "fetch", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "fetches", ing = "fetching", ed = "fetched" } },
			{ root = "find", to = "locate", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "locates", ing = "locating", ed = "located" } },
			{ root = "buy", to = "purchase", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "purchases", ing = "purchasing", ed = "purchased" } },
			{ root = "sell", to = "sell", sourceForms = { s = "sells", ing = "selling", ed = "sold" } },
			{ root = "steal", to = { light = "steal", heavy = "pilfer" }, sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, forms = { s = { light = "steals", heavy = "pilfers" }, ing = { light = "stealing", heavy = "pilfering" }, ed = { light = "stole", heavy = "pilfered" } } },
			{ root = "drink", to = { light = "drink", heavy = "imbibe" }, regular = true },
			{ root = "want", to = { light = "want", heavy = "desire" }, regular = true },
			{ root = "gather", to = { light = "gather", heavy = "assemble" }, regular = true },

			-- speech and thought ("thought" stays a noun, so the verb is covered by "I thought" frames)
			{ root = "say", to = "declare", sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = "declares", ing = "declaring", ed = "declared" } },
			{ root = "tell", to = "inform", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = "informs", ing = "informing", ed = "informed" } },
			{ root = "ask", to = "enquire of", obj = true, regular = true, forms = { s = "enquires of", ing = "enquiring of", ed = "enquired of" } },
			{ root = "talk", to = { light = "talk", heavy = "converse" }, regular = true },
			{ root = "think", to = "think", sourceForms = { s = "thinks", ing = "thinking", ed = "thought" } },
			{ root = "hope", to = "hope", regular = true },
			{ root = "remember", to = "recall", regular = true },
			{ root = "forget", to = "forget", sourceForms = { s = "forgets", ing = "forgetting", ed = "forgot" } },
			{ root = "understand", to = "comprehend", sourceForms = { s = "understands", ing = "understanding", ed = "understood" }, forms = { s = "comprehends", ing = "comprehending", ed = "comprehended" } },
			{ root = "teach", to = "instruct", sourceForms = { s = "teaches", ing = "teaching", ed = "taught" }, forms = { s = "instructs", ing = "instructing", ed = "instructed" } },
			{ root = "love", to = "adore", regular = true },
			{ root = "hate", to = "abhor", regular = true },
			{ root = "enjoy", to = "relish", regular = true },
			{ root = "ignore", to = "disregard", regular = true },

			-- comings and goings
			{ root = "stay", to = { light = "stay", heavy = "remain" }, regular = true },
			{ root = "follow", to = "follow", regular = true },
			{ root = "join", to = "fall in with", obj = true, regular = true, forms = { s = "falls in with", ing = "falling in with", ed = "fell in with" } },
			{ root = "retreat", to = "withdraw", regular = true, forms = { s = "withdraws", ing = "withdrawing", ed = "withdrew" } },
			{ root = "chase", to = "pursue", regular = true },
			{ root = "sleep", to = "slumber", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "slumbers", ing = "slumbering", ed = "slumbered" } },
			{ root = "stop", to = { light = "stop", heavy = "cease" }, regular = true },
			{ root = "start", to = { light = "start", heavy = "commence" }, regular = true },
			{ root = "begin", to = "commence", sourceForms = { s = "begins", ing = "beginning", ed = "began" }, forms = { s = "commences", ing = "commencing", ed = "commenced" } },
			{ root = "try", to = { light = "try", heavy = "attempt" }, regular = true },
			{ root = "watch", to = { light = "watch", heavy = "observe" }, regular = true },

			-- fighting and fortune
			{ root = "lose", to = "forfeit", sourceForms = { s = "loses", ing = "losing", ed = "lost" }, forms = { s = "forfeits", ing = "forfeiting", ed = "forfeited" } },
			{ root = "cast", to = "invoke", sourceForms = { s = "casts", ing = "casting", ed = "casted" }, forms = { s = "invokes", ing = "invoking", ed = "invoked" } },
			{ root = "pull", to = { light = "pull", heavy = "draw" }, sourceForms = { s = "pulls", ing = "pulling", ed = "pulled" }, forms = { s = { light = "pulls", heavy = "draws" }, ing = { light = "pulling", heavy = "drawing" }, ed = { light = "pulled", heavy = "drew" } } },
			{ root = "carry", to = "bear", sourceForms = { s = "carries", ing = "carrying", ed = "carried" }, forms = { s = "bears", ing = "bearing", ed = "bore" } },
			{ root = "wear", to = "don", sourceForms = { s = "wears", ing = "wearing", ed = "wore" }, forms = { s = "dons", ing = "donning", ed = "donned" } },
			{ root = "kick", to = { light = "kick", heavy = "dismiss" }, regular = true },
			{ root = "ban", to = "banish", regular = true },
			{ root = "save", to = "preserve", regular = true },
			{ root = "grab", to = { light = "grab", heavy = "seize" }, regular = true },
			{ root = "pick", to = { light = "pick", heavy = "select" }, regular = true },
			{ root = "drop", to = "relinquish", regular = true },
			{ root = "send", to = "dispatch", sourceForms = { s = "sends", ing = "sending", ed = "sent" }, forms = { s = "dispatches", ing = "dispatching", ed = "dispatched" } },
			{ root = "pay", to = "remit", sourceForms = { s = "pays", ing = "paying", ed = "paid" }, forms = { s = "remits", ing = "remitting", ed = "remitted" } },
		},

		modifiers = {
			good = "tolerable", great = "splendid", awesome = "admirable", amazing = "astonishing", excellent = "exemplary",
			wonderful = "delightful", fantastic = "splendid", nice = "pleasant", perfect = "impeccable",
			bad = "dreadful", terrible = "dreadful", awful = "ghastly", worst = "most dreadful",
			happy = "pleased", sad = "melancholy", angry = "vexed", wrathful = "vexed", tired = "weary",
			afraid = "unnerved", scared = "unnerved", ugly = "unsightly", stupid = "tiresome", boring = "tedious",
			easy = "elementary", hard = "arduous", dangerous = "perilous", strange = "peculiar", crazy = "unhinged",
			strong = "formidable", weak = "feeble", fast = "swift", slow = "sluggish", big = "considerable",
			small = "modest", cheap = "paltry", expensive = "exorbitant", ready = "prepared", rich = "well-heeled",
			quickly = "with some haste",
			simple = "elementary", mighty = "admirable", old = "aged", new = "fresh", dead = "deceased", asleep = "slumbering",
			bigger = "larger", biggest = "greatest", faster = "swifter", slower = "more sluggish", stronger = "more formidable", weaker = "more feeble",
			sick = "unwell", hungry = "famished", thirsty = "parched", dumb = "witless", lazy = "indolent", rude = "ill-mannered",
			funny = "droll", lucky = "fortunate", busy = "occupied", wrong = "mistaken", safe = "secure", quick = "swift",
			danger = "peril", dangers = "perils", soon = "presently", again = "once more", really = "quite", maybe = "perhaps",
		},

		phrases = heavyOnlyPhrases({
			{ "chest", { light = "splendid chest", heavy = "splendid chest" } },
			{ "cave", { light = "cave", heavy = "rather damp cave" } },
			{ "inn", { light = "inn", heavy = "rather humble inn" } },
			{ "herbs", { light = "herbs", heavy = "quite ordinary herbs" } },
			{ "steed", { light = "splendid steed", heavy = "most splendid steed" } },
			{ "mage", { light = "quite capable mage", heavy = "quite capable mage" } },
			{ "merchant", { light = "merchant", heavy = "commoner merchant" } },
			{ "gate", { light = "gate", heavy = "most imposing gate" } },
			{ "anyone", { light = "anyone", heavy = "any commoner" } },
			{ "nobody", { light = "not a soul", heavy = "not even a commoner" } },
			{ "best", { light = "best", heavy = "most splendid" } },
			{ "rare drop", { light = "rare prize", heavy = "rare prize" } }, { "a rare drop", "a rare prize" },
			{ "you all", { "the lot of you", "all of you" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "I am styled", "I am known as", "one is called" } },

			-- people (the Lexicon renders a boss as "champion", a tank as "shield-bearer", a child as "youngling")
			{ "friend", { "acquaintance", "associate" } }, { "friends", { "acquaintances", "associates" } },
			{ "a friend", "an acquaintance" }, { "my friend", "my good acquaintance" }, { "best friend", "dearest acquaintance" },
			{ "buddy", "acquaintance" }, { "a buddy", "an acquaintance" }, { "pal", "acquaintance" }, { "a pal", "an acquaintance" },
			{ "mate", "acquaintance" }, { "a mate", "an acquaintance" }, { "teammate", "companion" }, { "teammates", "companions" },
			{ "enemy", { "ruffian", "brigand" } }, { "enemies", { "ruffians", "brigands" } },
			{ "an enemy", { "a ruffian", "a brigand" } },
			{ "monster", "beast" }, { "monsters", "beasts" }, { "mob", "rabble" }, { "mobs", "rabble" },
			{ "champion", "brute" }, { "champions", "brutes" }, { "a champion", "a brute" },
			{ "boss", "brute" }, { "bosses", "brutes" }, { "a boss", "a brute" },
			{ "shield-bearer", { "bulwark", "man-at-arms" } }, { "shield-bearers", { "bulwarks", "men-at-arms" } },
			{ "a shield-bearer", { "a bulwark", "a man-at-arms" } },
			{ "tank", "bulwark" }, { "tanks", "bulwarks" }, { "a tank", "a bulwark" },
			{ "healer", "physician" }, { "healers", "physicians" }, { "a healer", "a physician" },
			{ "mender", "physician" }, { "menders", "physicians" }, { "a mender", "a physician" },
			{ "thief", "cutpurse" }, { "a thief", "a cutpurse" }, { "noob", "novice" }, { "noobs", "novices" }, { "a noob", "a novice" },
			{ "newbie", "novice" }, { "newbies", "novices" }, { "a newbie", "a novice" },
			{ "youngling", "youth" }, { "younglings", "youths" }, { "kid", "youth" }, { "kids", "youths" },
			{ "people", { "persons", "folk", "commoners" } },
			{ "guys", "fellows" }, { "guard", "sentry" }, { "guards", "sentries" }, { "a guard", "a sentry" },
			{ "my guild", "my house" }, { "the guild", "the house" }, { "guild", "house" },
			{ "party", "company" }, { "my party", "my retinue" }, { "group", "retinue" }, { "groups", "retinues" },
			{ "band", "company" }, { "a band", "a company" }, { "bands", "companies" }, { "team", "company" },

			-- money (the Lexicon renders gold as "coin")
			{ "gold", "coin" }, { "money", { "coin", "filthy lucre" } },
			{ "a lot of coin", "a fortune" }, { "a lot of gold", "a fortune" }, { "a lot of money", "a fortune" }, { "lots of coin", "a fortune" },
			{ "a bit of coin", "a pittance" }, { "a little coin", "a pittance" }, { "a little money", "a pittance" }, { "a bit of money", "a pittance" },
			{ "gold coins", "coin" }, { "coins", "coin" },
			{ "treasure", "riches" }, { "a treasure", "a prize" }, { "reward", "recompense" }, { "rewards", "recompense" },
			{ "spoils", "rightful due" }, { "price", "cost" }, { "prices", "costs" },

			-- places
			{ "go home", "return to the manor" }, { "going home", "returning to the manor" },
			{ "went home", "returned to the manor" }, { "goes home", "returns to the manor" },
			{ "head home", "return to the manor" }, { "heading home", "returning to the manor" },
			{ "at home", "at the manor" }, { "my home", "my estate" }, { "your home", "your estate" },
			{ "our home", "our estate" }, { "the home", "the estate" }, { "a home", "an estate" },
			{ "hut", "manor" }, { "a hut", "a manor" }, { "my hut", "my manor" }, { "the hut", "the manor" },
			{ "the town", "the township" }, { "a town", "a township" }, { "in town", "in the township" },
			{ "to town", "to the township" }, { "town", "township" },
			{ "tavern", "alehouse" }, { "a tavern", "an alehouse" }, { "the tavern", "the alehouse" },
			{ "a village", "a hamlet" },

			-- weapons, battle, victuals
			{ "weapon", "armament" }, { "a weapon", "an armament" }, { "weapons", "arms" }, { "sword", "blade" },
			{ "battle", "engagement" }, { "a battle", "an engagement" }, { "battles", "engagements" },
			{ "war", "conflict" }, { "a war", "a conflict" },
			{ "a fight", "an affray" }, { "the fight", "the affray" }, { "this fight", "this affray" }, { "that fight", "that affray" },
			{ "a good fight", "a tolerable affray" }, { "a great fight", "a splendid affray" }, { "a fine fight", "a tolerable affray" },
			{ "good fight", "tolerable affray" }, { "fine fight", "tolerable affray" }, { "fights", "affrays" },
			{ "an attack", "an assault" }, { "the attack", "the assault" }, { "this attack", "this assault" },
			{ "a heal", "a tending" }, { "a drink", "a libation" }, { "the drink", "the libation" },
			{ "food", "fare" }, { "a meal", "a repast" }, { "the best", { light = "the best", heavy = "the most splendid" } },

			-- verb frames that a plain verb swap would break
			{ "well fought", "well contested" }, { "want to", "wish to" }, { "wants to", "wishes to" }, { "wanted to", "wished to" }, { "wanting to", "wishing to" },
			{ "wait for", "await" }, { "waiting for", "awaiting" }, { "waited for", "awaited" }, { "waits for", "awaits" },
			{ "find out", "discover" }, { "found out", "discovered" }, { "finding out", "discovering" }, { "finds out", "discovers" },
			{ "give up", "yield" }, { "gave up", "yielded" }, { "giving up", "yielding" }, { "gives up", "yields" },
			{ "come back", "return" }, { "came back", "returned" }, { "coming back", "returning" }, { "comes back", "returns" },
			{ "come with", "accompany" }, { "coming with", "accompanying" }, { "came with", "accompanied" },
			{ "talk to", "converse with" }, { "talking to", "conversing with" }, { "talked to", "conversed with" }, { "talks to", "converses with" },
			{ "try to", "endeavor to" }, { "tried to", "endeavored to" }, { "trying to", "endeavoring to" },
			{ "hurry up", "make haste" }, { "in a hurry", "in some haste" },
			{ "meet me", "attend me" }, { "meet us", "attend us" }, { "meet up", "convene" },
			{ "meet at", "convene at" }, { "meet in", "convene in" }, { "meet here", "convene here" }, { "meet there", "convene there" },
			{ "tell me", "inform me" }, { "told me", "informed me" },
			{ "thanks for", { "my thanks for", "much obliged for" } }, { "thank you for", "I am obliged to you for" },
			{ "the help", "the assistance" }, { "your help", "your assistance" }, { "my help", "my assistance" },
			{ "some help", "some assistance" }, { "any help", "any assistance" }, { "more help", "more assistance" },
			{ "for help", "for assistance" }, { "need help", "require assistance" }, { "needs help", "requires assistance" },
			{ "needed help", "required assistance" }, { "no help", "no assistance" },
			{ "take care", "mind yourself" }, { "take a break", "repose awhile" },
			{ "of course", { "naturally", "but of course" } },

			-- movement and manner
			{ "go to", "repair to" }, { "goes to", "repairs to" }, { "went to", "repaired to" },
			{ "go with", "accompany" }, { "goes with", "accompanies" }, { "went with", "accompanied" }, { "going with", "accompanying" },
			{ "go ahead", "proceed" }, { "went ahead", "proceeded" }, { "go away", "begone" },
			{ "go back", "return" }, { "goes back", "returns" }, { "went back", "returned" }, { "going back", "returning" },
			{ "go in", "enter" }, { "went in", "entered" }, { "going in", "entering" },
			{ "come here", "approach" }, { "come in", "enter" }, { "came in", "entered" }, { "come out", "emerge" }, { "came out", "emerged" },
			{ "come on", "make haste" }, { "how come", "why" }, { "go to sleep", "retire for the night" }, { "going to sleep", "retiring for the night" },
			{ "going to the", "repairing to the" }, { "going to a", "repairing to a" }, { "going to my", "repairing to my" }, { "going to your", "repairing to your" },
			{ "going to our", "repairing to our" }, { "going to this", "repairing to this" }, { "going to that", "repairing to that" }, { "going to town", "repairing to the township" },
			{ "going to go", "about to depart" }, { "gonna go", "about to depart" },
			{ "cannot wait to", "am eager to" }, { "cannot wait for", "am eager for" },
			{ "i cannot wait to", "I am eager to" }, { "we cannot wait to", "we are eager to" }, { "you cannot wait to", "you are eager to" },
			{ "they cannot wait to", "they are eager to" }, { "he cannot wait to", "he is eager to" }, { "she cannot wait to", "she is eager to" },
			{ "good fortune and good fighting", "fortune favor you, and may your blades stay sharp" }, { "good fortune", "fortune's favor" },
			{ "very well", "quite so" },
			{ "went to sleep", "retired for the night" }, { "go to bed", "retire" }, { "going to bed", "retiring" }, { "went to bed", "retired" },
			{ "stay put", "remain precisely where you are" }, { "stay here", "remain here" }, { "stay there", "remain there" },
			{ "stay behind", "remain behind" }, { "stay close", "remain close" },
			{ "join in", "take part" }, { "join up", "fall in" },
			{ "follow the road", "keep to the road" }, { "follow the path", "keep to the path" }, { "follow the trail", "keep to the trail" },
			{ "take down", "fell" }, { "took down", "felled" }, { "taking down", "felling" }, { "take out", "eliminate" }, { "took out", "eliminated" }, { "taking out", "eliminating" },
			{ "pick up", "collect" }, { "picked up", "collected" }, { "picking up", "collecting" }, { "picks up", "collects" },
			{ "run out of", "exhaust the supply of" }, { "ran out of", "exhausted the supply of" }, { "running out of", "exhausting the supply of" }, { "runs out of", "exhausts the supply of" },
			{ "look for", "seek" }, { "looked for", "sought" }, { "looking for", "seeking" }, { "looks for", "seeks" },
			{ "look at", "regard" }, { "looked at", "regarded" }, { "looking at", "regarding" }, { "looks at", "regards" },
			{ "look like", "resemble" }, { "looked like", "resembled" }, { "looking like", "resembling" }, { "looks like", "resembles" },
			{ "look into", "investigate" }, { "looked into", "investigated" }, { "look after", "see to" }, { "looked after", "saw to" },
			{ "watch out for", "beware of" }, { "watch out", "have a care" }, { "watch your back", "mind your back" }, { "watch your step", "mind your step" },
			{ "think about", "ponder" }, { "thinking about", "pondering" }, { "thought about", "pondered" }, { "thinks about", "ponders" },
			{ "think so", "suppose so" }, { "i think so", "I suppose so" },
			{ "make sure", "ensure" }, { "made sure", "ensured" }, { "makes sure", "ensures" }, { "making sure", "ensuring" },
			{ "make indeed", "ensure" }, { "made indeed", "ensured" }, { "makes indeed", "ensures" }, { "making indeed", "ensuring" },
			{ "make money", "earn coin" }, { "made money", "earned coin" }, { "making money", "earning coin" }, { "make coin", "earn coin" },
			{ "ask for", "request" }, { "asked for", "requested" }, { "asking for", "requesting" }, { "asks for", "requests" },
			{ "ask a question", "pose a question" }, { "asked a question", "posed a question" },
			{ "pay for", "defray" }, { "paid for", "defrayed" }, { "paying for", "defraying" },
			{ "get used to", "grow accustomed to" }, { "got used to", "grew accustomed to" }, { "getting used to", "growing accustomed to" },
			{ "am used to", "am accustomed to" }, { "is used to", "is accustomed to" }, { "are used to", "are accustomed to" },
			{ "was used to", "was accustomed to" }, { "were used to", "were accustomed to" },
			{ "get ready", "make ready" }, { "got ready", "made ready" }, { "getting ready", "making ready" },
			{ "get out of", "depart from" }, { "get lost", "begone" }, { "get back", "return" }, { "got back", "returned" },
			{ "get up", "rise" }, { "got up", "rose" },
			{ "am lost", "am adrift" }, { "is lost", "is adrift" }, { "are lost", "are adrift" }, { "was lost", "was adrift" }, { "were lost", "were adrift" },
			{ "got lost", "wandered off" }, { "lost in", "adrift in" }, { "be lost", "be adrift" },
			{ "is called", "is styled" }, { "was called", "was styled" }, { "are called", "are styled" }, { "were called", "were styled" }, { "so called", "so-styled" },
			{ "afraid of", "fearful of" }, { "scared of", "fearful of" }, { "afraid to", "loath to" }, { "scared to", "loath to" },
			{ "sick of", "weary of" }, { "tired of", "weary of" },
			{ "good at", "adept at" }, { "bad at", "inept at" }, { "not bad", "not unacceptable" },
			{ "good luck", "may fortune favor you" }, { "good night", "a restful night" }, { "good morning", "a pleasant morning" },
			{ "what is wrong", "what is amiss" }, { "something wrong", "something amiss" }, { "something is wrong", "something is amiss" }, { "nothing wrong", "nothing amiss" },
			{ "go wrong", "miscarry" }, { "goes wrong", "miscarries" }, { "went wrong", "miscarried" }, { "gone wrong", "gone awry" },
			{ "you are right", "you are quite correct" }, { "that is right", "that is correct" }, { "right now", "this instant" },
			{ "what is new", "what news" }, { "anything new", "any news" },
			{ "as soon as", "the moment that" }, { "years old", "years of age" }, { "how old", "how aged" }, { "brand new", "freshly minted" },
			{ "tonight", "this evening" }, { "last night", "last evening" }, { "at night", "by night" }, { "all night", "the whole night through" },
			{ "all day long", "the livelong day" }, { "all day", "the livelong day" }, { "today", "this day" },
			{ "dead end", "cul-de-sac" }, { "small talk", "idle chatter" }, { "hit points", "vitality" }, { "drop rate", "yield" },
			{ "greetings everyone", "greetings, one and all" }, { "farewell everyone", "farewell, all" }, { "nobody", "not a soul" }, { "no one", "not a soul" },
			{ "my love", "my dear" }, { "in love", "enamored" },
			{ "away for a moment for a moment", "away for a moment" }, { "stepping away a moment for a moment", "stepping away a moment" },

			-- loot lands here as "spoils" (plural form), so its verb needs a matching form
			{ "spoils are", "rightful due is" }, { "spoils were", "rightful due was" }, { "spoils have", "rightful due has" },

			-- nouns beyond the basics
			{ "warband", "house" }, { "my warband", "my house" }, { "the warband", "the house" }, { "our warband", "our house" }, { "a warband", "a house" }, { "warbands", "houses" },
			{ "leader", "commander" }, { "leaders", "commanders" }, { "a leader", "a commander" },
			{ "player", "participant" }, { "players", "participants" }, { "a player", "a participant" },
			{ "woman", "lady" }, { "women", "ladies" }, { "a woman", "a lady" },
			{ "ally", "confederate" }, { "allies", "confederates" }, { "an ally", "a confederate" },
			{ "idiot", "dullard" }, { "idiots", "dullards" }, { "an idiot", "a dullard" }, { "moron", "dullard" }, { "morons", "dullards" },
			{ "armor", "panoply" }, { "armour", "panoply" }, { "gear", "equipage" }, { "swords", "blades" }, { "dagger", "stiletto" }, { "daggers", "stilettos" },
			{ "potion", "tincture" }, { "potions", "tinctures" }, { "bag", "satchel" }, { "bags", "satchels" },
			{ "city", "metropolis" }, { "cities", "metropolises" }, { "road", "thoroughfare" }, { "roads", "thoroughfares" },
			{ "dungeon", "catacomb" }, { "dungeons", "catacombs" }, { "a dungeon", "a catacomb" },
			{ "problem", "difficulty" }, { "problems", "difficulties" }, { "a problem", "a difficulty" },
			{ "idea", "notion" }, { "ideas", "notions" }, { "an idea", "a notion" }, { "mistake", "error" }, { "mistakes", "errors" },
			{ "my stuff", "my belongings" }, { "your stuff", "your belongings" }, { "our stuff", "our belongings" },
			{ "an awful", "a ghastly" }, { "an angry", "a vexed" },
		}),

		guards = {
			-- the Lexicon turns the verb "loot" into "spoils"; "I will loot" must not read "I will rightful due"
			{ word = "spoils", to = "collect", after = { "will", "to", "can", "should", "must", "shall", "would", "could", "i", "we", "they", "you", "let", "please" } },
			{ word = "run", to = "hasten", after = { "to", "will", "should", "must", "can", "we", "i", "they", "you", "would", "could", "let", "and" }, notBefore = { "the", "this", "that", "a", "it", "them", "out", "into" } },
			{ word = "take", to = "claim", before = { "the", "all", "those", "these", "my", "your", "our", "his", "her", "their", "some", "that", "this", "more", "another", "any" } },
			{ word = "took", to = "claimed", before = { "the", "all", "those", "these", "my", "your", "our", "his", "her", "their", "some", "that", "this", "more", "another", "any" } },
			{ word = "takes", to = "claims", before = { "the", "all", "those", "these", "my", "your", "our", "his", "her", "their", "some", "that", "this", "more", "another", "any" } },
			{ word = "taking", to = "claiming", before = { "the", "all", "those", "these", "my", "your", "our", "his", "her", "their", "some", "that", "this", "more", "another", "any" } },
			{ word = "ran", to = "hastened", after = { "i", "we", "they", "he", "she", "you" }, notBefore = { "the", "this", "that", "a", "it", "them", "out", "into", "away", "from", "to" } },
			{ word = "going", to = "departing", before = { "now", "home", "there", "here", "away", "out", "back", "in", "up", "down", "off", "ahead", "together", "alone", "first", "north", "south", "east", "west" } },
			-- verbs that are also nouns or take non-object senses: only swapped before an object
			{ word = "see", to = "behold", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "that", "this", "those", "these", "it", "some", "any", "all", "anyone", "everything" } },
			{ word = "sees", to = "beholds", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "that", "this", "those", "these", "it", "some", "any", "all" } },
			{ word = "saw", to = "beheld", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "that", "this", "those", "these", "it", "some", "any", "all" } },
			{ word = "seen", to = "beheld", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "that", "this", "those", "these", "it", "some", "any", "all" } },
			{ word = "seeing", to = "beholding", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "that", "this", "those", "these", "it" } },
			{ word = "tell", to = "inform", before = { "you", "him", "her", "them", "us", "everyone", "everybody", "anyone" } },
			{ word = "told", to = "informed", before = { "you", "him", "her", "them", "us", "everyone", "everybody", "anyone" } },
			{ word = "leave", to = "quit", before = { "the", "this", "that", "my", "our", "your", "a", "an" } },
			{ word = "leaves", to = "quits", before = { "the", "this", "that", "my", "our", "your", "a", "an" } },
			{ word = "leaving", to = "quitting", before = { "the", "this", "that", "my", "our", "your", "a", "an" } },
			{ word = "left", to = "quit", before = { "the", "this", "that", "my", "our", "your" }, after = { "i", "we", "they", "he", "she", "you", "who" } },
			{ word = "trade", to = "barter", before = { "me", "you", "him", "her", "them", "us", "it", "with", "the", "my", "your", "some", "any", "for" } },
			{ word = "trade", to = "barter", after = { "to", "will", "can", "should", "must", "shall", "would", "could", "i", "we", "you", "they", "let", "please" } },
			{ word = "traded", to = "bartered", after = { "i", "we", "you", "they", "he", "she", "have", "had", "has" } },
			{ word = "trading", to = "bartering", after = { "am", "are", "is", "was", "were", "be", "been" } },
			{ word = "call", to = "summon", before = { "the", "a", "an", "my", "your", "our", "their", "some", "all", "more", "another" } },
			{ word = "called", to = "summoned", before = { "the", "a", "an", "my", "your", "our", "their", "some", "all", "more", "another" } },
			{ word = "calls", to = "summons", before = { "the", "a", "an", "my", "your", "our", "their", "some", "all", "more", "another" } },
			{ word = "calling", to = "summoning", before = { "the", "a", "an", "my", "your", "our", "their", "some", "all", "more", "another" } },
			{ word = "meet", to = "encounter", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "some", "new", "any" } },
			{ word = "met", to = "encountered", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "some", "new", "any" } },
			{ word = "meets", to = "encounters", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "some", "new", "any" } },
			{ word = "meeting", to = "encountering", before = { "the", "a", "an", "him", "her", "them", "my", "your", "our", "his", "their", "some", "new", "any" } },
			{ word = "looks", to = "appears", before = { "good", "bad", "great", "fine", "dangerous", "strong", "weak", "tired", "afraid", "scared", "ready", "dead", "easy", "hard", "terrible", "awful", "nice", "big", "small", "angry", "happy", "sad" } },
		},
	},

	-- Heavy-only effects; each rule's output cannot re-match its own pattern.
	syntax = {
		{ pattern = "%f[%a]very%f[%A]", replace = "frightfully", minLevel = "heavy" },
		{ pattern = "%f[%a]Very%f[%A]", replace = "Frightfully", minLevel = "heavy" },
		{ pattern = "^[Ww]here (.+%?)$", replace = "Pray, where %1", minLevel = "heavy" },
		{ pattern = "^[Ww]hich (.+%?)$", replace = "Pray, which %1", minLevel = "heavy" },
		{ pattern = "^[Ww]ho (.+%?)$", replace = "Pray, who %1", minLevel = "heavy" },
		{ pattern = "^[Hh]ow (.+%?)$", replace = "Pray, how %1", minLevel = "heavy" },
		{ pattern = "^[Cc]an you (.+%?)$", replace = "Pray, can you %1", minLevel = "heavy" },
		{ pattern = "^[Cc]an I (.+%?)$", replace = "Pray, can I %1", minLevel = "heavy" },
		{ pattern = "^[Dd]oes (.+%?)$", replace = "Pray, does %1", minLevel = "heavy" },
		{ pattern = "^[Ww]here (.+%?)$", replace = "Pray, where %1", chance = 0.5 },
		{ pattern = "^[Cc]an you (.+%?)$", replace = "Pray, can you %1", chance = 0.5 },
		{ pattern = "%f[%a](is) so (%a+)", replace = "%1 most %2", minLevel = "heavy" },
		{ pattern = "%f[%a](am) so (%a+)", replace = "%1 most %2", minLevel = "heavy" },
		{ pattern = "%f[%a](are) so (%a+)", replace = "%1 most %2", minLevel = "heavy" },
		{ pattern = "^we should not (.+)", replace = "we ought not to %1", sentenceType = "suggestive", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^we should (.+)", replace = "we ought to %1", sentenceType = "suggestive", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^you should not (.+)", replace = "you ought not to %1", sentenceType = "suggestive", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^you should (.+)", replace = "you ought to %1", sentenceType = "suggestive", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^I think (.+)", replace = "I rather suppose %1", sentenceType = "statement", chance = 0.4 },
		{ pattern = "%f[%a][Ii] will not%f[%A]", replace = "one shall not", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "one shall", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] have to%f[%A]", replace = "one must", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] need to%f[%A]", replace = "one must", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] cannot%f[%A]", replace = "one cannot", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] would%f[%A]", replace = "one would", minLevel = "heavy" },
		{ pattern = "%f[%a]too (%a+)", replace = "rather too %1", minLevel = "heavy" },
		{ pattern = "%f[%a][Cc]an someone%f[%A]", replace = "Might some commoner", minLevel = "heavy" },
		{ pattern = "%f[%a]Can anyone%f[%A]", replace = "Might any commoner", minLevel = "heavy" },
		{ pattern = "%f[%a]([Ss])omeone%f[%A]", replace = "%1ome commoner", minLevel = "heavy" },
		{ pattern = "%f[%a]([Aa])nybody%f[%A]", replace = "%1ny commoner", minLevel = "heavy" },
		{ pattern = "%f[%a]([Ss])omebody%f[%A]", replace = "%1ome commoner", minLevel = "heavy" },
		{ pattern = "%f[%a]([Ll])ocal%f[%A]", replace = "%1ocal commoner", minLevel = "heavy" },
		{ pattern = "%f[%a]truly (%a+)", replace = "quite %1", minLevel = "heavy" },
		{ pattern = "%f[%a]a bit (%a+)", replace = "rather %1" },
		{ pattern = "%f[%a]pretty (good)", replace = "rather tolerable" },
		{ pattern = "%f[%a]Honestly%f[%A]", replace = "Quite honestly" },
		{ pattern = "%f[%a]everyone%f[%A]", replace = "every commoner", minLevel = "heavy" },
		{ pattern = "%f[%a]everybody%f[%A]", replace = "every commoner", minLevel = "heavy" },
		{ pattern = "%f[%a]Everyone%f[%A]", replace = "Every commoner", minLevel = "heavy" },
	},

	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "greetings there", "hail", "ho", "well met" }, phrases = { "Good day to you, I suppose", "Ah, you. Greetings", "One acknowledges your presence", "Well met, my good fellow", "Ah, good day; do step inside", "How do you do", "Greetings; do be presentable", "Good day; do be brief", "Ah, there you are; good day", "Hello; do try to make it brief", "Well, hello; you may approach", "Good to see you; one supposes", "Greetings; mind your manners", "Ah, a visitor; how diverting" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya", "see you later, bye", "see you later, farewell", "later", "catch you later", "take care", "see you around", "see you tomorrow" }, phrases = { "You are dismissed", "Farewell; duty calls", "Do run along, then", "Until we are forced to meet again", "Good day to you; one is expected elsewhere", "Farewell; do see yourself out", "Until next time; do try to improve", "Goodbye; regards to none", "One takes one's leave; good day", "Off you go, then", "We shall meet again, one fears", "Farewell, and mind the door", "Good day; do see yourself out" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "A tolerable morning to you", "Good morning; do not dawdle", "Morning, and mind the carpets", "Good morning; one has not yet had tea", "Good morning; do lower your voice", "A fine morning, for those who are up", "Good morning to you; do be useful today", "Morning; the day awaits, and so do I", "Good morning; one trusts you slept adequately", "Good day; the morning is not yet spoiled", "Ah, morning; breakfast is at eight" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "A pleasant evening, if one must", "Good evening; one dines shortly", "Evening, and do keep to the servants' stair", "Good evening; one trusts you are dressed for dinner", "Good evening; the wine is breathing", "A good evening to you, if you must linger", "Evening; do not track mud in", "Good afternoon; one was just about to take tea", "Good evening; one's patience is intact, for now", "Ah, evening; the lamps are lit" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Good night; one retires", "Sleep well, commoner", "One bids you goodnight, and not a sound", "Good night; do not wake the household", "Good night, and pleasant dreams, I suppose", "Good night; one's bed awaits", "Sleep well; one certainly shall", "Good night; the candles are out", "Good night to you; do keep the noise down", "One wishes you a restful night; do not make a habit of it" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice sees them, and "sup"/"wassup" to "how fare you" - list every raw
			-- and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "One is well, naturally; and you", "Splendid, as ever; do you have anything to report", "One endures; and you, my good fellow", "Tolerable, thank you; and the rabble", "Magnificent, naturally; you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "Charmed, I am sure; do try to keep up", "A pleasure; one rarely meets new faces", "How delightful; you may approach", "Charmed, truly; mind the silver", "Splendid; one is gracious to newcomers" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "One is quite well; and you", "Impeccable, naturally; you", "Perfectly composed, thank you; and you", "One endures, as one must; you", "Splendid, as always; and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Quite so", "Indeed, naturally", "Precisely", "Yes, of course", "Just so", "Yes; as one expected", "Quite; you are correct, for once", "Yes, naturally", "Exactly so", "Undoubtedly", "Yes; how astute of you" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Very well", "Granted", "So be it" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Certainly, naturally", "But of course", "Most assuredly" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay", "i disagree", "i do not agree" }, phrases = { "Certainly not", "I think not", "Out of the question", "No; one would not dream of it", "Absolutely not", "No, and do not ask again", "One declines", "No; how could you suppose otherwise", "Surely you jest; no", "No, I am afraid that will not do", "Not at all" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks", "thank you so much", "thank you very much" }, phrases = { "One is obliged to you", "Most gracious of you; do not let it go to your head", "Your service is noted", "Thank you; that will be all", "Thank you; you have done adequately", "One thanks you; do not presume upon it", "Thank you; how very thoughtful", "Thank you kindly; one is touched", "One is most grateful; do carry on", "Thank you; the house will remember it", "Thank you; you may consider yourself thanked" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm", "thanks a lot", "thanks a lot for the help", "thanks for the help", "thank you for the help", "thank you so much", "thanks so much" }, phrases = { "Obliged", "Noted, with gratitude", "Most kind, my good fellow", "Thanks; one is obliged", "Much obliged to you", "Thank you; that was decent of you", "Thank you, most kindly", "Many thanks; you are a credit", "Thanks; one shall not forget it", "Thank you; well done", "Thanks; one most appreciates the effort" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault", "sorry, my bad", "my apologies, my fault", "sorry about that", "my mistake" }, phrases = { "One regrets the lapse", "A lapse, and one's own; most irregular", "My apologies; one rarely offers them", "Sorry; it was an oversight", "I am sorry; it was my error", "Forgive me; that was careless", "My apologies; the fault is mine", "Sorry; one was not attending", "Do forgive the lapse", "Sorry about that; it shall not recur", "My sincere apologies" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "good luck everyone", "good fortune everyone", "good fortune to all", "best of luck", "good luck to you all" }, phrases = { "Do try not to disgrace yourselves", "Fortune favors the well-bred; you shall need it", "Good fortune, and do not embarrass the house", "Good luck; one expects results", "Good luck, all of you; one shall be watching", "Best of luck; you will require it", "Good luck; do represent us well", "Good luck, and do try to return intact", "May fortune favor you; it has little else to go on", "Good luck; one has every confidence, more or less", "Good luck to you all; do not dawdle" } },
			congrats = { mode = "replace", triggers = { "congrats", "congratulations", "grats", "well deserved", "gz", "congratulations on the win", "gz on the win", "grats on the win" }, phrases = { "My compliments; do not let it go to your head", "Felicitations, I suppose", "Congratulations; how very unexpected", "Congratulations; a credit to the house", "Well done; one is nearly impressed", "Congratulations; you have earned a moment's pride", "Hearty congratulations; do not gloat", "Congratulations; quite the achievement, for your sort", "My congratulations; one had doubts", "Congratulations; that will do nicely", "Felicitations; a respectable result" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "Good heavens", "Remarkable, for once", "One is almost impressed" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "How tiresome", "Most vexing", "Tut; how irregular" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh, how unfortunate", "Alas, a complication", "Good heavens, what now" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "*chuckles, politely*", "Ha; quite droll", "*a restrained titter*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "Splendid", "Quite acceptable", "Tolerably fine, I dare say", "Rather good" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Mind yourselves, commoners", "Have a care, my good fellow", "Do take care; one cannot be everywhere" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "One is behind you, naturally", "Behind you, you fool; do turn about", "Behind you, my good fellow" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "See to my wounds at once", "One requires mending, this instant", "Healer, attend me; one is bleeding on the carpet" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "One's reserves are spent; a moment, if you please", "One requires a pause to restore one's power", "Out of power; how very inconvenient" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "One has returned; you may rejoice", "I am back; did you miss me", "One returns, and not a moment too soon" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "One shall return shortly; do not touch anything", "A brief absence; keep the household in order", "One withdraws momentarily" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "One moment; you shall wait", "Do be patient, commoner", "Hold, one is not finished" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "One steps away; carry on without me", "A brief absence; do behave", "One is indisposed a moment" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Adequate; do not grow vain", "Satisfactory, given the company", "Tolerable work" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "You are welcome, naturally", "It was nothing; to one of my station", "Think nothing of it", "Not at all; it was no trouble", "You are most welcome", "Quite all right; do not mention it", "Happy to oblige", "It was my pleasure, I suppose", "No trouble at all; one is generous", "Don't mention it", "One was glad to be of use" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "One is not informed on the matter", "No notion; such details are for servants", "One has no idea, and has no interest" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "One concurs", "Quite right, and so say I", "Precisely my view" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Perhaps, if one must", "It may be so; one shall consider it", "Possibly; one shall see" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "But of course", "Naturally, my good fellow", "Obviously; need one say it" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "Out of the question", "Preposterous; no way", "Absolutely not" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Quite truly?", "Is that so?", "One is astonished; truly?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Cease at once", "Desist, this instant", "Halt, you wretches" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Come along, do keep up", "Make haste, commoners", "Let us proceed; one's patience wanes" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Dispatch them", "See them off, the vermin", "At them; one has no time to waste" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "A strategic withdrawal, at once", "Withdraw, this instant; it is not fleeing", "Retire in good order; do not look back" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "How tiresome; whatever you like", "One does not care in the least", "Do as you please; one is above it" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "If you would be so good", "One asks it of you, as a courtesy", "If one must ask, then do oblige" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Assist me, at once", "One requires assistance; the servants had best attend", "Someone, assist; one is not accustomed to this" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "One is ready; are you", "Prepared, naturally; are you", "Ready, and not a moment late" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where have you got to, you wretches?", "Where are the servants?", "Where is everyone? How tiresome" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, and keep a respectful distance", "Attend me, commoners", "Follow, and do not trample the hedges" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "One is en route; do not fret", "On my way, naturally", "One approaches, and shall be worth the wait" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "The rabble approaches", "Brigands approach; how tiresome", "Vermin approach; stand ready" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back; you were scarcely missed", "You have returned; how nice", "Back already, my good fellow", "Welcome back; do tell us everything", "Ah, you return; one hoped you might", "Welcome back; the house is as you left it", "Back at last; one was beginning to wonder", "Welcome home; do wipe your feet", "You are back; splendid", "Welcome back; do take a seat" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome; do wipe your feet", "You are welcome here, for now", "Welcome to the house; touch nothing", "Welcome; do make yourself comfortable", "Welcome, and mind your manners", "Welcome; one trusts you will behave", "A warm welcome to you", "Welcome; the servants will see to you", "Welcome; do not sit on the good chairs", "Welcome to our company; do try to fit in" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "One must away; matters of rank", "I must depart; do carry on", "One is expected elsewhere" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Let us dispatch them", "To arms; the vermin await", "Into battle, and do not embarrass me" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why, pray?", "Why ever not?", "And what, precisely, is the reason?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What is it, pray?", "What now? How tiresome", "What, precisely, has occurred?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long must one wait?", "How much longer? One's patience thins", "How long, pray; one has engagements" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who is that, pray?", "And who might you be?", "Who goes there, commoner?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Is anyone attending?", "Is there no one of use about?", "Anybody? How very tiresome" } },

			-- Rare, context-triggered tags only (no stock openers/closers); the pattern is tested
			-- against the translated text.
			fightTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "affray", phrases = { "How tedious.", "Do try to keep it tidy.", "One trusts the carpets will survive." } },
			fightTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "brute", phrases = { "Distasteful work, but someone must.", "Do mind the silver." } },
			moneyTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "pittance", phrases = { "Hardly worth the trouble.", "One has spent more on gloves." } },
			moneyTail2 = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "coin", phrases = { "How vulgar to discuss it.", "I suppose." } },
			waitTail = { mode = "suffix", sentenceTypes = { imperative = true }, requiresCombatVerb = true, combatPattern = "tarry", phrases = { "One is not accustomed to waiting.", "Do not dawdle." } },
		},
	},
}

extend(voice.semantics.phrases, tankPhrases)
extend(voice.semantics.phrases, framePhrases)
extend(voice.semantics.guards, guardFrames)
extend(voice.semantics.phrases, nounPhrases)
extend(voice.semantics.phrases, tankProgressive)
extend(voice.semantics.phrases, needPhrases)
ns.RegisterVoiceV2(voice)
