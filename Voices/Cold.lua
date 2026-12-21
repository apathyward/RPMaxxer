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
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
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

-- Asking for something is the one place a shy speaker hesitates; only now and then.
local function hesitate(text)
	for _, p in ipairs(REQUEST_STARTS) do
		if text:sub(1, #p) == p and math.random() < 0.35 then
			return "Um, " .. text:sub(1, 1):lower() .. text:sub(2)
		end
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
		},
		guards = {
			{ word = "friend", to = "friend", after = { "my", "your", "his", "her", "our", "their", "a", "the", "old", "good", "best", "close" } },
			{ word = "friend", to = "you", notAfter = { "my", "your", "his", "her", "our", "their", "a", "the", "old", "good", "best", "close" } },
			{ word = "friends", to = "friends", after = { "my", "your", "his", "her", "our", "their", "the", "old", "good", "best", "close" } },
			{ word = "friends", to = "you lot", notAfter = { "my", "your", "his", "her", "our", "their", "the", "old", "good", "best", "close" } },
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
		{ pattern = "%.%.%.%.+", replace = "..." },
		-- a trailed-off "..." reaction reads better without the comma the line still carries
		{ pattern = "^(%.%.%.),%s*", replace = "%1 " },
		-- filler at the very start of a sentence is shielded from the phrase swaps
		{ pattern = "^[Ii] think%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] guess%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] mean%f[%A],?%s*", replace = "" },
		{ pattern = "^[Ii] feel like%f[%A],?%s*", replace = "" },
	},

	hooks = {
		postTranslate = function(text, level)
			text = stripLeadFiller(text)
			text = text:gsub("^[Gg]reetings,?%s+you,%s+", "hi, "):gsub("^[Gg]reetings,%s+", "hi, ")
			if level == "heavy" then
				text = hesitate(shorten(stripPreamble(text)))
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
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "greetings", "greetings there", "hail" }, phrases = { "Hi", "Um, hi", "Hi..." } },
			greetingCurt = { mode = "replace", triggers = { "hey", "yo", "ho" }, phrases = { "Hi", "Um, hi", "Oh. Hi" } },
			greetingMm = { mode = "replace", triggers = { "well met", "howdy" }, phrases = { "Hi", "Mm" } },
			parting = { mode = "replace", triggers = { "goodbye", "farewell" }, phrases = { "Bye", "Bye..." } },
			partingBye = { mode = "replace", triggers = { "bye" }, phrases = { "Bye", "Bye..." } },
			partingLater = { mode = "replace", triggers = { "see you later", "see you", "until next time", "cya" }, phrases = { "Later", "See you", "Later..." } },
			morning = { mode = "replace", triggers = { "good morning" }, phrases = { "Morning" } },
			goodDay = { mode = "replace", triggers = { "good day" }, phrases = { "Mm" } },
			evening = { mode = "replace", triggers = { "good evening" }, phrases = { "Evening" } },
			afternoon = { mode = "replace", triggers = { "good afternoon" }, phrases = { "Afternoon" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Night" } },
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

			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye" }, phrases = { "Yes", "Mm", "Okay", "Yes..." } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Okay", "Mm", "Okay..." } },
			sure = { mode = "replace", triggers = { "sure", "certainly", "indeed" }, phrases = { "Okay", "Mm", "Sure" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "No", "...no", "Um, no" } },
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
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Mm", "It's okay", "Okay" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "No idea", "Don't know", "Um, don't know", "..." } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Yes", "Agreed", "Mm" } },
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
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "Sorry", "Um, sorry", "Sorry..." } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Back, then", "Mm" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome", "Mm" } },
			thanks = { mode = "replace", triggers = { "thank you", "many thanks", "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Thanks", "Um, thanks", "Thanks..." } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "Luck", "Good luck", "Good luck..." } },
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
