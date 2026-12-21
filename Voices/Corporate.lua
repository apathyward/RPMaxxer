-- Corporate: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Board-meeting speak applied deadpan to a dungeon crawl: combat is
-- execution, loot is capital, a wipe is a missed quarterly target. The jargon comes from swapped
-- words (verbs, nouns, modifiers), not wrappers; stock phrases ("circle back", "per my last
-- message") are rare and context-triggered. Light: a polite core of swaps. Heavy: more swaps.
-- DISCLAIMER (shown in the settings UI): this voice buries simple messages under business
-- jargon, which can make urgent calls (heals, retreats) slower to read, so it is not picked by
-- default for any channel and the UI nudges players to check the preview before using it.
local _, ns = ...
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` and `.overlay`
-- straight from the `pragmatics.intents` table below.
ns.RegisterVoiceV2({
	meta = {
		id = "corporate",
		label = "Corporate",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 0.6, randomFlavorChance = 0.02 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.05 },
		},
		disclaimer = "Corporate rewrites your message in buzzword-heavy business jargon as your main voice - urgent calls can get buried under the corporate speak, so check the preview before using it in a pinch. Layered on top of a race/class voice, it only adds formal leads/tails.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps. Plain interjections (yes/no/ok/
	-- thanks/sorry/wow) are deliberately NOT here; they are whole-remark intents only.
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = "proceed", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "proceeds", ing = "proceeding", ed = "proceeded" } },
			{ root = "flee", to = "withdraw", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { s = "withdraws", ing = "withdrawing", ed = "withdrew" } },
			{ root = "wait", to = "hold", regular = true, forms = { s = "holds", ing = "holding", ed = "held" } },
			{ root = "return", to = "revert", regular = true, forms = { s = "reverts", ing = "reverting", ed = "reverted" } },

			-- combat
			{ root = "kill", to = { light = "neutralize", heavy = "eliminate" }, regular = true, forms = { s = { light = "neutralizes", heavy = "eliminates" }, ing = { light = "neutralizing", heavy = "eliminating" }, ed = { light = "neutralized", heavy = "eliminated" } } },
			{ root = "slay", to = "neutralize", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "neutralizes", ing = "neutralizing", ed = "neutralized" } },
			{ root = "defeat", to = "outperform", regular = true, forms = { s = "outperforms", ing = "outperforming", ed = "outperformed" } },
			{ root = "destroy", to = "dismantle", regular = true, forms = { s = "dismantles", ing = "dismantling", ed = "dismantled" } },
			{ root = "fight", to = "engage", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "engages", ing = "engaging", ed = "engaged" } },
			{ root = "attack", to = "engage", regular = true, forms = { s = "engages", ing = "engaging", ed = "engaged" } },
			{ root = "die", to = "expire", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "expires", ing = "expiring", ed = "expired" } },
			{ root = "protect", to = "safeguard", regular = true },
			{ root = "defend", to = "safeguard", regular = true },
			{ root = "surrender", to = "stand down", regular = true, forms = { s = "stands down", ing = "standing down", ed = "stood down" } },

			-- help / support
			{ root = "help", to = "assist", regular = true },
			{ root = "heal", to = "provide healing to", obj = true, regular = true, forms = { s = "provides healing to", ing = "providing healing to", ed = "provided healing to" } },
			{ root = "revive", to = "reactivate", regular = true, forms = { s = "reactivates", ing = "reactivating", ed = "reactivated" } },
			{ root = "rescue", to = "extract", regular = true },
			{ root = "give", to = "provide", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "provides", ing = "providing", ed = "provided" } },
			{ root = "find", to = "locate", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "locates", ing = "locating", ed = "located" } },
			{ root = "gather", to = "source", regular = true, forms = { s = "sources", ing = "sourcing", ed = "sourced" } },
			{ root = "share", to = "socialize", regular = true, forms = { s = "socializes", ing = "socializing", ed = "socialized" } },

			-- wants and trade
			{ root = "need", to = "require", regular = true },
			{ root = "want", to = "desire", regular = true, forms = { s = "desires", ing = "desiring", ed = "desired" } },
			{ root = "use", to = "leverage", regular = true, forms = { s = "leverages", ing = "leveraging", ed = "leveraged" } },
			{ root = "try", to = "attempt", sourceForms = { s = "tries", ing = "trying", ed = "tried" }, forms = { s = "attempts", ing = "attempting", ed = "attempted" } },
			{ root = "start", to = "initiate", regular = true, forms = { s = "initiates", ing = "initiating", ed = "initiated" } },
			{ root = "begin", to = "commence", sourceForms = { s = "begins", ing = "beginning", ed = "began" }, forms = { s = "commences", ing = "commencing", ed = "commenced" } },
			{ root = "finish", to = "conclude", regular = true, forms = { s = "concludes", ing = "concluding", ed = "concluded" } },
			{ root = "check", to = "validate", regular = true, forms = { s = "validates", ing = "validating", ed = "validated" } },
			{ root = "buy", to = "procure", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "procures", ing = "procuring", ed = "procured" } },
			{ root = "sell", to = "divest", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "divests", ing = "divesting", ed = "divested" } },
			{ root = "steal", to = "misappropriate", sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, forms = { s = "misappropriates", ing = "misappropriating", ed = "misappropriated" } },
			{ root = "eat", to = "consume", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "consumes", ing = "consuming", ed = "consumed" } },
			{ root = "drink", to = "consume", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "consumes", ing = "consuming", ed = "consumed" } },
		},

		modifiers = {
			good = "solid", great = "excellent", bad = "suboptimal", very = "highly", really = "genuinely", extremely = "exceedingly",
			angry = "dissatisfied", wrathful = "dissatisfied", happy = "satisfied", sad = "disengaged",
			tired = "at capacity", weary = "at capacity", busy = "heads-down",
			ready = "resourced", prepared = "resourced",
			easy = "low-effort", dangerous = "high-risk", important = "mission-critical",
			strong = "robust", weak = "under-resourced", dead = "non-operational",
			rich = "well-capitalized", poor = "under-budgeted", lucky = "fortunate", stupid = "ill-advised",
			fast = "expedited", quick = "expedited", slow = "delayed", scared = "apprehensive",
			quickly = "expeditiously",
		},

		phrases = {
			{ "you all", { "all stakeholders", "the whole team" } }, -- yall / y'all / you guys arrive here as "you all"

			-- people
			{ "friend", { "colleague", "stakeholder" } }, { "friends", { "colleagues", "stakeholders" } },
			{ "dear friend", "valued colleague" }, { "buddy", "colleague" }, { "pal", "colleague" }, { "mate", "colleague" },
			{ "teammate", "colleague" }, { "teammates", "colleagues" }, { "ally", "partner" }, { "an ally", "a partner" }, { "allies", "partners" },
			{ "enemy", "competitor" }, { "enemies", "competitors" }, { "an enemy", "a competitor" },
			{ "monster", "adversary" }, { "monsters", "adversaries" }, { "a monster", "an adversary" },
			{ "mob", "adversary" }, { "mobs", "adversaries" },
			{ "everyone", "every stakeholder" }, { "everybody", "every stakeholder" }, { "people", "personnel" },
			{ "team", "cross-functional team" }, { "teams", "cross-functional teams" },
			-- the shared Lexicon renders group as "band"
			{ "group", "task force" }, { "groups", "task forces" }, { "band", "task force" }, { "bands", "task forces" },
			{ "a band", "a task force" }, { "party", "task force" }, { "guild", "organization" }, { "the guild", "the organization" },
			{ "my guild", "my organization" },
			-- the shared Lexicon renders a boss as "champion" and a tank as "shield-bearer"
			{ "boss", "senior leadership" }, { "bosses", "senior leaders" }, { "a boss", "a senior executive" },
			{ "champion", "senior leadership" }, { "champions", "senior leaders" }, { "a champion", "a senior executive" },
			{ "shield-bearer", "frontline resource" }, { "shield-bearers", "frontline resources" }, { "a shield-bearer", "a frontline resource" },
			{ "healer", "recovery specialist" }, { "healers", "recovery specialists" }, { "a healer", "a recovery specialist" },
			{ "mender", "recovery specialist" }, { "menders", "recovery specialists" }, { "a mender", "a recovery specialist" },
			{ "leader", "executive sponsor" }, { "leaders", "executive sponsors" },
			{ "traitor", "disengaged stakeholder" }, { "coward", "risk-averse stakeholder" }, { "thief", "compliance risk" },

			-- money and loot (the Lexicon renders gold as "coin" and loot as "spoils")
			{ "gold", { "capital", "budget" } }, { "coin", { "capital", "budget" } }, { "coins", "capital" }, { "gold coins", "capital" },
			{ "money", { "capital", "budget" } }, { "treasure", "assets" },
			{ "spoils", "compensation" }, { "loot", "compensation" },
			{ "reward", "incentive" }, { "rewards", "incentives" }, { "price", "rate" }, { "prices", "rates" },
			{ "payment", "remuneration" }, { "bank", "treasury" },

			-- places and things
			{ "go home", "return to headquarters" }, { "return home", "return to headquarters" }, { "going home", "returning to headquarters" },
			{ "home", "headquarters" }, { "at home", "at headquarters" },
			{ "hut", "branch office" }, { "a hut", "a branch office" },
			{ "town", "regional office" }, { "the town", "the regional office" }, { "a town", "a regional office" }, { "in town", "at the regional office" },
			{ "city", "metropolitan hub" }, { "village", "satellite office" },
			{ "tavern", "offsite venue" }, { "a tavern", "an offsite venue" }, { "the tavern", "the offsite venue" },
			{ "inn", "offsite venue" }, { "an inn", "an offsite venue" }, { "the inn", "the offsite venue" },
			{ "weapon", "instrument" }, { "weapons", "instruments" }, { "a weapon", "an instrument" },
			{ "sword", "instrument" }, { "a sword", "an instrument" }, { "swords", "instruments" },
			{ "dungeon", "project site" }, { "deep delve", "project site" }, { "a deep delve", "a project site" },
			{ "the deep delve", "the project site" }, { "deep delves", "project sites" },
			{ "mission", "deliverable" }, { "quest", "deliverable" }, { "quests", "deliverables" },
			{ "battle", "engagement" }, { "battles", "engagements" }, { "a battle", "an engagement" },
			{ "a fight", "an engagement" }, { "the fight", "the engagement" }, { "this fight", "this engagement" },
			{ "that fight", "that engagement" }, { "fights", "engagements" }, { "war", "campaign" }, { "the war", "the campaign" },
			{ "a fine fight", "a strong engagement" }, { "well fought", "well executed" }, { "a good fight", "a solid engagement" }, { "a great fight", "an excellent engagement" },
			{ "a hard fight", "a high-effort engagement" }, { "an epic fight", "a major engagement" }, { "a big fight", "a major engagement" },
			{ "food", "catering" }, { "ale", "beverage" }, { "an ale", "a beverage" }, { "a drink", "a refreshment" }, { "drinks", "refreshments" },
			{ "meeting", "sync" }, { "meetings", "syncs" },
			{ "plan", "roadmap" }, { "plans", "roadmaps" }, { "a plan", "a roadmap" },
			{ "problem", "pain point" }, { "problems", "pain points" }, { "a problem", "a pain point" },
			{ "idea", "concept" }, { "ideas", "concepts" }, { "an idea", "a concept" },
			{ "task", "action item" }, { "tasks", "action items" }, { "a task", "an action item" },
			{ "victory", "positive outcome" }, { "a victory", "a positive outcome" },

			-- frames and verbs that need a nearby word to stay grammatical
			{ "need help", "require assistance" }, { "needs help", "requires assistance" }, { "need some help", "require some assistance" },
			{ "some help", "some assistance" }, { "your help", "your support" }, { "my help", "my support" },
			{ "the help", "the support" }, { "for help", "for support" }, { "any help", "any assistance" }, { "more help", "more assistance" },
			{ "need to", "must" }, { "needs to", "must" }, { "needed to", "had to" },
			{ "want to", "wish to" }, { "wants to", "wishes to" }, { "wanted to", "wished to" },
			{ "ask for", "request" }, { "asks for", "requests" }, { "asked for", "requested" }, { "asking for", "requesting" },
			{ "meet me", "sync with me" }, { "meet us", "sync with us" }, { "meet you", "sync with you" }, { "meet them", "sync with them" },
			{ "meet up", "convene" }, { "meet at", "convene at" }, { "meet in", "convene in" }, { "meet here", "convene here" },
			{ "meet there", "convene there" },
			{ "give up", "stand down" }, { "gave up", "stood down" }, { "giving up", "standing down" }, { "gives up", "stands down" },
			{ "call forth", "mobilize" }, { "called forth", "mobilized" }, { "calls forth", "mobilizes" }, { "calling forth", "mobilizing" },
			{ "take care", "stay safe" }, { "take a break", "take a breather" },
			{ "the kill", "the outcome" },
			{ "hurry", "expedite" },
			{ "from now on", "going forward" }, { "for now", "for the time being" }, { "not now", "not at this time" },
			{ "for example", "for instance" }, { "a lot of", "a significant volume of" }, { "a lot", "a great deal" },
			{ "also", "additionally" },
		},

		guards = {
			-- "tank" the verb (the noun is pre-renamed by the Lexicon); both pre- and post-rename forms
			{ word = "shield-bearer", to = "take point on", before = { "it", "this", "them", "the", "that", "these", "champion", "boss" } },
			{ word = "tank", to = "take point on", before = { "it", "this", "them", "the", "that", "these", "champion", "boss" } },
			{ word = "tank", to = "take point", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss" }, after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "acquire", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			{ word = "run", to = "retreat", after = { "to", "will", "should", "must", "can", "we", "i", "they", "you", "would", "could", "let", "and" }, notBefore = { "the", "this", "that", "a", "it", "them", "an" } },
			{ word = "ran", to = "retreated", notBefore = { "the", "this", "that", "a", "it", "them", "an" } },
			{ word = "leave", to = "depart", after = { "to", "will", "should", "must", "can", "we", "i", "they", "would", "could" }, notBefore = { "the", "a", "it", "this", "that", "me", "them", "him", "her", "us", "my", "your", "you", "his", "their", "our" } },
			{ word = "ask", to = "escalate to", before = { "the", "him", "her", "them", "us", "you", "me", "our", "my", "senior", "every" } },
			{ word = "asked", to = "escalated to", before = { "the", "him", "her", "them", "us", "you", "me", "our", "my", "senior", "every" } },
			{ word = "asks", to = "escalates to", before = { "the", "him", "her", "them", "us", "you", "me", "our", "my", "senior", "every" } },
			{ word = "take", to = "acquire", before = { "the", "those", "these", "all", "your", "their" } },
			{ word = "took", to = "acquired", before = { "the", "those", "these", "all", "your", "their" } },
			{ word = "bring", to = "deliver", notBefore = { "me", "us", "him", "her", "them", "you", "along", "back", "up", "down", "it" } },
			{ word = "brought", to = "delivered", notBefore = { "me", "us", "him", "her", "them", "you", "along", "back", "up", "down", "it" } },
			{ word = "fight", to = "engagement", after = { "a", "the", "that", "this", "good", "great", "big", "hard", "epic", "fine", "solid", "strong", "excellent" } },
			{ word = "drink", to = "refreshment", after = { "a", "the", "that", "this", "one", "another" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- heavy-only asides. Ordered so no rule re-matches its own output.
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a][Ww]e should%f[%A]", replace = "we should proactively", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "I assess", minLevel = "heavy" },
		{ pattern = "%f[%a][Aa]fter that%f[%A]", replace = "subsequently", minLevel = "heavy" },
		{ pattern = "%f[%a][Ll]ater%f[%A]", replace = "offline", minLevel = "heavy" },
		{ pattern = "%f[%a]soon%f[%A]", replace = "in the near term" },
		{ pattern = "%f[%a][Rr]ight now%f[%A]", replace = "at this juncture", minLevel = "heavy" },
		{ pattern = "(%a)%s+now([%.!?,])", replace = "%1 at this time%2" },
		{ pattern = "%f[%a][Aa]s I said%f[%A]", replace = "per my last message", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies and sentence-type flavor.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "good to connect", "thanks for joining", "welcome to the sync", "glad you could make it" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "thanks for your time", "I'll follow up offline", "signing off for now", "let's reconvene" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning, team", "good morning, let's make today count", "morning, all stakeholders" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening, team", "good afternoon, let's keep the momentum", "good evening, end of day is near" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night, signing off for the day", "good night, let's reconvene in the morning", "end of day, good night" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- and "sup"/"wassup" to "how fare you" before this voice sees them.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "any updates on your end", "what's the status", "let's get a quick sync", "any blockers on your side", "how are things tracking" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "a pleasure to connect", "looking forward to synergy", "great to put a face to the name", "excited to partner with you", "a pleasure to onboard you" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "performing at capacity, and you", "bandwidth is limited, but morale is strong", "tracking well against targets", "all KPIs are green, thanks", "busy but aligned, and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "confirmed", "affirmative", "agreed, let's proceed" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "noted", "understood, proceeding", "acknowledged" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "happy to action that", "consider it done", "absolutely, will do" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "unfortunately, that is a no-go", "I must respectfully decline", "that is out of scope" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "thank you for your contribution", "much appreciated, team", "sincerely appreciated" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "appreciated", "thanks for your support", "thanks, team" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the lexicon to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "apologies for the oversight", "I take full accountability", "that was a miss on my end, lessons learned" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "best of luck with the deliverable", "wishing you a strong quarter", "good luck, team" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "that exceeds expectations", "impressive results", "a remarkable outcome" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" become "curse it"/"bah"/"dung" in the lexicon.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "that is suboptimal", "this is a setback", "not ideal, team" } },
			-- raw "oh no" becomes "alas" in the lexicon; "uh oh" does not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "we have a situation", "this is a risk to the timeline", "that is a critical escalation" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "ha, noted for the minutes", "a good laugh, and now back to work", "amusing, let's stay on agenda" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat", "mighty" }, phrases = { "excellent", "a strong result", "this is a real win" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "please mitigate the risk", "proceed with caution", "flagging a potential hazard" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "flagging a threat behind you", "heads up, hostile stakeholder at your six" } },
			-- "need healing" is pre-rewritten by the lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "requesting urgent healing support", "I need a healing resource allocated ASAP", "escalating a healing request" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "my mana budget is depleted", "requesting additional mana capital", "mana reserves are at zero" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'm back online", "back at my desk, let's resume", "returning to the project" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "stepping out briefly, back shortly", "brief offline break, I'll return shortly" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "let's pause for alignment", "please hold while I check", "one moment, I will revert shortly" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "out of office for a moment", "stepping out of the office briefly", "I'll be away from my desk" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "excellent execution, team", "strong performance all around", "that is a win for the quarter", "deliverable achieved, well done" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "happy to support", "all part of the service", "glad to add value" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I'll need to circle back on that", "that is outside my bandwidth", "let me take that as an action item" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "fully aligned", "I echo that sentiment", "we are in alignment" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "it is under consideration", "let's table that for now", "we'll revisit in the next cycle" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "of course, that is the baseline", "naturally, per the plan" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "that is not feasible", "absolutely out of scope" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "can you confirm that", "is that a firm commitment", "please validate that" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "let's halt operations", "please cease and desist", "all activity on hold" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "let's execute", "time to deliver, team", "let's move the needle" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "let's execute", "engage the competitor now", "initiate the hostile takeover" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "strategic retreat, team", "initiating an immediate exit strategy", "we are pivoting to the exit" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "I'll defer to leadership", "I have no strong position on this" } },
			-- raw "please" is pre-rewritten by the lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "kindly action this at your earliest convenience", "I would appreciate your support" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "requesting urgent support", "I need additional resources here", "escalating for assistance" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "all systems are a go", "fully resourced and ready to execute", "ready to deliver" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are all stakeholders?", "can someone share their location?", "please advise on your current whereabouts" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "please follow my lead", "let's align and proceed together", "team, follow me" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "en route, ETA shortly", "on my way, will update you", "in transit to the site" } },
			-- raw "incoming" is pre-rewritten by the lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "heads up, competitors incoming", "hostile stakeholders approaching", "inbound, please prepare" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "welcome back to the team", "good to have you back online", "glad you could rejoin" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome aboard", "welcome to the team", "pleased to onboard you" } },
			-- raw "gotta go" is pre-rewritten by the lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "I have another meeting, signing off", "I must drop off, let's follow up", "my calendar requires my departure" } },
			-- "let's fight" gets uncontracted to "let us fight" by the lexicon.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "let's engage the competition", "time to execute our strategy", "let's win this quarter" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "what is the rationale?", "can you share the business case?", "what is the driver here?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "can you clarify the ask?", "what are the action items?", "what is the current status?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "what is the expected timeline?", "what is the ETA on this deliverable?", "when will this be completed?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who is the stakeholder?", "who owns this?", "can someone identify that party?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "do we have any availability?", "is anyone on the line?", "can any stakeholder join?" } },

			engageTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "engage", phrases = { "Excellent execution!", "A win for the quarter!" } },
			moneyTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "capital", phrases = { "Pending budget approval.", "Noted for the record." } },
			offlineTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "offline", phrases = { "Let's circle back." } },
			deadlineTail = { mode = "suffix", sentenceTypes = { imperative = true }, requiresCombatVerb = true, combatPattern = "at this time", phrases = { "Thanks in advance." } },
		},
	},
})
