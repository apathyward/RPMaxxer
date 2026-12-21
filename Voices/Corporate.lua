-- Corporate: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Board-meeting speak applied deadpan to a dungeon crawl: combat is
-- execution, loot is capital, a wipe is a missed quarterly target. Light: a few polite word
-- swaps and the occasional jargon tag. Heavy: dense buzzwords and passive-aggressive formality.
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
			light = { densityCap = 1000, randomFlavorChance = 0.2 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.35 },
		},
		disclaimer = "Corporate rewrites your message in buzzword-heavy business jargon as your main voice - urgent calls can get buried under the corporate speak, so check the preview before using it in a pinch. Layered on top of a race/class voice, it only adds formal leads/tails.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps. Plain interjections (yes/no/ok/
	-- thanks/sorry/wow) are deliberately NOT here; they are whole-remark intents only.
	-- ===================================================================
	semantics = {
		phrases = {
			{ "you all", { "all stakeholders", "the whole team" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "friend", "colleague" }, { "friends", "colleagues" },
			{ "enemy", { "competitor", "hostile stakeholder" } }, { "enemies", { "competitors", "hostile stakeholders" } },
			{ "gold", { "capital", "budget" } }, { "money", { "capital", "budget" } },
			{ "everyone", "every stakeholder" },
			{ "fast", "expeditiously" }, { "quickly", "expeditiously" },
			{ "kill", { "neutralize", "offboard" } },
			{ "go home", "return to headquarters" }, { "return home", "return to headquarters" }, { "going home", "returning to headquarters" },
			{ "home", "headquarters" },
			{ "tired", "at capacity" }, { "weary", "at capacity" },
			{ "problem", "challenge" }, { "problems", "challenges" },
			{ "plan", "roadmap" },
			{ "team", "cross-functional team" },
			{ "boss", "senior leadership" },
			{ "meeting", "sync" },
			{ "mission", "deliverable" }, { "quest", "deliverable" },
			{ "reward", "compensation package" },
			{ "dungeon", "project site" },
			{ "busy", "heads-down" },
			{ "idea", "value-add" },
			{ "hurry", "expedite" },
		},
	},

	-- ===================================================================
	-- SYNTAX -- heavy-only asides. Ordered so no rule re-matches its own output.
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a][Ww]e should%f[%A]", replace = "we should proactively", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e need to%f[%A]", replace = "we must align on the need to", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "it is my assessment that", minLevel = "heavy" },
		{ pattern = "%f[%a][Aa]fter that%f[%A]", replace = "going forward", minLevel = "heavy" },
		{ pattern = "%f[%a][Ll]ater%f[%A]", replace = "offline", minLevel = "heavy" },
		{ pattern = "%f[%a][Ss]oon%f[%A]", replace = "in the near term", minLevel = "heavy" },
		{ pattern = "%f[%a][Rr]ight now%f[%A]", replace = "at this juncture", minLevel = "heavy" },
		{ pattern = "%f[%a][Aa]s I said%f[%A]", replace = "per my last message", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies and sentence-type flavor.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "good to connect", "thanks for joining", "welcome to the sync", "glad you could make it" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "let's circle back soon", "thanks for your time", "signing off, let's touch base later", "I'll follow up offline" } },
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
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "let's pause for alignment", "please hold while I check", "one moment, circling back shortly" } },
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
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "kindly action this at your earliest convenience", "I would appreciate your support", "per my last message, please" } },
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

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "Quick question:", "Circling back:", "For alignment:", "Just to clarify:" } },
			questionTail = { mode = "suffix", sentenceTypes = { question = true }, phrases = { "Thoughts?", "Per my last message?", "Can we align?" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "Proposal:", "Going forward, let's align:", "Action item:" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "Please action this ASAP.", "Thanks in advance.", "By end of day." } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "Excellent synergy!", "A win for the quarter!", "Well within our KPIs!" } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Per my last message,", "Going forward,", "To circle back,", "At this juncture,", "For visibility," } },
		},
	},
})
