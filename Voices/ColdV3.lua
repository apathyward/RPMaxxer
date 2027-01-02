-- Cold: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Cold.lua - restructured, not
-- reinvented. A shy, quiet speaker: says as little as possible. Filler, flattery, intensifiers
-- and exclamation marks are cut, pleasantries shrink to a soft word, and replies are shortened
-- to their core point rather than padded. Hesitant "um"/"sorry"/"..." show up only in context
-- (asking, being thanked), never as a wrapper on every line.
-- Light: trimmed and flat. Heavy: a long line is cut at a clause boundary (after the main
-- clause), trailing off with "..." - never mid-clause, and never if the dropped part holds a
-- negation, number, link or question.
-- DISCLAIMER (shown in the settings UI): this voice cuts messages down - filler, warmth and
-- exclamation marks go - so check the preview before anything that needs to land gently.
local _, ns = ...
local FUNCTION_WORDS = {}
for w in ("for of to in on at with from by into about the a an and or but my your his her our their that this as than if because so is are was be i we you it he she they"):gmatch("%S+") do FUNCTION_WORDS[w] = true end
local SUBORDINATORS = {}
for w in ("if when while although though unless once whenever since because before after until as"):gmatch("%S+") do SUBORDINATORS[w] = true end

-- Boundaries a long line may be cut at: punctuation, or a conjunction that opens a trailing clause.
local CONJUNCTIONS = { " because ", " since ", " so ", " while ", " which ", " although ", " before ", " after ", " until ", " and then " }
local NEGATIONS = { "not", "no", "never", "cannot", "nothing", "nobody", "none", "nor", "neither", "nowhere" }

local function wordCount(s)
	local n = 0
	for _ in s:gmatch("%S+") do n = n + 1 end
	return n
end

-- True when the part being dropped holds anything that must survive: numbers, links, tags,
-- commands, out-of-character text, a question, or a negation.
local function dropsSomethingImportant(rest)
	if rest:find("[%d|<>/%(%)%[%]%?]") or rest:find("n't") then return true end
	local low = rest:lower()
	for _, w in ipairs(NEGATIONS) do
		if low:find("%f[%a]" .. w .. "%f[%A]") then return true end
	end
	return false
end

-- A tail that opens with "then"/"and"/"or"... is more of the same request, not an aside.
local function continuesList(rest)
	local first = rest:lower():match("^%s*(%a+)")
	return first == "then" or first == "and" or first == "or" or first == "but" or first == "also" or first == "finally"
end

local function usablePrefix(prefix)
	if wordCount(prefix) < 4 then return false end
	local last = prefix:lower():match("(%a+)[%p%s]*$")
	if not last or FUNCTION_WORDS[last] then return false end
	for w in prefix:lower():gmatch("%a+") do
		if SUBORDINATORS[w] then return false end
	end
	return true
end

-- Heavy: cut the line after its main clause, at the first boundary where the dropped tail is safe.
local function shorten(text)
	if wordCount(text) < 12 then return text end
	local cuts = {}
	local init = 1
	while true do
		local s, e = text:find("[,;:%.]%s+", init)
		if not s then break end
		cuts[#cuts + 1] = { s - 1, e + 1 }
		init = e + 1
	end
	for _, c in ipairs(CONJUNCTIONS) do
		local s, e = text:find(c, 1, true)
		while s do
			cuts[#cuts + 1] = { s - 1, e }
			s, e = text:find(c, e, true)
		end
	end
	table.sort(cuts, function(a, b) return a[1] < b[1] end)
	for _, c in ipairs(cuts) do
		local prefix, rest = text:sub(1, c[1]), text:sub(c[2])
		if wordCount(rest) >= 2 and usablePrefix(prefix) and not dropsSomethingImportant(rest) and not continuesList(rest) then
			return (prefix:gsub("[%s,;:%.]+$", "")) .. "..."
		end
	end
	return text
end

local LEAD_FILLER = { "well", "so", "okay", "ok", "anyway", "also", "oh", "hmm", "ah", "then", "right", "alright" }
local PREAMBLES = { "I was thinking that ", "I wanted to say that ", "I just wanted to say that ", "I just wanted to say ", "I wanted to tell you that " }

local function stripLeadFiller(text)
	for _ = 1, 2 do
		for _, w in ipairs(LEAD_FILLER) do
			local rest = text:match("^" .. w .. "[,%s]+(%S.*)$") or text:match("^" .. w:sub(1, 1):upper() .. w:sub(2) .. "[,%s]+(%S.*)$")
			if rest and wordCount(rest) >= 3 and not rest:find("^fought") and not rest:find("^done") then text = rest:gsub("^%l", string.upper) end
		end
	end
	return text
end

local function stripPreamble(text)
	for _, p in ipairs(PREAMBLES) do
		if text:sub(1, #p) == p and wordCount(text:sub(#p + 1)) >= 3 then
			return (text:sub(#p + 1):gsub("^%l", string.upper))
		end
	end
	return text
end

local REQUEST_STARTS = { "Can you", "Could you", "Will you", "Would you" }
local HEDGE_STARTS = {}
for w in ("The That This My Our Your There Anyone Anybody Need Any Does Did Can Who What Where Trade Free Thanks Whisper Give Hit Roll Do Not Stop Wait Check Barter Sell Selling Buying Looking Everyone Welcome Hold Please Join Meet Someone Nobody Hello Ho Mm Done Okay Fine Good Glad Run Those These Its It We They You He She Here How When Why Let If Just Still"):gmatch("%S+") do HEDGE_STARTS[w] = true end

-- Asking for something is the one place a shy speaker hesitates; only now and then.
local function hesitate(text)
	for _, p in ipairs(REQUEST_STARTS) do
		if text:sub(1, #p) == p and math.random() < 0.35 then
			return "Um, " .. text:sub(1, 1):lower() .. text:sub(2)
		end
	end
	-- heavy: a few more places where a shy speaker hedges
	if text:find("^I ") and math.random() < 0.6 then
		return "I, um, " .. text:sub(3)
	elseif text:find("^We should ") and math.random() < 0.6 then
		return "Perhaps we should " .. text:sub(11)
	elseif text:find("^Let us ") and math.random() < 0.5 then
		return "If you want, let us " .. text:sub(8)
	end
	local first = text:match("^(%a+)[ ,]")
	if first and HEDGE_STARTS[first] and not text:find("^%a+%.") and math.random() < 0.85 then
		local pre = ({ "Um, ", "Hm, ", "Maybe, ", "Perhaps, " })[math.random(4)]
		if text:find("%?") then pre = math.random() < 0.5 and "Um, " or "Hm, " end
		return pre .. first:lower() .. text:sub(#first + 1)
	end
	return text
end

ns.RegisterVoiceV2({
	meta = {
		id = "cold",
		label = "Cold",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.15 },
		},
		disclaimer = "Cold is shy and says as little as possible: filler, warmth and exclamation marks are removed, long lines are cut down to their main point and trail off with \"...\", and short remarks shrink to a word - so check the preview before anything that needs to land gently.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence swaps, always applied: filler goes, warmth cools.
	-- Plain interjections (yes/no/ok/thanks/sorry/wow...) live in the intents below.
	-- ===================================================================
	semantics = {
		phrases = {
			{ "we should", "maybe we should" }, { "i reckon", "perhaps" }, { "i figure", "perhaps" }, { "good", "fine" }, { "okay", "fine" }, { "alright", "fine" }, { "nice", "fine" }, { "great", "fine" }, { "best", "fine" }, { "the best", "the best" }, { "a best", "a best" }, { "your best", "your best" }, { "my best", "my best" }, { "do your best", "do your best" }, { "best of", "best of" }, { "probably", "maybe" },
			{ "my name is", { "I'm", "name's", "call me", "I'm called", "it's" } },
			-- filler goes
			{ "very", "" }, { "really", "" }, { "just", "" }, { "totally", "" }, { "honestly", "" }, { "basically", "" },
			{ "literally", "" }, { "kind of", "" }, { "sort of", "" }, { "a bit", "" }, { "a little", "" }, { "quite", "" }, { "pretty", "", chance = 0.7 },
			{ "actually", "" }, { "you know", "" }, { "i mean", "" }, { "i think", "" }, { "i guess", "" }, { "i feel like", "" },
			{ "to be honest", "" }, { "to be fair", "" }, { "obviously", "" }, { "definitely", "" }, { "absolutely", "" }, { "super", "" }, { "extremely", "" }, { "incredibly", "" },
			{ "thank you so much", "thanks" }, { "thank you very much", "thanks" }, { "thanks a lot", "thanks" }, { "many thanks", "thanks" }, { "thank you", "thanks" },
			-- polite padding becomes a plain, soft ask
			{ "i would really appreciate it if you could", "please" }, { "i would appreciate it if you could", "please" }, { "i would really appreciate it if you would", "please" },
			{ "would you kindly", "could you" }, { "if you would", "please" },
			{ "i do not know what i would do without you", "I would be lost without you" }, { "i really do not know what i would do without you", "I would be lost without you" },
			{ "i don't know what i would do without you", "I would be lost without you" }, { "i really don't know what i would do without you", "I would be lost without you" },
			{ "how are you today", "how are you" },
			-- the shared lexicon's period words go back to plain ones
			{ "shield-bearer", "tank" }, { "shield-bearers", "tanks" }, { "champion", "boss" }, { "champions", "bosses" }, { "deep delve", "dungeon" },
			{ "spoils", "loot" }, { "call forth", "summon" }, { "steed", "horse" }, { "steeds", "horses" }, { "hut", "house" }, { "ale", "beer" }, { "fowl", "bird" }, { "chapel", "church" }, { "coin", "gold" },
			-- warmth cools, quietly
			{ "amazing", "good" }, { "awesome", "good" }, { "wonderful", "good" }, { "fantastic", "good" }, { "great", "good" }, { "excellent", "good" }, { "perfect", "good" }, { "beautiful", "nice" }, { "lovely", "nice" },
			{ "love", "like" }, { "loved", "liked" }, { "adore", "like" }, { "excited", "glad" }, { "thrilled", "glad" }, { "happy", "glad" }, { "fun", "nice" },
			{ "buddy", "you" }, { "pal", "you" }, { "dude", "you" }, { "bro", "you" }, { "guys", "everyone" },
			{ "sweetheart", "you" }, { "darling", "you" }, { "dear", "you" },
			{ "terrible", "bad" }, { "horrible", "bad" }, { "awful", "bad" }, { "disaster", "problem" }, { "nightmare", "problem" }, { "crazy", "odd" }, { "insane", "odd" },
			{ "hate", "dislike" }, { "furious", "upset" }, { "angry", "upset" }, { "wrathful", "upset" }, { "scared", "nervous" }, { "afraid", "nervous" }, { "terrified", "nervous" },
			{ "would like to", "want to" }, { "would love to", "want to" },
			{ "i'm sorry", "sorry" }, { "i am sorry", "sorry" }, { "my apologies", "sorry" }, { "apologies", "sorry" },
			{ "oh my god", "hm" }, { "oh my", "hm" },
			{ "a lot of", "some" }, { "a lot", "" }, { "lots of", "some" }, { "tons of", "some" }, { "forever", "a while" }, { "ages", "a while" },
			-- "an <vowel word>" must lose its "an" when the swap starts with a consonant (the engine only fixes a -> an)
			{ "an amazing", "a good" }, { "an awesome", "a good" }, { "an mighty", "a good" }, { "an excellent", "a good" }, { "an awful", "a bad" },
			{ "an excited", "a glad" }, { "an ecstatic", "a glad" }, { "an epic", "a good" }, { "an exhausted", "a tired" }, { "an enormous", "a big" },
			{ "an immense", "a big" }, { "an enemy", "a foe" }, { "an attempt", "a try" }, { "an assist", "some help" }, { "an afraid", "a nervous" },
			{ "an extremely", "a" }, { "an incredibly", "a" }, { "an absolutely", "a" }, { "an honestly", "a" },
			-- set phrases the word swaps above would break
			{ "afraid so", "afraid so" }, { "afraid not", "afraid not" }, { "afraid that", "afraid that" }, { "afraid of", "nervous about" }, { "scared of", "nervous about" },
			{ "my love", "my love" }, { "my dear friend", "my friend" }, { "my dear", "you" }, { "dear friend", "friend" }, { "dear friends", "friends" },
			{ "my buddy", "my friend" }, { "my pal", "my friend" }, { "my bro", "my friend" }, { "my dude", "my friend" }, { "old buddy", "old friend" }, { "old pal", "old friend" },
			{ "you guys", "you all" }, { "the guys", "the others" }, { "my guys", "my people" },
			{ "have fun", "enjoy" }, { "having fun", "enjoying" }, { "for fun", "for fun" }, { "much fun", "much fun" }, { "more fun", "more fun" }, { "no fun", "no fun" }, { "some fun", "some fun" },
			{ "mender", "healer" }, { "menders", "healers" }, { "sleeping bag", "sleeping bag" },
			-- verbs whose past participle differs from the swapped past
			{ "has died", "has fallen" }, { "have died", "have fallen" }, { "had died", "had fallen" }, { "having died", "having fallen" }, { "has not died", "has not fallen" },
			{ "give up", "quit" }, { "gives up", "quits" }, { "gave up", "quit" }, { "giving up", "quitting" },
			{ "give me a hand", "help me" }, { "give you a hand", "help you" }, { "give us a hand", "help us" }, { "give a hand", "help" }, { "gave me a hand", "helped me" },
			{ "a heal", "a heal" }, { "the heal", "the heal" }, { "more heals", "more heals" }, { "some heals", "some heals" }, { "my heal", "my heal" },
			{ "the retreat", "the retreat" }, { "a retreat", "a retreat" }, { "full retreat", "full retreat" },
			-- the Lexicon's quest/raid/wipe/delve wording goes back to plain
			{ "delve into", "go into" }, { "delves into", "goes into" }, { "delved into", "went into" }, { "delving into", "going into" },
			{ "fall as one", "wipe" }, { "fell as one", "wiped" }, { "falling as one", "wiping" }, { "falls as one", "wipes" },
			{ "war party band", "raid group" }, { "seeking a band", "looking for a group" }, { "war party", "raid" }, { "marching to war", "raiding" },
			{ "band of", "group of" }, { "band", "group" }, { "bands", "groups" }, { "warband", "guild" },
			{ "youngling", "child" }, { "younglings", "children" },
			-- nouns: plain and small
			{ "enemy", "foe" }, { "enemies", "foes" }, { "sword", "blade" }, { "swords", "blades" }, { "city", "town" }, { "cities", "towns" },
			{ "road", "path" }, { "roads", "paths" },
		},
		verbs = {
			{ root = "die", to = "fall", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "falls", ing = "falling", ed = "fell" } },
			{ root = "defend", to = "guard", obj = true, sourceForms = { s = "defends", ing = "defending", ed = "defended" } },
			{ root = "protect", to = "shield", obj = true, sourceForms = { s = "protects", ing = "protecting", ed = "protected" } },
			{ root = "heal", to = "mend", obj = true, sourceForms = { s = "heals", ing = "healing", ed = "healed" } },
			{ root = "defeat", to = "beat", sourceForms = { s = "defeats", ing = "defeating", ed = "defeated" }, forms = { s = "beats", ing = "beating", ed = "beat" } },
			{ root = "vanquish", to = "beat", sourceForms = { s = "vanquishes", ing = "vanquishing", ed = "vanquished" }, forms = { s = "beats", ing = "beating", ed = "beat" } },
			{ root = "slay", to = "kill", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "kills", ing = "killing", ed = "killed" } },
			{ root = "slaughter", to = "kill", sourceForms = { s = "slaughters", ing = "slaughtering", ed = "slaughtered" }, forms = { s = "kills", ing = "killing", ed = "killed" } },
			{ root = "strike", to = "hit", sourceForms = { s = "strikes", ing = "striking", ed = "struck" }, forms = { s = "hits", ing = "hitting", ed = "hit" } },
			{ root = "assault", to = "hit", sourceForms = { s = "assaults", ing = "assaulting", ed = "assaulted" }, forms = { s = "hits", ing = "hitting", ed = "hit" } },
			{ root = "begin", to = "start", sourceForms = { s = "begins", ing = "beginning", ed = "began" }, forms = { s = "starts", ing = "starting", ed = "started" } },
			{ root = "attempt", to = "try", sourceForms = { s = "attempts", ing = "attempting", ed = "attempted" }, forms = { s = "tries", ing = "trying", ed = "tried" } },
			{ root = "retreat", to = "back off", sourceForms = { s = "retreats", ing = "retreating", ed = "retreated" }, forms = { s = "backs off", ing = "backing off", ed = "backed off" } },
			{ root = "assist", to = "help", sourceForms = { s = "assists", ing = "assisting", ed = "assisted" }, forms = { s = "helps", ing = "helping", ed = "helped" } },
			{ root = "obtain", to = "get", sourceForms = { s = "obtains", ing = "obtaining", ed = "obtained" }, forms = { s = "gets", ing = "getting", ed = "got" } },
			{ root = "require", to = "need", sourceForms = { s = "requires", ing = "requiring", ed = "required" }, forms = { s = "needs", ing = "needing", ed = "needed" } },
			{ root = "discover", to = "find", sourceForms = { s = "discovers", ing = "discovering", ed = "discovered" }, forms = { s = "finds", ing = "finding", ed = "found" } },
			{ root = "observe", to = "watch", sourceForms = { s = "observes", ing = "observing", ed = "observed" }, forms = { s = "watches", ing = "watching", ed = "watched" } },
			{ root = "depart", to = "leave", sourceForms = { s = "departs", ing = "departing", ed = "departed" }, forms = { s = "leaves", ing = "leaving", ed = "left" } },
			{ root = "reside", to = "live", sourceForms = { s = "resides", ing = "residing", ed = "resided" }, forms = { s = "lives", ing = "living", ed = "lived" } },
			{ root = "sleep", to = "rest", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "rests", ing = "resting", ed = "rested" } },
			{ root = "flee", to = "run", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { s = "runs", ing = "running", ed = "ran" } },
			{ root = "sprint", to = "run", sourceForms = { s = "sprints", ing = "sprinting", ed = "sprinted" }, forms = { s = "runs", ing = "running", ed = "ran" } },
			{ root = "rush", to = "hurry", sourceForms = { s = "rushes", ing = "rushing", ed = "rushed" }, forms = { s = "hurries", ing = "hurrying", ed = "hurried" } },
			{ root = "wander", to = "walk", sourceForms = { s = "wanders", ing = "wandering", ed = "wandered" }, forms = { s = "walks", ing = "walking", ed = "walked" } },
			{ root = "grab", to = "take", sourceForms = { s = "grabs", ing = "grabbing", ed = "grabbed" }, forms = { s = "takes", ing = "taking", ed = "took" } },
			{ root = "snatch", to = "take", sourceForms = { s = "snatches", ing = "snatching", ed = "snatched" }, forms = { s = "takes", ing = "taking", ed = "took" } },
			{ root = "announce", to = "say", sourceForms = { s = "announces", ing = "announcing", ed = "announced" }, forms = { s = "says", ing = "saying", ed = "said" } },
			{ root = "exclaim", to = "say", sourceForms = { s = "exclaims", ing = "exclaiming", ed = "exclaimed" }, forms = { s = "says", ing = "saying", ed = "said" } },
		},
		modifiers = {
			huge = "big", enormous = "big", massive = "big", giant = "big", gigantic = "big", immense = "big",
			tiny = "small", minuscule = "small",
			powerful = "strong", mighty = "good", rapid = "fast", swift = "fast",
			feeble = "weak", frail = "weak", exhausted = "tired", weary = "tired", ancient = "old",
			difficult = "hard", challenging = "hard", dangerous = "risky",
			joyful = "glad", delighted = "glad", cheerful = "glad", ecstatic = "glad",
			frightened = "nervous", worried = "uneasy", anxious = "uneasy",
			stunning = "nice", gorgeous = "nice", epic = "good", brilliant = "good", superb = "good", magnificent = "good", splendid = "good", marvelous = "good", terrific = "good", fabulous = "good",
			dreadful = "bad", wretched = "bad", dreadfully = "badly",
		},
		guards = {
			{ word = "friend", to = "friend", after = { "my", "your", "his", "her", "our", "their", "a", "the", "old", "good", "best", "close" } },
			{ word = "friend", to = "you", notAfter = { "my", "your", "his", "her", "our", "their", "a", "the", "old", "good", "best", "close" } },
			{ word = "friends", to = "friends", after = { "my", "your", "his", "her", "our", "their", "the", "old", "good", "best", "close" } },
			{ word = "friends", to = "you lot", notAfter = { "my", "your", "his", "her", "our", "their", "the", "old", "good", "best", "close" } },
			{ word = "mount", to = "ride", after = { "my", "your", "his", "her", "our", "their", "a", "the", "this", "that", "new", "flying" } },
			{ word = "mounts", to = "rides", after = { "my", "your", "his", "her", "our", "their", "the", "new", "flying", "two", "some" } },
			{ word = "leader", to = "lead", after = { "my", "your", "our", "their", "the", "a", "group", "raid", "guild" } },
			{ word = "leaders", to = "leads", after = { "our", "their", "the", "group", "raid", "guild" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- tone shaping: exclamation marks go flat and repeated punctuation collapses
	-- (all levels); at heavy a long line is cut after its main clause (see postTranslate below).
	-- Rules run in order and none re-matches its own output.
	-- ===================================================================
	syntax = {
		{ pattern = "!+", replace = "." },
		{ pattern = "%?%?+", replace = "?" },
		-- hyphenated Lexicon words cannot be matched as phrases
		{ pattern = "shield%-bearers", replace = "tanks" }, { pattern = "Shield%-bearers", replace = "Tanks" },
		{ pattern = "shield%-bearer", replace = "tank" }, { pattern = "Shield%-bearer", replace = "Tank" },
		{ pattern = "war%-bands", replace = "raids" }, { pattern = "War%-bands", replace = "Raids" },
		{ pattern = "war%-band", replace = "raid" }, { pattern = "War%-band", replace = "Raid" },
		{ pattern = "An bone%-tired", replace = "A tired" }, { pattern = "an bone%-tired", replace = "a tired" },
		{ pattern = "bone%-tired", replace = "tired" }, { pattern = "Bone%-tired", replace = "Tired" },
		{ pattern = "%.%.%.%.+", replace = "..." },
		-- a trailed-off "..." reaction reads better without the comma the line still carries
		{ pattern = "^(%.%.%.),%s*", replace = "%1 " },
		-- filler at the very start of a sentence is shielded from the phrase swaps
		{ pattern = "^[Ii] think%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] guess%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] mean%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] feel like%f[%A],?%s*", replace = "" },
		-- heavy: a quiet "um" before questions and doubts
		{ pattern = "^Where is", replace = "Um, where is", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^How do", replace = "Um, how do", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^Do you", replace = "Um, do you", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^What are", replace = "Um, what are", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^Is ", replace = "Um, is ", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^I do not know", replace = "I, um, do not know", minLevel = "heavy" },
		{ pattern = "^Honestly", replace = "Hm, honestly", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^Sorry", replace = "Um, sorry", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^Wait for", replace = "Hm, wait for", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^Meet ", replace = "Um, meet ", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^I found", replace = "Hm, I found", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^Who wants", replace = "Um, who wants", minLevel = "heavy", chance = 0.6 },
		{ pattern = "^Roll on", replace = "Hm, roll on", minLevel = "heavy", chance = 0.5 },
		-- a shy speaker hedges even when mild
		{ pattern = "^Can someone", replace = "Um, can someone", chance = 0.5 },
		{ pattern = "^Can anyone", replace = "Um, can anyone", chance = 0.5 },
		{ pattern = "^Does anybody", replace = "Um, does anybody", chance = 0.5 },
		{ pattern = "^Give me", replace = "Um, give me", chance = 0.5 },
		{ pattern = "^Do not go", replace = "Maybe do not go", chance = 0.5 },
		{ pattern = "^I keep", replace = "I, um, keep", chance = 0.5 },
		{ pattern = "^I need", replace = "I, um, need", chance = 0.5 },
		{ pattern = "^I will", replace = "I, um, will", chance = 0.5 },
		{ pattern = "^I can ", replace = "I, um, can ", chance = 0.5 },
		{ pattern = "^Who has", replace = "Um, who has", chance = 0.5 },
		{ pattern = "^Who is", replace = "Hm, who is", chance = 0.5 },
		{ pattern = "^Everyone ", replace = "Perhaps everyone ", chance = 0.5 },
		{ pattern = "^Free ", replace = "Maybe free ", chance = 0.5 },
		{ pattern = "^Stop ", replace = "Maybe stop ", chance = 0.5 },
		{ pattern = "^Any ", replace = "Um, any ", chance = 0.5 },
		{ pattern = "^Trade you", replace = "Um, trade you", chance = 0.5 },
	},

	hooks = {
		postTranslate = function(text, level)
			text = stripLeadFiller(text)
			text = text:gsub("^[Gg]reetings,?%s+you,%s+", "hi, "):gsub("^[Gg]reetings,%s+", "hi, ")
			if level ~= "heavy" then
				local first = text:match("^(%a+)[ ,]")
				if first and HEDGE_STARTS[first] and not text:find("^%a+%.") and not text:find("%f[%a]um%f[%A]") and math.random() < 0.3 then
					text = "Um, " .. first:lower() .. text:sub(#first + 1)
				end
			end
			if level == "heavy" then
				text = hesitate(shorten(stripPreamble(text)))
				if not text:find("[%.%?!|]%s*$") and not text:find("%.%.%.") and math.random() < 0.3 then
					text = text .. "..."
				elseif text:find("[^%.]%.$") and not text:find("%.%.%.") and math.random() < 0.3 then
					text = text:sub(1, -2) .. "..."
				end
				if not text:find("[%d|<>/%(%)%[%]%?]") and not text:find("n't") and not text:find("%.%.%.") and wordCount(text) >= 4 and math.random() < 0.8 then
					local low = text:lower()
					local neg = false
					for _, w in ipairs(NEGATIONS) do if low:find("%f[%a]" .. w .. "%f[%A]") then neg = true end end
					if not neg then
						local tails = text:lower():find("%f[%a]um%f[%A]") and { ", perhaps", ", I guess", ", maybe" } or { ", um, perhaps", ", I guess, um", ", maybe, um" }
						local tail = tails[math.random(#tails)]
						text = text:gsub("[%.!]?$", function() return tail .. "." end, 1)
					end
				end
			end
			return text
		end,
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table plus the
	-- pleasantry rules) and the heavy-only flat closer.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 10,
		cooldownSeconds = 120,
		intents = {
			-- pleasantries shrink to an acknowledgement. "hello"/"hi"/"howdy" and "hey"/"yo" are
			-- pre-rewritten by the shared lexicon to "greetings"/"ho"; list both forms.
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "greetings", "greetings there", "hail" }, phrases = { "Hi", "Um, hi", "Hi...", "Oh. Hi", "Hello", "Hey", "Um... hello", "Hi. Um", "Oh, hi", "Hello...", "Mm. Hi", "Hi, I guess" } },
			greetingCurt = { mode = "replace", triggers = { "hey", "yo", "ho" }, phrases = { "Hi", "Um, hi", "Oh. Hi", "Hey", "Hm. Hi", "Hey...", "Oh. Hey", "Hi. Um", "Yeah. Hi", "Hi, um" } },
			greetingMm = { mode = "replace", triggers = { "well met", "howdy" }, phrases = { "Hi", "Mm", "Hey", "Oh. Hi", "Um, hi", "Hello", "Mm. Hi", "Hi..." } },
			parting = { mode = "replace", triggers = { "goodbye", "farewell" }, phrases = { "Bye", "Bye...", "Goodbye", "Um, bye", "See you", "Take care", "Okay. Bye", "Bye. Um", "Later", "Goodbye..." } },
			partingBye = { mode = "replace", triggers = { "bye" }, phrases = { "Bye", "Bye...", "Um, bye", "Okay. Bye", "Later", "See you", "Bye, then", "Mm. Bye" } },
			partingLater = { mode = "replace", triggers = { "see you later", "see you", "until next time", "cya" }, phrases = { "Later", "See you", "Later...", "See you around", "Okay. Later", "Um, see you", "Until then", "Bye, then", "See you..." } },
			morning = { mode = "replace", triggers = { "good morning" }, phrases = { "Morning", "Morning...", "Um, morning", "Good morning", "Oh. Morning", "Morning. Um", "Mm. Morning", "Morning, I guess" } },
			goodDay = { mode = "replace", triggers = { "good day" }, phrases = { "Mm", "Hi", "Day", "Good day", "Um, hi", "Hello", "Mm. Hi", "Good day..." } },
			evening = { mode = "replace", triggers = { "good evening" }, phrases = { "Evening", "Evening...", "Um, evening", "Good evening", "Oh. Evening", "Mm. Evening", "Evening. Um", "Hi. Evening" } },
			afternoon = { mode = "replace", triggers = { "good afternoon" }, phrases = { "Afternoon", "Afternoon...", "Um, afternoon", "Good afternoon", "Oh. Afternoon", "Mm. Afternoon", "Hi. Afternoon", "Afternoon. Um" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Night", "Night...", "Good night", "Um, night", "Sleep well", "Mm. Night", "Okay. Night", "Night. Um", "Rest well" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing" }, phrases = { "fine", "I'm fine. You?", "okay", "fine... you?", "alright" } },
			smalltalkGoing = { mode = "replace", triggers = { "how's it going", "hows it going", "how is it going" }, phrases = { "fine", "it goes", "okay", "alright", "fine..." } },
			-- "what news"/"how fare you" are pre-rewritten by the lexicon to "what tidings"/
			-- "how fare you" ("sup"/"wassup" -> "how fare you"); list raw and post-lexicon forms.
			whatsup = { mode = "replace", triggers = { "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "nothing", "um, nothing", "nothing. You?", "not much", "nothing..." } },
			whatNews = { mode = "replace", triggers = { "what news", "what tidings" }, phrases = { "Um, what news?" } },
			howFare = { mode = "replace", triggers = { "how fare you" }, phrases = { "fine" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "hi", "nice to meet you", "um, hi", "hi...", "oh, hi" } },
			-- a standalone "really"/"seriously" is the canned reply, not filler
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Really", "Hm", "Is that so" } },
			-- raw "please" is pre-rewritten by the lexicon to "if you would".
			pleaseExplain = { mode = "replace", triggers = { "please explain", "if you would explain" }, phrases = { "explain" } },
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please", "Um, please", "Please..." } },

			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye" }, phrases = { "Yes", "Mm", "Okay", "Yes...", "Yeah", "Right", "Um, yes", "Yes. Okay", "Mm-hm", "Yeah. Okay", "Sure" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Okay", "Mm", "Okay..." } },
			sure = { mode = "replace", triggers = { "sure", "certainly", "indeed" }, phrases = { "Okay", "Mm", "Sure" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "No", "...no", "Um, no", "Nope", "No...", "Not really", "I don't think so", "Mm, no", "No. Sorry", "Nah", "Um... no" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "great", "amazing", "sweet", "neat", "mighty" }, phrases = { "Nice", "Good", "Mm" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "Heh", "Hm", "..." } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Careful", "Watch out", "Um, careful" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Behind you" } },
			-- "need healing" is pre-rewritten by the lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Heal me", "Um, heal me", "Heal me..." } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "No mana", "Out of mana", "Um, no mana" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "Back", "Here" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Moment", "Back soon", "Wait" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Away", "Gone a moment" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Okay", "Done", "Mm" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Mm", "It's okay", "Okay", "No problem", "Sure", "It's fine", "Mm. Okay", "Don't mention it", "Yeah", "Anytime", "Okay. Sure", "Mm, welcome" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "No idea", "Don't know", "Um, don't know", "..." } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Yes", "Agreed", "Mm", "Me too", "Same", "Yeah, same", "I agree", "Right", "Yeah. Agreed", "Mm. Yes", "True", "Fair enough" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Maybe", "We'll see", "..." } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "Obviously", "Yes", "Fine" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "No", "No way", "Um, no" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "great spirits" }, phrases = { "Hm", "...", "Noted" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are pre-rewritten by the lexicon to "curse it"/
			-- "bah"/"dung".
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Tch", "...", "Typical" } },
			-- raw "oh no" is pre-rewritten by the lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Hm", "Of course", "Typical" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Stop", "Don't", "Enough" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Go", "Move", "Now" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Attack", "Kill it", "Go" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Run", "Out", "Leave" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever", "...", "Don't care" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait", "Um, wait", "Wait..." } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Help", "Assist. Now" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Ready", "Yes", "Go ahead" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where are you", "Location" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow", "This way", "Come" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "Coming", "On my way", "Moving" } },
			-- raw "incoming" is pre-rewritten by the lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "Incoming", "Contact", "Here they come" } },
			-- raw "sorry"/"my bad" are pre-rewritten by the lexicon to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "Sorry", "Um, sorry", "Sorry...", "My bad", "Sorry. Um", "I'm sorry", "Oops. Sorry", "Sorry about that", "Um... sorry", "Mm. Sorry", "Sorry, my fault", "Sorry. I'll fix it" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Back, then", "Mm", "Oh. You're back", "Welcome back", "Hi again", "Back already", "Mm. Back", "Hey. Back", "Welcome back..." } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome", "Mm", "Hi. Welcome", "Um, welcome", "Welcome...", "Come in", "Mm. Welcome", "Oh. Welcome" } },
			thanks = { mode = "replace", triggers = { "thank you", "many thanks", "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Thanks", "Um, thanks", "Thanks...", "Thank you", "Thanks. Really", "Mm. Thanks", "Okay. Thanks", "Thanks, I guess", "Um... thank you", "Thanks for that", "Appreciate it", "Thanks. Okay" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "gl", "gl hf", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "good fortune and fight well" }, phrases = { "Luck", "Good luck", "Good luck...", "Um, good luck", "Luck. Um", "Good luck. Really", "Do well", "Mm. Luck", "Luck to you", "You'll be fine", "Good luck, I guess", "Luck. Go" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "grats", "gz", "gratz" }, phrases = { "Congrats", "Um, congrats", "Congrats...", "Good job", "Nice", "Well done", "Mm. Congrats", "Good for you", "Congratulations", "Oh. Congrats", "Nice one", "Good. Congrats" } },
			-- raw "gotta go" is pre-rewritten by the lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "Leaving", "Bye", "Going..." } },
			-- "let's fight" is uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Fight", "Go", "Now" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why", "Reason?", "..." } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What", "What now", "Speak" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long", "Time?", "Well?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who", "Who's that", "Name" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Anyone", "Hello", "..." } },

			-- heavy only: the light level's randomFlavorChance is 0; a shy trailing-off, not a sign-off
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "..." } },
		},
	},
})
