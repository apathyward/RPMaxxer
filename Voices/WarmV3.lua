-- Warm: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Warm.lua - restructured, not
-- reinvented. Kind, patient and encouraging. Orders turn into requests, insults into gentle
-- teasing, and there is always a word of reassurance to spare. Light: softened phrasing and a
-- kind lead/tail now and then. Heavy: every request gets its "please", every success gets
-- praise, and "dear heart" creeps into the address.
-- DISCLAIMER (shown in the settings UI): this voice rewrites orders into requests and softens
-- sharp words, so check the preview if you need to be blunt.
local _, ns = ...

-- Neighbor guards are checked across punctuation, so verb readings are anchored on the
-- word BEFORE (a modal/pronoun) as well as the object after, keeping noun uses ("the help,
-- my friend") untouched.
local VERB_BEFORE = { "will", "would", "can", "could", "should", "must", "shall", "might", "may", "to", "not", "i", "we", "they", "you", "us", "please", "let", "gladly", "go", "come", "and", "or", "then", "just", "now", "also", "gonna", "wanna", "gotta", "always", "never", "help", "really", "kindly" }
local OBJECTS = { "me", "us", "you", "him", "her", "them", "it", "everyone", "the", "my", "our", "your", "his", "their", "this", "that", "these", "those" }
local PRONOUN_OBJECTS = { "me", "us", "you", "him", "her", "them", "everyone" }
local THINGS = { "the", "a", "an", "some", "my", "your", "our", "his", "her", "their", "this", "that", "these", "those", "any", "more", "extra" }
local GIVE_BEFORE = { "him", "them", "you", "us", "her" }
local RUN_BEFORE = { "to", "back", "home", "there", "here", "over", "ahead", "inside", "outside" }
local NOUN_BEFORE = { "the", "a", "an", "my", "your", "our", "his", "her", "their", "this", "that", "first", "big", "quick", "good", "last", "great", "no" }
local TANK_OBJ = { "it", "this", "them", "the", "that", "these", "champion", "boss", "big" }
local GUARDS = {
	-- help -> lend a hand (the "help me <verb>" shapes are rewritten as phrases further down)
	{ word = "help", to = "lend a hand to", after = VERB_BEFORE, before = OBJECTS },
	{ word = "helps", to = "lends a hand to", before = OBJECTS, notAfter = { "the", "a", "an", "some", "no", "my", "your", "of" } },
	{ word = "helped", to = "lent a hand to", before = OBJECTS },
	{ word = "helping", to = "lending a hand to", before = PRONOUN_OBJECTS, notAfter = { "the", "a", "an" } },
	-- fight -> work together
	{ word = "fight", to = "work together against", after = VERB_BEFORE, before = OBJECTS },
	{ word = "fight", to = "fight together", after = VERB_BEFORE, atEnd = true },
	-- attack -> take on
	{ word = "attack", to = "take on", after = VERB_BEFORE, before = OBJECTS },
	{ word = "attacked", to = "took on", before = OBJECTS },
	{ word = "attacking", to = "taking on", before = OBJECTS, notAfter = { "the", "a", "an", "this", "that" } },
	-- heal -> look after
	{ word = "heal", to = "look after", after = VERB_BEFORE, before = OBJECTS },
	{ word = "healed", to = "looked after", before = OBJECTS },
	-- kill -> deal with
	{ word = "kill", to = "deal with", after = VERB_BEFORE, before = OBJECTS },
	{ word = "kill", to = "deal with", atStart = true, before = OBJECTS },
	{ word = "kills", to = "deals with", after = { "he", "she", "it", "who", "that" }, before = OBJECTS },
	-- wait -> wait patiently
	{ word = "wait", to = "wait patiently", before = { "for", "until" } },
	{ word = "wait", to = "wait patiently", after = VERB_BEFORE, before = { "here", "there", "outside", "inside" } },
	{ word = "waited", to = "waited patiently", before = { "for", "until", "here", "there" } },
	{ word = "bring", to = "bring along", after = VERB_BEFORE, before = { "the", "a", "an", "some", "your", "my", "extra", "enough", "plenty" } },
	-- the Lexicon pre-renames tank -> shield-bearer and boss -> champion (selftest sometimes shows them raw), so both forms are guarded
	{ word = "tank", to = "step up to face", before = TANK_OBJ },
	{ word = "tank", to = "step up", notBefore = TANK_OBJ },
	-- the Lexicon pre-renames loot -> spoils: restore the verb reading, otherwise the noun
	{ word = "spoils", to = "treasure", before = { "was", "is", "has", "looks", "belongs", "drops" }, notAfter = VERB_BEFORE },
	{ word = "spoils", to = "gather", after = VERB_BEFORE },
	{ word = "spoils", to = "treasures", notAfter = VERB_BEFORE },
	-- boss -> champion (Lexicon) -> "the big one"; "one-shot" would double the word
	{ word = "champion", to = "big fellow", before = { "one" } },
	{ word = "champion", to = "big one", notBefore = { "one" } },
	{ word = "champions", to = "big ones" },
	-- more collocations (kill/fight/heal/attack forms the first set did not reach)
	{ word = "killing", to = "dealing with", before = OBJECTS, notAfter = { "the", "a", "an", "this", "that" } },
	{ word = "fighting", to = "working together against", before = { "the", "a", "an", "this", "that", "them", "him", "her", "it", "these", "those" }, notAfter = { "the", "a", "an", "of", "in", "this", "that" } },
	{ word = "fought", to = "worked together against", before = OBJECTS },
	{ word = "healing", to = "looking after", before = PRONOUN_OBJECTS, notAfter = { "the", "a", "an", "need", "some", "more", "my", "your" } },
	{ word = "heals", to = "looks after", after = { "he", "she", "it", "who", "that" }, before = OBJECTS },
	{ word = "waiting", to = "waiting patiently", before = { "for", "until", "here", "there", "outside", "inside" } },
	-- give/ask/watch/love/fix: only the verb reading (an object follows), so nouns stay alone
	{ word = "give", to = "offer", after = VERB_BEFORE, before = GIVE_BEFORE },
	{ word = "gives", to = "offers", before = GIVE_BEFORE },
	{ word = "gave", to = "offered", before = GIVE_BEFORE, notBefore = { "me" } },
	{ word = "giving", to = "offering", before = GIVE_BEFORE, notAfter = { "the", "a", "an" } },
	{ word = "ask", to = "kindly ask", after = VERB_BEFORE, before = PRONOUN_OBJECTS },
	{ word = "asked", to = "kindly asked", before = PRONOUN_OBJECTS },
	{ word = "watch", to = "keep an eye on", after = VERB_BEFORE, before = OBJECTS },
	{ word = "watching", to = "keeping an eye on", before = OBJECTS, notAfter = { "the", "a", "an" } },
	{ word = "watched", to = "kept an eye on", before = OBJECTS },
	{ word = "love", to = "cherish", after = VERB_BEFORE, notAfter = { "would", "gladly" }, before = OBJECTS },
	{ word = "loved", to = "cherished", before = OBJECTS },
	{ word = "fix", to = "mend", after = VERB_BEFORE, before = OBJECTS },
	{ word = "fixed", to = "mended", before = OBJECTS },
	{ word = "fixing", to = "mending", before = OBJECTS, notAfter = { "the", "a", "an" } },
	{ word = "repair", to = "mend", after = VERB_BEFORE, before = OBJECTS },
	{ word = "repaired", to = "mended", before = OBJECTS },
	{ word = "protect", to = "watch over", after = VERB_BEFORE },
	{ word = "protects", to = "watches over", after = { "he", "she", "it", "who", "that" } },
	{ word = "protected", to = "watched over" },
	{ word = "protecting", to = "watching over", notAfter = { "the", "a", "an" } },
	{ word = "defend", to = "stand up for", after = VERB_BEFORE, before = OBJECTS },
	{ word = "defended", to = "stood up for", before = OBJECTS },
	{ word = "defending", to = "standing up for", before = OBJECTS, notAfter = { "the", "a", "an" } },
	-- cast keeps its form in the past, so only base/-s/-ing before an object turn cozy
	{ word = "cast", to = "weave", after = VERB_BEFORE, before = { "a", "an", "some", "my", "your", "our", "his", "her", "their", "more" } },
	{ word = "casts", to = "weaves", before = { "a", "an", "some", "my", "your", "our", "his", "her", "their", "more" } },
	{ word = "casting", to = "weaving", before = THINGS, notAfter = { "the", "a", "an" } },
	{ word = "eat", to = "tuck into", after = VERB_BEFORE, before = { "some", "a", "an", "my", "your", "our", "more", "extra" } },
	{ word = "drink", to = "sip", after = VERB_BEFORE, before = THINGS },
	{ word = "drank", to = "sipped", before = THINGS },
	{ word = "drinking", to = "sipping", before = THINGS, notAfter = { "the", "a", "an" } },
	{ word = "trade", to = "swap", after = VERB_BEFORE, before = { "with", "for", "me", "you", "it", "the", "my", "your", "a", "some" } },
	{ word = "trading", to = "swapping", before = { "with", "for", "me", "you", "it", "the", "my", "your", "a", "some" }, notAfter = { "the", "a", "an" } },
	{ word = "win", to = "triumph", after = VERB_BEFORE, notBefore = THINGS },
	{ word = "won", to = "triumphed", after = { "we", "i", "they", "you", "he", "she" }, notBefore = THINGS },
	{ word = "lose", to = "come up short", after = VERB_BEFORE, atEnd = true },
	{ word = "buy", to = "pick up", after = VERB_BEFORE, before = THINGS },
	{ word = "bought", to = "picked up", before = THINGS },
	{ word = "buying", to = "picking up", before = THINGS, notAfter = { "the", "a", "an" } },
	{ word = "leave", to = "head off", after = VERB_BEFORE, atEnd = true },
	{ word = "leave", to = "head off", after = VERB_BEFORE, before = { "now", "soon", "early", "already", "tonight", "first" } },
	{ word = "leaving", to = "heading off", before = { "now", "soon", "early", "already", "tonight" } },
	{ word = "run", to = "hurry along", after = VERB_BEFORE, before = RUN_BEFORE },
	{ word = "ran", to = "hurried along", before = RUN_BEFORE },
	{ word = "running", to = "hurrying along", before = RUN_BEFORE },
	{ word = "get", to = "fetch", after = VERB_BEFORE, before = { "the", "a", "an", "some", "more", "my", "your", "our", "his", "her", "their" } },
	{ word = "hard", to = "tricky", before = { "to", "for", "one", "fight", "time", "task", "mode", "decision", "choice", "lesson", "day" } },
	{ word = "happy", to = "glad", notBefore = { "birthday", "name", "hour", "holidays", "new", "ending", "halloween", "day", "camper" } },
	{ word = "dead", to = "fallen", notBefore = { "tired", "end", "serious", "wrong", "last", "center", "zone", "slow", "on", "silence", "set", "line", "ahead", "sure", "certain" } },
}

local HELP_VERBS = { "fight", "find", "kill", "heal", "carry", "get", "win", "defend", "clear", "move", "escape", "survive", "protect", "pull", "reach", "finish", "gather", "stay", "save", "do", "make", "build", "look", "farm", "run", "go", "take", "bring", "delve", "plunder", "mend", "hold", "stand", "deal", "slay", "bear", "call", "fix", "clean", "open", "cook", "catch", "learn", "stop", "rescue", "revive", "attack", "fetch" }
local PRONOUNS = { "me", "us", "you", "him", "her", "them" }

local function extraPhrases()
	local out = {}
	-- "help me find" -> "lend me a hand to find" (the pronoun precedes the infinitive)
	for _, p in ipairs(PRONOUNS) do
		out[#out + 1] = { "help " .. p .. " with", "lend " .. p .. " a hand with" }
		for _, v in ipairs(HELP_VERBS) do out[#out + 1] = { "help " .. p .. " " .. v, "lend " .. p .. " a hand to " .. v } end
	end
	return out
end

-- The Lexicon renames tank -> shield-bearer in some verb contexts, and phrases cannot match a
-- hyphenated word, so the verb reading is restored with syntax patterns instead.
local function tankSyntax()
	local out = {}
	for _, m in ipairs({ "will", "would", "can", "could", "should", "must", "shall", "to", "not" }) do
		out[#out + 1] = { pattern = "(%f[%a]" .. m .. ") shield%-bearer( %f[%a]the%f[%A])", replace = "%1 step up to face%2" }
		for _, o in ipairs({ "it", "them", "this", "that", "these", "champion", "big" }) do
			out[#out + 1] = { pattern = "(%f[%a]" .. m .. ") shield%-bearer( " .. o .. "%f[%A])", replace = "%1 step up to face%2" }
		end
		out[#out + 1] = { pattern = "(%f[%a]" .. m .. ") shield%-bearer%f[%A]", replace = "%1 step up" }
	end
	return out
end
local VOICE = {
	meta = {
		id = "warm",
		label = "Warm",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.16 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.28 },
		},
		disclaimer = "Warm rewrites your message to be gentle and encouraging as your main voice - orders become requests and sharp words soften, so check the preview if you need to be blunt. Layered on top of a race/class voice, it only adds kind leads/tails and the occasional reassurance.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied. Orders become
	-- requests, sharp words soften, address turns affectionate.
	-- ===================================================================
	semantics = {
		phrases = {
			{ "herbs", { light = "herbs", heavy = "lovely herbs" } },
			{ "inn", { light = "cozy inn", heavy = "cozy, lovely inn" } },
			{ "cave", { light = "cave", heavy = "gentle cave" } },
			{ "chest", { light = "chest", heavy = "lovely chest" } },
			{ "group", { light = "group", heavy = "caring group" } },
			{ "help", { light = "help", heavy = "gladly help, dear" } },
			{ "city", { light = "city", heavy = "lovely city" } },
			{ "blade", { light = "blade", heavy = "gentle blade" } },
			{ "nobody", { light = "nobody", heavy = "not one dear soul" } },
			{ "can someone", { light = "can someone", heavy = "could someone kindly" } },
			{ "can anyone", { light = "can anyone", heavy = "could anyone kindly" } },
			{ "can anybody", { light = "can anybody", heavy = "could anybody kindly" } },
			{ "mages", { light = "mages", heavy = "kind mages" } },
			{ "any tips", { light = "any tips", heavy = "any gentle tips" } },
			{ "need help", { light = "need help", heavy = "could use a kind hand" } },
			{ "herb", { light = "herb", heavy = "lovely herb" } },
			{ "junk", { light = "junk", heavy = "dear old junk" } },
			{ "flasks", { light = "flasks", heavy = "lovely flasks" } },
			{ "guild family", { light = "guild family", heavy = "dear guild family" } },
			{ "hound", { light = "hound", heavy = "dear hound" } },
			{ "teacher", { light = "teacher", heavy = "kind teacher" } },
			{ "mother", { light = "mother", heavy = "dear mother" } },
			{ "close call", { light = "close call", heavy = "close call, dear" } },
			{ "rogue", { light = "rogue", heavy = "gentle rogue" } },
			{ "prices", { light = "prices", heavy = "gentle prices" } },
			{ "bandages", { light = "bandages", heavy = "soft, caring bandages" } },
			{ "perfect", { light = "perfect", heavy = "wonderful" } },
			{ "amazing", { light = "amazing", heavy = "wonderful" } },
			{ "awesome", { light = "awesome", heavy = "wonderful" } },
			{ "really", { light = "really", heavy = "truly" } },
			{ "very", { light = "very", heavy = "ever so" } },
			{ "bag", { light = "bag", heavy = "little bag" } },
			{ "map", { light = "map", heavy = "little map" } },
			{ "welcome", { light = "welcome", heavy = "warmly welcome" }, chance = 0.5 },
			{ "graveyard", { light = "graveyard", heavy = "quiet graveyard" } },
			{ "thanks", { light = { "thank you kindly", "thank you" }, heavy = "thank you so much, dear" } },
			{ "please", { light = "please", heavy = "if you would be so kind" }, chance = 0.5 },
			{ "good", { light = "good", heavy = "lovely" } },
			{ "town", { light = "little town", heavy = "lovely little town" } },
			{ "rest for a minute", { light = "rest for a minute", heavy = "rest together for a minute" } },
			{ "reward", { light = "reward", heavy = "lovely reward" } },
			{ "congratulations", { light = "congratulations", heavy = "so proud of you" } },
			{ "congrats", { light = "congrats", heavy = "so proud of you" } },
			{ "honestly", { light = "honestly. you've got this", heavy = "honestly, dear" } },
			{ "mender", { light = "kind mender", heavy = "caring mender" } },
			{ "great", { light = "wonderful", heavy = "wonderful" } },
			{ "best", { light = "best", heavy = "most wonderful" } },
			{ "sorry", { light = "sorry", heavy = "so sorry, dear" } },
			{ "welcome back", { light = "welcome back", heavy = "welcome back, dear one" } },
			{ "the help", { light = "the help", heavy = "the kind help" } },
			{ "my name is", { "I'm", "please, call me", "my name is", "you can call me", "I go by" } },
			-- orders become requests
			{ "give me", "could I have" }, { "gave me", "so kindly gave me" }, { "you need to", "you might want to" }, { "you have to", "it might help to" },
			{ "you should not", "please do not" }, { "you must not", "please do not" }, { "you should", "you might" }, { "you must", "please" },
			{ "shut up", "hush now, dear" }, { "be quiet", "hush now, dear" }, { "go away", "please give me a moment" }, { "leave me alone", "I need a little space, sorry" },
			{ "hurry up", "whenever you're ready, no rush" }, { "come on", "come along" },
			-- wants
			{ "i want", "I would love" }, { "we want", "we would love" },
			-- movement: "go" only swaps in clear phrases (bare "go" is a noun/verb/"let's go" soup)
			{ "we should go", "we should head over together" }, { "we need to go", "we need to head over together" }, { "we have to go", "we have to head over together" },
			{ "we must go", "we must head over together" }, { "we will go", "we will head over together" }, { "we can go", "we can head over together" },
			{ "go ahead", "please, go right ahead" }, { "go home", "head on home" }, { "go back", "head back" }, { "go back shortly", "go back shortly" }, { "go back in a moment", "go back in a moment" }, { "go there", "head over there" }, { "go here", "come on over here" },
			{ "go to the", "head over to the" }, { "go to my", "head over to my" }, { "go to your", "head over to your" }, { "go to our", "head over to our" },
			{ "went to the", "headed over to the" }, { "goes to the", "heads over to the" },
			{ "go find", "go and find" }, { "come find", "come and find" }, { "go get", "go and get" },
			{ "run away", "get to safety" }, { "ran away", "got to safety" }, { "running away", "getting to safety" }, { "runs away", "gets to safety" },
			-- thanks / sorry (thanks -> a few "that means a lot" varieties)
			{ "thanks for", { "thank you so much for", "that means a lot, thank you for", "I'm so grateful for" } },
			{ "thanks to", "thanks to" }, { "thanks a lot", "thank you so much" }, { "thanks so much", "thank you so much" }, { "thank you for", { "thank you so much for", "that means so much, thank you for" } },
			{ "my apologies", { "I'm so sorry", "I'm truly sorry" } },
			{ "well fought", "beautifully fought" }, { "a fine fight", "a lovely fight" }, { "good job", "beautifully done" }, { "well done", "beautifully done" }, { "nice work", "lovely work" },
			-- sharp words soften
			{ "an idiot", "a silly goose" }, { "idiot", "silly goose" }, { "an moron", "a silly goose" }, { "moron", "silly goose" }, { "stupid", "silly" }, { "noob", "newcomer" }, { "an fool", "a silly goose" }, { "a fool", "a silly goose" }, { "fool", "silly goose" }, { "fools", "silly geese" }, { "an vexing", "a trying" }, { "vexing", "trying" }, { "loser", "friend" },
			{ "ugly", "unusual" }, { "terrible", "rough" }, { "horrible", "rough" }, { "an awful", "a hard" }, { "awful", "hard" }, { "worst", "hardest" },
			{ "bad", "rough" }, { "sucks", "is hard, I know" }, { "fail", "stumble" }, { "failed", "stumbled" }, { "wiped", "had a setback" },
			{ "wrathful", "upset" }, { "angry", "upset" }, { "mad", "upset" }, { "furious", "quite upset" }, { "an annoying", "a trying" }, { "annoying", "trying" }, { "annoyed", "a bit frustrated" },
			{ "an insane", "a wild" }, { "crazy", "wild" }, { "insane", "wild" },
			-- "kill" the noun keeps its meaning; "kill" the verb becomes "deal with"
			{ "the kill", "the kill" }, { "a kill", "a kill" }, { "this kill", "this kill" }, { "that kill", "that kill" }, { "my kill", "my kill" }, { "your kill", "your kill" }, { "his kill", "his kill" }, { "her kill", "her kill" }, { "our kill", "our kill" }, { "their kill", "their kill" }, { "first kill", "first kill" }, { "kill steal", "kill steal" },
			{ "die", "fall" }, { "died", "fell" }, { "killed", "dealt with" }, { "destroy", "see off" }, { "destroy it", "see it off" }, { "destroy them", "see them off" }, { "destroy him", "see him off" }, { "destroy her", "see her off" }, { "destroy us", "see us off" },
			{ "afraid so", "afraid so" }, { "afraid not", "afraid not" }, { "afraid that", "afraid that" }, { "scared", "nervous" }, { "afraid", "nervous" }, { "tired", "weary" }, { "sad", "heavy-hearted" },
			-- address (an "everyone" stays "everyone"; "man" is left alone since "the man" is not an address)
			{ "dude", "friend" }, { "bro", "friend" }, { "you guys", "all of you" }, { "guys", "friends" }, { "guy", "fellow" }, { "kid", "little one" }, { "kids", "little ones" },
			{ "everybody", "everyone" }, { "stranger", "new friend" }, { "strangers", "new friends" },
			-- friend
			{ "friend", { light = "dear friend", heavy = "dear heart" } }, { "friends", { light = "dear friends", heavy = "dear hearts" } },
			{ "new friend", "new friend" }, { "new friends", "new friends" }, { "dear friend", "dear friend" }, { "dear friends", "dear friends" }, { "dear", "dear" },
			-- the Lexicon pre-renames boss -> champion, tank -> shield-bearer, loot -> spoils, gold -> coin, group -> band, house -> hut
			{ "band of", "band of" }, { "band", "little band of friends" },
			{ "hut", "cozy home" }, { "huts", "cozy homes" },
			{ "enemies", "opponents" }, { "enemy", "opponent" },
			{ "weapons", "trusty weapons" }, { "weapon", "trusty weapon" },
			{ "the battle", "the good fight" }, { "this battle", "this good fight" }, { "that battle", "that good fight" },
			{ "food", "warm food" }, { "a drink", "a nice warm drink" }, { "some drinks", "some nice warm drinks" }, { "money", "coin" },
			{ "the town", "the little town" }, { "a town", "a little town" },
			-- warmth grows (plain interjections - thanks/sorry/ok - live in the intents below); common set phrases keep "good"
			{ "good luck", "good luck" }, { "good night", "good night" }, { "good morning", "good morning" }, { "good evening", "good evening" }, { "good afternoon", "good afternoon" },
			{ "good day", "good day" }, { "good enough", "good enough" }, { "good riddance", "good riddance" }, { "for good", "for good" }, { "no good", "no good" }, { "good grief", "good grief" },
			{ "good", { "lovely", "wonderful", "good" } }, { "nice", "lovely" }, { "cool", "wonderful" }, { "great", "wonderful" },
			-- Lexicon sees "omg/wtf/lol" first, so these are the forms that reach the voice mid-sentence
			{ "by the ancestors", "oh my" }, { "great spirits", "oh my" }, { "what in the nether", "what on earth" }, { "what in the world", "what on earth" },
			{ "ha, by the light", "hehe" }, { "i jest", "I'm only teasing" }, { "very well", "all right" }, { "aye", "yes" }, { "nay", "no" },
			{ "away from my post", "away for a moment" }, { "stepping away a moment", "stepping away for a moment" }, { "to away for a moment", "to step away for a moment" }, { "to stepping away a moment", "to step away for a moment" },
			{ "band up", "gather round" }, { "band together", "gather together" }, { "call me to", "invite me to" }, { "call us to", "invite us to" }, { "call him to", "invite him to" }, { "call her to", "invite her to" }, { "call them to", "invite them to" }, { "if you would call me", "if you would invite me" },
			{ "can we if you would", "can we please" }, { "could we if you would", "could we please" }, { "can you if you would", "can you please" }, { "could you if you would", "could you please" }, { "can i if you would", "can I please" }, { "may i if you would", "may I please" },
			{ "am my apologies", "am truly sorry" }, { "are my apologies", "are truly sorry" }, { "is my apologies", "is truly sorry" }, { "so my apologies", "so sorry" }, { "feel my apologies", "feel so sorry" }, { "no trouble", "no trouble at all" },
			{ "thanks", "thank you" }, { "greetings", "hello" }, { "farewell", "take care" },
			-- movement and meeting up
			{ "go with", "go along with" }, { "go in", "head in" }, { "go out", "head out" }, { "go up", "head up" }, { "go down", "head down" }, { "go into", "head into" }, { "go through", "head through" },
			{ "go inside", "head inside" }, { "go outside", "head outside" }, { "go on ahead", "go on ahead" },
			{ "went in", "headed in" }, { "went out", "headed out" }, { "went back", "headed back" }, { "went home", "headed home" }, { "went there", "headed over there" }, { "went with", "went along with" }, { "went to", "headed over to" },
			{ "going home", "heading home" }, { "going back", "heading back" }, { "going in", "heading in" }, { "going out", "heading out" }, { "going there", "heading over there" },
			{ "come here", "come over here" }, { "come back", "come on back" }, { "came back", "came on back" }, { "come with", "come along with" }, { "come in", "come on in" }, { "come over", "come on over" },
			{ "meet me", "gather with me" }, { "meet us", "gather with us" }, { "meet up", "gather" }, { "meet at", "gather at" }, { "meet in", "gather in" }, { "meet here", "gather here" }, { "meet there", "gather there" }, { "let us meet", "let us gather" },
			{ "join us", "come and join us" }, { "join me", "come and join me" }, { "follow me", "come along with me" }, { "follow us", "come along with us" },
			{ "stay with me", "stay close to me" }, { "stay behind me", "stay close behind me" }, { "stay close", "stay close" },
			{ "looking for", "hoping to find" }, { "look for", "search for" }, { "look at", "take a look at" }, { "looked at", "took a look at" }, { "look after", "look after" },
			{ "wait a moment", "wait just a moment" }, { "wait a minute", "wait just a moment" }, { "wait a sec", "wait just a moment" }, { "wait a second", "wait just a moment" },
			{ "take care", "take good care" }, { "take a break", "take a nice rest" }, { "take a rest", "take a nice rest" }, { "take your time", "take all the time you need" }, { "take it simple", "take it gently" }, { "take it easy", "take it gently" },
			{ "make sure", "be sure" }, { "see you later", "see you again soon" },
			{ "dies", "falls" }, { "dying", "fading" }, { "is dead", "has fallen" }, { "are dead", "have fallen" }, { "am dead", "have fallen" }, { "was dead", "had fallen" },
			-- orders passed along gently
			{ "tell me to", "gently ask me to" }, { "tell you to", "gently ask you to" }, { "tell him to", "gently ask him to" }, { "tell her to", "gently ask her to" }, { "tell them to", "gently ask them to" }, { "tell us to", "gently ask us to" },
			{ "told me to", "gently asked me to" }, { "told you to", "gently asked you to" }, { "told him to", "gently asked him to" }, { "told her to", "gently asked her to" }, { "told them to", "gently asked them to" },
			{ "tell me if", "let me know if" }, { "tell me when", "let me know when" }, { "tell us if", "let us know if" }, { "tell us when", "let us know when" },
			{ "said that", "mentioned that" },
			-- wants and needs
			{ "do you want to", "would you like to" }, { "do you want", "would you like" }, { "do they want to", "would they like to" }, { "did you want to", "did you want to" },
			{ "you want to", "you would like to" }, { "they want to", "they would like to" }, { "he wants to", "he would like to" }, { "she wants to", "she would like to" },
			{ "do you need", "could you use" }, { "do you need to", "do you need to" }, { "does he need", "could he use" }, { "does she need", "could she use" }, { "do they need", "could they use" },
			-- places and things
			{ "my home", "my cozy home" }, { "our home", "our hearth and home" }, { "your home", "your lovely home" }, { "at home", "at home" },
			{ "an inn", "a cozy inn" }, { "inns", "cozy inns" }, { "inn", "cozy inn" }, { "an ale", "a mug of ale" },
			{ "an armor", "a snug armor" }, { "an old", "a dear old" }, { "the old", "the dear old" }, { "my old", "my dear old" }, { "our old", "our dear old" }, { "your old", "your dear old" }, { "this old", "this dear old" }, { "that old", "that dear old" },
			{ "old friend", "dear old friend" }, { "old friends", "dear old friends" }, { "an mighty", "a wonderful" }, { "an simple", "a nice and simple" }, { "an easy", "a nice and simple" },
			{ "an afraid", "a nervous" }, { "an angry", "an upset" }, { "an wrathful", "an upset" }, { "an exhausted", "a weary" }, { "an awesome", "a wonderful" }, { "an amazing", "a wonderful" },
			{ "the king", "the good king" }, { "our king", "our dear king" }, { "a king", "a kind king" }, { "the queen", "the good queen" }, { "our queen", "our dear queen" }, { "a queen", "a kind queen" },
			{ "a man", "a gentleman" }, { "the man", "the gentleman" }, { "that man", "that gentleman" }, { "this man", "this gentleman" }, { "young man", "young gentleman" }, { "men", "gentlemen" },
			{ "my mount", "my faithful steed" }, { "your mount", "your faithful steed" }, { "our mount", "our faithful steed" }, { "a mount", "a faithful steed" }, { "the mount", "the faithful steed" },
			{ "this day", "this lovely day" }, { "every day", "every single day" }, { "all day", "all day long" }, { "this night", "this quiet night" },
		},
		verbs = {
			{ root = "hug", to = "cuddle", regular = true, sourceForms = { s = "hugs", ing = "hugging", ed = "hugged" }, forms = { s = "cuddles", ing = "cuddling", ed = "cuddled" } },
			{ root = "annoy", to = "trouble", regular = true, forms = { s = "troubles", ing = "troubling", ed = "troubled" } },
			{ root = "laugh", to = "chuckle", regular = true, forms = { s = "chuckles", ing = "chuckling", ed = "chuckled" } },
			{ root = "revive", to = "bring {obj} back", obj = true, sourceForms = { s = "revives", ing = "reviving", ed = "revived" }, forms = { s = "brings {obj} back", ing = "bringing {obj} back", ed = "brought {obj} back" } },
		},
		modifiers = {
			-- adjectives
			small = "little", tiny = "wee little", weak = "frail", strong = "sturdy", mighty = "wonderful", simple = "nice and simple",
			big = { light = "big", heavy = "great big" }, lonely = "lonesome", hungry = "peckish",
			-- nouns: the Lexicon's renamed forms get a softer face
			companion = "dear companion", companions = "dear companions", mender = "kind mender", menders = "kind menders",
			steed = "faithful steed", steeds = "faithful steeds", task = "errand", tasks = "errands", warband = "guild family", warbands = "guild families",
			leader = "guide", leaders = "guides", sword = "trusty sword", swords = "trusty swords", armor = "snug armor", armour = "snug armor",
			potion = "tonic", potions = "tonics", youngling = "little one", younglings = "little ones", woman = "lady", women = "ladies",
			people = "folk", player = "fellow adventurer", players = "fellow adventurers", road = "path", roads = "paths",
			city = "lovely city", cities = "lovely cities", tavern = "cozy tavern", taverns = "cozy taverns", campfire = "cozy campfire", mom = "dear mother", dad = "dear father",
		},
		guards = GUARDS,
	},

	-- ===================================================================
	-- SYNTAX -- the old heavy-only "thick" table. Ordering matters: patterns run in sequence on
	-- the whole sentence, so "could/would you" and "dear" go before the rules that emit those
	-- same words, and none of them can re-match its own output.
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a][Ii] need (%a+) for%f[%A]", replace = "I would be grateful to have %1 for", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e need (%a+) for%f[%A]", replace = "we would be grateful to have %1 for", minLevel = "heavy" },
		{ pattern = "%f[%a][Cc]ould you%f[%A]", replace = "could you, please,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]ould you%f[%A]", replace = "would you, please,", minLevel = "heavy" },
		{ pattern = "%f[%a][Cc]an you%f[%A]", replace = "could you, please,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]ill you%f[%A]", replace = "would you, please,", minLevel = "heavy" },
		{ pattern = "%f[%a][Ee]veryone%f[%A]", replace = "dear everyone", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] need you to%f[%A]", replace = "I would be so grateful if you would", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e need you to%f[%A]", replace = "we would be so grateful if you would", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] need to%f[%A]", replace = "I really ought to", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e need to%f[%A]", replace = "we would do well to", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] need%f[%A]", replace = "I would be grateful for", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e need%f[%A]", replace = "we could really use", minLevel = "heavy" },
		{ pattern = "%f[%a][Dd]o not worry%f[%A]", replace = "please do not worry", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii]t is fine%f[%A]", replace = "it is quite all right", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "I rather feel", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] believe%f[%A]", replace = "I do believe", minLevel = "heavy" },
		{ pattern = "%f[%a][Mm]aybe%f[%A]", replace = "perhaps", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers/reassurance).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 12,
		cooldownSeconds = 180,
		intents = {
			-- raw "hello"/"hi"/"hey"/"yo" are pre-rewritten by the shared lexicon to "greetings"/"ho",
			-- so both forms are listed.
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "ho", "hail", "well met" }, phrases = { "hello there", "oh hello", "lovely to see you", "well hello", "hello, dear", "hi there, friend", "so good to see you", "hello, you", "oh, there you are", "hello, it's lovely to see you", "hello, friend" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "cya", "see you later", "see you", "see you soon", "see you tomorrow", "see ya", "later", "take care", "until next time" }, phrases = { "take care, friend", "goodbye, be well", "safe travels, dear", "until next time, take care", "go gently", "see you soon, dear", "bye for now, stay safe", "it was lovely, take care", "be well, friend", "look after yourself", "off you go, safe travels" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning, sunshine", "good morning, dear", "morning, friend, how did you sleep", "a lovely morning to you", "good morning, I hope you slept well", "rise and shine, dear", "good morning, lovely to see you", "morning, dear, have a wonderful day" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening", "good evening, dear", "good afternoon, friend", "lovely evening to you", "good evening, I hope your day was kind", "afternoon, dear, how are you", "good evening, come sit a while", "a peaceful evening to you" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "sleep well", "good night, dear", "sweet dreams, friend", "good night, rest easy", "sleep well, and stay warm", "nighty night, be well", "good night, see you in the morning", "rest well, dear" } },
			-- "what news" is pre-rewritten by the shared lexicon to "what tidings".
			news = { mode = "replace", triggers = { "what news", "what tidings" }, phrases = { "What's on your mind?" } },
			-- "sup"/"wassup" are pre-rewritten to "how fare you" (or "what's up"/"what news").
			howfare = { mode = "replace", triggers = { "how fare you" }, phrases = { "How are you?" } },
			whatsup = { mode = "replace", triggers = { "what's up", "what is up", "whats up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "how are you, dear", "what's on your mind", "everything all right", "how can I help", "what can I do for you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "so lovely to meet you", "a pleasure, truly", "wonderful to meet you", "I'm so glad to meet you", "welcome, friend" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "how are you, dear", "I'm well, thank you for asking. And you", "I'm lovely, and you", "all the better for seeing you", "well, and yourself" } },
			-- raw yes/yep/yup/sure/ok/okay are pre-rewritten to "aye"/"indeed"/"very well".
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Of course, gladly", "Yes, happily", "Yes, of course", "Gladly", "Yes, absolutely", "Of course, dear", "Yes, that sounds right", "Yes, please", "Certainly, friend" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Of course", "That sounds lovely", "Whatever you need", "All right, happily" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Of course, gladly", "Yes, happily", "Gladly" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "I'm afraid not, I'm sorry", "Not this time, but soon", "No, but thank you for asking", "Oh, I'm afraid I can't", "No, I'm sorry, dear", "I don't think so, but thank you", "Not just now, I'm sorry", "I'd rather not, if that's all right", "Sorry, friend, that's a no" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks", "thank you very much" }, phrases = { "Thank you so much", "That's so kind, thank you", "Thank you, truly", "Thank you, dear, that means a lot", "Bless you, thank you", "You're so thoughtful, thank you", "I can't thank you enough", "Thank you, I really appreciate it" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm", "tyvm", "thanks a lot", "thanks again", "thanks so much", "thanks very much", "thank you so much" }, phrases = { "Thanks so much, friend", "Thank you, that's so kind", "Thanks, dear, truly", "Oh, thank you", "Thanks, you're a treasure", "That's so sweet, thanks", "Thank you kindly", "Many thanks, friend" } },
			-- raw "sorry"/"my bad" are always pre-rewritten to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "sry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault", "sorry about that", "my apologies about that", "sorry for that" }, phrases = { "I'm so sorry, truly", "Forgive me, I never meant it", "Oh, I'm sorry", "I'm so sorry, dear", "Oh, that was my mistake, sorry", "Please forgive me", "I'm sorry, I'll do better", "Oh dear, I'm sorry about that", "Sorry, friend, that's on me" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "gl", "good fortune and good fighting", "good fortune, and may your blades stay sharp" }, phrases = { "Good luck, you've got this", "Take care out there", "Luck be with you, friend", "Best of luck, dear", "I'm rooting for you", "You'll do wonderfully, good luck", "Good luck, and stay safe", "Fingers crossed for you", "Go well, friend, good luck" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats" }, phrases = { "Congratulations, I'm so happy for you", "Oh, congratulations, dear", "How wonderful, congratulations", "Well done, congratulations", "I'm so proud of you", "Congratulations, you deserve it", "That's wonderful news, congratulations", "Congratulations, friend, you earned it" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "great spirits" }, phrases = { "Oh my", "Goodness", "Oh, how wonderful", "My word" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are pre-rewritten to "curse it"/"bah"/"dung".
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Oh dear", "Oh, bother", "Well, that's a shame" } },
			-- raw "oh no" is pre-rewritten to "alas".
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh no, are you all right?", "Oh dear", "Oh no, I'm sorry" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh", "ha, by the light" }, phrases = { "*laughs warmly*", "Oh, you do make me smile", "Ha, that's lovely", "*chuckles fondly*" } },
			-- raw "awesome" is pre-rewritten to "mighty".
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "Oh, how lovely", "That's wonderful", "I'm so glad", "That warms my heart" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Please be careful", "Take care of yourself", "Mind yourself, please" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you, careful now" } },
			-- "need healing" is pre-rewritten to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Could I trouble you for a heal, when you have a moment?", "A little healing, please, if you can spare it", "I'm hurt, but no rush" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "I need a moment for mana, thank you for your patience", "Out of mana, sorry, one moment" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm back, did you miss me?", "Back now, thank you for waiting" } },
			-- raw "brb" is pre-rewritten to "i will return shortly"/"back shortly"/"back in a moment".
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly", "brb" }, phrases = { "Back in a moment, take care of each other", "One moment, I won't be long", "Be right back, don't go anywhere" } },
			-- raw "afk" is pre-rewritten to "away from my post"/"away for a moment"/"stepping away a moment".
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post", "afk" }, phrases = { "Stepping away a moment, be well", "Away briefly, back soon" } },
			-- raw "gg"/"wp" are pre-rewritten to "good fight"/"well fought"/"a fine fight"/"well done".
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight", "gg", "wp" }, phrases = { "Beautifully done", "I'm so proud of you", "You were wonderful", "Well done, truly" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Any time at all", "It was my pleasure", "Of course, always", "You're so welcome, dear", "Happy to help", "Anything for a friend", "Oh, it was nothing", "My pleasure, truly", "Think nothing of it" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I'm not certain, I'm sorry", "I wish I knew", "I'm not sure, but we'll find out together" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "I feel the same", "Yes, exactly", "I agree wholeheartedly", "You're quite right", "I couldn't agree more", "That's just what I was thinking", "Yes, I think so too", "I'm with you, friend" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Perhaps, we'll see", "Maybe so", "It might be" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course", "Naturally, gladly", "Yes, absolutely" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "Oh, I don't think so", "Surely not" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Oh, truly?", "Is that so?", "Really? How wonderful" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Please, wait a moment", "Hold on, please", "Easy now" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Let's go together", "Onward, whenever you're ready", "Come along, dears" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Let's take care of this together", "Go on, I'm right behind you", "Together now" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Run, stay safe", "Get clear, please", "Go, I'll cover you" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever makes you happy", "As you like, friend" } },
			friend = { mode = "replace", triggers = { "friend" }, phrases = { "friend", "dear" } },
			friends = { mode = "replace", triggers = { "friends" }, phrases = { "friends", "everyone", "all of you dears" } },
			-- raw "please" is always pre-rewritten to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please", "If you would be so kind", "Please, if you can" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Take your time, no rush", "Of course, I'll wait", "Whenever you're ready" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Could someone lend a hand, please?", "A little help, if you can spare it", "I could use a hand" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Ready whenever you are", "Ready, let's do this together", "I'm ready, friends" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where did you get to, dear?", "Are you all right? Where are you?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, I've got you", "This way, stay close", "Come with me" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way", "omw" }, phrases = { "On my way, hold on", "Coming, I'll be right there", "Almost there" } },
			-- raw "inc"/"incoming" are always pre-rewritten to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "inc", "they approach" }, phrases = { "Incoming, stay together", "Here they come, stay safe", "Careful, they're coming" } },
			wb = { mode = "replace", triggers = { "welcome back", "wb" }, phrases = { "Welcome back, we missed you", "There you are, welcome back" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome, make yourself at home", "Welcome, friend", "So glad you're here" } },
			-- raw "gotta go" is always pre-rewritten to "got to go"; "gtg" to "i must be off".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go", "gtg" }, phrases = { "I have to go, take care of yourselves", "Off I go, be well", "I must go, but it was lovely" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice sees it; bare
			-- "fight" is just vocabulary, not a whole-remark reply.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Let's do this, together", "To battle, carefully", "Stay together, we've got this" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why's that, dear?", "Oh? Why?", "May I ask why?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What is it, dear?", "What happened? Are you all right?", "Yes, friend?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long, do you think?", "No rush, but how long?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who's that, friend?", "Oh, who might that be?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Is anyone there, friends?", "Hello? Anyone about?" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "If you don't mind me asking,", "Forgive me, but" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "How about we", "Perhaps, if everyone's happy, we" } },
			imperativeLead = { mode = "prefix", sentenceTypes = { imperative = true }, phrases = { "Would you mind," } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "whenever you're ready.", "if it's no trouble.", "take your time." } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "I'm so glad!", "Isn't that wonderful!", "Oh, bless you!" } },
			opener = { mode = "prefix", phrases = { "Oh,", "Well now," } },
			reassurance = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true, suggestive = true, imperative = true }, phrases = { "You've got this.", "I'm right here.", "We'll manage together.", "I believe in you." } },
		},
	},
}

for _, p in ipairs(extraPhrases()) do
	VOICE.semantics.phrases[#VOICE.semantics.phrases + 1] = p
end
for _, r in ipairs(tankSyntax()) do
	VOICE.syntax[#VOICE.syntax + 1] = r
end
-- Hyphenated Lexicon forms cannot be phrase-matched; these run after the tank verb readings above.
for _, r in ipairs({
	{ pattern = "%f[%a]([Aa])n bone%-weary%f[%A]", replace = "%1 worn out" },
	{ pattern = "%f[%a]([Aa])n bone%-tired%f[%A]", replace = "%1 worn out" },
	{ pattern = "%f[%a]bone%-weary%f[%A]", replace = "worn out" },
	{ pattern = "%f[%a]bone%-tired%f[%A]", replace = "worn out" },
	{ pattern = "%f[%a]shield%-bearing%f[%A]", replace = "standing guard over" },
}) do
	VOICE.syntax[#VOICE.syntax + 1] = r
end
for _, w in ipairs({ "someone", "anyone", "who", "can", "could", "cannot", "never", "just", "also" }) do
	VOICE.syntax[#VOICE.syntax + 1] = { pattern = "(%f[%a][" .. w:sub(1, 1):upper() .. w:sub(1, 1):lower() .. "]" .. w:sub(2) .. ") shield%-bearer%f[%A]", replace = "%1 step up" }
end
for _, w in ipairs({ "the", "a", "our", "my", "your", "this", "that", "one", "his", "her", "their" }) do
	VOICE.syntax[#VOICE.syntax + 1] = { pattern = "(%f[%a][" .. w:sub(1, 1):upper() .. w:sub(1, 1) .. "]" .. w:sub(2) .. ") shield%-bearer", replace = "%1 sturdy shield-bearer" }
end
ns.RegisterVoiceV2(VOICE)

