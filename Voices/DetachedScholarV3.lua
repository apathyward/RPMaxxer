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
	local dets = { "the", "this", "that", "my", "your", "our", "his", "her", "their", "some", "any", "no", "more", "another", "each", "every", "good", "great", "big", "hard", "tough", "long", "epic", "nice", "fine", "bad", "first", "last", "final", "next", "quick", "same", "whole", "easy", "simple", "mighty", "small", "brutal", "clean", "lucky", "huge" }
	for _, d in ipairs(dets) do
		nounPhrases[#nounPhrases + 1] = { d .. " " .. from, d .. " " .. to }
		if fromPlural then nounPhrases[#nounPhrases + 1] = { d .. " " .. fromPlural, d .. " " .. toPlural } end
	end
	nounPhrases[#nounPhrases + 1] = { "a " .. from, (article or "a") .. " " .. to }
	nounPhrases[#nounPhrases + 1] = { "an simple " .. from, "a trivial " .. to }
	nounPhrases[#nounPhrases + 1] = { "an easy " .. from, "a trivial " .. to }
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
addNoun("win", "wins", "success", "successes")
addNoun("look", "looks", "observation", "observations", "an")
addNoun("call", "calls", "summons", "summonses")
addNoun("stay", "stays", "residency", "residencies")
addNoun("sleep", nil, "period of dormancy", nil)
addNoun("trade", "trades", "craft", "crafts")
addNoun("use", nil, "utilization", nil)
addNoun("mount", "mounts", "conveyance", "conveyances")
addNoun("sword", "swords", "bladed instrument", "bladed instruments")
addNoun("road", "roads", "thoroughfare", "thoroughfares")
addNoun("city", "cities", "urban center", "urban centers", "an")
addNoun("king", "kings", "sovereign", "sovereigns")
addNoun("leader", "leaders", "principal investigator", "principal investigators")
addNoun("player", "players", "participant", "participants")
addNoun("woman", "women", "female individual", "female individuals")
addNoun("man", "men", "male individual", "male individuals")
addNoun("kid", "kids", "juvenile", "juveniles")
addNoun("run", "runs", "traversal", "traversals")
addNoun("task", "tasks", "assignment", "assignments")
addNoun("pet", "pets", "companion animal", "companion animals")
for _, d in ipairs({ "the", "this", "that", "my", "our", "your", "his", "her", "their" }) do
	for _, f in ipairs({ { "leave", "depart from" }, { "leaves", "departs from" }, { "leaving", "departing from" }, { "left", "departed from" } }) do
		nounPhrases[#nounPhrases + 1] = { f[1] .. " " .. d, f[2] .. " " .. d }
	end
end
for _, p in ipairs({ "me", "him", "her", "us", "them", "you", "it" }) do
	for _, f in ipairs({ { "leave", "abandon", "refrain from disturbing", "depart from" }, { "leaves", "abandons", "refrains from disturbing", "departs from" }, { "leaving", "abandoning", "refraining from disturbing", "departing from" }, { "left", "abandoned", "refrained from disturbing", "departed from" } }) do
		nounPhrases[#nounPhrases + 1] = { f[1] .. " " .. p .. " behind", f[2] .. " " .. p }
		nounPhrases[#nounPhrases + 1] = { f[1] .. " " .. p .. " alone", f[3] .. " " .. p }
		nounPhrases[#nounPhrases + 1] = { f[1] .. " " .. p, f[4] .. " " .. p }
	end
end
for _, r in ipairs({ "mana", "gold", "coin", "time", "food", "water", "health", "ammo", "arrows", "potions", "patience", "energy", "rage" }) do
	for _, f in ipairs({ { "run out of", "exhaust the supply of" }, { "runs out of", "exhausts the supply of" }, { "ran out of", "exhausted the supply of" }, { "running out of", "exhausting the supply of" } }) do
		nounPhrases[#nounPhrases + 1] = { f[1] .. " " .. r, f[2] .. " " .. r }
	end
end
addNoun("heal", "heals", "restoration", "restorations")
addNoun("kill", "kills", "elimination", "eliminations", "an")
addNoun("fall as one", "falls as one", "total failure", "total failures")
for _, a in ipairs({ "we", "i", "they", "you", "to", "will", "can", "should", "must", "shall", "could", "would", "let us" }) do
	nounPhrases[#nounPhrases + 1] = { a .. " war party", a .. " conduct a large-scale trial" }
end
nounPhrases[#nounPhrases + 1] = { "war party", "large-scale trial" }
nounPhrases[#nounPhrases + 1] = { "war parties", "large-scale trials" }
for _, s in ipairs({ "i", "we", "you", "they", "he", "she", "" }) do
	local subj = s == "" and "" or (s .. " ")
	local out = s == "i" and "I " or subj
	for _, a in ipairs({ { "need to", "must" }, { "have to", "must" }, { "want to", "wish to" }, { "will", "will" }, { "can", "can" }, { "must", "must" }, { "should", "should" }, { "gotta", "must" }, { "got to", "must" }, { "am", "am" }, { "are", "are" }, { "is", "is" }, { "was", "was" } }) do
		for _, f in ipairs({ "away for a moment", "stepping away a moment", "away from my post" }) do
			local to = (a[2] == "am" or a[2] == "are" or a[2] == "is" or a[2] == "was") and "briefly stepping away" or "step away briefly"
			nounPhrases[#nounPhrases + 1] = { subj .. a[1] .. " " .. f, out .. a[2] .. " " .. to }
		end
	end
end
for _, p in ipairs({ "it", "that", "this", "them", "him", "her", "you", "me", "us" }) do
	for _, f in ipairs({ { "make", "render" }, { "makes", "renders" }, { "made", "rendered" }, { "making", "rendering" } }) do
		nounPhrases[#nounPhrases + 1] = { f[1] .. " " .. p .. " look", f[2] .. " " .. p }
	end
end
for _, e in ipairs({ "everyone", "everybody" }) do
	for _, f in ipairs({ { "is", "are" }, { "was", "were" }, { "has", "have" }, { "does", "do" }, { "wants", "want" }, { "needs", "need" }, { "gets", "get" }, { "goes", "go" }, { "knows", "know" }, { "takes", "take" }, { "comes", "come" }, { "seems", "seem" }, { "thinks", "think" }, { "sees", "see" }, { "likes", "like" }, { "gets", "get" } }) do
		nounPhrases[#nounPhrases + 1] = { e .. " " .. f[1], "all subjects " .. f[2] }
	end
end
for _, x in ipairs({ "road", "wyvern", "path", "ferry", "boat", "zeppelin", "portal", "stairs", "bridge", "exit", "trail", "route", "tunnel", "gate", "flight" }) do
	for _, f in ipairs({ { "take", "proceed via" }, { "took", "proceeded via" }, { "taking", "proceeding via" }, { "takes", "proceeds via" } }) do
		nounPhrases[#nounPhrases + 1] = { f[1] .. " the " .. x, f[2] .. " the " .. (x == "road" and "thoroughfare" or x) }
	end
end
nounPhrases[#nounPhrases + 1] = { "how come", "how is it that" }
nounPhrases[#nounPhrases + 1] = { "what brings you", "what prompts you" }
for _, e in ipairs({ "everyone", "everybody" }) do
	for _, f in ipairs({ { "is", "are" }, { "was", "were" }, { "does", "do" }, { "has", "have" }, { "did", "did" } }) do
		nounPhrases[#nounPhrases + 1] = { f[1] .. " " .. e, f[2] .. " all subjects" }
	end
end
for _, f in ipairs({ { "do", "do" }, { "did", "did" }, { "does", "does" }, { "doing", "doing" }, { "done", "done" } }) do
	nounPhrases[#nounPhrases + 1] = { f[1] .. " great", f[2] .. " exceptionally" }
end
nounPhrases[#nounPhrases + 1] = { "i am my apologies", "I offer my apologies" }
nounPhrases[#nounPhrases + 1] = { "we are my apologies", "we offer our apologies" }
nounPhrases[#nounPhrases + 1] = { "take care of", "attend to" }
nounPhrases[#nounPhrases + 1] = { "took care of", "attended to" }
nounPhrases[#nounPhrases + 1] = { "taking care of", "attending to" }
nounPhrases[#nounPhrases + 1] = { "takes care of", "attends to" }
nounPhrases[#nounPhrases + 1] = { "happy birthday", "felicitations on the occasion" }
nounPhrases[#nounPhrases + 1] = { "happy name day", "felicitations on the occasion" }
nounPhrases[#nounPhrases + 1] = { "what is going on", "what is occurring" }
nounPhrases[#nounPhrases + 1] = { "what was going on", "what was occurring" }
for _, w in ipairs({ "here", "there", "now", "in", "outside", "inside" }) do
	nounPhrases[#nounPhrases + 1] = { "going on " .. w, "occurring " .. w }
end
nounPhrases[#nounPhrases + 1] = { "nice to meet you", "a pleasure to make your acquaintance" }
nounPhrases[#nounPhrases + 1] = { "nice to meet", "a pleasure to make the acquaintance of" }
for _, w in ipairs({ { "you", "your" }, { "we", "our" }, { "they", "their" } }) do
	nounPhrases[#nounPhrases + 1] = { "where are " .. w[1] .. " going", "what is " .. w[2] .. " destination" }
end
nounPhrases[#nounPhrases + 1] = { "where is he going", "what is his destination" }
nounPhrases[#nounPhrases + 1] = { "where is she going", "what is her destination" }
nounPhrases[#nounPhrases + 1] = { "what brought you", "what prompted you" }
nounPhrases[#nounPhrases + 1] = { "an simple", "a trivial" }
nounPhrases[#nounPhrases + 1] = { "an easy", "a trivial" }
nounPhrases[#nounPhrases + 1] = { "an wrathful", "an agitated" }
nounPhrases[#nounPhrases + 1] = { "for help", "for assistance" }
nounPhrases[#nounPhrases + 1] = { "call for help", "request assistance" }
nounPhrases[#nounPhrases + 1] = { "calls for help", "requests assistance" }
nounPhrases[#nounPhrases + 1] = { "called for help", "requested assistance" }
nounPhrases[#nounPhrases + 1] = { "calling for help", "requesting assistance" }
nounPhrases[#nounPhrases + 1] = { "ask for help", "request assistance" }
nounPhrases[#nounPhrases + 1] = { "asked for help", "requested assistance" }
nounPhrases[#nounPhrases + 1] = { "asking for help", "requesting assistance" }
nounPhrases[#nounPhrases + 1] = { "make indeed to", "take care to" }
nounPhrases[#nounPhrases + 1] = { "made indeed to", "took care to" }
nounPhrases[#nounPhrases + 1] = { "making indeed to", "taking care to" }
nounPhrases[#nounPhrases + 1] = { "makes indeed to", "takes care to" }
nounPhrases[#nounPhrases + 1] = { "make indeed", "ensure" }
nounPhrases[#nounPhrases + 1] = { "made indeed", "ensured" }
nounPhrases[#nounPhrases + 1] = { "making indeed", "ensuring" }
nounPhrases[#nounPhrases + 1] = { "marching to war", "conducting a large-scale trial" }
nounPhrases[#nounPhrases + 1] = { "need help", "need assistance" }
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
local auxes = { "will", "shall", "can", "could", "should", "would", "must", "to", "i", "we", "you", "they", "let", "gonna", "not", "and", "then", "also" }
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
	{ "damage", { light = "damage", heavy = "recorded damage" } },
	{ "cave", { light = "cave", heavy = "observed cave" } },
	{ "chest", { light = "chest", heavy = "chest of evidence" } },
	{ "check", { light = "check", heavy = "verify by experiment" } },
	{ "herbs", { light = "herbs", heavy = "specimens of herbs" } },
	{ "city", { light = "city", heavy = "city under observation" } },
	{ "gate", { light = "gate", heavy = "control gate" } },
	{ "adds", { light = "adds", heavy = "additional variables" } },
	{ "damage", { light = "damage", heavy = "measured damage" } },
	{ "day", { light = "day", heavy = "observation day" } },
	{ "chest", { light = "chest", heavy = "sample chest" } },
	{ "herbs", { light = "herbs", heavy = "botanical samples" } },
	{ "merchant", { light = "merchant", heavy = "trade subject" } },
	{ "nobody", { light = "nobody", heavy = "no subject" } },
	{ "mage", { light = "mage", heavy = "arcane subject" } },
	{ "inn", { light = "inn", heavy = "observation post" } },
	{ "drop", { light = "drop", heavy = "recorded result" } },
	{ "nag", { light = "nag", heavy = "test animal" } },
	{ "cave", { light = "cave", heavy = "observation cave" } },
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
	{ "task", "assignment" }, { "tasks", "assignments" },
	{ "warband", "institute" }, { "warbands", "institutes" },
	{ "sword", "bladed instrument" }, { "swords", "bladed instruments" },
	{ "blade", "bladed instrument" }, { "blades", "bladed instruments" },
	{ "armors", "sets of protective equipment" },
	{ "city", "urban center" }, { "cities", "urban centers" },
	{ "road", "thoroughfare" }, { "roads", "thoroughfares" },
	{ "homes", "residences" }, { "hut", "dwelling" }, { "huts", "dwellings" },
	{ "tavern", "refreshment establishment" }, { "taverns", "refreshment establishments" },
	{ "chapel", "ceremonial site" }, { "ale", "fermented beverage" },
	{ "drinks", "beverages" },
	{ "steed", "equine conveyance" }, { "steeds", "equine conveyances" },
	{ "mounts", "conveyances" },
	{ "companion", "companion animal" }, { "companions", "companion animals" },
	{ "pets", "companion animals" },
	{ "dungeon", "experimental site" }, { "dungeons", "experimental sites" },
	{ "mender", "restorative specialist" }, { "menders", "restorative specialists" },
	{ "healer", "restorative specialist" }, { "healers", "restorative specialists" },
	{ "leader", "principal investigator" }, { "leaders", "principal investigators" },
	{ "player", "participant" }, { "players", "participants" },
	{ "woman", "female individual" }, { "women", "female individuals" },
	{ "men", "male individuals" },
	{ "youngling", "juvenile" }, { "younglings", "juveniles" }, { "kid", "juvenile" }, { "kids", "juveniles" },
	{ "king", "sovereign" }, { "kings", "sovereigns" }, { "queen", "sovereign" },
	{ "fowl", "avian specimen" },
	{ "all day long", "throughout the diurnal cycle" }, { "all night long", "throughout the nocturnal period" },
	{ "all day", "throughout the diurnal cycle" }, { "every day", "each diurnal cycle" },
	{ "all night", "throughout the nocturnal period" }, { "every night", "each nocturnal period" },
	{ "come home", "return to the residence" }, { "came home", "returned to the residence" },
	{ "coming home", "returning to the residence" }, { "comes home", "returns to the residence" },
	{ "go back", "return" }, { "going back", "returning" }, { "went back", "returned" }, { "come back", "return" },
	{ "came back", "returned" }, { "coming back", "returning" },
	{ "make sure to", "be certain to" }, { "make sure", "ensure" }, { "made sure", "ensured" }, { "making sure", "ensuring" },
	{ "take care", "exercise caution" }, { "take a break", "take a recess" },
	{ "take a look at", "make an observation of" }, { "take a look", "make an observation" },
	{ "have a look at", "make an observation of" }, { "have a look", "make an observation" },
	{ "i need to", "I must" }, { "we need to", "we must" }, { "you need to", "you must" }, { "they need to", "they must" },
	{ "i have to", "I am obliged to" }, { "we have to", "we are obliged to" }, { "you have to", "you are obliged to" },
	{ "i want to", "I wish to" }, { "we want to", "we wish to" }, { "you want to", "you wish to" },
	{ "do you want", "do you desire" },
	{ "look like", "resemble" }, { "looks like", "resembles" }, { "looked like", "resembled" }, { "looking like", "resembling" },
	{ "look for", "search for" }, { "looks for", "searches for" }, { "looked for", "searched for" }, { "looking for", "searching for" },
	{ "looks at", "observes" }, { "looked at", "observed" }, { "looking at", "observing" },
	{ "watch for", "monitor for" }, { "watching for", "monitoring for" }, { "watched for", "monitored for" },
	{ "call for", "request" }, { "calls for", "requests" }, { "called for", "requested" }, { "calling for", "requesting" },
	{ "call out", "announce" }, { "called out", "announced" }, { "calling out", "announcing" },
	{ "is called", "is designated" }, { "are called", "are designated" }, { "was called", "was designated" },
	{ "were called", "were designated" }, { "be called", "be designated" }, { "been called", "been designated" },
	{ "ask a question", "pose a query" }, { "asked a question", "posed a query" }, { "ask for", "request" },
	{ "asked for", "requested" }, { "asking for", "requesting" }, { "asks for", "requests" },
	{ "meet up", "convene" }, { "meet at", "convene at" }, { "meet in", "convene in" }, { "meet me at", "convene with me at" },
	{ "meet me in", "convene with me in" }, { "meet me", "convene with me" }, { "meet us at", "convene with us at" },
	{ "meet us", "convene with us" }, { "meeting up", "convening" }, { "met up", "convened" },
	{ "hurry up", "accelerate" }, { "hurried up", "accelerated" }, { "hurrying up", "accelerating" },
	{ "run to", "sprint to" }, { "ran to", "sprinted to" }, { "running to", "sprinting to" },
	{ "go to sleep", "enter dormancy" }, { "going to sleep", "entering dormancy" }, { "went to sleep", "entered dormancy" },
	{ "fall asleep", "lapse into dormancy" }, { "fell asleep", "lapsed into dormancy" }, { "asleep", "dormant" },
	{ "sign up", "enroll" }, { "signed up", "enrolled" }, { "log in", "authenticate" }, { "log out", "conclude the session" },
	{ "pick up", "collect" }, { "picked up", "collected" }, { "picking up", "collecting" },
	{ "get ready", "prepare" }, { "getting ready", "preparing" }, { "got ready", "prepared" },
	{ "tired of", "weary of" }, { "happy to", "pleased to" }, { "happy with", "satisfied with" }, { "happy for", "pleased for" },
	{ "is hard", "is arduous" }, { "was hard", "was arduous" }, { "are hard", "are arduous" }, { "too hard", "excessively arduous" },
	{ "how old are", "what age are" }, { "how old is", "what age is" },
	{ "slowly", "at a reduced pace" }, { "carefully", "with due diligence" }, { "suddenly", "without precedent" },
	{ "i guess", "my provisional hypothesis is" },
	{ "i see", "I observe" }, { "i saw", "I observed" }, { "we saw", "we observed" },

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
	{ "very well", "noted" },
}

-- everyday words the light level leaves alone; heavy swaps them for the clinical term
local heavyOnly = {}
for w in ("friend friends buddy mate dude bro guys guy person people everyone everybody group band party team crew "
	.. "mob mobs monster monsters foe foes maybe probably always gold coin town road steed sword blade"):gmatch("%S+") do heavyOnly[w] = true end

local function phrasesWith(base)
	local all = {}
	for _, p in ipairs(nounPhrases) do all[#all + 1] = p end
	for _, p in ipairs(base) do
		if heavyOnly[p[1]] and type(p[2]) == "string" then p = { p[1], { light = p[1], heavy = p[2] } } end
		all[#all + 1] = p
	end
	return all
end

-- light keeps the core clinical adjectives; the rest turn clinical at heavy only
local function heavyMods(t)
	for _, w in ipairs({ "many", "big", "huge", "small", "tiny", "quick", "simple", "new", "old", "ready", "lucky", "unlucky", "rich", "poor",
		"smart", "brave", "safe", "sad", "lonely", "hungry", "thirsty", "wounded", "sick", "alive", "loud", "cold", "weird", "mighty" }) do
		if t[w] then t[w] = { light = w, heavy = t[w] } end
	end
	return t
end
local TAILSPAN = string.rep("[^\1]", 40) .. string.rep("[^\1]?", 20) -- no stashed phrase inside, so closers never pile onto a canned reply
ns.RegisterVoiceV2({
	meta = {
		id = "detachedscholar",
		label = "Detached Scholar",
		kind = "personality",
		register = "formal",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.05 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.1 },
		},
		disclaimer = "Detached Scholar rewrites your message in clinical, academic, emotionally detached language as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds analytical leads/tails and clinical punctuation.",
	},

	morphology = {},

	semantics = {
		phrases = phrasesWith(baseSwaps),

		modifiers = heavyMods({
			good = "favorable", bad = "unfavorable", better = "more favorable", worse = "less favorable",
			worst = "least favorable", many = "numerous", big = "substantial", huge = "substantial",
			strong = "robust", weak = "deficient", easy = "trivial", important = "significant",
			dangerous = "hazardous", weird = "anomalous", crazy = "statistically irregular",
			great = "exceptional", mighty = "exceptional", small = "modest", tiny = "minuscule", quick = "rapid",
			simple = "trivial", new = "novel", old = "aged", ready = "prepared", terrible = "deleterious",
			awful = "deleterious", amazing = "remarkable", lucky = "fortuitous", unlucky = "unfortunate",
			rich = "affluent", poor = "impoverished", smart = "analytically capable", brave = "undaunted", safe = "secure",
			sad = "despondent", lonely = "isolated", hungry = "nutritionally deficient", thirsty = "dehydrated",
			wounded = "injured", sick = "afflicted", alive = "viable", loud = "high-amplitude", cold = "frigid",
		}),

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
			{ root = "try", to = "attempt", sourceForms = { s = "tries", ing = "trying", ed = "tried" }, forms = { s = "attempts", ing = "attempting", ed = "attempted" } },
			{ root = "start", to = "commence", forms = { s = "commences", ing = "commencing", ed = "commenced" } },
			{ root = "begin", to = "commence", sourceForms = { s = "begins", ing = "beginning", ed = "began" }, forms = { s = "commences", ing = "commencing", ed = "commenced" } },
			{ root = "finish", to = "conclude", forms = { s = "concludes", ing = "concluding", ed = "concluded" } },
			{ root = "stop", to = "cease", forms = { s = "ceases", ing = "ceasing", ed = "ceased" } },
			{ root = "buy", to = "purchase", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "purchases", ing = "purchasing", ed = "purchased" } },
			{ root = "eat", to = "consume", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "consumes", ing = "consuming", ed = "consumed" } },
			{ root = "drink", to = "consume", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "consumes", ing = "consuming", ed = "consumed" } },
			{ root = "tell", to = "inform", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = "informs", ing = "informing", ed = "informed" } },
			{ root = "defeat", to = "overcome", forms = { s = "overcomes", ing = "overcoming", ed = "overcame" } },
			{ root = "protect", to = "safeguard", forms = { s = "safeguards", ing = "safeguarding", ed = "safeguarded" } },
			{ root = "say", to = "state", sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = "states", ing = "stating", ed = "stated" } },
			{ root = "ask", to = "query", forms = { s = "queries", ing = "querying", ed = "queried" } },
			{ root = "stay", to = "remain", forms = { s = "remains", ing = "remaining", ed = "remained" } },
			{ root = "leave", to = "depart", sourceForms = { s = "leaves", ing = "leaving", ed = "leaved" }, forms = { s = "departs", ing = "departing", ed = "departed" } },
			{ root = "lose", to = "forfeit", sourceForms = { s = "loses", ing = "losing", ed = "losed" }, forms = { s = "forfeits", ing = "forfeiting", ed = "forfeited" } },
			{ root = "defend", to = "shield", forms = { s = "shields", ing = "shielding", ed = "shielded" } },
			{ root = "sleep", to = "rest", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "rests", ing = "resting", ed = "rested" } },
			{ root = "hurry", to = "expedite", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "expedites", ing = "expediting", ed = "expedited" } },
			{ root = "meet", to = "encounter", sourceForms = { s = "meets", ing = "meeting", ed = "met" }, forms = { s = "encounters", ing = "encountering", ed = "encountered" } },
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
			{ word = "see", to = "observe", before = { "the", "a", "an", "that", "this", "these", "those", "my", "your", "his", "her", "their", "it", "them", "what", "how", "if", "who", "where", "why", "whether", "some", "any" } },
			{ word = "sees", to = "observes", before = { "the", "a", "an", "that", "this", "it", "them", "what", "how", "if", "my", "your", "his", "her", "their" } },
			{ word = "saw", to = "observed", before = { "the", "a", "an", "that", "this", "these", "those", "my", "your", "his", "her", "their", "it", "them", "what", "how", "some", "any" } },
			{ word = "seen", to = "observed", before = { "the", "a", "an", "that", "this", "my", "your", "his", "her", "their", "it", "them", "what", "any" } },
			{ word = "seeing", to = "observing", before = { "the", "a", "an", "that", "this", "my", "your", "his", "her", "their", "it", "them" } },
			{ word = "know", to = "comprehend", before = { "what", "how", "where", "why", "who", "if", "whether", "that", "which", "when" } },
			{ word = "knows", to = "comprehends", before = { "what", "how", "where", "why", "who", "if", "whether", "that", "which", "when" } },
			{ word = "knew", to = "comprehended", before = { "what", "how", "where", "why", "who", "if", "whether", "that", "which", "when" } },
			{ word = "get", to = "obtain", before = { "the", "a", "an", "some", "any", "my", "your", "his", "her", "their", "our", "all" } },
			{ word = "gets", to = "obtains", before = { "the", "a", "an", "some", "any", "my", "your", "his", "her", "their", "all" } },
			{ word = "got", to = "obtained", before = { "the", "a", "an", "some", "any", "my", "your", "his", "her", "their", "our", "all" } },
			{ word = "getting", to = "obtaining", before = { "the", "a", "an", "some", "any", "my", "your", "his", "her", "their", "our", "all" } },
			{ word = "make", to = "produce", before = { "the", "some", "more", "this", "that", "these", "those" } },
			{ word = "makes", to = "produces", before = { "the", "some", "more", "this", "that" } },
			{ word = "made", to = "produced", before = { "the", "some", "more", "this", "that", "these", "those" } },
			{ word = "use", to = "utilize", before = { "the", "a", "an", "that", "this", "these", "those", "my", "your", "his", "her", "their", "our", "it", "them", "some", "any", "all" } },
			{ word = "uses", to = "utilizes", before = { "the", "a", "an", "that", "this", "my", "your", "his", "her", "their", "it", "them", "some", "any" } },
			{ word = "used", to = "utilized", before = { "the", "a", "an", "that", "this", "these", "those", "my", "your", "his", "her", "their", "our", "it", "them", "some", "any", "all" } },
			{ word = "using", to = "utilizing", before = { "the", "a", "an", "that", "this", "these", "those", "my", "your", "his", "her", "their", "our", "it", "them", "some", "any", "all" } },
			{ word = "lost", to = "forfeited", before = { "the", "a", "an", "my", "your", "his", "her", "their", "our", "it", "them", "some", "all", "this", "that", "another", "more", "everything" } },
			{ word = "lost", to = "forfeited", after = { "we", "i", "they", "you", "he", "she", "have", "had", "has", "just", "already", "also", "who" } },
			{ word = "trade", to = "exchange", before = { "with", "for", "it", "them", "my", "your", "the", "some", "a" } },
			{ word = "trades", to = "exchanges", before = { "with", "for", "it", "them", "my", "your", "the", "some", "a" } },
			{ word = "traded", to = "exchanged", before = { "with", "for", "it", "them", "my", "your", "the", "some", "a" } },
			{ word = "trading", to = "exchanging", before = { "with", "for", "it", "them", "my", "your", "the", "some", "a" } },
			{ word = "watch", to = "observe", before = { "the", "this", "that", "it", "them", "him", "her", "me", "us", "my", "your", "our", "his", "their", "how", "what" } },
			{ word = "watches", to = "observes", before = { "the", "this", "that", "it", "them", "him", "her", "my", "your", "his", "their" } },
			{ word = "watched", to = "observed", before = { "the", "this", "that", "it", "them", "him", "her", "me", "us", "my", "your", "our", "his", "their", "how", "what" } },
			{ word = "watching", to = "observing", before = { "the", "this", "that", "it", "them", "him", "her", "me", "us", "my", "your", "our", "his", "their", "how", "what" } },
			{ word = "following", to = "accompanying", after = { "am", "is", "are", "was", "were", "be", "been", "still", "now", "just", "already", "i", "we", "they", "you", "he", "she" } },
			{ word = "cast", to = "deploy", after = { "will", "to", "can", "could", "should", "would", "must", "shall", "let", "not", "gonna", "may", "might", "cannot", "did", "do", "does" } },
			{ word = "casts", to = "deploys", after = { "he", "she", "it" } },
			{ word = "casting", to = "deploying", before = { "a", "the", "my", "your", "this", "that", "it", "them", "some", "spells", "spell" } },
		},
	},

	-- Heavy-only effects; each rule's output cannot re-match its own pattern.
	syntax = {
		{ pattern = "%f[%a]war%-bands%f[%A]", replace = "large-scale trials" },
		{ pattern = "%f[%a]war%-band%f[%A]", replace = "large-scale trial" },
		{ pattern = "%f[%a]War%-band%f[%A]", replace = "Large-scale trial" },
		{ pattern = "%f[%a]war%-bander%f[%A]", replace = "trial participant" },
		{ pattern = "%f[%a]warband%-mates?%f[%A]", replace = "institute colleagues" },
		{ pattern = "%f[%a]shield%-bearing the%f[%A]", replace = "holding the aggression of the" },
		{ pattern = "%f[%a]shield%-bearing it%f[%A]", replace = "holding the aggression of it" },
		{ pattern = "%f[%a]shield%-bearing them%f[%A]", replace = "holding the aggression of them" },
		{ pattern = "%f[%a]shield%-bearing this%f[%A]", replace = "holding the aggression of this" },
		{ pattern = "%f[%a]shield%-bearing that%f[%A]", replace = "holding the aggression of that" },
		{ pattern = "%f[%a]shield%-bearing%f[%A]", replace = "holding aggression" },
		{ pattern = "%f[%a]an bone%-%a+", replace = "an exhausted" },
		{ pattern = "%f[%a]a bone%-%a+", replace = "an exhausted" },
		{ pattern = "%f[%a]An bone%-%a+", replace = "An exhausted" },
		{ pattern = "%f[%a]bone%-%a+", replace = "exhausted" },
		{ pattern = "%f[%a]someone shield%-bearer%f[%A]", replace = "someone hold aggression" },
		{ pattern = "%f[%a]anyone shield%-bearer%f[%A]", replace = "anyone hold aggression" },
		{ pattern = "%f[%a]somebody shield%-bearer%f[%A]", replace = "somebody hold aggression" },
		{ pattern = "%f[%a]you shield%-bearer%f[%A]", replace = "you hold aggression" },
		{ pattern = "%f[%a]can shield%-bearer%f[%A]", replace = "can hold aggression" },
		{ pattern = "%f[%a]cannot shield%-bearer%f[%A]", replace = "cannot hold aggression" },
		{ pattern = "%f[%a]shield%-bearers%f[%A]", replace = "defensive specialists" },
		{ pattern = "%f[%a]shield%-bearer%f[%A]", replace = "defensive specialist" },
		{ pattern = "%f[%a]Shield%-bearer%f[%A]", replace = "Defensive specialist" },
		{ pattern = "(%?)!+$", replace = "%1" },
		{ pattern = "([^%?!])!+$", replace = "%1." },
		{ pattern = "(%d%a?)%s+coins?%f[%A]", replace = "%1 units of currency" },
		{ pattern = "(%d%a?)%s+gold%f[%A]", replace = "%1 units of currency" },
		{ pattern = "%f[%a]very%f[%A]", replace = "markedly", minLevel = "heavy" },
		{ pattern = "%f[%a]Very%f[%A]", replace = "Markedly", minLevel = "heavy" },
		{ pattern = "%.$", replace = "; noted.", minLevel = "heavy", chance = 0.12 },
		-- heavy-only closers on mid-length plain statements (40-60 chars); all contain "ecord", so only one ever lands
		{ pattern = "^(" .. string.rep("[^\1]", 25) .. string.rep("[^\1]?", 15) .. "[%a%d])%.$", replace = "%1. Noted for the record.", sentenceType = "statement", chance = 0.22, unless = "ecord" },
		{ pattern = "^(" .. string.rep("[^\1]", 25) .. string.rep("[^\1]?", 15) .. "[%a%d])$", replace = "%1; noted for the record", sentenceType = "statement", chance = 0.22, unless = "ecord" },
		{ pattern = "^(" .. TAILSPAN .. "[%a%d])%.$", replace = "%1. Recorded as an observation.", minLevel = "heavy", sentenceType = "statement", chance = 0.4, unless = "ecord" },
		{ pattern = "^(" .. TAILSPAN .. "[%a%d])%.$", replace = "%1. Result noted for the record.", minLevel = "heavy", sentenceType = "statement", chance = 0.35, unless = "ecord" },
		{ pattern = "^(" .. TAILSPAN .. "[%a%d])%.$", replace = "%1. The data are recorded.", minLevel = "heavy", sentenceType = "statement", chance = 0.35, unless = "ecord" },
		{ pattern = "^(" .. TAILSPAN .. "[%a%d])$", replace = "%1; recorded as an observation.", minLevel = "heavy", sentenceType = "statement", chance = 0.4, unless = "ecord" },
		{ pattern = "^(" .. TAILSPAN .. "[%a%d])$", replace = "%1; result noted for the record.", minLevel = "heavy", sentenceType = "statement", chance = 0.35, unless = "ecord" },
		{ pattern = "^(" .. TAILSPAN .. "[%a%d])$", replace = "%1; the data are recorded.", minLevel = "heavy", sentenceType = "statement", chance = 0.35, unless = "ecord" },
	},

	pragmatics = {
		cooldownMessages = 14,
		cooldownSeconds = 150,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "greetings there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "Greetings, colleague", "Subject acknowledged", "Greetings; noted", "Hello, colleague", "Greetings; observing", "Hello; recording", "Greetings, subject", "Good to see you", "Welcome, colleague", "Greetings; you are expected" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "Observation concluded; farewell", "Session ended; notes later", "Farewell, colleague", "Until the next trial", "Farewell, colleague; travel safely", "Goodbye; we will continue later", "Until we meet again, colleague", "Farewell; session concluded", "Goodbye; until our next discussion", "Take care, colleague", "Farewell; may your work go well", "Until later; farewell" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "Good morning; conditions are acceptable", "Morning, colleague; the data await", "A favorable morning, per the observation", "Good morning, colleague; I trust you slept well", "Good morning; a productive day is anticipated", "A pleasant morning to you, colleague", "Good morning; shall we begin", "Good day, colleague; the work awaits", "Good morning; the conditions are favorable", "Good morning; I hope the day proves fruitful" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "Good evening; the day's results are pending", "Evening, colleague; the notes are in order", "A pleasant evening, per the observation", "Good evening, colleague; I trust the day went well", "Good afternoon, colleague; I hope you are well", "Good evening; the work is nearly done", "A pleasant evening to you, colleague", "Good evening; shall we review the day", "Good afternoon; the hours have been productive", "Good evening; I hope your day was fruitful" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "Good night; rest is a necessary variable", "Sleep well; the experiment resumes at dawn", "Night, colleague; recording ends", "Good night, colleague; rest well", "Good night; we shall resume tomorrow", "Rest well; the work will keep until morning", "Good night; I wish you restful sleep", "Good night, colleague; until morning", "Sleep well, colleague; good night", "Good night; may your rest be undisturbed" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice sees them, and "sup"/"wassup" to "how fare you" - list every raw
			-- and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "No anomalies to report; and you", "Conditions nominal; do you have new data", "Status: stable; and your own", "Nothing of note, per the observation; you", "Results pending; what have you recorded" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "A pleasure; a new subject of study", "Introduction logged; pleased to meet you", "Noted, with interest; a pleasure", "Pleasant, by any measure; a new colleague", "A favorable first observation" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "Functioning within normal parameters; and you", "Nominal, thank you; and you", "Stable, per my own observation; you", "No notable deviations; and yourself", "Within expected range; and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "Confirmed", "Affirmative", "As hypothesized", "Correct", "I concur", "That is accurate", "Precisely", "Yes; the evidence supports it", "Indeed; that is correct", "Agreed; the premise holds" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "Acknowledged", "Noted; proceeding", "Protocol accepted" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "Confirmed", "Affirmative; proceeding", "Without reservation" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "Negative", "The data say otherwise", "Hypothesis rejected", "No; that is incorrect", "I must disagree", "That is not the case", "Unfortunately, no", "I do not concur", "The evidence does not support that", "No; the premise does not hold" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "Your contribution is noted, with gratitude", "Gratitude, for the record", "Much appreciated; logged accordingly", "Thank you, colleague; I am grateful", "My sincere thanks", "I appreciate your assistance", "Thank you; that was considerate", "With gratitude, colleague", "Many thanks; your help is noted", "I am most grateful", "Thank you; it is appreciated" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "Noted, with thanks", "Thanks, colleague", "Gratitude recorded", "Thank you", "Thanks; much appreciated", "Appreciated, colleague", "Thank you; noted", "Thanks for that", "Grateful, colleague", "Thank you kindly" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "An error on my part; noted for the record", "My apologies; the variable was mine", "Fault acknowledged; correction will follow", "I apologize; that was an oversight", "My apologies, colleague", "I regret the error", "Please accept my apologies", "The mistake was mine; I apologize", "Apologies; it will not recur", "I am sorry; I will correct it", "My sincere apologies" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "gl", "gl hf", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "good fortune and fight well" }, phrases = { "May the variables favor you", "Favorable outcomes to you, colleague", "Good luck; the odds are not zero", "Good luck, colleague", "I wish you success", "May your efforts succeed", "Good fortune to you; be thorough", "Best of luck with the endeavor", "I wish you a favorable result", "Good luck; proceed with care", "May the outcome be in your favor" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "grats", "gz", "gratz" }, phrases = { "Congratulations, colleague", "Well deserved; congratulations", "My congratulations on the result", "An impressive achievement; congratulations", "Congratulations; a notable accomplishment", "Well done; congratulations", "Congratulations; the result is excellent", "My sincere congratulations" } },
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
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Pause the trial", "Hold; recording", "One moment; recording", "Holding; noted" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Stepping away; the trial is paused", "A brief recess from the laboratory", "Away from the apparatus momentarily" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "A statistically pleasing result", "Result exceeded expectation", "Well executed; data favorable" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "You are welcome; no cost was incurred", "Acknowledged; no debt is recorded", "No anomaly; you are welcome", "You are most welcome, colleague", "It was no trouble", "Happy to assist", "You are welcome; glad to help", "No thanks are necessary", "My pleasure, colleague", "Think nothing of it", "Any time; you are welcome" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "Insufficient data to answer", "The data are inconclusive; I do not know", "No hypothesis at present" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "My findings concur", "The data support your conclusion", "Consistent with my observation", "I agree with your assessment", "That is my conclusion as well", "I concur, colleague", "Your reasoning is sound", "We are in agreement", "I share that view", "Agreed; that is well reasoned" } },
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
			wtf = { mode = "replace", triggers = { "wtf", "what the hell", "what in the nether", "what the" }, phrases = { "That result defies the model", "An unexpected deviation; noted", "The data do not explain this" } },
			gotit = { mode = "replace", triggers = { "got it", "understood", "i see", "makes sense", "i understand" }, phrases = { "Understood; the findings are logged", "Comprehension confirmed", "Logical; noted" } },
			onit = { mode = "replace", triggers = { "on it", "i am on it", "i will do it", "leave it to me" }, phrases = { "Proceeding with the task", "The procedure is underway", "Handled; the results will follow" } },
			honestly = { mode = "replace", triggers = { "tbh", "honestly" }, phrases = { "Candidly", "For the record, candidly" } },
			np = { mode = "replace", triggers = { "np" }, phrases = { "No anomaly", "No cost incurred" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "For the record:", "A query:" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "A proposed protocol:", "Hypothesis:" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "and record the result.", "per the protocol." } },
			-- Context-triggered: only when the line already talks about an engagement.
			engageNote = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true, imperative = true }, requiresCombatVerb = true, combatPattern = "engage", phrases = { "the sample size is small.", "results are preliminary." } },
			hypothesisNote = { mode = "prefix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "hypothes", phrases = { "Noted:", "For the record," } },
		},
	},
})
