-- Detached Scholar: a personality voice, selectable instead of a race/class/form on any channel,
-- or layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Treats every situation as an experiment: clinical, academic,
-- emotionally detached. Observes rather than feels; never cruel, merely uninvolved.
-- Light: mild clinical phrasing and a few swaps. Heavy: dense academic asides and observations.
local _, ns = ...

-- Noun/verb collisions (fight, help, plan, ...) are swapped as nouns only after a determiner or
-- adjective, because phrases run before the verb table; bare uses fall through to the verbs.
local nounPhrases = {}
local function addNoun(from, fromPlural, to, toPlural, article)
	local dets = { "the", "this", "that", "my", "your", "our", "his", "her", "their", "some", "any", "no", "more", "another", "each", "every", "good", "great", "big", "hard", "tough", "long", "epic", "nice", "fine", "bad", "first", "last", "final", "next", "quick", "same", "whole" }
	for _, d in ipairs(dets) do
		nounPhrases[#nounPhrases + 1] = { d .. " " .. from, d .. " " .. to }
		if fromPlural then nounPhrases[#nounPhrases + 1] = { d .. " " .. fromPlural, d .. " " .. toPlural } end
	end
	nounPhrases[#nounPhrases + 1] = { "a " .. from, (article or "a") .. " " .. to }
	if fromPlural then
		for _, d in ipairs({ "these", "those", "many", "all", "two", "three", "few", "several", "of", "for", "with" }) do
			nounPhrases[#nounPhrases + 1] = { d .. " " .. fromPlural, d .. " " .. toPlural }
		end
	end
end
addNoun("fight", "fights", "engagement", "engagements", "an")
addNoun("help", nil, "assistance", nil)
addNoun("plan", "plans", "protocol", "protocols")
addNoun("drink", "drinks", "beverage", "beverages")
addNoun("attack", "attacks", "assault", "assaults", "an")
nounPhrases[#nounPhrases + 1] = { "for help", "for assistance" }
nounPhrases[#nounPhrases + 1] = { "need help", "need assistance" }
nounPhrases[#nounPhrases + 1] = { "a bad", "an unfavorable" }
nounPhrases[#nounPhrases + 1] = { "a problem", "an anomaly" }
nounPhrases[#nounPhrases + 1] = { "a friend", "an associate" }
nounPhrases[#nounPhrases + 1] = { "an enemy", "a hostile specimen" }
nounPhrases[#nounPhrases + 1] = { "a idea", "a hypothesis" }
nounPhrases[#nounPhrases + 1] = { "an idea", "a hypothesis" }
nounPhrases[#nounPhrases + 1] = { "a ideas", "hypotheses" }
nounPhrases[#nounPhrases + 1] = { "a weapon", "an armament" }
nounPhrases[#nounPhrases + 1] = { "a battle", "an engagement" }
nounPhrases[#nounPhrases + 1] = { "a monster", "a hostile specimen" }
nounPhrases[#nounPhrases + 1] = { "a mob", "a hostile specimen" }
nounPhrases[#nounPhrases + 1] = { "a quest", "an assignment" }
nounPhrases[#nounPhrases + 1] = { "a raid", "a large-scale trial" }
nounPhrases[#nounPhrases + 1] = { "a deep delve", "an experimental site" }
nounPhrases[#nounPhrases + 1] = { "the deep delve", "the experimental site" }
nounPhrases[#nounPhrases + 1] = { "a town", "a settlement" }
nounPhrases[#nounPhrases + 1] = { "a meal", "a ration" }
nounPhrases[#nounPhrases + 1] = { "a team", "a cohort" }
nounPhrases[#nounPhrases + 1] = { "food and drink", "sustenance and beverages" }

-- "tank" / the Lexicon's "shield-bearer" used as a verb ("I will tank the champion").
local auxes = { "will", "shall", "can", "could", "should", "would", "must", "to", "i", "we", "you", "they", "let", "gonna", "not" }
local objs = { "the", "it", "them", "this", "that", "these", "those", "him", "her", "my", "your", "our", "his", "their" }
for _, form in ipairs({ "shield-bearer", "tank" }) do
	for _, a in ipairs(auxes) do
		for _, o in ipairs(objs) do
			nounPhrases[#nounPhrases + 1] = { a .. " " .. form .. " " .. o, a .. " hold the aggression of " .. o }
		end
		nounPhrases[#nounPhrases + 1] = { a .. " " .. form, a .. " serve as the shield-bearer" }
	end
end

local baseSwaps = {
	{ "you all", { "all subjects present", "the full sample" } }, -- yall / y'all / you guys arrive here as "you all"
	{ "my name is", { "for the record, I am designated", "the researcher is designated", "I am recorded as" } },

	-- people
	{ "friend", "associate" }, { "friends", "associates" },
	{ "buddy", "associate" }, { "mate", "associate" }, { "dude", "associate" }, { "bro", "associate" },
	{ "guys", "colleagues" }, { "guy", "individual" }, { "person", "individual" }, { "people", "individuals" },
	{ "everyone", "all subjects" }, { "everybody", "all subjects" },
	{ "group", "cohort" }, { "band", "cohort" }, { "party", "cohort" }, { "team", "cohort" }, { "crew", "cohort" },
	{ "my guild", "my research institute" }, { "the guild", "the institute" }, { "guild", "institute" },

	-- opponents (the Lexicon pre-renames boss -> champion)
	{ "an enemy", "a hostile specimen" }, { "enemy", "hostile specimen" }, { "enemies", "hostile specimens" },
	{ "foe", "hostile specimen" }, { "foes", "hostile specimens" },
	{ "mob", "hostile specimen" }, { "mobs", "hostile specimens" },
	{ "monster", "hostile specimen" }, { "monsters", "hostile specimens" },
	{ "boss", "primary subject" }, { "bosses", "primary subjects" },
	{ "champion", "primary subject" }, { "champions", "primary subjects" },
	{ "death", "expiration" },

	-- things
	{ "gold", "currency" }, { "coin", "currency" }, { "coins", "units of currency" }, { "money", "currency" },
	{ "loot", "yield" }, { "spoils", "yield" }, { "treasure", "specimens" },
	{ "food", "sustenance" }, { "meal", "ration" }, { "meals", "rations" },
	{ "weapon", "armament" }, { "weapons", "armaments" },
	{ "armor", "protective equipment" },
	{ "battle", "engagement" }, { "battles", "engagements" }, { "fights", "engagements" },
	{ "town", "settlement" }, { "towns", "settlements" },
	{ "go home", "proceed to the residence" }, { "going home", "proceeding to the residence" },
	{ "went home", "proceeded to the residence" }, { "head home", "proceed to the residence" },
	{ "my home", "my residence" }, { "your home", "your residence" }, { "our home", "our residence" },
	{ "at home", "at the residence" },
	{ "idea", "hypothesis" }, { "ideas", "hypotheses" },
	{ "quest", "assignment" }, { "quests", "assignments" },
	{ "raid", "large-scale trial" }, { "raids", "large-scale trials" },
	{ "deep delve", "experimental site" },
	{ "problem", "anomaly" }, { "problems", "anomalies" },
	{ "plans", "protocols" },
	{ "the best", "the optimal" },

	-- states and attitudes
	{ "angry", "agitated" }, { "wrathful", "agitated" },
	{ "scared", "exhibiting fear response" }, { "afraid", "exhibiting fear response" },
	{ "happy", "in a favorable state" },
	{ "tired", "showing signs of fatigue" },
	{ "stupid", "statistically unwise" },
	{ "boring", "methodologically dull" },
	{ "quickly", "with minimal delay" },
	{ "dead", "expired" },

	-- reasoning
	{ "i think", "my hypothesis is" }, { "we think", "our hypothesis is" },
	{ "because of", "as a consequence of" }, { "because", "as a consequence of the fact that" },
	{ "run away", "withdraw" }, { "wait and see", "observe the outcome" },
	{ "wait for", "hold position for" }, { "i cannot wait", "i am eager" }, { "we cannot wait", "we are eager" },
	{ "look at", "observe" }, { "find out", "ascertain" }, { "figure out", "ascertain" },
	{ "give up", "abandon the attempt" },
	{ "maybe", "possibly" }, { "probably", "with moderate probability" }, { "always", "invariably" },
}

local function phrasesWith(base)
	local all = {}
	for _, p in ipairs(nounPhrases) do all[#all + 1] = p end
	for _, p in ipairs(base) do all[#all + 1] = p end
	return all
end

ns.RegisterVoiceV2({
	meta = {
		id = "detachedscholar",
		label = "Detached Scholar",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.05 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.1 },
		},
		disclaimer = "Detached Scholar rewrites your message in clinical, academic, emotionally detached language as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds analytical leads/tails and clinical punctuation.",
	},

	morphology = {},

	semantics = {
		phrases = phrasesWith(baseSwaps),

		modifiers = {
			good = "favorable", bad = "unfavorable", better = "more favorable", worse = "less favorable",
			worst = "least favorable", many = "numerous", big = "substantial", huge = "substantial",
			strong = "robust", weak = "deficient", easy = "trivial", important = "significant",
			dangerous = "hazardous", weird = "anomalous", crazy = "statistically irregular",
		},

		verbs = {
			{ root = "go", to = "proceed", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "proceeds", ing = "proceeding", ed = "proceeded" } },
			{ root = "kill", to = { light = "eliminate", heavy = "terminate" }, forms = { s = { light = "eliminates", heavy = "terminates" }, ing = { light = "eliminating", heavy = "terminating" }, ed = { light = "eliminated", heavy = "terminated" } } },
			{ root = "die", to = "expire", forms = { s = "expires", ing = "expiring", ed = "expired" } },
			{ root = "fight", to = "engage", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "engages", ing = "engaging", ed = "engaged" } },
			{ root = "attack", to = "assault", forms = { s = "assaults", ing = "assaulting", ed = "assaulted" } },
			{ root = "help", to = "assist", forms = { s = "assists", ing = "assisting", ed = "assisted" } },
			{ root = "heal", to = "restore", forms = { s = "restores", ing = "restoring", ed = "restored" } },
			{ root = "give", to = "provide", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "provides", ing = "providing", ed = "provided" } },
			{ root = "bring", to = "convey", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "conveys", ing = "conveying", ed = "conveyed" } },
			{ root = "want", to = "desire", forms = { s = "desires", ing = "desiring", ed = "desired" } },
			{ root = "think", to = "hypothesize", sourceForms = { s = "thinks", ing = "thinking", ed = "thought" }, forms = { s = "hypothesizes", ing = "hypothesizing", ed = "hypothesized" } },
			{ root = "try", to = "attempt", sourceForms = { s = "tries", ing = "trying", ed = "tried" }, forms = { s = "attempts", ing = "attempting", ed = "attempted" } },
			{ root = "start", to = "commence", forms = { s = "commences", ing = "commencing", ed = "commenced" } },
			{ root = "begin", to = "commence", sourceForms = { s = "begins", ing = "beginning", ed = "began" }, forms = { s = "commences", ing = "commencing", ed = "commenced" } },
			{ root = "finish", to = "conclude", forms = { s = "concludes", ing = "concluding", ed = "concluded" } },
			{ root = "stop", to = "cease", forms = { s = "ceases", ing = "ceasing", ed = "ceased" } },
			{ root = "buy", to = "purchase", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "purchases", ing = "purchasing", ed = "purchased" } },
			{ root = "sell", to = "divest", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "divests", ing = "divesting", ed = "divested" } },
			{ root = "eat", to = "consume", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "consumes", ing = "consuming", ed = "consumed" } },
			{ root = "drink", to = "consume", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "consumes", ing = "consuming", ed = "consumed" } },
			{ root = "tell", to = "inform", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = "informs", ing = "informing", ed = "informed" } },
			{ root = "wait", to = "remain stationary", forms = { s = "remains stationary", ing = "remaining stationary", ed = "remained stationary" } },
			{ root = "defeat", to = "overcome", forms = { s = "overcomes", ing = "overcoming", ed = "overcame" } },
			{ root = "protect", to = "safeguard", forms = { s = "safeguards", ing = "safeguarding", ed = "safeguarded" } },
		},

		-- Neighbor-checked: ambiguous words only change in the context that shows their reading.
		guards = {
			{ word = "need", to = "require", before = { "it", "that", "this", "the", "a", "an", "your", "my", "our", "some", "more", "you", "me", "us", "him", "her", "them", "assistance", "healing", "mending" } },
			{ word = "needs", to = "requires", before = { "it", "that", "this", "the", "a", "an", "your", "my", "our", "some", "more", "him", "her", "them", "assistance" } },
			{ word = "needed", to = "required", before = { "it", "that", "this", "the", "a", "an", "your", "my", "our", "some", "more", "him", "her", "them" } },
			{ word = "find", to = "locate", before = { "the", "a", "an", "my", "your", "his", "her", "their", "our", "it", "them", "him", "me", "us", "some", "any", "that", "this", "these", "those" } },
			{ word = "finds", to = "locates", before = { "the", "a", "an", "my", "your", "his", "her", "their", "it", "them", "some", "any" } },
			{ word = "found", to = "located", before = { "the", "a", "an", "my", "your", "his", "her", "their", "it", "them", "some", "any", "that", "this" } },
			{ word = "finding", to = "locating", before = { "the", "a", "an", "my", "your", "his", "her", "their", "it", "them", "some", "any" } },
			{ word = "take", to = "obtain", before = { "the", "it", "them", "that", "this", "these", "those", "my", "your", "his", "her", "their", "all" } },
			{ word = "took", to = "obtained", before = { "the", "it", "them", "that", "this", "my", "your", "his", "her", "their", "all" } },
			{ word = "run", to = "oversee", before = { "the", "this", "that" } },
			{ word = "yield", to = "harvest", after = { "i", "you", "we", "they", "will", "shall", "to", "can", "must", "should", "could", "would" } },
			{ word = "yields", to = "harvests", after = { "he", "she", "it" } },
		},
	},

	-- Heavy-only effects; each rule's output cannot re-match its own pattern.
	syntax = {
		{ pattern = "(%?)!+$", replace = "%1" },
		{ pattern = "([^%?!])!+$", replace = "%1." },
		{ pattern = "(%d%a?)%s+coins?%f[%A]", replace = "%1 units of currency" },
		{ pattern = "(%d%a?)%s+gold%f[%A]", replace = "%1 units of currency" },
		{ pattern = "%f[%a]very%f[%A]", replace = "markedly", minLevel = "heavy" },
		{ pattern = "%f[%a]Very%f[%A]", replace = "Markedly", minLevel = "heavy" },
		{ pattern = "%.$", replace = "; noted.", minLevel = "heavy", chance = 0.12 },
	},

	pragmatics = {
		cooldownMessages = 14,
		cooldownSeconds = 150,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "Greetings, colleague; observation begins", "Subject acknowledged; greetings", "Noted: you have arrived. Greetings", "Greetings; the session is now in progress" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "Observation concluded; farewell", "Session ended; we shall compare notes later", "Departure recorded; farewell, colleague", "Until the next trial" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "Good morning; conditions are acceptable", "Morning, colleague; the data await", "A favorable morning, per the observation" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "Good evening; the day's results are pending", "Evening, colleague; the notes are in order", "A pleasant evening, per the observation" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Good night; rest is a necessary variable", "Sleep well; the experiment resumes at dawn", "Night, colleague; recording ends" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice sees them, and "sup"/"wassup" to "how fare you" - list every raw
			-- and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "No anomalies to report; and you", "Conditions nominal; do you have new data", "Status: stable; and your own", "Nothing of note, per the observation; you", "Results pending; what have you recorded" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "A pleasure; a new subject of study", "Introduction logged; pleased to meet you", "Noted, with interest; a pleasure", "Pleasant, by any measure; a new colleague", "A favorable first observation" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "Functioning within normal parameters; and you", "Nominal, thank you; and you", "Stable, per my own observation; you", "No notable deviations; and yourself", "Within expected range; and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Confirmed", "Affirmative", "As hypothesized" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Acknowledged", "Noted; proceeding", "Protocol accepted" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Confirmed", "Affirmative; proceeding", "Without reservation" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "Negative", "The data say otherwise", "Hypothesis rejected" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "Your contribution is noted, with gratitude", "Gratitude, for the record", "Much appreciated; logged accordingly" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Noted, with thanks", "Thanks, colleague", "Gratitude recorded" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "An error on my part; noted for the record", "My apologies; the variable was mine", "Fault acknowledged; correction will follow" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "May the variables favor you", "Favorable outcomes to you, colleague", "Good luck; the odds are not zero" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "A curious result", "Remarkable; an outlier", "Fascinating; noted" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "An unfavorable result", "A regrettable data point", "Suboptimal; noted" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "An anomaly has appeared", "Unexpected; recalculating", "A complication, per the observation" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "*notes the humor, clinically*", "Amusing; recorded", "*a brief, measured exhalation*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "A favorable result", "Statistically pleasing", "Marginally impressive", "An acceptable outcome" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Caution advised; the variables are unstable", "Observe your surroundings, colleagues", "Risk elevated; proceed carefully" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "Observe: a subject is behind you", "Note the rear; a subject is behind you", "Behind you, per the observation" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Requesting restorative intervention", "Restorative intervention required; vitals are declining", "Subject requires restoration; at your convenience, though soon" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "Energy reserves depleted; a pause is required", "Arcane reserves at zero; recovery needed", "Reserves exhausted; the trial must pause" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "Researcher returned; observation resumes", "I am back; the session continues", "Absence concluded; resuming" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Brief interruption; I will return shortly", "Pausing observation; back momentarily", "A short recess; resuming shortly" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Pause the trial", "Hold the experiment; a variable requires attention", "One moment; recording" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Stepping away; the trial is paused", "A brief recess from the laboratory", "Away from the apparatus momentarily" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "A statistically pleasing result", "The outcome exceeded expectation", "Well executed; the data are favorable" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "You are welcome; no cost was incurred", "Acknowledged; no debt is recorded", "No anomaly; you are welcome" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "Insufficient data to answer", "The data are inconclusive; I do not know", "No hypothesis at present" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "My findings concur", "The data support your conclusion", "Consistent with my observation" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Inconclusive; further trials are warranted", "Plausible, though unverified", "The probability is non-zero" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "As hypothesized", "Naturally; it follows from the premise", "Self-evident, per the data" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "Statistically improbable", "That result is not plausible", "The data forbid it" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Is that verified?", "A curious claim; is it true?", "Confirmed, then?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Cease the trial", "Halt the procedure", "Terminate the current action" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "Proceed to the next phase", "Commence movement; time is a variable", "Advance; the schedule is fixed" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "Commencing the trial", "Begin the engagement", "Initiate the trial; target the subject" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "Aborting the experiment", "Abort; the variables are unfavorable", "Withdraw; the trial is compromised" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "The outcome is immaterial", "Of marginal consequence", "No preference recorded" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "If you would, colleague", "A request, for the record", "Cooperation is requested" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "Assistance required", "Requesting assistance; the variables exceed my capacity", "Support is required, colleagues" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Prepared; the apparatus is calibrated", "Calibration complete; all variables are set" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Your position is unrecorded; where are you?", "Where are the subjects?", "Location unknown; where is everyone?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me; the route is mapped", "Follow, and observe the path", "Proceed behind me, per the protocol" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "En route; arrival is imminent", "In transit, per the schedule", "On my way; the arrival time is brief" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "Hostile subjects approaching", "Observe: new subjects incoming", "A fresh trial approaches" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back; observation resumes", "Return noted; welcome back", "Welcome back, colleague; the data awaited you" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome; do not disturb the apparatus", "Welcome to the laboratory", "Welcome; your presence is logged" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "I must depart; the session ends", "Departure required; carry on without me", "I am needed elsewhere; recording ends" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "Let us begin the trial", "Commence the engagement", "To the trial; observe closely" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "What is the cause?", "What variable explains this?", "On what grounds?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What was observed?", "What is the anomaly?", "Please clarify the result" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "What is the estimated duration?", "How long, per the schedule?", "How long will the trial run?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who is the subject?", "Identify the subject", "Who is that, for the record?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Are there any subjects present?", "Is anyone recording?", "Any colleague in range?" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "For the record:", "A query:" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "A proposed protocol:", "Hypothesis:" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "and record the result.", "per the protocol." } },
			-- Context-triggered: only when the line already talks about an engagement.
			engageNote = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true, imperative = true }, requiresCombatVerb = true, combatPattern = "engage", phrases = { "the sample size is small.", "results are preliminary." } },
			hypothesisNote = { mode = "prefix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "hypothes", phrases = { "Noted:", "For the record," } },
		},
	},
})
