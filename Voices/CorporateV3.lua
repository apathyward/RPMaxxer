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
-- everyday words the light level leaves plain; heavy swaps them for the business term
local HEAVY_ONLY = {}
for w in ("friend friends buddy pal mate enemy enemies monster monsters mob mobs boss bosses people team teams guys "
	.. "gold money treasure price prices town tavern sword battle war food weapon weapons city road dungeon problem problems "
	.. "idea ideas potion bag reward rewards spoils help attack drink meal home break hurry village stuff mistake"):gmatch("%S+") do
	HEAVY_ONLY[w] = true
end
-- light keeps only swaps whose target is a charter-style jargon term; everything else is heavy-only
local LIGHT_KEEP = { "stakeholder", "compensation", "sync", "align", "engagement", "deliverable", "action item", "going forward", "bandwidth", "task force", "colleague" }
local function heavyOnlyPhrases(t)
	for i, p in ipairs(t) do
		if type(p[2]) == "string" then
			local keep = false
			for _, k in ipairs(LIGHT_KEEP) do
				if p[2]:find(k, 1, true) then keep = true end
			end
			if not keep then t[i] = { p[1], { light = p[1], heavy = p[2] } } end
		end
	end
	return t
end

local def = {
	meta = {
		id = "corporate",
		label = "Corporate",
		kind = "personality",
		register = "formal",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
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
			{ root = "wait", to = "pause", regular = true, forms = { s = "pauses", ing = "pausing", ed = "paused" } },
			{ root = "stay", to = "remain", regular = true, forms = { s = "remains", ing = "remaining", ed = "remained" } },
			{ root = "escape", to = "exit", regular = true, forms = { s = "exits", ing = "exiting", ed = "exited" } },
			{ root = "send", to = "dispatch", sourceForms = { s = "sends", ing = "sending", ed = "sent" }, forms = { s = "dispatches", ing = "dispatching", ed = "dispatched" } },
			{ root = "carry", to = "shoulder", sourceForms = { s = "carries", ing = "carrying", ed = "carried" }, forms = { s = "shoulders", ing = "shouldering", ed = "shouldered" } },
			{ root = "say", to = "state", sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = "states", ing = "stating", ed = "stated" } },
			{ root = "tell", to = "inform", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = "informs", ing = "informing", ed = "informed" } },
			{ root = "see", to = "observe", sourceForms = { s = "sees", ing = "seeing", ed = "seed" }, forms = { s = "observes", ing = "observing", ed = "observed" } },
			{ root = "lose", to = "forfeit", sourceForms = { s = "loses", ing = "losing", ed = "losed" }, forms = { s = "forfeits", ing = "forfeiting", ed = "forfeited" } },

			-- combat
			{ root = "kill", to = { light = "neutralize", heavy = "eliminate" }, regular = true, forms = { s = { light = "neutralizes", heavy = "eliminates" }, ing = { light = "neutralizing", heavy = "eliminating" }, ed = { light = "neutralized", heavy = "eliminated" } } },
			{ root = "slay", to = "neutralize", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "neutralizes", ing = "neutralizing", ed = "neutralized" } },
			{ root = "destroy", to = "dismantle", regular = true, forms = { s = "dismantles", ing = "dismantling", ed = "dismantled" } },
			{ root = "fight", to = "engage", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "engages", ing = "engaging", ed = "engaged" } },
			{ root = "attack", to = "engage", regular = true, forms = { s = "engages", ing = "engaging", ed = "engaged" } },
			{ root = "die", to = "expire", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "expires", ing = "expiring", ed = "expired" } },
			{ root = "protect", to = "safeguard", regular = true },
			{ root = "defend", to = "safeguard", regular = true },

			-- help / support
			{ root = "help", to = "assist", regular = true },
			{ root = "revive", to = "reactivate", regular = true, forms = { s = "reactivates", ing = "reactivating", ed = "reactivated" } },
			{ root = "rescue", to = "extract", regular = true },
			{ root = "give", to = "provide", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "provides", ing = "providing", ed = "provided" } },
			{ root = "find", to = "locate", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "locates", ing = "locating", ed = "located" } },

			-- wants and trade
			{ root = "need", to = "require", regular = true },
			{ root = "want", to = "desire", regular = true, forms = { s = "desires", ing = "desiring", ed = "desired" } },
			{ root = "use", to = "leverage", sourceForms = { s = "uses", ing = "using", ed = "useded" }, forms = { s = "leverages", ing = "leveraging", ed = "leveraged" } }, -- "used" lives in guards so "used to" survives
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
			big = "substantial", large = "sizable", huge = "significant", small = "modest", tiny = "minimal",
			afraid = "apprehensive", new = "net-new", worse = "more suboptimal", worst = "most suboptimal",
			stronger = "more robust", weaker = "less resourced", alive = "operational", perfect = "optimal",
			terrible = "subpar", awful = "substandard", horrible = "substandard", boring = "low-engagement",
			crazy = "unprecedented", impossible = "infeasible", annoying = "high-friction", empty = "depleted",
			late = "behind schedule", lazy = "low-output",
		},

		phrases = heavyOnlyPhrases({
			{ "reward", { light = "reward", heavy = "incentive" } },
			{ "ty all", { light = "thanks all", heavy = "thank you, all" } },
			{ "thanks", { light = "thanks", heavy = "thank you for your time" } },
			{ "mana", { light = "mana", heavy = "bandwidth" } },
			{ "i cannot make it", { light = "i cannot make it", heavy = "I do not have the bandwidth for it" } },
			{ "repeat that", { light = "repeat that", heavy = "circle back on that" } },
			{ "show me the way", { light = "show me the way", heavy = "align me on the path" } },
			{ "nobody", { light = "no stakeholder", heavy = "no stakeholder" } },
			{ "anyone", { light = "any stakeholder", heavy = "any stakeholder" } },
			{ "merchant", { light = "vendor stakeholder", heavy = "vendor stakeholder" } },
			{ "be right back", { light = "be right back", heavy = "circle back shortly" } },
			{ "thanks for the help", { light = "thanks for the help", heavy = "thanks for your engagement" } },
			{ "gold", { light = "compensation", heavy = "compensation" } },
			{ "coin", { light = "compensation", heavy = "compensation" } },
			{ "inn", { light = "offsite venue", heavy = "offsite venue" } },
			{ "you all", { "all stakeholders", "the whole team" } }, -- yall / y'all / you guys arrive here as "you all"

			-- people
			{ "friend", { "colleague", "stakeholder" } }, { "friends", { "colleagues", "stakeholders" } },
			{ "dear friend", "valued colleague" }, { "buddy", "colleague" }, { "pal", "colleague" }, { "mate", "colleague" },
			{ "teammate", "colleague" }, { "teammates", "colleagues" }, { "ally", "partner" }, { "an ally", "a partner" }, { "allies", "partners" },
			-- enemies: see the champion block below
			{ "monster", "adversary" }, { "monsters", "adversaries" }, { "a monster", "an adversary" },
			{ "mob", "adversary" }, { "mobs", "adversaries" },
			{ "everyone", "every stakeholder" }, { "everybody", "every stakeholder" }, { "people", "personnel" },
			{ "team", "cross-functional team" }, { "teams", "cross-functional teams" },
			-- the shared Lexicon renders group as "band"
			{ "group", "task force" }, { "groups", "task forces" }, { "band", "task force" }, { "bands", "task forces" },
			{ "a band", "a task force" }, { "party", "task force" }, { "guild", "organization" }, { "the guild", "the organization" },
			{ "my guild", "my organization" },
			-- the shared Lexicon renders a boss as "champion" and a tank as "shield-bearer"
			{ "champion", { light = "champion", heavy = "senior stakeholder" } }, { "champions", { light = "champions", heavy = "senior stakeholders" } }, { "a champion", { light = "a champion", heavy = "a senior stakeholder" } },
			{ "the call forth", "the mobilization" }, { "very well", "understood" }, { "check out", "have a look at" }, { "see you", { light = "see you", heavy = "see you" } },
			{ "march to war", { light = "march to war", heavy = "march to war" } }, { "happy birthday", { light = "happy birthday", heavy = "happy birthday" } },
			{ "pull on", "kick off the engagement on" }, { "pulled that", "kicked off that engagement" }, { "the next pack", "the next engagement" }, { "you guys", { light = "you guys", heavy = "all stakeholders" } }, { "guys", { light = "guys", heavy = "stakeholders" } },
			{ "next time", "going forward" }, { "pm me", "sync with me offline" }, { "whisper me", "sync with me offline" },
			{ "from here on", "going forward" }, { "talk later", "sync offline" }, { "the pull", "the kickoff" },
			{ "enemy", { light = "enemy", heavy = "competing stakeholder" } }, { "enemies", { light = "enemies", heavy = "competing stakeholders" } }, { "an enemy", { light = "an enemy", heavy = "a competing stakeholder" } },
			{ "boss", "senior leadership" }, { "bosses", "senior leaders" }, { "a boss", "a senior executive" },
			{ "shield-bearer", "frontline resource" }, { "shield-bearers", "frontline resources" }, { "a shield-bearer", "a frontline resource" },
			{ "healer", "recovery specialist" }, { "healers", "recovery specialists" }, { "a healer", "a recovery specialist" },
			{ "mender", "recovery specialist" }, { "menders", "recovery specialists" }, { "a mender", "a recovery specialist" },
			{ "leader", "executive sponsor" }, { "leaders", "executive sponsors" },
			{ "traitor", "disengaged stakeholder" }, { "coward", "risk-averse stakeholder" }, { "thief", "compliance risk" },

			-- money and loot (the Lexicon renders gold as "coin" and loot as "spoils")
			{ "gold", "capital" }, { "coin", "capital" }, { "coins", "capital" }, { "gold coins", "capital" },
			{ "money", "capital" }, { "treasure", "assets" },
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

			-- more people and places
			{ "warband", "organization" }, { "warbands", "organizations" }, { "a warband", "an organization" },
			{ "companion", "direct report" }, { "companions", "direct reports" }, { "a companion", "a direct report" },
			{ "steed", "company vehicle" }, { "steeds", "company vehicles" }, { "a steed", "a company vehicle" },
			{ "mount", "company vehicle" }, { "mounts", "company vehicles" }, { "a mount", "a company vehicle" },
			{ "youngling", "junior associate" }, { "younglings", "junior associates" }, { "a youngling", "a junior associate" },
			{ "kid", "junior associate" }, { "kids", "junior associates" }, { "a kid", "a junior associate" },
			{ "the man", "the individual" }, { "a man", "an individual" }, { "that man", "that individual" }, { "this man", "this individual" },
			{ "old man", "senior individual" }, { "young man", "junior individual" }, { "men", "individuals" },
			{ "woman", "individual" }, { "women", "individuals" }, { "a woman", "an individual" },
			{ "player", "participant" }, { "players", "participants" }, { "a player", "a participant" },
			{ "king", "CEO" }, { "kings", "CEOs" }, { "the king", "the CEO" }, { "queen", "CEO" }, { "the queen", "the CEO" },
			{ "road", "thoroughfare" }, { "roads", "thoroughfares" }, { "the road ahead", "the path forward" }, { "on the road", "in transit" },
			{ "a drink", "a refreshment" }, { "armor", "protective equipment" }, { "my armor", "my protective equipment" }, { "your armor", "your protective equipment" },
			{ "gear", "equipment" }, { "old gear", "legacy equipment" },
			{ "tonight", "this evening" }, { "at night", "after hours" }, { "last night", "yesterday evening" },
			{ "all night", "around the clock" }, { "all day", "around the clock" }, { "every day", "on a daily basis" }, { "each day", "on a daily basis" },
			{ "one day", "at some point" }, { "next day", "following business day" }, { "the next day", "the following business day" },
			{ "a win", "a quick win" }, { "a trade", "a transaction" }, { "a deal", "an agreement" }, { "a heal", "a recovery action" },
			{ "the heal", "the recovery action" }, { "my heals", "my recovery actions" }, { "your heals", "your recovery actions" },
			{ "the attack", "the offensive" }, { "an attack", "an offensive" }, { "the start", "the kickoff" }, { "at the start", "at kickoff" }, { "a start", "a kickoff" },

			-- verbs that need a particle or object to read naturally
			{ "come back", "return" }, { "came back", "returned" }, { "coming back", "returning" }, { "comes back", "returns" },
			{ "get back", "return" }, { "got back", "returned" }, { "getting back", "returning" }, { "gets back", "returns" },
			{ "go back", "return" }, { "went back", "returned" }, { "going back", "returning" }, { "goes back", "returns" },
			{ "come on", "let us proceed" }, { "go ahead", "proceed" }, { "go ahead and", "proceed to" }, { "come up with", "develop" }, { "came up with", "developed" }, { "coming up with", "developing" },
			{ "come from", "originate from" }, { "came from", "originated from" }, { "comes from", "originates from" }, { "coming from", "originating from" },
			{ "go away", "disengage" }, { "wait up", "pause" }, { "fall back", "reposition" }, { "falling back", "repositioning" },
			{ "run out of", "exhaust the supply of" }, { "ran out of", "exhausted the supply of" }, { "running out of", "exhausting the supply of" }, { "runs out of", "exhausts the supply of" },
			{ "hurry up", "accelerate the timeline" }, { "hurried", "expedited" }, { "hurrying", "expediting" }, { "hurries", "expedites" }, { "in a hurry", "on a tight timeline" },
			{ "make sure", "ensure" }, { "made sure", "ensured" }, { "making sure", "ensuring" }, { "makes sure", "ensures" },
			{ "make money", "generate revenue" }, { "make coin", "generate revenue" }, { "made money", "generated revenue" }, { "made coin", "generated revenue" },
			{ "make a deal", "close a deal" }, { "made a deal", "closed a deal" },
			{ "think about", "evaluate" }, { "thinking about", "evaluating" }, { "thought about", "evaluated" }, { "thinks about", "evaluates" }, { "think so", "believe so" },
			{ "an easy", "a low-effort" }, { "an important", "a mission-critical" }, { "an empty", "a depleted" },
			{ "an annoying", "a high-friction" }, { "an awful", "a substandard" }, { "an horrible", "a substandard" },
			{ "let me know", "keep me posted" }, { "let us know", "keep us posted" }, { "see if", "verify whether" }, { "see whether", "verify whether" },
			{ "tell the truth", "be transparent" }, { "told the truth", "was transparent" },
			{ "ask about", "follow up on" }, { "asked about", "followed up on" }, { "asking about", "following up on" },
			{ "bring me", "supply me" }, { "brought me", "supplied me" }, { "bring us", "supply us" }, { "brought us", "supplied us" },
			{ "leave the", "vacate the" }, { "left the", "vacated the" }, { "leaving the", "vacating the" }, { "leaves the", "vacates the" },
			{ "leave it", "table it" }, { "leave them", "deprioritize them" }, { "leave him", "deprioritize him" }, { "leave her", "deprioritize her" },
			{ "stay here", "remain on site" }, { "join in", "participate" },
			{ "take me", "transport me" }, { "take us", "transport us" },
			{ "take care of", "handle" }, { "took care of", "handled" }, { "taking care of", "handling" }, { "takes care of", "handles" },
			{ "take out", "neutralize" }, { "took out", "neutralized" }, { "taking out", "neutralizing" }, { "takes out", "neutralizes" },
			{ "take over", "assume ownership of" }, { "took over", "assumed ownership of" }, { "taking over", "assuming ownership of" },
			{ "take a look", "conduct a review" }, { "took a look", "conducted a review" },
			{ "take damage", "sustain damage" }, { "took damage", "sustained damage" }, { "taking damage", "sustaining damage" }, { "takes damage", "sustains damage" },
			{ "look at", "review" }, { "looked at", "reviewed" }, { "looking at", "reviewing" }, { "looks at", "reviews" },
			{ "look for", "seek" }, { "looked for", "sought" }, { "looking for", "seeking" }, { "looks for", "seeks" },
			{ "looks like", "appears to be" }, { "look like", "appear to be" }, { "looked like", "appeared to be" },
			{ "call out", "flag" }, { "called out", "flagged" }, { "calling out", "flagging" }, { "call off", "cancel" }, { "called off", "canceled" },
			{ "call for help", "escalate for support" }, { "called for help", "escalated for support" }, { "call for", "request" }, { "called for", "requested" },
			{ "talk to", "connect with" }, { "talked to", "connected with" }, { "talking to", "connecting with" }, { "talks to", "connects with" },
			{ "talk with", "connect with" }, { "talk about", "discuss" }, { "talked about", "discussed" }, { "talking about", "discussing" }, { "talks about", "discusses" },
			{ "meet the", "connect with the" }, { "met with", "synced with" }, { "meet with", "sync with" },
			{ "pay for", "fund" }, { "paid for", "funded" }, { "paying for", "funding" }, { "pay me", "remunerate me" }, { "paid me", "remunerated me" },
			{ "go to sleep", "go offline" }, { "going to sleep", "going offline" }, { "went to sleep", "went offline" }, { "need sleep", "require downtime" },
			{ "some sleep", "some downtime" }, { "more sleep", "more downtime" }, { "sleep", "recharge" }, { "slept", "recharged" },
			{ "mount up", "mobilize" },

			-- smalltalk words used mid-sentence
			{ "maybe", "potentially" }, { "perhaps", "potentially" }, { "tbh", "to be candid" }, { "imo", "in my assessment" },
			{ "by the ancestors", "remarkably" },
		}),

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

			-- words that are also nouns/adjectives, so they only swap next to a verb-like neighbour
			{ word = "used", to = "leveraged", notBefore = { "to" } },
			{ word = "get", to = "obtain", before = { "the", "some", "more", "all", "those", "these", "my", "your", "their", "our" } },
			{ word = "got", to = "obtained", before = { "the", "some", "more", "all", "those", "these", "my", "your", "their", "our" } },
			{ word = "gets", to = "obtains", before = { "the", "some", "more", "all", "those", "these", "my", "your", "their", "our" } },
			{ word = "saw", to = "observed", after = { "i", "we", "you", "he", "she", "they", "who" } },
			{ word = "lost", to = "forfeited", before = { "the", "a", "my", "our", "your", "his", "her", "their", "all", "this", "that", "it", "them", "him", "another", "every" } },
			{ word = "win", to = "secure", after = { "to", "will", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "may", "might", "gonna" } },
			{ word = "won", to = "secured", after = { "i", "we", "you", "they", "he", "she", "have", "has", "had", "who", "already" } },
			{ word = "winning", to = "securing", after = { "are", "is", "was", "were", "keep", "keeps", "be", "been", "am" } },
			{ word = "trade", to = "exchange", after = { "to", "will", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "gonna" } },
			{ word = "traded", to = "exchanged", after = { "i", "we", "you", "they", "he", "she", "have", "has", "had" } },
			{ word = "trading", to = "exchanging", after = { "are", "is", "was", "were", "be", "been", "am", "keep" } },
			{ word = "cast", to = "deploy", before = { "a", "an", "the", "my", "your", "this", "that", "some", "it", "them", "heals", "spells" } },
			{ word = "casts", to = "deploys", before = { "a", "an", "the", "my", "your", "this", "that", "some", "it", "them" } },
			{ word = "casting", to = "deploying", before = { "a", "an", "the", "my", "your", "this", "that", "some", "it", "them" } },
			{ word = "stop", to = "halt", before = { "the", "it", "that", "this", "them", "him", "her", "me", "us", "you", "all", "casting", "attacking", "running", "and", "now", "here", "doing", "talking" } },
			{ word = "stopped", to = "halted", before = { "the", "it", "that", "this", "them", "him", "her", "me", "us", "you", "all", "casting", "attacking", "running", "and", "because", "when" } },
			{ word = "stopping", to = "halting", before = { "the", "it", "that", "this", "them", "him", "her", "me", "us", "you", "all" } },
			{ word = "watch", to = "monitor", before = { "the", "this", "that", "my", "your", "him", "her", "them", "us", "me", "it", "for", "how" } },
			{ word = "watches", to = "monitors", before = { "the", "this", "that", "my", "your", "him", "her", "them", "us", "me", "it" } },
			{ word = "watched", to = "monitored", before = { "the", "this", "that", "my", "your", "him", "her", "them", "us", "me", "it" } },
			{ word = "watching", to = "monitoring", before = { "the", "this", "that", "my", "your", "him", "her", "them", "us", "me", "it", "for" } },
			{ word = "call", to = "contact", before = { "me", "us", "him", "her", "them", "you", "my", "your", "our", "his", "their", "the", "all" } },
			{ word = "calls", to = "contacts", before = { "me", "us", "him", "her", "them", "you", "my", "your", "our", "his", "their", "the", "all" } },
			{ word = "called", to = "contacted", after = { "i", "we", "you", "he", "she", "they" }, before = { "me", "us", "him", "her", "them", "you", "my", "your", "our", "his", "their", "the", "all" } },
			{ word = "calling", to = "contacting", before = { "me", "us", "him", "her", "them", "you", "my", "your", "our", "his", "their", "the", "all" } },
			{ word = "invite", to = "onboard", before = { "me", "us", "him", "her", "them", "you", "the", "everyone", "all", "more" } },
			{ word = "invites", to = "onboards", before = { "me", "us", "him", "her", "them", "you", "the", "everyone", "all", "more" } },
			{ word = "invited", to = "onboarded", before = { "me", "us", "him", "her", "them", "you", "the", "everyone", "all", "more" } },
			{ word = "inviting", to = "onboarding", before = { "me", "us", "him", "her", "them", "you", "the", "everyone", "all", "more" } },
			{ word = "met", to = "synced with", after = { "i", "we", "you", "they", "he", "she", "have", "has", "had" }, notBefore = { "with" } },
			{ word = "hard", to = "challenging", after = { "is", "are", "was", "were", "be", "so", "too", "very", "really", "pretty", "a", "that", "this", "quite", "not" }, notBefore = { "at", "on", "and", "enough" } },
			{ word = "old", to = "legacy", before = { "one", "ones", "system", "systems", "version", "plan", "plans", "process", "method", "methods", "ways", "guard", "tools", "data" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- heavy-only asides. Ordered so no rule re-matches its own output.
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a]([Ii]) think so%f[%A]", replace = "%1 believe so", minLevel = "heavy" },
		{ pattern = "^[Aa]ye([,%.!])", replace = "Confirmed%1" },
		{ pattern = "^[Nn]o,", replace = "Negative," },
		{ pattern = "^[Nn]ope,", replace = "Negative," },
		{ pattern = "^[Vv]ery well,", replace = "Noted," },
		{ pattern = "^[Mm]y apologies,", replace = "Apologies for the oversight," },
		{ pattern = "%f[%a][Ww]e should%f[%A]", replace = "we should proactively", minLevel = "heavy" },
		{ pattern = "%f[%a][Aa]fter that%f[%A]", replace = "subsequently", minLevel = "heavy" },
		{ pattern = "%f[%a][Ll]ater%f[%A]", replace = "offline", minLevel = "heavy" },
		{ pattern = "%f[%a]soon%f[%A]", replace = "in the near term" },
		{ pattern = "%f[%a][Rr]ight now%f[%A]", replace = "at this juncture", minLevel = "heavy" },
		{ pattern = "(%a)%s+now([%.!?,])", replace = "%1 immediately%2", sentenceType = "imperative" },
		{ pattern = "%f[%a][Aa]s I said%f[%A]", replace = "per my last message", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies and sentence-type flavor.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "Good to connect", "Hello, team", "Glad you could make it", "Welcome to the sync", "Hello, and welcome", "Pleased to connect", "Good to see you", "Hello, colleague", "A pleasure to connect", "Greetings, team", "Hello, everyone", "Good to have you here" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "Thanks for your time", "I'll follow up offline", "Signing off for now", "Let's reconvene soon", "Until next time, team", "Talk soon", "Best regards", "We'll be in touch", "Have a productive day", "Farewell, colleague", "Let's connect again soon", "Take care, team" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "Good morning, team", "Good morning, let's make today count", "Morning, all stakeholders", "Good morning, colleagues", "A productive morning to you", "Good morning, and welcome to the day's agenda", "Good morning, let's get started", "Good morning, I trust you are well", "Morning, team; ready when you are", "Good morning, everyone", "Good morning, let's align on priorities" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "Good evening, team", "Good afternoon, let's keep the momentum", "Good evening, end of day is near", "Good afternoon, colleagues", "Good evening, I trust the day went well", "Good afternoon, team; let's stay aligned", "Good evening, everyone", "A productive afternoon to you", "Good evening, and thank you for your time", "Good afternoon, let's continue", "Good evening, colleagues" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Good night, signing off for the day", "Good night, let's reconvene in the morning", "End of day; good night", "Good night, team", "Good night, and thank you for today", "Good night, rest well", "Good night, see you in the morning", "Good night, colleagues", "Signing off; good night", "Good night, great work today" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- and "sup"/"wassup" to "how fare you" before this voice sees them.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "any updates on your end", "what's the status", "let's get a quick sync", "any blockers on your side", "how are things tracking" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "a pleasure to connect", "looking forward to synergy", "great to put a face to the name", "excited to partner with you", "a pleasure to onboard you" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "performing at capacity, and you", "bandwidth is limited, but morale is strong", "tracking well against targets", "all KPIs are green, thanks", "busy but aligned, and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Confirmed", "Affirmative", "Agreed, let's proceed", "Yes, that works", "Yes, absolutely", "Correct", "That is correct", "Yes, I concur", "Approved", "Yes, that is right", "Yes, we are aligned" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "noted", "understood, proceeding", "acknowledged", "understood", "agreed, proceeding", "that works for me", "sounds good", "very good", "fine by me", "received, thank you" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "happy to action that", "consider it done", "absolutely, will do", "certainly", "of course", "gladly", "will do", "by all means", "happy to help" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "Unfortunately, that is a no-go", "I must respectfully decline", "That is out of scope", "No, I do not concur", "No, that will not work", "I'm afraid not", "Respectfully, no", "I cannot support that", "No, that is not the case", "I see it differently", "That does not align with my view" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks", "thank you very much", "thank you so much", "thanks a lot", "thanks so much" }, phrases = { "Thank you for your contribution", "Much appreciated, team", "Sincerely appreciated", "Thank you for your support", "Many thanks for your effort", "I am grateful for your help", "Thank you for your time", "Your support is appreciated", "Thank you, colleague", "Thank you for the assistance", "We appreciate your partnership" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Appreciated", "Thanks for your support", "Thanks, team", "Thanks, colleague", "Much appreciated", "Thanks for the help", "Thanks for your input", "Thank you", "Thanks for your effort", "Thanks, I appreciate it", "Thanks for the assist" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the lexicon to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "Apologies", "I take accountability", "Lessons learned", "My apologies", "Noted, my apologies", "I regret the error", "Sincere apologies", "My mistake" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "good fortune and good fighting", "good fortune, and may your blades stay sharp" }, phrases = { "Best of luck with the deliverable", "Wishing you a strong quarter", "Good luck, team", "Best of luck", "Wishing you every success", "Good luck with the launch", "All the best", "I'm confident you'll deliver", "Best wishes for a strong result", "Wishing you a successful outcome" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "gz", "grats", "gratz" }, phrases = { "Congratulations, team", "Congratulations on the result", "Well deserved; congratulations", "Congratulations on a strong outcome", "Congratulations, colleague", "A well-earned success; congratulations", "Congratulations on the milestone", "Excellent result; congratulations", "Congratulations, a job well done", "Hearty congratulations", "Congratulations on the achievement" } },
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
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "excellent execution, team", "strong performance all around", "that is a win for the quarter", "deliverable achieved, well done", "well done, team", "great work, everyone", "strong result, congratulations", "excellent work, colleague", "a job well done", "impressive effort" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Happy to support", "All part of the service", "Glad to add value", "You're welcome", "My pleasure", "Glad I could help", "Happy to assist", "Anytime", "No trouble at all", "Always glad to help", "Pleased to support", "Glad to be of service" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I'll need to circle back on that", "that is outside my bandwidth", "let me take that as an action item" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Fully aligned", "I echo that sentiment", "We are in alignment", "I agree", "I concur", "I share that view", "Agreed, well said", "I am in full agreement", "That is also my view", "I second that", "Likewise" } },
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
			deadlineTail = { mode = "suffix", sentenceTypes = { imperative = true }, requiresCombatVerb = true, combatPattern = "immediately", phrases = { "Thanks in advance." } },
		},
	},
}

-- Light stays plain except for "use" -> "leverage"; every other verb/modifier swap is heavy-only.
for _, v in ipairs(def.semantics.verbs) do
	if v.root == "kill" then
		v.to = { light = "kill", heavy = "eliminate" }
		v.forms = { s = { light = "kills", heavy = "eliminates" }, ing = { light = "killing", heavy = "eliminating" }, ed = { light = "killed", heavy = "eliminated" } }
	elseif v.root ~= "use" and type(v.to) == "string" then
		local src = v.sourceForms
		if v.forms and src then
			for _, k in ipairs({ "s", "ing", "ed" }) do
				if type(v.forms[k]) == "string" then v.forms[k] = { light = src[k], heavy = v.forms[k] } end
			end
		end
		v.to = { light = v.root, heavy = v.to }
		if v.forms and not src then v.forms = nil end
	end
end
for w, to in pairs(def.semantics.modifiers) do
	if type(to) == "string" then def.semantics.modifiers[w] = { light = w, heavy = to } end
end

-- heavy-only closers on longer plain statements; each fires at a modest chance so none dominates
local LONG = string.rep("[^\1]", 40) .. string.rep("[^\1]?", 20) -- 40-60 chars with no stashed phrase, so tails never pile onto long or canned lines
for _, tail in ipairs({ { "Let's circle back.", 0.3 }, { "Let's log an action item.", 0.25 }, { "Let's touch base.", 0.25 } }) do
	def.syntax[#def.syntax + 1] = { pattern = "^(" .. LONG .. "[%a%d])%.$", replace = "%1. " .. tail[1], minLevel = "heavy", sentenceType = "statement", chance = tail[2], unless = "[Ll]et's " }
	def.syntax[#def.syntax + 1] = { pattern = "^(" .. LONG .. "[%a%d])$", replace = "%1; " .. tail[1]:lower(), minLevel = "heavy", sentenceType = "statement", chance = tail[2], unless = "[Ll]et's " }
end

-- "help me kill X" must not become "assist me neutralize X": generate "help <pron> <verb>" frames
-- that carry the gerund so the sentence stays grammatical.
local helpVerbs = {
	{ "kill", { light = "neutralizing", heavy = "eliminating" } }, { "fight", "engaging" }, { "defeat", "outperforming" },
	{ "find", "locating" }, { "get", "obtaining" }, { "take", "taking" }, { "carry", "shouldering" }, { "clear", "clearing" },
	{ "win", "securing" }, { "save", "preserving" }, { "escape", "exiting" }, { "gather", "sourcing" }, { "move", "moving" },
	{ "beat", "outperforming" }, { "protect", "safeguarding" }, { "defend", "safeguarding" }, { "finish", "concluding" },
	{ "check", "validating" }, { "do", "executing" }, { "stop", "halting" }, { "reach", "reaching" }, { "fix", "remediating" },
	{ "build", "building" }, { "complete", "completing" }, { "survive", "surviving" }, { "hold", "holding" }, { "run", "running" },
}
for _, pron in ipairs({ "me", "us", "him", "her", "them", "you" }) do
	for _, hv in ipairs(helpVerbs) do
		local to
		if type(hv[2]) == "table" then
			to = { light = "help " .. pron .. " " .. hv[1], heavy = "assist " .. pron .. " in " .. hv[2].heavy }
		else
			to = { light = "help " .. pron .. " " .. hv[1], heavy = "assist " .. pron .. " in " .. hv[2] }
		end
		def.semantics.phrases[#def.semantics.phrases + 1] = { "help " .. pron .. " " .. hv[1], to }
	end
end

ns.RegisterVoiceV2(def)
