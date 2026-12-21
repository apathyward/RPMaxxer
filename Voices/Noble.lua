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
local voice = {
	meta = {
		id = "noble",
		label = "Noble",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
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
			{ root = "go", to = "depart", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "departs", ing = "departing", ed = "departed" } },
			{ root = "come", to = "arrive", sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { s = "arrives", ing = "arriving", ed = "arrived" } },
			{ root = "wait", to = "tarry", regular = true, forms = { s = "tarries", ing = "tarrying", ed = "tarried" } },
			{ root = "hurry", to = "make haste", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "makes haste", ing = "making haste", ed = "made haste" } },
			{ root = "flee", to = "withdraw", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { s = "withdraws", ing = "withdrawing", ed = "withdrew" } },
			{ root = "walk", to = "stroll", regular = true },
			{ root = "travel", to = "journey", regular = true },
			{ root = "hide", to = "conceal oneself", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "conceals oneself", ing = "concealing oneself", ed = "concealed oneself" } },

			-- combat
			{ root = "kill", to = "dispatch", regular = true, forms = { s = "dispatches", ing = "dispatching", ed = "dispatched" } },
			{ root = "slay", to = "dispatch", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "dispatches", ing = "dispatching", ed = "dispatched" } },
			{ root = "defeat", to = "vanquish", regular = true, forms = { s = "vanquishes", ing = "vanquishing", ed = "vanquished" } },
			{ root = "destroy", to = "demolish", regular = true, forms = { s = "demolishes", ing = "demolishing", ed = "demolished" } },
			{ root = "fight", to = "engage", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "engages", ing = "engaging", ed = "engaged" } },
			{ root = "attack", to = "assail", regular = true },
			{ root = "ambush", to = "waylay", regular = true },
			{ root = "die", to = "perish", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "perishes", ing = "perishing", ed = "perished" } },
			{ root = "protect", to = "shield", regular = true },
			{ root = "defend", to = "uphold", regular = true },
			{ root = "use", to = "employ", regular = true },

			-- healing / support
			{ root = "heal", to = "tend to", obj = true, regular = true, forms = { s = "tends to", ing = "tending to", ed = "tended to" } },
			{ root = "bandage", to = "tend to", obj = true, regular = true, forms = { s = "tends to", ing = "tending to", ed = "tended to" } },
			{ root = "help", to = "assist", regular = true },
			{ root = "rescue", to = "extricate", regular = true },

			-- trade / loot / needs
			{ root = "give", to = "grant", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "grants", ing = "granting", ed = "granted" } },
			{ root = "bring", to = "fetch", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "fetches", ing = "fetching", ed = "fetched" } },
			{ root = "find", to = "locate", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "locates", ing = "locating", ed = "located" } },
			{ root = "buy", to = "purchase", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "purchases", ing = "purchasing", ed = "purchased" } },
			{ root = "sell", to = "dispose of", obj = true, sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "disposes of", ing = "disposing of", ed = "disposed of" } },
			{ root = "steal", to = "pilfer", regular = true, sourceForms = { s = "steals", ing = "stealing", ed = "stole" } },
			{ root = "eat", to = "dine upon", obj = true, sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "dines upon", ing = "dining upon", ed = "dined upon" } },
			{ root = "drink", to = "imbibe", regular = true },
			{ root = "want", to = "desire", regular = true },
			{ root = "gather", to = "assemble", regular = true },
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
		},

		phrases = {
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
			{ "food", "fare" }, { "a meal", "a repast" }, { "the best", "the finest" },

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
			{ "take care", "mind yourself" }, { "take a break", "take some repose" },
			{ "of course", { "naturally", "but of course" } },
		},

		guards = {
			-- the Lexicon turns the verb "loot" into "spoils"; "I will loot" must not read "I will rightful due"
			{ word = "spoils", to = "collect", after = { "will", "to", "can", "should", "must", "shall", "would", "could", "i", "we", "they", "you", "let", "please" } },
			{ word = "run", to = "hasten", after = { "to", "will", "should", "must", "can", "we", "i", "they", "you", "would", "could", "let", "and" }, notBefore = { "the", "this", "that", "a", "it", "them", "out", "into" } },
			{ word = "take", to = "claim", before = { "the", "all", "those", "these" } },
		},
	},

	-- Heavy-only effects; each rule's output cannot re-match its own pattern.
	syntax = {
		{ pattern = "%f[%a]very%f[%A]", replace = "frightfully", minLevel = "heavy" },
		{ pattern = "%f[%a]Very%f[%A]", replace = "Frightfully", minLevel = "heavy" },
		{ pattern = "^we should not (.+)", replace = "we ought not to %1", sentenceType = "suggestive", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^we should (.+)", replace = "we ought to %1", sentenceType = "suggestive", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^you should not (.+)", replace = "you ought not to %1", sentenceType = "suggestive", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^you should (.+)", replace = "you ought to %1", sentenceType = "suggestive", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^I think (.+)", replace = "I dare say %1", sentenceType = "statement", chance = 0.4 },
	},

	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "Good day to you, I suppose", "Ah, you. Greetings", "One acknowledges your presence", "Well met, my good fellow" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "You are dismissed", "Farewell; one has matters of consequence", "Do run along, then", "Until we are forced to meet again" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "A tolerable morning to you", "Good morning; do not dawdle", "Morning, and mind the carpets" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "A pleasant evening, if one must", "Good evening; one dines shortly", "Evening, and do keep to the servants' stair" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Good night; one retires", "Sleep well, commoner", "One bids you goodnight, and not a sound" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice sees them, and "sup"/"wassup" to "how fare you" - list every raw
			-- and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "One is well, naturally; and you", "Splendid, as ever; do you have anything to report", "One endures; and you, my good fellow", "Tolerable, thank you; and the rabble", "Magnificent, naturally; you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "Charmed, I am sure; do try to keep up", "A pleasure; one rarely meets new faces", "How delightful; you may approach", "Charmed, truly; mind the silver", "Splendid; one is gracious to newcomers" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "One is quite well; and you", "Impeccable, naturally; you", "Perfectly composed, thank you; and you", "One endures, as one must; you", "Splendid, as always; and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Quite so", "Indeed, naturally", "Precisely" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Very well", "Granted", "So be it" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Certainly, naturally", "But of course", "Most assuredly" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "Certainly not", "I think not", "Out of the question" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "One is obliged to you", "Most gracious of you; do not let it go to your head", "Your service is noted" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Obliged", "Noted, with gratitude", "Most kind, my good fellow" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "One regrets the inconvenience; it will not recur", "A lapse, and one's own; most irregular", "My apologies; one is not accustomed to offering them" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "Do try not to disgrace yourselves", "Fortune favors the well-bred; you shall need it", "Good fortune, and do not embarrass the house" } },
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
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Adequate; do not let it go to your heads", "Satisfactory, given the company", "Tolerable work; one is nearly pleased" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "You are welcome, naturally", "It was nothing; to one of my station", "Think nothing of it" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "One is not informed on the matter", "No notion; such details are for servants", "One has no idea, and has no interest" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "One concurs", "Quite right, and so say I", "Precisely my view" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Perhaps, if one must", "It may be so; one shall consider it", "Possibly; one shall see" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "But of course", "Naturally, my good fellow", "Obviously; need one say it" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "Out of the question", "Preposterous; no way", "Absolutely not" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Truly?", "Is that so?", "One is astonished; truly?" } },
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
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back; you were scarcely missed", "You have returned; how nice", "Back already, my good fellow" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome; do wipe your feet", "You are welcome here, for now", "Welcome to the house; touch nothing" } },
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
extend(voice.semantics.phrases, tankProgressive)
extend(voice.semantics.phrases, needPhrases)
ns.RegisterVoiceV2(voice)
