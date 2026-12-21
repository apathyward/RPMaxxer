local _, ns = ...

-- Orc voice, rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua).
-- Mined from the old hand-written Orc.lua: Throm-ka/Lok'tar ogar/Aka'magosh/dabu/zug zug
-- greetings and replies, pinkskin for human, grog/meat/coin/camp/clan vocabulary, "me"/"us"
-- grammar with dropped helper verbs at heavy, blood-and-honor idiom -- restructured, not
-- reinvented.

-- Speaker-gender word pick (brother/sister/sibling), read from ns.PlayerGender() -- this is
-- about the *speaker*, not the listener, so it is a plain function value here rather than
-- hooks.addressForTarget (see Voices/context.md's "Gender conventions").
local function speakerKin(single)
  return function()
    local g = ns.PlayerGender()
    if single then
      return g == "female" and "sister" or g == "neutral" and "sibling" or "brother"
    end
    return g == "female" and "sisters" or g == "neutral" and "siblings" or "brothers"
  end
end

ns.RegisterVoiceV2({
	meta = {
		id = "orc",
		label = "Orc",
		kind = "race",
		raceTokens = { "Orc" },
		faction = "Horde",
		allLower = false,
		-- Rules target the uncontracted forms ("I am", "do not"...); the old voice explicitly
		-- ran E.Uncontract first, so this just keeps the default pipeline behavior instead of
		-- opting out of it.
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 0.30, randomFlavorChance = 0 },
			heavy = { densityCap = 0.55, randomFlavorChance = 0.03 },
		},
	},

	-- ===================================================================
	-- MORPHOLOGY -- function words. Blunt, martial: "me"/"us" grammar and dropped helper
	-- verbs at heavy; light keeps plain English with only the occasional word swap.
	-- ===================================================================
	morphology = {
		pronouns = {
			["i"] = { light = "I", heavy = "me" },
			me = "me",
			my = { light = "my", heavy = "me" },
			mine = { light = "mine", heavy = "me own" },
			myself = { light = "myself", heavy = "meself" },
			we = { light = "we", heavy = "us" },
			our = { light = "our", heavy = "us" },
			ours = { light = "ours", heavy = "us own" },
			ourselves = { light = "ourselves", heavy = "us own selves" },
		},
		auxiliaries = {
			-- blunt martial speech drops helper verbs at heavy ("you are a warrior" -> "you a warrior")
			["is"] = { light = "is", heavy = "" },
			["am"] = { light = "am", heavy = "" },
			["are"] = { light = "are", heavy = "" },
			["was"] = { light = "was", heavy = "" },
			["were"] = { light = "were", heavy = "" },
			["have"] = "have",
			["has"] = "has",
			["going"] = "going",
		},
		modals = {
			must = "must",
			should = { light = "should", heavy = "must" },
			would = "would",
			could = "could",
			can = "can",
		},
		negatives = {
			["not"] = "not",
			["none"] = "none",
			["nothing"] = "nothing",
			["nobody"] = "nobody",
			["never"] = "never",
			["do not"] = { light = "do not", heavy = "no" },
			["does not"] = { light = "does not", heavy = "no" },
			["did not"] = { light = "did not", heavy = "no" },
			["is not"] = { light = "is not", heavy = "no" },
			["are not"] = { light = "are not", heavy = "no" },
			["cannot"] = { light = "cannot", heavy = "no can" },
			["will not"] = { light = "will not", heavy = "no" },
		},
		articles = {
			["the"] = { light = "the", heavy = { to = "", chance = 1 } },
			["a"] = { light = "a", heavy = { to = "", chance = 1 } },
			["an"] = { light = "an", heavy = { to = "", chance = 1 } },
			["some"] = { light = "some", heavy = "" },
		},
		prepositions = {},
		determiners = {
			["going to"] = { light = "going to", heavy = "go to" },
			["want to"] = { light = "want to", heavy = "want" },
			["have to"] = { light = "have to", heavy = "must" },
		},
	},

	-- ===================================================================
	-- SEMANTICS: VERBS -- movement, combat, healing, social, trade, callouts.
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = "go", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "goes", ing = "going", ed = "went" } },
			{ root = "walk", to = "march", regular = true },
			{ root = "run", to = "run", regular = true }, -- plain movement sense; ambiguous dungeon sense is guarded
			{ root = "climb", to = "scale", regular = true },
			{ root = "jump", to = "leap", regular = true },
			{ root = "move", to = "move", regular = true },
			{ root = "follow", to = "follow", regular = true },
			{ root = "wait", to = "hold", regular = true, sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "holds", ing = "holding", ed = "held" } },
			{ root = "stop", to = "halt", regular = true },
			{ root = "leave", to = "depart", sourceForms = { s = "leaves", ing = "leaving", ed = "left" }, regular = true },
			{ root = "arrive", to = "arrive", regular = true },
			{ root = "return", to = "return", regular = true },
			{ root = "enter", to = "push in", regular = true, forms = { s = "pushes in", ing = "pushing in", ed = "pushed in" } },
			{ root = "hide", to = "lie low", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "lies low", ing = "lying low", ed = "lay low" } },
			{ root = "sneak", to = "creep", regular = true },
			{ root = "mount", to = "mount", regular = true },
			{ root = "dismount", to = "dismount", regular = true },
			{ root = "swim", to = "swim", regular = true },
			{ root = "fly", to = "take to the air", sourceForms = { s = "flies", ing = "flying", ed = "flew" }, forms = { s = "takes to the air", ing = "taking to the air", ed = "took to the air" } },
			{ root = "fall", to = "fall", sourceForms = { s = "falls", ing = "falling", ed = "fell" }, forms = { s = "falls", ing = "falling", ed = "fell" } },
			{ root = "turn", to = "turn", regular = true },
			{ root = "lead", to = "take point", sourceForms = { s = "leads", ing = "leading", ed = "led" }, forms = { s = "takes point", ing = "taking point", ed = "took point" } },
			{ root = "charge", to = "charge", regular = true },
			{ root = "flee", to = "flee", sourceForms = { s = "flees", ing = "fleeing", ed = "fled" }, forms = { ed = "fled" } },
			{ root = "scout", to = "scout", regular = true },
			{ root = "patrol", to = "patrol", regular = true },
			{ root = "travel", to = "march", regular = true },

			-- combat
			{ root = "fight", to = "fight", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { ed = "fought" } },
			{ root = "attack", to = "hack", regular = true }, -- "strike" converged across half the roster; orcs are blunter
			{ root = "kill", to = { light = "slay", heavy = "crush" }, regular = true, forms = { s = { light = "slays", heavy = "crushes" }, ing = { light = "slaying", heavy = "crushing" }, ed = { light = "slew", heavy = "crushed" } } },
			{ root = "die", to = "fall", regular = true },
			{ root = "block", to = "block", regular = true },
			{ root = "dodge", to = "dodge", regular = true },
			{ root = "parry", to = "turn the blow aside", regular = true, forms = { s = "turns the blow aside", ing = "turning the blow aside", ed = "turned the blow aside" } },
			{ root = "retreat", to = "turn tail", regular = true, forms = { s = "turns tail", ing = "turning tail", ed = "turned tail" } }, -- contempt for cowardice, not the civilized "fall back"
			{ root = "defend", to = "take the blows for", obj = true, regular = true, forms = { s = "takes the blows for", ing = "taking the blows for", ed = "took the blows for" } },
			{ root = "guard", to = "stand watch over", regular = true, forms = { s = "stands watch over", ing = "standing watch over", ed = "stood watch over" } },
			{ root = "shoot", to = "loose an arrow at", obj = true, sourceForms = { s = "shoots", ing = "shooting", ed = "shot" }, forms = { s = "looses an arrow at", ing = "loosing an arrow at", ed = "loosed an arrow at" } },
			{ root = "throw", to = "hurl", sourceForms = { s = "throws", ing = "throwing", ed = "threw" }, regular = true },
			{ root = "hit", to = "strike", sourceForms = { s = "hits", ing = "hitting", ed = "hit" }, regular = true },
			{ root = "punch", to = "club", regular = true },
			{ root = "smash", to = "smash", regular = true },
			{ root = "crush", to = "crush", regular = true },
			{ root = "chop", to = "hack down", regular = true, forms = { s = "hacks down", ing = "hacking down", ed = "hacked down" } },
			{ root = "stab", to = "skewer", regular = true },
			{ root = "shield", to = "shield", regular = true },
			{ root = "daze", to = "stagger", regular = true }, -- shared Lexicon normalizes stun -> daze upstream
			{ root = "silence", to = "choke off", regular = true, forms = { s = "chokes off", ing = "choking off", ed = "choked off" } }, -- shared Lexicon normalizes interrupt -> silence upstream
			{ root = "provoke", to = "goad", regular = true }, -- shared Lexicon normalizes taunt -> provoke upstream
			{ root = "weaken", to = "break down", regular = true, forms = { s = "breaks down", ing = "breaking down", ed = "broke down" } },
			{ root = "revive", to = "raise up", regular = true, forms = { s = "raises up", ing = "raising up", ed = "raised up" } }, -- shared Lexicon normalizes rez/resurrect -> revive upstream
			{ root = "explode", to = "burst", regular = true },
			{ root = "ambush", to = "jump them", regular = true, forms = { s = "jumps them", ing = "jumping them", ed = "jumped them" } },
			{ root = "surrender", to = "drop the axe", regular = true, forms = { s = "drops the axe", ing = "dropping the axe", ed = "dropped the axe" } },
			{ root = "win", to = "triumph", regular = true },
			{ root = "lose", to = "come off worse", sourceForms = { s = "loses", ing = "losing", ed = "lost" }, forms = { s = "comes off worse", ing = "coming off worse", ed = "came off worse" } },
			{ root = "wound", to = "wound", regular = true },
			{ root = "slay", to = "slay", sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { ed = "slew" } },
			{ root = "duel", to = "duel", regular = true },
			{ root = "conquer", to = "conquer", regular = true },
			{ root = "raid", to = "raid", regular = true },

			-- healing / support
			{ root = "heal", to = "fix {obj} up", obj = true, regular = true, forms = { s = "fixes {obj} up", ing = "fixing {obj} up", ed = "fixed {obj} up" } },
			{ root = "cure", to = "mend", regular = true },
			{ root = "bandage", to = "patch {obj} up", obj = true, regular = true, forms = { s = "patches {obj} up", ing = "patching {obj} up", ed = "patched {obj} up" } },
			{ root = "protect", to = "guard", regular = true },
			{ root = "rescue", to = "pull out of the fire for", obj = true, regular = true, forms = { s = "pulls out of the fire for", ing = "pulling out of the fire for", ed = "pulled out of the fire for" } },
			{ root = "save", to = "save", regular = true },
			{ root = "comfort", to = "steady", regular = true },
			{ root = "calm", to = "settle", regular = true },
			{ root = "rest", to = "rest", regular = true },

			-- social
			{ root = "talk", to = "speak", regular = true },
			{ root = "chat", to = "speak", regular = true },
			{ root = "say", to = "say", sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { ed = "said" } },
			{ root = "tell", to = "tell", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { ed = "told" } },
			{ root = "ask", to = "ask", regular = true },
			{ root = "shout", to = "roar", regular = true },
			{ root = "whisper", to = "whisper", regular = true },
			{ root = "laugh", to = "bark a laugh", regular = true, forms = { s = "barks a laugh", ing = "barking a laugh", ed = "barked a laugh" } },
			{ root = "cry", to = "cry", regular = true },
			{ root = "smile", to = "grin", regular = true },
			{ root = "greet", to = "greet", regular = true },
			{ root = "thank", to = "thank", regular = true },
			{ root = "apologize", to = "own the fault", regular = true, forms = { s = "owns the fault", ing = "owning the fault", ed = "owned the fault" } },
			{ root = "warn", to = "give fair warning", regular = true, forms = { s = "gives fair warning", ing = "giving fair warning", ed = "gave fair warning" } },
			{ root = "agree", to = "agree", regular = true },
			{ root = "disagree", to = "see it different", regular = true, forms = { s = "sees it different", ing = "seeing it different", ed = "saw it different" } },
			{ root = "argue", to = "argue", regular = true },
			{ root = "joke", to = "jest", regular = true },
			{ root = "trust", to = "trust", regular = true },
			{ root = "promise", to = "swear an oath", regular = true, forms = { s = "swears an oath", ing = "swearing an oath", ed = "swore an oath" } },
			{ root = "lie", to = "speak false", sourceForms = { s = "lies", ing = "lying", ed = "lied" }, forms = { s = "speaks false", ing = "speaking false", ed = "spoke false" } },
			{ root = "boast", to = "boast", regular = true },
			{ root = "complain", to = "grumble", regular = true },
			{ root = "invite", to = "call", regular = true },
			{ root = "welcome", to = "welcome", regular = true },
			{ root = "hug", to = "clasp arms", regular = true, forms = { s = "clasps arms", ing = "clasping arms", ed = "clasped arms" } },
			{ root = "wave", to = "give a wave", regular = true, forms = { s = "gives a wave", ing = "giving a wave", ed = "gave a wave" } },
			{ root = "remember", to = "remember", regular = true },
			{ root = "forget", to = "forget", sourceForms = { s = "forgets", ing = "forgetting", ed = "forgot" }, forms = { ed = "forgot" } },
			{ root = "obey", to = "obey", regular = true },
			{ root = "command", to = "command", regular = true },
			{ root = "rule", to = "rule", regular = true },
			{ root = "mourn", to = "mourn", regular = true },
			{ root = "bury", to = "bury", sourceForms = { s = "buries", ing = "burying", ed = "buried" } },
			{ root = "pray", to = "call to the ancestors", regular = true, forms = { s = "calls to the ancestors", ing = "calling to the ancestors", ed = "called to the ancestors" } },
			{ root = "curse", to = "curse", regular = true },
			{ root = "swear", to = "swear", sourceForms = { s = "swears", ing = "swearing", ed = "swore" }, forms = { ed = "swore" } },
			{ root = "growl", to = "growl", regular = true },
			{ root = "insult", to = "run down", regular = true, forms = { s = "runs down", ing = "running down", ed = "ran down" } },
			{ root = "forgive", to = "let it lie", sourceForms = { s = "forgives", ing = "forgiving", ed = "forgave" }, forms = { s = "lets it lie", ing = "letting it lie", ed = "let it lie" } },
			{ root = "respect", to = "give honor to", obj = true, regular = true, forms = { s = "gives honor to", ing = "giving honor to", ed = "gave honor to" } },

			-- trade / crafting
			{ root = "buy", to = "pay for", obj = true, sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "pays for", ing = "paying for", ed = "paid for" } },
			{ root = "sell", to = "trade away", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "trades away", ing = "trading away", ed = "traded away" } },
			{ root = "trade", to = "trade", regular = true },
			{ root = "barter", to = "haggle", regular = true },
			{ root = "mine", to = "dig", regular = true },
			{ root = "smith", to = "hammer out", regular = true, forms = { s = "hammers out", ing = "hammering out", ed = "hammered out" } },
			{ root = "forge", to = "forge", regular = true },
			{ root = "build", to = "raise", sourceForms = { s = "builds", ing = "building", ed = "built" }, regular = true },
			{ root = "repair", to = "patch", regular = true },
			{ root = "brew", to = "brew", regular = true },
			{ root = "cook", to = "cook up meat", regular = true, forms = { s = "cooks up meat", ing = "cooking up meat", ed = "cooked up meat" } },
			{ root = "scrounge", to = "scrounge", regular = true },
			{ root = "collect", to = "gather up", regular = true, forms = { s = "gathers up", ing = "gathering up", ed = "gathered up" } },
			{ root = "carry", to = "haul", regular = true },
			{ root = "drag", to = "haul", regular = true },
			{ root = "lift", to = "hoist", regular = true },
			{ root = "pay", to = "pay out", sourceForms = { s = "pays", ing = "paying", ed = "paid" }, forms = { s = "pays out", ing = "paying out", ed = "paid out" } },
			{ root = "cheat", to = "cheat", regular = true },
			{ root = "steal", to = "plunder", sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, regular = true },
			{ root = "craft", to = "craft", regular = true },

			-- dungeon / raid callouts
			{ root = "pull", to = "pull", regular = true }, -- plain dungeon sense; "pull" also exists as a guard word for ambiguous cases
			{ root = "mark", to = "mark", regular = true },
			{ root = "focus", to = "focus", regular = true },
			{ root = "gather", to = "rally up", regular = true, forms = { s = "rallies up", ing = "rallying up", ed = "rallied up" } },
			{ root = "spread", to = "spread out", regular = true, forms = { s = "spreads out", ing = "spreading out", ed = "spread out" } },
			{ root = "position", to = "get in place", regular = true, forms = { s = "gets in place", ing = "getting in place", ed = "got in place" } },
			{ root = "loot", to = "take the spoils", regular = true, forms = { s = "takes the spoils", ing = "taking the spoils", ed = "took the spoils" } },
			{ root = "roll", to = "roll", regular = true },
			{ root = "queue", to = "get in line", regular = true, forms = { s = "gets in line", ing = "getting in line", ed = "got in line" } },
			{ root = "watch", to = "keep an eye on", obj = true, regular = true, forms = { s = "keeps an eye on", ing = "keeping an eye on", ed = "kept an eye on" } },
			{ root = "interrupt", to = "cut off", regular = true, forms = { s = "cuts off", ing = "cutting off", ed = "cut off" } },
			{ root = "count", to = "count down", regular = true, forms = { s = "counts down", ing = "counting down", ed = "counted down" } },
			{ root = "signal", to = "give the word", regular = true, forms = { s = "gives the word", ing = "giving the word", ed = "gave the word" } },
			{ root = "flank", to = "flank", regular = true },
			{ root = "rally", to = "rally", sourceForms = { s = "rallies", ing = "rallying", ed = "rallied" } },

			-- miscellaneous useful
			{ root = "think", to = "say", sourceForms = { s = "thinks", ing = "thinking", ed = "thought" }, forms = { ed = "said" } },
			{ root = "know", to = "know", sourceForms = { s = "knows", ing = "knowing", ed = "knew" }, forms = { ed = "knew" } },
			{ root = "believe", to = "say", regular = true },
			{ root = "understand", to = "follow", sourceForms = { s = "understands", ing = "understanding", ed = "understood" }, regular = true },
			{ root = "learn", to = "learn", regular = true },
			{ root = "teach", to = "show", sourceForms = { s = "teaches", ing = "teaching", ed = "taught" }, forms = { s = "shows", ing = "showing", ed = "showed" } },
			{ root = "need", to = "need", regular = true },
			{ root = "want", to = "want", regular = true },
			{ root = "like", to = "like", regular = true },
			{ root = "love", to = "love", regular = true },
			{ root = "hate", to = "hate", regular = true },
			{ root = "hope", to = "hope", regular = true },
			{ root = "try", to = "try", sourceForms = { s = "tries", ing = "trying", ed = "tried" } },
			{ root = "help", to = "stand with", obj = true, regular = true, forms = { s = "stands with", ing = "standing with", ed = "stood with" } }, -- "aid" converged across voices; this leans on Horde solidarity instead
			{ root = "work", to = "toil", regular = true },
			{ root = "drink", to = "drink grog", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "drinks grog", ing = "drinking grog", ed = "drank grog" } },
			{ root = "eat", to = "feast", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, regular = true },
			{ root = "sing", to = "sing a war song", sourceForms = { s = "sings", ing = "singing", ed = "sang" }, forms = { s = "sings a war song", ing = "singing a war song", ed = "sang a war song" } },
			{ root = "dance", to = "dance", regular = true },
			{ root = "sleep", to = "rest", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "rests", ing = "resting", ed = "rested" } },
			{ root = "wake", to = "rise", sourceForms = { s = "wakes", ing = "waking", ed = "woke" }, forms = { s = "rises", ing = "rising", ed = "rose" } },
			{ root = "see", to = "see", sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = { ed = "saw" } },
			{ root = "look", to = "look", regular = true },
			{ root = "find", to = "find", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { ed = "found" } },
			{ root = "start", to = "start", regular = true },
			{ root = "finish", to = "finish", regular = true },
			{ root = "check", to = "check", regular = true },
			{ root = "worry", to = "fret", regular = true },
			{ root = "decide", to = "decide", regular = true },
			{ root = "plan", to = "plan", regular = true },
			{ root = "change", to = "change", regular = true },
			{ root = "break", to = "break", sourceForms = { s = "breaks", ing = "breaking", ed = "broke" }, forms = { ed = "broke" } },
			{ root = "fix", to = "set right", regular = true, forms = { s = "sets right", ing = "setting right", ed = "set right" } },
			{ root = "open", to = "break open", regular = true, forms = { s = "breaks open", ing = "breaking open", ed = "broke open" } },
			{ root = "close", to = "shut", regular = true },
			{ root = "push", to = "shove", regular = true },
			{ root = "hold", to = "hold", sourceForms = { s = "holds", ing = "holding", ed = "held" }, forms = { ed = "held" } },
			{ root = "drop", to = "drop", regular = true },
			{ root = "pick", to = "pick", regular = true },
			{ root = "give", to = "give", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { ed = "gave" } },
			{ root = "take", to = "take", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { ed = "took" } },
			{ root = "bring", to = "bring", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { ed = "brought" } },
			{ root = "send", to = "send", sourceForms = { s = "sends", ing = "sending", ed = "sent" }, forms = { ed = "sent" } },
			{ root = "listen", to = "listen", regular = true },
			{ root = "read", to = "read", regular = true },
			{ root = "write", to = "mark down", sourceForms = { s = "writes", ing = "writing", ed = "wrote" }, forms = { s = "marks down", ing = "marking down", ed = "marked down" } },
			{ root = "measure", to = "size up", regular = true, forms = { s = "sizes up", ing = "sizing up", ed = "sized up" } },
			{ root = "guess", to = "guess", regular = true },
			{ root = "explain", to = "lay it out", regular = true, forms = { s = "lays it out", ing = "laying it out", ed = "laid it out" } },
			{ root = "suggest", to = "say", regular = true },
			{ root = "suppose", to = "say", regular = true },
			{ root = "mean", to = "mean", sourceForms = { s = "means", ing = "meaning", ed = "meant" }, forms = { ed = "meant" } },
			{ root = "matter", to = "matter", regular = true },
			{ root = "deserve", to = "have earned", regular = true, forms = { s = "has earned", ing = "earning", ed = "earned" } },
			{ root = "explore", to = "scout out", regular = true, forms = { s = "scouts out", ing = "scouting out", ed = "scouted out" } },
			{ root = "hunt", to = "hunt", regular = true },
			{ root = "track", to = "track", regular = true },
			-- "camp" removed: too ambiguous with the common noun ("the camp", "near the camp") for a
			-- word-level verb swap, which has no neighbor-guard support unlike semantics.guards;
			-- see Lexicon/Gaming.lua's chance = 0 note on the same ambiguity.
			{ root = "celebrate", to = "celebrate", regular = true },
		},

		-- ===================================================================
		-- MODIFIERS -- adjectives/adverbs. Blunt, martial coloring.
		-- ===================================================================
		modifiers = {
			good = "strong",
			wonderful = "mighty", lovely = "mighty", great = "mighty", awesome = "mighty",
			amazing = "mighty", excellent = "mighty", impressive = "mighty", powerful = "mighty",
			weak = "puny", small = "puny", tiny = "puny", feeble = "puny",
			brave = "fierce", lazy = "idle", boring = "dull",
			fun = "glorious", funny = "laughable", happy = "glad", sad = "grim",
			stupid = "foolish", dumb = "foolish",
			best = "mightiest", strongest = "mightiest", worst = "weakest",
			hard = "grueling", easy = "simple", loud = "booming",
			dangerous = "deadly", danger = "peril",
			tired = "weary", angry = "wrathful", mad = "wrathful",
			afraid = "fearful", scared = "fearful", rich = "wealthy",
			quiet = "silent", careless = "reckless", clever = "cunning",
			honest = "true", peaceful = "quiet",
			drunk = "sloshed",
			fast = "swift", quick = "swift", slow = "sluggish",
			smart = "sharp-witted", wise = "wise",
			old = "grizzled", ancient = "ancient", young = "young",
			ugly = "hideous", beautiful = "striking", pretty = "striking",
			poor = "beggared",
			proud = "proud", humble = "humble", kind = "kind", cruel = "ruthless", gentle = "gentle",
			heavy = "heavy",
			bright = "blazing", dark = "shadowed",
			cold = "bitter", hot = "scorching",
			dry = "parched", clean = "clean", dirty = "filthy",
			sharp = "keen", dull = "dull",
			early = "early", late = "late",
			long = "long", short = "short",
			tall = "towering", wide = "broad", narrow = "narrow",
			deep = "deep", shallow = "shallow",
			empty = "empty", full = "full",
			fair = "fair", unfair = "unjust",
			lucky = "fortunate", unlucky = "cursed",
			safe = "safe", risky = "risky", calm = "steady", wild = "wild", tame = "tame",
			free = "free", trapped = "trapped",
			broken = "broken", whole = "whole", strong = "mighty",
			fragile = "brittle", sturdy = "sturdy",
			simple = "simple", complex = "tangled", clear = "plain", confusing = "muddled",
			certain = "certain", uncertain = "uncertain",
			ready = "ready", rested = "rested",
			hungry = "ravenous", thirsty = "parched", sick = "sick", healthy = "hale",
			injured = "wounded", hurt = "wounded",
			bored = "restless",
			generous = "open-handed", greedy = "grasping",
			loyal = "true", disloyal = "oathbroken",
			noisy = "booming", calmly = "steadily", quickly = "swiftly", slowly = "slowly",
			carefully = "warily", carelessly = "recklessly",
			bravely = "fiercely", quietly = "silently",
			really = "", very = "", quite = "",
		},

		-- ===================================================================
		-- PHRASES -- idioms, lore sayings, and multi-word (or single standout noun) swaps.
		-- ===================================================================
		phrases = {
			-- lore greetings / partings / idiom
			{ "for the horde", "Lok'tar ogar" },
			{ "very well", "dabu" }, { "ok", "dabu" }, { "okay", "dabu" }, { "alright", "dabu" },
			{ "all right", "dabu" }, { "sure", "dabu" },
			{ "i understand", "dabu" }, { "understood", "dabu" }, { "got it", "dabu" }, { "i see", "dabu" },
			{ "yes sir", "zug zug" }, { "yes ma'am", "zug zug" }, { "work work", "zug zug" },
			{ "ha", "kek" }, { "ha ha", "kek" }, { "hah", "kek" }, { "heh", "kek" },
			{ "on my way", "marching your way, warrior" },
			-- speaker-gendered kinship, see speakerKin() above
			{ "friend", { light = speakerKin(true), heavy = "clanmate" } },
			{ "friends", { light = speakerKin(false), heavy = "clanmates" } },
			{ "dear friend", { light = speakerKin(true), heavy = "clanmate" } },
			{ "brother", { light = "brother", heavy = "clanmate" } },
			{ "brothers", { light = "brothers", heavy = "clanmates" } },
			{ "sister", { light = "sister", heavy = "clanmate" } },
			{ "sisters", { light = "sisters", heavy = "clanmates" } },
			{ "sibling", { light = "sibling", heavy = "clanmate" } },
			{ "siblings", { light = "siblings", heavy = "clanmates" } },
			{ "hero", { light = "hero", heavy = "champion of the Horde" } },
			{ "scout", { light = "scout", heavy = "tracker" } },
			-- softeners and hedges, orcs don't use soft language
			{ "would you mind", "you mind" }, { "would you like", "you want" }, { "could you", "can you" },
			{ "would you kindly", "you" }, { "i beg you", "hear me" },
			{ "i think", "I say" }, { "i believe", "I say" }, { "perhaps", "maybe" },
			{ "a watch", "a timepiece" },
			{ "the pass", "the pass" }, { "no do not", "no, do not" }, { "no dont", "no, dont" },
			{ "sorry", "my fault" }, { "my apologies", "my fault" }, { "my apology", "my fault" },
			{ "no trouble", "no matter" }, { "no problem", "no matter" },
			-- people and family
			{ "younglings", "whelps" }, { "youngling", "whelp" },
			{ "welcome back", "well met again" }, { "welcome", "well met" }, { "no way", "never" },
			{ "boys", "grunts" }, { "kids", "whelps" }, { "kid", "whelp" }, { "baby", "whelp" }, { "child", "whelp" },
			{ "children", "whelps" }, { "mom", "mother" }, { "mum", "mother" }, { "dad", "father" },
			{ "everyone", "every warrior" }, { "everybody", "every warrior" }, { "people", "warriors" },
			{ "girl", "shaman" }, { "woman", "warrior" }, { "man", "warrior" },
			{ "liar", "oathbreaker" }, { "traitor", "oathbreaker" }, { "thief", "sneak" }, { "coward", "weakling" },
			{ "boss", "warchief" }, { "leader", "warchief" }, { "teammate", "clanmate" }, { "teammates", "clanmates" },
			-- the shared Lexicon renders a raid/dungeon boss as "champion" and a tank as "shield-bearer"
			-- before voice rules run
			{ "champion", { light = "beast", heavy = "warlord" } }, { "champions", { light = "beasts", heavy = "warlords" } },
			{ "shield-bearer", { light = "shield-bearer", heavy = "shield-brother" } },
			{ "shield-bearers", { light = "shield-bearers", heavy = "shield-brothers" } },
			{ "need help", "need aid" }, { "needs help", "needs aid" }, { "needed help", "needed aid" },
			{ "some help", "some aid" }, { "your help", "your aid" }, { "my help", "my aid" },
			{ "for help", "for aid" }, { "any help", "any aid" }, { "more help", "more aid" }, { "the help", "the aid" },
			{ "thanks for the help", { light = "my thanks for the aid", heavy = "me thank you, brother" } },
			{ "thank you for the help", { light = "my thanks for the aid", heavy = "me thank you, brother" } },
			{ "group", "war band" }, { "party", "war band" }, { "guild", "clan" }, { "ally", "brother-in-arms" },
			{ "allies", "brothers-in-arms" }, { "monster", "beast" }, { "monsters", "beasts" }, { "mobs", "beasts" },
			{ "cowards", "weaklings" }, { "noob", "whelp" }, { "noobs", "whelps" }, { "victory", "glory" },
			{ "battle", "battle" }, { "war", "war" }, { "healer", "mender" }, { "healers", "menders" },
			{ "stranger", "outsider" }, { "tribe", "clan" },
			{ "enemy", "foe" }, { "enemies", "foes" },
			-- virtue and vice
			{ "respect", "honor" }, { "trust", "honor" },
			{ "promise", "oath" }, { "swear", "oath" },
			-- everyday things
			{ "food", "meat" }, { "money", "coin" }, { "gold coins", "coin" },
			{ "ale", "grog" }, { "beer", "grog" }, { "home", "hearth" }, { "house", "hut" },
			{ "run away", "flee" }, { "escape", "flee" },
			{ "destroy", "smash" }, { "defeat", "crush" },
			{ "died", "fell" }, { "dead", "slain" }, { "die", "fall in battle" },
			{ "together", "as one clan" }, { "again", "once more" },
			-- war and camp
			{ "team", "war band" }, { "army", "horde" }, { "meeting", "war council" }, { "plan", "battle plan" },
			{ "strategy", "battle plan" }, { "village", "clanhold" }, { "town", "clanhold" }, { "city", "stronghold" },
			{ "castle", "fortress" }, { "road", "trail" }, { "weapon", "blade" }, { "gift", "tribute" },
			{ "reward", "spoils" }, { "loot", "spoils" }, { "steal", "plunder" },
			{ "message", "word" }, { "secret", "hidden truth" }, { "interesting", "worth another look" },
			{ "spy", "hidden watcher" }, { "mistake", "error" }, { "journey", "march" },
			{ "alliance", "Alliance" }, { "peace", "quiet" },
			{ "the best", "the mightiest" }, { "the worst", "the weakest" },
			-- common idiom
			{ "good luck", "strength and honor" }, { "bad luck", "ill fortune" },
			{ "watch out", "stay sharp" }, { "look out", "stay sharp" },
			{ "be careful", "mind your blade" }, { "take care", "mind your blade" },
			{ "it's fine", "it is no matter" }, { "don't worry", "do not fear" }, { "no worries", "do not fear" },
			{ "of course", "of course, warrior" }, { "for sure", "of course, warrior" },
			{ "right now", "this instant" },
			{ "a lot of", "much" }, { "a little bit", "a touch" }, { "a little", "a touch" },
			{ "very good", "truly mighty" }, { "very bad", "truly wretched" },
			{ "by the way", "mark this" }, { "in my opinion", "as I see it" },
			{ "to be honest", "plainly spoken" }, { "honestly", "plainly spoken" },
			{ "oh no", "by Grommash" }, { "oh well", "so be it" },
			{ "come on", "move, warriors" }, { "let's go", "to the front" }, { "let's do this", "to battle" },
			{ "good job", "well fought" }, { "well done", "well fought" }, { "nice work", "fought well" },
			{ "good game", "well fought" },
			{ "my bad", "my error" }, { "it's my fault", "my error" }, { "not my fault", "no fault of mine" },
			{ "makes sense", "that rings true" }, { "doesn't make sense", "that rings false" },
			-- these target the uncontracted form, since the pipeline expands "i'm" to "i am"
			-- before phrases run.
			{ "i am hungry", "my belly roars" }, { "i am starving", "I could eat a yak whole" },
			{ "i am tired", "I am weary" }, { "i am exhausted", "I am spent" },
			{ "i am cold", "the wind bites" }, { "i am bored", "this waiting wears on me" },
			{ "long story short", "short of it" }, { "to make a long story short", "short of it" },
			{ "at the end of the day", "when all is done" },
			{ "sooner or later", "sooner or later" }, { "from now on", "from this day" },
			{ "once in a while", "now and again" }, { "every now and then", "now and again" },
			{ "all the time", "always" }, { "most of the time", "most times" }, { "the whole time", "the whole time" },
			{ "right away", "at once" }, { "as soon as possible", "swift as you can" },
			{ "once and for all", "once and for all" },
			{ "little by little", "stride by stride" }, { "step by step", "stride by stride" },
			{ "piece of cake", "nothing to it" }, { "easy as pie", "simple as swinging an axe" },
			{ "hard as a rock", "sturdy as mountain stone" },
			{ "once upon a time", "long ago" },
			{ "the whole thing", "the whole lot" }, { "the whole place", "the whole clanhold" }, { "the whole world", "the whole world" },
			{ "thank goodness", "thank the ancestors" }, { "thank god", "thank the ancestors" },
			{ "oh my god", "by the ancestors" }, { "oh my goodness", "by the ancestors" },
			{ "for goodness sake", "by the Horde" }, { "good grief", "blood and thunder" },
			{ "gut feeling", "warrior's instinct" }, { "sixth sense", "orcish instinct" },
			{ "rule of thumb", "rule of axe and honor" },
			{ "hit the nail on the head", "struck true" }, { "break a leg", "fight well" },
			{ "cross your fingers", "trust to the ancestors" }, { "knock on wood", "trust to the ancestors" },
			{ "better safe than sorry", "better guarded than sorry" },
			{ "actions speak louder than words", "deeds over words" },
			{ "where there's a will there's a way", "a firm will finds a way" },
			{ "when in rome", "among the clans, do as they do" },
			{ "time will tell", "time will tell" }, { "only time will tell", "only time will tell" },
			{ "out of nowhere", "out of nowhere" }, { "out of the blue", "out of nowhere" },
			{ "once more", "once more" }, { "one more time", "once more" },
		},

		-- ===================================================================
		-- GUARDS -- single ambiguous words, resolved by immediate neighbor.
		-- ===================================================================
		guards = {
			{ word = "right", to = "aye", after = { "is", "are", "that's", "thats", "you're", "youre" } },
			{ word = "right", to = "right", notAfter = { "is", "are", "that's", "thats", "you're", "youre" }, notBefore = { "turn", "take", "go" } },
			{ word = "well", to = "aye", atStart = true },
			{ word = "well", to = "strong", after = { "doing", "feeling", "looking" } },
			{ word = "well", to = "fine", notAfter = { "doing", "feeling", "looking" } },
			{ word = "like", to = "fancy", before = { "that", "this", "it" } },
			{ word = "like", to = "like", notBefore = { "that", "this", "it" } },
			{ word = "back", to = "support", after = { "i", "we", "you'll" } },
			-- directional "back" (go/come/fall back) only -- avoid misfiring on the common
			-- "I'm back"/"back shortly" sense, which should stay "back" rather than a swap.
			{ word = "back", to = "back", after = { "get", "go", "come", "head", "turn", "step", "fall", "pull", "sit", "stand", "move" } },
			{ word = "run", to = "manage", before = { "the", "this", "that" } },
			{ word = "run", to = "run", notBefore = { "the", "this", "that" } },
			{ word = "pull", to = "pull", before = { "the", "it", "them" } },
			{ word = "pull", to = "haul", notBefore = { "the", "it", "them" } },
			{ word = "tank", to = "hold the line against", before = { "it", "this", "them", "the", "that", "these", "champion", "beast", "warlord", "boss" } },
			{ word = "tank", to = "hold the line", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "beast", "warlord", "boss" } },
			-- "help" as a noun must not get the verb swap
			{ word = "roll", to = "need roll", after = { "i'll", "we'll", "just" } },
			{ word = "roll", to = "roll", notAfter = { "i'll", "we'll", "just" } },
			{ word = "drop", to = "spoils", after = { "boss", "the" } },
			{ word = "drop", to = "fall", notAfter = { "boss", "the" } },
			{ word = "farm", to = "grind", before = { "it", "this", "gold" } },
			{ word = "farm", to = "steading", notBefore = { "it", "this", "gold" } },
			{ word = "pop", to = "use", before = { "it", "cooldown", "trinket" } },
			{ word = "pop", to = "burst", notBefore = { "it", "cooldown", "trinket" } },
			{ word = "stack", to = "group up", before = { "up", "on" } },
			{ word = "stack", to = "pile", notBefore = { "up", "on" } },
			{ word = "split", to = "split spoils", before = { "loot", "it" } },
			{ word = "split", to = "divide", notBefore = { "loot", "it" } },
			{ word = "wipe", to = "wipe", after = { "we", "that's", "thats" } },
			{ word = "wipe", to = "clean", notAfter = { "we", "that's", "thats" } },
			{ word = "kite", to = "kite", before = { "it", "them" } },
			{ word = "kite", to = "fly a kite", notBefore = { "it", "them" } },
			{ word = "mark", to = "mark", before = { "it", "them", "the" } },
			{ word = "mark", to = "notice", notBefore = { "it", "them", "the" } },
			{ word = "sap", to = "sap", before = { "it", "them" } },
			{ word = "sap", to = "drain", notBefore = { "it", "them" } },
			{ word = "check", to = "check", before = { "it", "this", "that" } },
			{ word = "check", to = "mind", notBefore = { "it", "this", "that" } },
			{ word = "need", to = "need roll", before = { "it", "that", "this" } },
			{ word = "need", to = "need", notBefore = { "it", "that", "this" } },
			{ word = "pass", to = "pass spoils", before = { "it", "that", "on" } },
			{ word = "pass", to = "go by", notBefore = { "it", "that", "on" } },
			{ word = "focus", to = "focus target", before = { "it", "them", "target" } },
			{ word = "focus", to = "focus", notBefore = { "it", "them", "target" } },
			{ word = "spot", to = "spot", before = { "the", "a" } },
			{ word = "spot", to = "notice", after = { "i", "you", "we" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- clause / sentence-structure reshaping.
	-- ===================================================================
	syntax = {
		{ pattern = "^(.-)[Ii] am my apologies(.*)", replace = "%1my fault%2" },
		{ pattern = "^(.-)[Ii] am so my apologies(.*)", replace = "%1my fault%2" },
		{ pattern = "^I am going to (.+)", replace = "Me go %1", minLevel = "heavy", sentenceType = "statement" },
		{ pattern = "^I am not (.+)", replace = "Me no %1", minLevel = "heavy" },
		{ pattern = "^I am (.+)", replace = "Me %1", minLevel = "heavy" },
		{ pattern = "^I will mine (.+)", replace = "Me dig %1", minLevel = "heavy" },
		{ pattern = "^I will not (.+)", replace = "Me no %1", minLevel = "heavy" },
		{ pattern = "^I will (.+)", replace = "Me %1", minLevel = "heavy" },
		{ pattern = "^I would (.+)", replace = "Me %1", minLevel = "heavy" },
		{ pattern = "^I have (.+)", replace = "Me have %1", minLevel = "heavy" },
		{ pattern = "^I think (.+)", replace = "I say %1", chance = 0.7 },
		{ pattern = "^I guess (.+)", replace = "I say %1", chance = 0.6 },
		{ pattern = "^I suppose (.+)", replace = "I say %1", chance = 0.5 },
		{ pattern = "^I do not know (.+)", replace = "I know not %1", minLevel = "heavy" },
		{ pattern = "^do you know (.+)%?$", replace = "you know %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^do you want (.+)%?$", replace = "you want %1?", sentenceType = "question", chance = 0.6 },
		{ pattern = "^would you like (.+)%?$", replace = "you want %1?", sentenceType = "question", chance = 0.6 },
		{ pattern = "^could you (.+)%?$", replace = "can you %1?", sentenceType = "question" },
		{ pattern = "^are you (.+)%?$", replace = "you %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^why don't we (.+)%?$", replace = "why we no %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^why don't you (.+)%?$", replace = "why you no %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^what do you think about (.+)%?$", replace = "what you say of %1?", sentenceType = "question" },
		{ pattern = "^how about we (.+)%?$", replace = "what say we %1?", sentenceType = "suggestive" },
		{ pattern = "^how about (.+)%?$", replace = "what say you to %1?", sentenceType = "suggestive" },
		{ pattern = "^maybe we should (.+)", replace = "we best %1", sentenceType = "suggestive", chance = 0.6 },
		{ pattern = "^we should (.+)", replace = "we best %1", sentenceType = "suggestive", chance = 0.5 },
		{ pattern = "^you should (.+)", replace = "you best %1", sentenceType = "suggestive", chance = 0.5 },
		{ pattern = "^let's (.+)", replace = "let us %1, for the Horde", sentenceType = "suggestive", chance = 0.08 },
		{ pattern = "^please (.+)", replace = "%1", sentenceType = "imperative", chance = 0.5 },
		{ pattern = "^can you please (.+)%?$", replace = "can you %1?", sentenceType = "question" },
		{ pattern = "^go (.+)!$", replace = "move, %1!", sentenceType = "imperative", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^stop (.+)!$", replace = "hold, %1!", sentenceType = "imperative", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^look out!?$", replace = "stay sharp!", sentenceType = "exclamation" },
		{ pattern = "^watch out!?$", replace = "stay sharp!", sentenceType = "exclamation" },
		{ pattern = "^if you (.+), I will (.+)", replace = "if you %1, I %2", minLevel = "heavy" },
		{ pattern = "^even if (.+)", replace = "even if %1, so be it", chance = 0.3 },
		{ pattern = "^unless (.+)", replace = "unless %1, mark me", chance = 0.3 },
		{ pattern = "^kind of (.+)", replace = "a bit %1", minLevel = "heavy" },
		{ pattern = "^sort of (.+)", replace = "a bit %1", minLevel = "heavy" },
		{ pattern = "^this is so (.+)", replace = "this is mighty %1", minLevel = "heavy" },
		{ pattern = "^that is so (.+)", replace = "that is mighty %1", minLevel = "heavy" },
		{ pattern = "^why is this happening", replace = "why does this happen", minLevel = "heavy" },
		{ pattern = "^this is ridiculous", replace = "this is madness", minLevel = "heavy" },
		{ pattern = "^this is unfair", replace = "this is no fair fight", minLevel = "heavy" },
		{ pattern = "^in the morning", replace = "at first light", chance = 0.4 },
		{ pattern = "^at night", replace = "when the fires burn low", chance = 0.4 },
		{ pattern = "^over here!?$", replace = "to me!", sentenceType = "exclamation", minLevel = "heavy" },
		{ pattern = "^over there!?$", replace = "there, look!", sentenceType = "exclamation", minLevel = "heavy" },
		{ pattern = "^heal me!?$", replace = "mender, to me!", sentenceType = "exclamation" },
		{ pattern = "^focus the healer!?$", replace = "focus target on the mender!", sentenceType = "imperative" },
		{ pattern = "^save your cooldowns", replace = "hold your strength back", minLevel = "heavy" },
		{ pattern = "^we need a tank", replace = "we need a shield-bearer", minLevel = "heavy" },
		{ pattern = "^we need a healer", replace = "we need a mender", minLevel = "heavy" },
		{ pattern = "^does anyone need (.+)%?$", replace = "does any warrior need %1?", sentenceType = "question" },
		-- clipped command speech: strip a leading subject pronoun before a verb at heavy, the
		-- way the old voice's terse() helper did ("Me need help" -> "Need help.")
		{ pattern = "^Me (%a.*)", replace = function(s) return s:sub(1, 1):upper() .. s:sub(2) end, minLevel = "heavy", sentenceType = "imperative", chance = 0.4 },
		{ pattern = "^You (%a.*)", replace = function(s) return s:sub(1, 1):upper() .. s:sub(2) end, minLevel = "heavy", sentenceType = "imperative", chance = 0.4 },
		{ pattern = "^Us (%a.*)", replace = function(s) return s:sub(1, 1):upper() .. s:sub(2) end, minLevel = "heavy", sentenceType = "imperative", chance = 0.4 },
		{ pattern = "^Me (%a.*)", replace = function(s) return s:sub(1, 1):upper() .. s:sub(2) end, minLevel = "heavy", chance = 0.18 },
		{ pattern = "^You (%a.*)", replace = function(s) return s:sub(1, 1):upper() .. s:sub(2) end, minLevel = "heavy", chance = 0.18 },
		{ pattern = "^Us (%a.*)", replace = function(s) return s:sub(1, 1):upper() .. s:sub(2) end, minLevel = "heavy", chance = 0.18 },
	},

	-- ===================================================================
	-- PHONOLOGY -- Orc speech is grammar-simplification, not sound-shift, so this voice has
	-- no systematic phonology rules (none required by the schema).
	-- ===================================================================
	phonology = {
		rules = {},
		exclude = {},
	},

	-- ===================================================================
	-- CADENCE -- punctuation / filler shaping. Orcs don't use soft language.
	-- ===================================================================
	cadence = {
		stripSofteners = { "please", "kindly", "just", "really", "very", "quite" },
		punctuation = {
			-- note: unlike some sibling voices, Orc does not strip commas globally -- the old
			-- voice only collapsed commas to periods at heavy, and a global strip would eat the
			-- comma racialGloss relies on right after an in-universe saying (see tests/run.lua's
			-- "racial gloss" checks, which run at light level).
			stripTrailingFiller = { "you know%??$", "right%??$", "okay%??$" },
			exclamationChance = 0.2,
		},
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies and cooldown-gated flavor lines.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = {
				mode = "replace",
				triggers = { "hi", "hello", "hiya", "hey", "yo", "greetings", "ho", "sup", "howdy", "hi there", "hello there", "hey there", "well met" },
				phrases = { "Throm-ka", "Lok'tar", "Throm-ka, warrior", "Strength and honor", "Strength to you, warrior", "Ho, Horde!" },
			},
			parting = {
				mode = "replace",
				triggers = { "bye", "goodbye", "see you", "see ya", "cya", "later", "farewell", "night", "gn", "until next time" },
				phrases = { "Lok'tar ogar", "Lok'tar", "Strength and honor", "Aka'Magosh", "May your axe stay sharp", "Until battle calls again" },
			},
			agreement = {
				mode = "replace",
				triggers = { "yes", "yeah", "yep", "yup", "sure", "ok", "okay", "alright", "aye", "indeed", "agreed", "very well" },
				phrases = { "Aye", "Lok'tar, aye", "It is so" },
			},
			disagreement = {
				mode = "replace",
				triggers = { "no", "nope", "nah", "never", "no way" },
				phrases = { "No", "Never", "It is not so" },
			},
			thanks = {
				mode = "replace",
				triggers = { "thanks", "thank you", "thx", "ty", "thankyou", "tysm", "many thanks" },
				phrases = { "Aka'magosh", "My thanks, brother", "You have my gratitude, warrior", "Well done, brother" },
			},
			apology = {
				mode = "replace",
				triggers = { "sorry", "my bad", "apologies", "my apologies", "my fault" },
				phrases = { "I have erred", "My honor is stained", "Forgive me, warrior" },
			},
			warning = {
				mode = "replace",
				triggers = { "watch out", "look out", "careful", "be careful", "danger", "incoming" },
				phrases = { "Guard yourself", "Keep your axe up", "Watch your flank" },
			},
			battlecry = {
				mode = "replace",
				triggers = { "charge", "attack", "kill it", "get them", "for the alliance", "for the horde", "lets go", "let's go" },
				phrases = { "For the Horde", "Blood and thunder, strike", "Cut them down" },
				requiresCombatVerb = false,
			},
			victory = {
				mode = "replace",
				triggers = { "we won", "victory", "gg", "good game", "well played", "gg wp", "well fought, well done", "gg ez", "well fought, and easily done", "well fought", "a fine fight", "good fight" },
				phrases = { "Fought with honor", "Strength and honor", "Lok'tar ogar", "A worthy fight" },
			},
			waiting = {
				mode = "replace",
				-- the global lexicon normalizes brb/bbl/bbs to these neutral phrases before this
				-- voice ever sees the remark, so all of them must be listed as triggers too.
				triggers = {
					"wait", "hold on", "one sec", "give me a sec", "brb",
					"back shortly", "back in a moment", "back later", "back soon",
					"i will return shortly", "i will return later", "i will return soon",
				},
				phrases = { "Hold", "Hold a moment", "Stay your hand" },
			},
			resources = {
				mode = "replace",
				triggers = { "low on mana", "oom", "no mana", "out of mana", "need mana" },
				phrases = { "My spirit runs dry", "My power wanes" },
			},
			readyCheck = {
				mode = "replace",
				triggers = { "ready", "im ready", "i am ready", "ready check", "are we ready", "are you ready" },
				phrases = { "My axe is ready", "Ready for battle", "Lok'tar, ready" },
			},
			notReady = {
				mode = "replace",
				triggers = { "not ready", "one moment", "not yet" },
				phrases = { "Hold, not yet", "Give me a moment, warrior" },
			},
			idk = {
				mode = "replace",
				triggers = { "idk", "i dont know", "i don't know", "i do not know", "dunno", "not sure" },
				phrases = { "I know not", "The ancestors have not told me" },
			},
			lol = {
				mode = "replace",
				triggers = { "lol", "lmao", "haha", "hahaha", "rofl", "ha", "hehe", "heh" },
				phrases = { "HAR", "Har har", "*barks a laugh*" },
			},
			wow = {
				mode = "replace",
				triggers = { "wow", "whoa", "woah", "omg", "by the ancestors", "by the spirits", "great spirits" },
				phrases = { "By the ancestors", "Blood and thunder" },
			},
			congrats = {
				mode = "replace",
				triggers = { "congrats", "congratulations", "nice job", "well earned" },
				phrases = { "Well fought, warrior", "A worthy victory", "Lok'tar ogar" },
			},
			drinking = {
				mode = "replace",
				triggers = { "cheers", "to your health", "bottoms up" },
				phrases = { "To your health, warrior", "Raise your cup", "Grog for everyone" },
			},
			smalltalk = {
				mode = "replace",
				triggers = { "how are you", "how's it going", "hows it going", "whats up", "what's up", "sup", "how fare you" },
				phrases = { "How fares the war band", "Still standing", "Strong as ever", "Ready for battle", "Unbroken" },
			},
			-- Battle cry, only on exclamations that mention a fight (no stock openers or leads:
			-- the voice comes from word choice, see docs/VOICE_THEMES.md rule 1).
			exclaimTail = {
				mode = "suffix",
				sentenceTypes = { exclamation = true },
				requiresCombatVerb = true,
				combatPattern = "fight",
				phrases = { "Lok'tar ogar!", "For the Horde!", "Blood and thunder!", "Victory or death!", "Strength and honor!" },
			},
		},
	},
})
