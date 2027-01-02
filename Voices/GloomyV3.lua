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

-- Light answers whole remarks with the shorter half of each long reply pool; heavy keeps them all.
local function tierIntents(intents)
	for _, intent in pairs(intents) do
		local ph = intent.phrases
		if intent.mode == "replace" and type(ph) == "table" and ph[1] and #ph >= 6 then
			local sorted = {}
			for i, s in ipairs(ph) do sorted[i] = { s = s, i = i } end
			table.sort(sorted, function(a, b) if #a.s ~= #b.s then return #a.s < #b.s end return a.i < b.i end)
			local light = {}
			for i = 1, math.ceil(#ph / 2) do light[i] = sorted[i].s end
			intent.phrases = { light = light, heavy = ph }
		end
	end
	return intents
end

-- Adjective/adverb swaps. Kept as a local so "an <vowel word>" -> "an <consonant word>" fixes can
-- be generated from it (the engine fixes a -> an after a swap, but never an -> a).
local MODS = {
	good = "passable", great = "less terrible", wonderful = "tolerable", lovely = "tolerable",
	awesome = "less terrible", amazing = "less terrible", excellent = "passable",
	mighty = "less terrible", perfect = "adequate", nice = "tolerable",
	better = "less awful", best = "least bad", fun = "tolerable",
	happy = "less miserable", sad = "miserable", easy = "less hopeless", hard = "punishing",
	dangerous = "doom-laden", danger = "doom", lucky = "briefly lucky", hopeful = "foolishly hopeful",
	tired = "worn through", weary = "worn through", angry = "wrathful, to no end",
	afraid = "resigned to it", scared = "resigned to it",
	safe = "temporarily safe", quickly = "hastily", fast = "hasty", quick = "hasty",
	eventually = "inevitably", finally = "at long last, inevitably", unfortunately = "alas",
	really = "", very = "",
	bad = "grim", big = "looming", huge = "looming", small = "meager", tiny = "meager",
	strong = "briefly strong", weak = "frail", slow = "plodding", slowly = "wearily",
	ready = "braced", new = "short-lived", brave = "foolhardy", beautiful = "fleeting",
	cool = "tolerable", strongest = "least frail", amazingly = "improbably",
	seen = "glimpsed",
}

-- "an easy" -> "a less hopeless" (an + consonant-initial replacement is ungrammatical, and the
-- engine's a/an fixer only goes a -> an).
local ANFIX = {
	{ "an wrathful", "a wrathful" }, { "an simple", "a simple" },
	{ "an armor", "a dented armor" }, { "an armour", "a dented armor" },
	{ "an old", "a worn-out" }, { "an old man", "a withered old man" },
	{ "an old woman", "a withered old woman" },
}
-- Light keeps a mild sample of the gloomy wording; the wordier or stronger swaps are heavy-only.
local HEAVY_MODS = {}
for w in ("eventually weary angry afraid scared hopeful brave beautiful "
	.. "dangerous quickly slowly seen amazingly huge big small tiny"):gmatch("%S+") do HEAVY_MODS[w] = true end
local LIGHT_MODS = {}
for word, to in pairs(MODS) do
	LIGHT_MODS[word] = HEAVY_MODS[word] and { light = word, heavy = to } or to
end

for word, to in pairs(MODS) do
	if to ~= "" and word:find("^[aeiou]") and to:find("^[^aeiou]") then
		ANFIX[#ANFIX + 1] = HEAVY_MODS[word] and { "an " .. word, { light = "an " .. word, heavy = "a " .. to } } or { "an " .. word, "a " .. to }
	end
end

local function cat(a, b)
	for _, p in ipairs(b) do a[#a + 1] = p end
	return a
end

-- Ambiguous verbs (noun senses: watch, drink, use, ...) are guarded by the word before them.
local GUARDS = {}
local function guard(word, to, after, extra)
	local g = { word = word, to = to, after = after }
	if extra then for k, v in pairs(extra) do g[k] = v end end
	GUARDS[#GUARDS + 1] = g
end
local INF = { "to", "will", "would", "can", "could", "must", "should", "shall", "may", "might", "not", "let", "us", "please", "i", "we", "you", "they", "then", "and", "gonna", "wanna" }
local SUBJ = { "i", "we", "you", "he", "she", "they", "who", "it", "just", "then", "had", "have", "has", "already", "never", "and" }
local BE = { "am", "is", "are", "was", "were", "be", "been", "still", "keep", "keeps" }
local OBJ = { "a", "an", "the", "him", "her", "them", "it", "us", "me", "my", "your", "his", "their", "our", "some", "any" }
for _, v in ipairs({
	{ "watch", "warily watch" }, { "drink", "glumly drink" }, { "use", "squander" }, { "try", "vainly try" },
	{ "stop", "halt" }, { "start", "reluctantly begin" }, { "sleep", "fitfully sleep" }, { "trade", "barter" },
	{ "call", "send word to" },
}) do guard(v[1], v[2], INF, v[1] == "call" and { notBefore = { "forth", "for", "out", "on", "upon", "off", "it", "in" } } or nil) end
for _, v in ipairs({
	{ "watched", "warily watched" }, { "tried", "vainly tried" }, { "started", "reluctantly began" },
	{ "stopped", "halted" }, { "traded", "bartered" }, { "called", "sent word to" }, { "slept", "fitfully slept" },
	{ "drank", "glumly drank" }, { "left", "departed" }, { "thought", "suspected" }, { "lost", "forfeited" },
}) do guard(v[1], v[2], SUBJ) end
for _, v in ipairs({
	{ "watching", "warily watching" }, { "trying", "vainly trying" }, { "starting", "reluctantly beginning" },
	{ "sleeping", "fitfully sleeping" }, { "drinking", "glumly drinking" }, { "following", "trailing behind" },
	{ "meeting", "crossing paths with" }, { "saying", "muttering" }, { "using", "squandering" },
	{ "calling", "sending word to" }, { "trading", "bartering" },
}) do guard(v[1], v[2], BE) end
for _, v in ipairs({ { "see", "glimpse" }, { "saw", "glimpsed" }, { "seeing", "glimpsing" } }) do
	guard(v[1], v[2], nil, { before = OBJ })
end
guard("get", "come by", nil, { before = { "a", "an", "the", "some", "my", "your", "our", "more", "another" } })
guard("got", "came by", nil, { before = { "a", "an", "the", "some", "my", "your", "our", "more", "another" } })
guard("make", "cobble together", nil, { before = { "the", "some", "more", "another" } })
guard("made", "cobbled together", nil, { before = { "the", "some", "more", "another" } })
guard("leaves", "departs", { "he", "she", "it", "who", "that" })
guard("used", "squandered", SUBJ, { notBefore = { "to" } })
guard("tank", "shield-bearer", { "a", "the", "our", "my", "your", "no", "any", "another", "one", "good", "great", "proper" })
guard("tank", "take the blows from", nil, { before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "him", "her", "you" } })
guard("tank", "take the blows", nil, { notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "him", "her", "you" } })
guard("run", "endure", nil, { before = { "the", "this", "that" } })
ns.RegisterVoiceV2({
	meta = {
		id = "gloomy",
		label = "Gloomy",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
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
			{ root = "die", to = "perish", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "perishes", ing = "perishing", ed = "perished" } },
			-- combat
			{ root = "fight", to = "struggle against", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "struggles against", ing = "struggling against", ed = "struggled against" } },
			{ root = "attack", to = "assail", regular = true },
			{ root = "kill", to = "put {obj} down", obj = true, regular = true, forms = { s = "puts {obj} down", ing = "putting {obj} down", ed = "put {obj} down" } },
			{ root = "slay", to = "put {obj} down", obj = true, sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "puts {obj} down", ing = "putting {obj} down", ed = "put {obj} down" } },
			-- support / social / trade
			-- further common verbs; ambiguous ones (watch, drink, use, try, call, ...) are in GUARDS
			{ root = "find", to = "unearth", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "unearths", ing = "unearthing", ed = "unearthed" } },
			-- "leaved"/"followinx" are deliberate non-words: the real forms are nouns/adjectives too and are guarded instead
			{ root = "leave", to = "depart", sourceForms = { s = "leavez", ing = "leaving", ed = "leaved" }, forms = { s = "departs", ing = "departing", ed = "departed" } },
			{ root = "follow", to = "trail behind", sourceForms = { s = "follows", ing = "followinx", ed = "followed" }, forms = { s = "trails behind", ing = "trailing behind", ed = "trailed behind" } },
			{ root = "join", to = "throw in with", obj = true, regular = true, forms = { s = "throws in with", ing = "throwing in with", ed = "threw in with" } },
			{ root = "hurry", to = "hasten", regular = true, forms = { s = "hastens", ing = "hastening", ed = "hastened" } },
		},

		modifiers = LIGHT_MODS,

		phrases = cat({
			{ "damage", { light = "damage", heavy = "futile damage" } },
			{ "adds", { light = "adds", heavy = "hopeless adds" } },
			{ "blessed", { light = "blessed", heavy = "cursed" } },
			{ "deal", { light = "deal", heavy = "grim bargain" } },
			{ "day", { light = "grey day", heavy = "grim day" } },
			{ "tonight", { light = "tonight", heavy = "this grim night" } },
			{ "the inn", { light = "the damp inn", heavy = "the grim inn" } },
			{ "an inn", { light = "a damp inn", heavy = "a grim inn" } },
			{ "the city", { light = "the grey city", heavy = "the gloom-choked city" } },
			{ "the auction house", { light = "the auction house", heavy = "the joyless auction house" } },
			{ "the merchant", { light = "the merchant", heavy = "the grim merchant" } },
			{ "the road", { light = "the bleak road", heavy = "the grim road" } },
			{ "the town", { light = "the dreary town", heavy = "the grim town" } },
			{ "the dungeon", { light = "the doomed dungeon", heavy = "the hopeless dungeon" } },
			{ "the loot", { light = "the meager spoils", heavy = "the pointless spoils" } },
			{ "raid", { light = "doomed raid", heavy = "futile raid" } },
			{ "group", { light = "doomed band", heavy = "hopeless band" } },
			{ "blade", { light = "blade", heavy = "rusting blade of dread" } },
			{ "gold", { light = "meager coin", heavy = "cursed, meager coin" } },
			{ "city", { light = "grey city", heavy = "gloom-choked city" } },
			{ "friend", { light = "fellow sufferer", heavy = "fellow sufferer, in this gloom" } },
			{ "quest", { light = "doomed errand", heavy = "futile errand" } },
			{ "dungeon", { light = "doomed dungeon", heavy = "hopeless dungeon" } },
			{ "loot", { light = "meager spoils", heavy = "grim spoils" } },
			{ "coin", { light = "meager coin", heavy = "meager, pointless coin" } },
			{ "town", { light = "dreary town", heavy = "grim town" } },
			{ "steed", { light = "worn through steed", heavy = "worn-out steed of dread" } },
			{ "nobody", { light = "nobody", heavy = "no one, inevitably" } },
			{ "ally", { light = "unfortunate ally", heavy = "hopeless ally" } },
			{ "mender", { light = "overworked mender", heavy = "grim mender" } },
			{ "inn", { light = "damp inn", heavy = "grim inn" } },
			{ "sword", { light = "rusting sword", heavy = "pointless sword" } },
			{ "cave", { light = "cave", heavy = "gloom of the cave" } },
			{ "chest", { light = "chest", heavy = "futile chest" } },
			{ "herbs", { light = "herbs", heavy = "hopeless herbs" } },
			{ "merchant", { light = "merchant", heavy = "grim merchant" } },
			{ "road", { light = "bleak road", heavy = "grim road" } },
			{ "gate", { light = "gate", heavy = "hopeless gate" } },
			{ "mage", { light = "mage", heavy = "mournful mage" } },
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
			{ "well fought", "well fought" },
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
			-- ===== expanded collocations and nouns =====
			-- verb collocations (the bare verb swaps live in semantics.verbs / guards)
			{ "take a look at", "spare a weary glance for" }, { "took a look at", "spared a weary glance for" },
			{ "taking a look at", "sparing a weary glance for" }, { "take a look", "spare a weary glance" },
			{ "took a look", "spared a weary glance" }, { "have a look at", "spare a weary glance for" },
			{ "look at", "peer wearily at" }, { "looked at", "peered wearily at" }, { "looking at", "peering wearily at" },
			{ "look for", "search in vain for" }, { "looked for", "searched in vain for" }, { "looking for", "searching in vain for" },
			{ "looking forward to", "faintly hoping for" }, { "look forward to", "faintly hope for" },
			{ "watch out for", "beware of" }, { "look out for", "beware of" }, { "watch out", "beware" },
			{ "find out", "learn" }, { "found out", "learned" }, { "finds out", "learns" }, { "finding out", "learning" },
			{ "think about", "brood over" }, { "thinking about", "brooding over" }, { "thought about", "brooded over" },
			{ "think of", "brood on" }, { "thinking of", "brooding on" }, { "think so", "fear so" },
			{ "hurry up", "hasten along" }, { "in a hurry", "in a rush" }, { "wait up", "linger a moment" },
			{ "come on", "straggle along" }, { "come along", "straggle along" },
			{ "meet up with", "gather with" }, { "meet up", "gather" }, { "met up with", "gathered with" },
			{ "get out", "slink out" }, { "got out", "slunk out" }, { "get away", "slink away" }, { "got away", "slunk away" },
			{ "make sure", "be certain" },
			{ "go fight", "go forth and fight" }, { "go kill", "go forth and kill" }, { "go heal", "go forth and heal" },
			{ "go find", "go forth and find" }, { "go get", "go forth and get" }, { "go buy", "go forth and buy" },
			{ "go sell", "go forth and sell" }, { "go help", "go forth and help" }, { "go loot", "go forth and loot" },
			{ "go eat", "go forth and eat" }, { "go sleep", "go forth and sleep" }, { "go see", "go forth and see" },
			{ "go meet", "go forth and meet" }, { "go join", "go forth and join" }, { "go ask", "go forth and ask" },
			{ "make it to", "limp to" }, { "made it to", "limped to" }, { "making it to", "limping to" },
			{ "make it back", "limp back" }, { "made it back", "limped back" }, { "make it out", "limp out" }, { "made it out", "limped out" },
			{ "make it through", "scrape through" }, { "made it through", "scraped through" }, { "makes it through", "scrapes through" }, { "making it through", "scraping through" },
			{ "let us say", "let us suppose" },
			{ "call for help", "cry out for aid" }, { "called for help", "cried out for aid" }, { "calling for help", "crying out for aid" },
			{ "call it a day", "give up for the day" }, { "called it a day", "gave up for the day" },
			{ "call out", "cry out" }, { "called out", "cried out" },
			{ "leave me alone", "let me be" }, { "leave us alone", "let us be" }, { "leave him alone", "let him be" },
			{ "leave her alone", "let her be" }, { "leave them alone", "let them be" }, { "leave it alone", "let it be" },
			{ "leave me", "abandon me" }, { "leave us", "abandon us" }, { "leave him", "abandon him" }, { "leave her", "abandon her" },
			{ "leave them", "abandon them" }, { "leave it", "abandon it" }, { "leave you", "abandon you" },
			{ "left me", "abandoned me" }, { "left us", "abandoned us" }, { "left him", "abandoned him" }, { "left her", "abandoned her" },
			{ "left them", "abandoned them" }, { "left it", "abandoned it" }, { "left you", "abandoned you" },
			{ "try to", "struggle to" }, { "tried to", "struggled to" }, { "trying to", "struggling to" }, { "tries to", "struggles to" },
			{ "cast heal on", "spare a feeble mending for" }, { "cast a heal on", "spare a feeble mending for" },
			{ "casting heal on", "sparing a feeble mending for" }, { "cast heal", "spare a feeble mending" },
			{ "a heal", "a feeble mending" }, { "the heal", "the feeble mending" }, { "your heal", "your feeble mending" },
			{ "my heal", "my feeble mending" },
			{ "sold out", "all gone" },
			{ "is dead", "is already dead" }, { "are dead", "are already dead" }, { "was dead", "was already dead" },
			{ "were dead", "were already dead" }, { "am dead", "am already dead" }, { "ready check", "readiness check" },
			{ "easy kill", "merciful end" }, { "a kill", "a grim end" }, { "the kill", "the grim end" }, { "kill count", "body count" },
			{ "great spirits", "by the spirits" }, { "what is new", "what is the latest ruin" }, { "brand new", "freshly made" },
			-- people and roles
			{ "leader", "reluctant leader" }, { "leaders", "reluctant leaders" },
			{ "mender", "overworked mender" }, { "menders", "overworked menders" },
			{ "healer", "overworked healer" }, { "healers", "overworked healers" },
			{ "player", "poor soul" }, { "players", "poor souls" },
			{ "a man", "a poor man" }, { "the man", "the poor man" }, { "that man", "that poor man" }, { "this man", "this poor man" },
			{ "young man", "poor young man" }, { "old man", "withered old man" }, { "men", "doomed men" },
			{ "woman", "poor woman" }, { "women", "poor women" },
			{ "youngling", "hapless youngling" }, { "younglings", "hapless younglings" },
			{ "king", "doomed king" }, { "kings", "doomed kings" }, { "queen", "doomed queen" }, { "lich king", "lich king" },
			{ "companion", "doomed companion" }, { "companions", "doomed companions" },
			{ "steed", "weary steed" }, { "steeds", "weary steeds" },
			{ "a mount", "a weary mount" }, { "my mount", "my weary mount" }, { "your mount", "your weary mount" },
			{ "the mount", "the weary mount" }, { "mounts", "weary mounts" },
			-- things and places
			{ "armor", "dented armor" }, { "armour", "dented armor" }, { "gear", "threadbare gear" },
			{ "road", "bleak road" }, { "roads", "bleak roads" },
			{ "drinks", "bitter drinks" }, { "homes", "drafty homes" },
			{ "a home", "a drafty home" }, { "his home", "his drafty home" }, { "her home", "her drafty home" }, { "their home", "their drafty home" },
			{ "dungeon", "doomed dungeon" }, { "dungeons", "doomed dungeons" },
			{ "war party", "war-party" }, { "warband", "doomed warband" }, { "warbands", "doomed warbands" },
			{ "task", "doomed errand" }, { "tasks", "doomed errands" },
			{ "night elf", "night elf" }, { "night elves", "night elves" }, { "night", "bleak night" }, { "nights", "bleak nights" },
			{ "all day long", "all the grey day long" }, { "all day", "all the grey day long" },
			{ "day", "grey day" }, { "days", "grey days" },
		}, ANFIX),

		guards = GUARDS,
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
		intents = tierIntents({
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { light = { "oh. hello", "hi, if you must", "oh. it's you", "hey. I suppose", "hello, again" }, heavy = { "oh. hello", "hi, if you must", "greetings, for what it's worth", "oh. it's you", "hi, try to cope", "hello, cheerfully", "oh, hello, another day", "hey. I suppose", "hello, again", "hi, if we must", "oh, hi, wonderful" } } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "goodbye, I guess", "farewell, not that it changes much", "bye, I suppose" , "goodbye. Try not to fall apart", "see you. Maybe", "bye. It was nice while it lasted", "later, if we're lucky", "goodbye, and good riddance to this day", "I'm off. Don't wait up", "bye. Try to enjoy it" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning. allegedly", "morning. another one", "good morning. Try to make it count", "morning. The sun's up, sadly", "good morning. It's early, at least", "morning. I'm awake, unfortunately", "good morning. Could be worse", "morning. Here we go again", "good day, if such a thing exists" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening. it got dark again", "evening. The day's nearly over, thankfully", "good evening. Almost done with today", "evening. Another day survived", "good afternoon. It's half gone already", "evening. The light's fading, as usual", "good evening. Could be worse", "evening. Not that it matters" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night. not that I'll sleep", "night. whatever", "good night. Sleep well, if you can", "night. Try not to dream", "good night. Tomorrow's probably worse", "night. See you in the gloom", "good night. Get what rest you can", "night. The dark's not so bad", "good night. Finally" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "nothing good, probably", "not much, as usual", "the same gray sky, I suppose", "oh, nothing worth mentioning", "just getting through it" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "nice to meet you too, I suppose", "well, that's something, I guess", "hope it works out better than usual", "nice of you to say, anyway", "a pleasure, for now" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "oh, the usual", "could be worse, probably", "still here, somehow", "about as well as can be expected", "same as always, unfortunately" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "yes, unfortunately", "aye, for what little it's worth", "indeed, apparently", "If we must", "Yes... sigh", "yes. Not that it'll help", "yeah. Sadly", "right. Unfortunately", "yep. That's how it goes", "sure, why not", "yes. I'd rather not, but yes" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "fine, so be it" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "if you insist" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Of course", "Naturally" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "no, probably for the best", "No, as expected", "Of course not", "no. It wouldn't work anyway", "nope. It never does", "no. Don't get your hopes up", "no, and you know it", "nah. Not worth it", "no. Sorry to disappoint", "no. Nothing good comes of it" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "oh, thanks, I suppose", "Many thanks, I suppose.", "thank you. That was unexpectedly kind", "thanks. I didn't expect that", "thank you. It's appreciated, oddly", "thank you. I'll try to deserve it", "thanks. Nobody usually bothers", "thank you. That helped, a little", "thank you. Truly, I mean it" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "thanks, for what it's worth", "Thanks, I suppose.", "thanks. Decent of you", "thanks. Didn't expect that", "thanks. That's something", "thanks. I'll remember it, briefly", "thanks. Small mercies", "thx. It helped, a little", "thanks, really" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault", "sry" }, phrases = { "sorry, as usual", "Sorry, as always", "My fault, naturally", "sorry. I ruin everything", "I'm sorry. It was my fault", "sorry. I'll try to do better, somehow", "sorry. That one's on me", "apologies. I should've known", "sorry, I messed that up", "sorry. Again" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "passable fortune and passable fighting", "passable fortune, and may your blades stay sharp" }, phrases = { "good luck, for all the good it'll do", "Good luck, you'll need it", "Luck. Ha", "good luck. Try to come back", "good luck. Not that luck exists", "good luck out there. Truly", "I hope it goes well. It probably won't", "good luck. I mean it, oddly", "may it go better than expected", "good luck. Stay in one piece" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "grats", "gz", "gratz" }, phrases = { "congratulations. Enjoy it while it lasts", "congrats. Somebody should be happy", "well, congratulations", "congrats. That's rare", "congratulations. I'm happy for you, really", "congrats. Savor it", "congratulations. Something went right", "congrats. You earned it, somehow", "congratulations. Don't let it go to waste" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "by the spirits", "great spirits", "omfg" }, phrases = { "huh. figures", "Huh", "Well. That happened" } },
			-- "wtf" arrives from the shared lexicon as "what in the nether"
			wtf = { mode = "replace", triggers = { "wtf", "what the hell", "what in the nether", "what the" }, phrases = { "What in the... of course", "What now, of all things", "Why would that happen. Naturally it did" } },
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
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly", "brb", "bbl", "be back later" }, phrases = { "Back shortly, probably", "Stepping away, not that it matters" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait", "Hold on, a moment", "One moment, sigh" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post", "afk" }, phrases = { "Away a moment", "Gone a while, you won't miss me" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Well done, I suppose", "Good work, for once", "It could have been worse", "well done. Surprising", "good job. Against the odds", "nice work. Don't get used to it", "well done. Something went right", "good fight. We survived" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries", "np", "yw" }, phrases = { "Don't mention it", "It was nothing, like most things", "you're welcome. It's nothing", "no trouble. It's not like I had plans", "you're welcome, I suppose", "anytime. Not that I'm busy", "it's fine. Really", "no problem. I'd have been idle anyway", "happy to. Mostly" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure", "idk", "dunno", "i dunno" }, phrases = { "I don't know. I rarely do", "No idea, as always" } },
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
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would", "pls", "plz" }, phrases = { "Please", "Please, if it's not too much" } },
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
		}),
	},

	hooks = {
		-- the deepest gloom trails off with a mournful aside, only on lines long enough to carry it
		postTranslate = function(text, level, ctx)
			if level ~= "heavy" or not ctx.extras or #text < 30 or text:find("[%*|]") or text:find("%.%s") or text:find("fellow sufferers") then return text end
			if text:find("%a%?$") and not text:find("[Dd]oom") then
				return (text:gsub("%?$", "? Doom."))
			elseif text:find("%a%.$") and not text:find("[Ss]igh") and math.random() < 0.8 then
				return text .. " Sigh."
			end
			return text
		end,
	},
})
