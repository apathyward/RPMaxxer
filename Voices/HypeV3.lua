-- Hype Teammate: a personality voice, selectable instead of a race/class/form on any channel
-- (it no longer layers onto one). Always ALL CAPS. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Hype.lua - restructured, not
-- reinvented. Relentlessly positive and encouraging, like the best cheerleader in the raid.
-- Light: upbeat. Heavy: full hype-squad energy, more exclamation and rallying cries.
-- DISCLAIMER (shown in the settings UI): this voice rewrites tone dramatically, so it is not
-- picked by default for any channel and the UI nudges players to check the preview before using it.
local _, ns = ...
ns.RegisterVoiceV2({
	meta = {
		id = "hype",
		label = "Hype Teammate",
		kind = "personality",
		allUpper = true,
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.04 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.25 },
		},
		disclaimer = "Hype Teammate rewrites your message with relentless cheerleader energy as your main voice - check the preview before anything serious goes out. Layered on top of a race/class voice, it only adds hype leads/tails and exclamation points.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as the animal-form voices).
	-- ===================================================================
	semantics = {
		phrases = {
			{ "herbs", { light = "herbs", heavy = "epic herbs" } },
			{ "dungeon", { light = "epic dungeon", heavy = "epic dungeon" } },
			{ "mages", { light = "mages", heavy = "fire mages" } },
			{ "mob", { light = "insane mob", heavy = "insane mob" } },
			{ "mobs", { light = "insane mobs", heavy = "insane mobs" } },
			{ "captain", { light = "captain", heavy = "legendary captain" } },
			{ "hound", { light = "hound", heavy = "epic hound" } },
			{ "sidekick", { light = "sidekick", heavy = "legendary sidekick" } },
			{ "priest", { light = "priest", heavy = "legendary priest" } },
			{ "rogue", { light = "rogue", heavy = "insane rogue" } },
			{ "auction hall", { light = "epic auction hall", heavy = "epic auction hall" } },
			{ "thief", { light = "thief", heavy = "legendary thief" } },
			{ "tips", { light = "fire tips", heavy = "fire tips" } },
			{ "helmet", { light = "helmet", heavy = "fire helmet" } },
			{ "pack", { light = "pack", heavy = "epic pack" } },
			{ "portal", { light = "portal", heavy = "epic portal" } },
			{ "flasks", { light = "flasks", heavy = "fire flasks" } },
			{ "bandages", { light = "bandages", heavy = "fire bandages" } },
			{ "gear", { light = "gear", heavy = "fire gear" } },
			{ "guild", { light = "guild", heavy = "hype guild" } },
			{ "a lot of", { light = "a lot of", heavy = "an insane amount of" } },
			{ "fun", { light = "hype", heavy = "hype" } },
			{ "dragon", { light = "dragon", heavy = "legendary dragon" } },
			{ "loot", { light = "epic loot", heavy = "epic loot" } },
			{ "inn", { light = "hype inn", heavy = "legendary inn" } },
			{ "cave", { light = "epic cave", heavy = "epic cave" } },
			{ "chest", { light = "epic chest", heavy = "legendary chest" } },
			{ "blade", { light = "fire blade", heavy = "legendary blade" } },
			{ "damage", { light = "damage", heavy = "epic damage" } },
			{ "best", { light = "best", heavy = "the absolute best" } },
			{ "city", { light = "hub", heavy = "legendary city" } },
			{ "great", { light = "epic", heavy = "insane" } },
			{ "awesome", { light = "epic", heavy = "legendary" } },
			{ "good", { light = "fire", heavy = "unreal" } },
			{ "hard", { light = "crazy", heavy = "insane" } },
			{ "cave", { light = "epic cave", heavy = "insane cave" } },
			{ "gold", { light = "epic gold", heavy = "epic gold" } },
			{ "mender", { light = "healer", heavy = "legendary mender" } },
			{ "blade", { light = "fire blade", heavy = "fire blade" } },
			{ "herbs", { light = "herbs", heavy = "unreal herbs" } },
			{ "chest", { light = "epic chest", heavy = "epic chest" } },
			{ "inn", { light = "hype inn", heavy = "hype inn" } },
			{ "steed", { light = "epic mount", heavy = "legendary mount" } },
			{ "mount", { light = "epic mount", heavy = "legendary mount" } },
			{ "drop", { light = "epic drop", heavy = "insane drop" } },
			{ "hub", { light = "hub", heavy = "crazy hub" } },
			{ "merchant", { light = "merchant", heavy = "unreal merchant" } },
			{ "gate", { light = "epic gate", heavy = "epic gate" } },
			{ "plan", { light = "plan", heavy = "insane plan" } },
			{ "nobody", { light = "nobody", heavy = "literally nobody" } },
			{ "champion", { light = "boss", heavy = "legendary boss" } },
			{ "mage", { light = "mage", heavy = "fire mage" } },
			{ "raid", { light = "raid", heavy = "hype raid" } },
			{ "squad", { light = "squad", heavy = "hype squad" } },
			{ "mission", { light = "mission", heavy = "insane mission" } },
			{ "you all", { "the squad", "all of you legends", "team" } }, -- yall / y'all / you guys arrive here as "you all"
			{ "my name is", { "you can call me", "I'm", "name's", "it's", "glad to say I'm" } },

			-- people
			{ "friend", { "legend", "champ" } }, { "friends", { "legends", "champs" } },
			{ "dear friend", "legend" }, { "buddy", "champ" }, { "pal", "champ" }, { "mate", "champ" },
			{ "ally", "squadmate" }, { "an ally", "a squadmate" }, { "allies", "squadmates" },
			{ "enemy", "challenger" }, { "an enemy", "a challenger" }, { "enemies", "challengers" },
			{ "monster", "big bad" }, { "monsters", "big bads" }, { "mob", "pack" }, { "mobs", "packs" },
			{ "everyone", "the whole squad" }, { "everybody", "the whole squad" }, { "people", "legends" },
			{ "youngling", "rookie" }, { "younglings", "rookies" },
			-- the shared Lexicon renders a raid/dungeon boss as "champion", a tank as "shield-bearer"
			-- and a group as "band"
			{ "champion", { light = "boss", heavy = "FINAL BOSS" } }, { "champions", { light = "bosses", heavy = "FINAL BOSSES" } },
			{ "a champion", { light = "a boss", heavy = "a FINAL BOSS" } },
			{ "boss", { light = "boss", heavy = "FINAL BOSS" } }, { "bosses", { light = "bosses", heavy = "FINAL BOSSES" } },
			{ "a boss", { light = "a boss", heavy = "a FINAL BOSS" } },
			{ "shield-bearer", "tank" }, { "shield-bearers", "tanks" }, { "a shield-bearer", "a tank" },
			{ "healer", "healer" }, { "mender", "healer" }, { "menders", "healers" },
			{ "band", "squad" }, { "bands", "squads" }, { "a band", "a squad" }, { "group", "squad" }, { "groups", "squads" },
			{ "a group", "a squad" }, { "party", "squad" }, { "the party", "the squad" },

			-- money and loot (the Lexicon renders gold as "coin" and the noun/verb loot as "spoils")
			{ "coin", "gold" }, { "coins", "gold" }, { "gold coins", "gold" },
			{ "money", "bank" }, { "spoils", "loot" }, { "treasure", "loot" }, { "reward", "drop" }, { "rewards", "drops" },
			{ "price", "cost" },

			-- places and things
			{ "home", "home base" }, { "go home", "head home" }, { "going home", "heading home" }, { "at home", "at home base" },
			{ "hut", "base" }, { "a hut", "a base" }, { "house", "base" },
			{ "the town", "the hub" }, { "in town", "in the hub" }, { "to town", "to the hub" }, { "a town", "a hub" }, { "town", "hub" },
			{ "weapon", { light = "loadout", heavy = "fire loadout" } }, { "weapons", { light = "loadouts", heavy = "fire loadouts" } }, { "sword", "blade" }, { "swords", "blades" },
			{ "battle", "showdown" }, { "battles", "showdowns" }, { "a battle", "a showdown" }, { "the battle", "the showdown" },
			{ "a fight", "a showdown" }, { "the fight", "the showdown" }, { "this fight", "this showdown" },
			{ "that fight", "that showdown" }, { "great fight", "legendary showdown" }, { "big fight", "huge showdown" },
			{ "good fight", { light = "sick showdown", heavy = "GOATED showdown" } },
			{ "a good fight", { light = "a sick showdown", heavy = "a GOATED showdown" } },
			{ "a great fight", { light = "a legendary showdown", heavy = "an ABSOLUTELY LEGENDARY showdown" } },
			{ "a fine fight", "a clean showdown" }, { "fine fight", "clean showdown" }, { "well fought", "well played" }, { "good fortune", "good luck" }, { "good fighting", "good showdowns" },
			{ "first fight", "first showdown" }, { "next fight", "next showdown" }, { "last fight", "last showdown" },
			{ "amazing fight", "unreal showdown" }, { "awesome fight", "unreal showdown" }, { "epic fight", "epic showdown" },
			{ "hard fight", "sweaty showdown" }, { "tough fight", "sweaty showdown" }, { "long fight", "long showdown" },
			{ "brutal fight", "brutal showdown" }, { "final fight", "final showdown" }, { "boss fight", "boss showdown" },
			{ "mighty fight", "legendary showdown" }, { "our fight", "our showdown" }, { "my fight", "my showdown" },
			{ "your fight", "your showdown" }, { "their fight", "their showdown" }, { "no fight", "no showdown" },
			{ "run it", "send it" },
			{ "the fights", "the showdowns" }, { "all fights", "all showdowns" },
			{ "easy fight", "easy showdown" }, { "simple fight", "easy showdown" }, { "quick fight", "quick showdown" },
			{ "fair fight", "fair showdown" }, { "real fight", "real showdown" }, { "whole fight", "whole showdown" },
			{ "entire fight", "entire showdown" }, { "bloody fight", "bloody showdown" }, { "clean fight", "clean showdown" },
			{ "nice fight", "clean showdown" }, { "bad fight", "rough showdown" }, { "terrible fight", "rough showdown" },
			{ "small fight", "tiny showdown" }, { "wonderful fight", "unreal showdown" }, { "one fight", "one showdown" },
			{ "another fight", "another showdown" }, { "every fight", "every showdown" }, { "each fight", "each showdown" },
			{ "any fight", "any showdown" },

			-- Lexicon pre-renames that need undoing or a/an patching
			{ "an mighty", "a legendary" }, { "an simple", "an easy" }, { "an wrathful", "a fired up" },
			{ "an ale", "a brew" }, { "ale", "brew" }, { "ales", "brews" },
			{ "warband", "guild" }, { "warbands", "guilds" }, { "task", { light = "mission", heavy = "epic mission" } }, { "tasks", { light = "missions", heavy = "epic missions" } },
			{ "creature", "mob" }, { "creatures", "mobs" }, { "tavern", "lounge" }, { "taverns", "lounges" },
			{ "fall as one", "wipe" }, { "falls as one", "wipes" }, { "fell as one", "wiped" }, { "falling as one", "wiping" },
			{ "companion", "sidekick" }, { "companions", "sidekicks" }, { "an companion", "a sidekick" },
			{ "what in the nether", "what the heck" }, { "great spirits", "oh my gosh" },
			{ "by the ancestors", "WOW" }, { "by the spirits", "WOW" },
			{ "very well", "all set" }, { "how come", "why" }, { "cannot wait to", "so hyped to" }, { "can not wait to", "so hyped to" },
			{ "fought well", "showed out" },
			{ "attack until", "go in until" }, { "attack when", "go in when" }, { "attack while", "go in while" },
			{ "attack before", "go in before" }, { "attack first", "go in first" }, { "attack now", "go in now" },
			{ "attack and", "go in and" }, { "attack or", "go in or" }, { "attacking and", "going in and" },
			{ "attack on", "assault on" }, { "an attack", "a hit" }, { "the attack", "the hit" }, { "fight well", "show out" }, { "fighting well", "showing out" }, { "fights well", "shows out" },
			{ "fought hard", "went hard" }, { "fight hard", "go hard" }, { "fighting hard", "going hard" }, { "fights hard", "goes hard" },
			{ "fought bravely", "went hard" }, { "fight bravely", "go hard" }, { "fought together", "squared up together" },
			{ "go back in a moment", "go, back in a sec" }, { "go back shortly", "go, back in a sec" }, { "go be right back", "go, brb" }, { "if you would", { light = "please", heavy = "pretty please" } },
			{ "my apologies", "my mistake" }, { "am my apologies", "am sorry" }, { "am my bad", "am sorry" }, { "am my fault", "am sorry" },
			{ "my apologies for", "sorry for" }, { "my apologies to", "sorry to" }, { "my bad for", "sorry for" }, { "my fault for", "sorry for" },
			{ "good night", "nighty night" }, { "good morning", "rise and grind" }, { "good evening", "evening" },
			{ "good afternoon", "afternoon" }, { "thank you so much", "huge thanks" }, { "thanks so much", "huge thanks" },
			{ "thanks a lot", "huge thanks" }, { "thank you very much", "huge thanks" }, { "thank you", { light = "big thanks", heavy = "HUGE thanks" } },
			{ "aye", "absolutely" }, { "ho", "hey" }, { "take care of", "look after" }, { "happy name day", "huge birthday" },
			{ "name day", "birthday" }, { "well earned", "HUGE congrats" }, { "advancement", "promotion" }, { "uproarious", "hilarious" },
			{ "would you kindly", "can you please" }, { "i beg you", "pretty please" }, { "sleep well", "rest well" }, { "slept well", "rested well" },
			{ "nice to meet you", "stoked to squad up with you" }, { "pleased to meet you", "stoked to squad up with you" },
			{ "campaign", "run" }, { "the kill", "the takedown" }, { "a kill", "a takedown" }, { "my kill", "my takedown" },
			{ "your kill", "your takedown" }, { "first kill", "first takedown" }, { "last kill", "last takedown" }, { "easily done", "EZ" }, { "my fault", "my mistake" }, { "thanks for", "props for" }, { "thanks to", "props to" },
			{ "war band", "raid" }, { "war bands", "raids" }, { "war party", "raid" }, { "war parties", "raids" },
			{ "marching to war", "raiding" }, { "my bad", "my mistake" },
			{ "greetings everyone", "hey squad" }, { "greetings everybody", "hey squad" }, { "greetings all", "hey squad" },
			{ "greetings friends", "hey legends" }, { "greetings", "hey" },
			{ "farewell everyone", "later, squad" }, { "farewell all", "later, squad" }, { "farewell", "later" },

			-- more nouns
			{ "armor", "drip" }, { "arms and armor", "gear" }, { "city", "hub" }, { "cities", "hubs" }, { "road", "route" }, { "roads", "routes" },
			{ "leader", "captain" }, { "leaders", "captains" }, { "player", "gamer" }, { "players", "gamers" },
			{ "man", "dude" }, { "men", "dudes" }, { "woman", "legend" }, { "women", "legends" },
			{ "kid", "rookie" }, { "kids", "rookies" },
			{ "every day", "every single day" }, { "all day", "all day long" }, { "all night", "all night long" },
			{ "food and drink", "fuel and refills" }, { "some sleep", "some rest" }, { "need sleep", "need some rest" },
			{ "more sleep", "more rest" }, { "enough sleep", "enough rest" }, { "of sleep", "of rest" },
			{ "go to sleep", "go recharge" }, { "going to sleep", "going to recharge" }, { "went to sleep", "went to recharge" },

			-- movement and verb collocations (verbs that are too ambiguous for a flat swap)
			{ "go to", "head to" }, { "goes to", "heads to" }, { "went to", "headed to" }, { "go back", "head back" },
			{ "went back", "headed back" }, { "go into", "charge into" }, { "go in", "charge in" }, { "go with", "roll with" },
			{ "come back", "roll back" }, { "came back", "rolled back" }, { "comes back", "rolls back" }, { "coming back", "rolling back" },
			{ "come on", "c'mon" }, { "take down", "drop" }, { "took down", "dropped" }, { "taking down", "dropping" },
			{ "take on", "face" }, { "took on", "faced" }, { "taking on", "facing" },
			{ "stay here", "post up here" }, { "stay there", "post up there" }, { "stay behind", "post up behind" },
			{ "stay with", "post up with" }, { "stay close", "post up close" }, { "stay put", "post up" }, { "stay back", "hang back" },
			{ "stayed", "posted up" }, { "staying here", "posting up here" }, { "staying behind", "posting up behind" },
			{ "get a", "snag a" }, { "get the", "snag the" }, { "get some", "snag some" }, { "get more", "snag more" },
			{ "get my", "snag my" }, { "get your", "snag your" }, { "get our", "snag our" }, { "get ready", "lock in" },
			{ "make a", "cook up a" }, { "made a", "cooked up a" }, { "making a", "cooking up a" },
			{ "try to", "push to" }, { "tried to", "pushed to" }, { "trying to", "pushing to" }, { "tries to", "pushes to" },
			{ "start to", "begin to" }, { "starting to", "beginning to" }, { "started to", "began to" },
			{ "think about", "chew on" }, { "thinking about", "chewing on" }, { "thought about", "chewed on" },
			{ "look at", "check out" }, { "looks at", "checks out" }, { "looked at", "checked out" }, { "looking at", "checking out" },
			{ "look for", "hunt for" }, { "looks for", "hunts for" }, { "looked for", "hunted for" }, { "looking for", "hunting for" },
			{ "watch the", "keep eyes on the" }, { "watch your", "keep eyes on your" }, { "watch my", "keep eyes on my" },
			{ "watch for", "keep eyes out for" }, { "call for", "shout for" }, { "called for", "shouted for" }, { "calling for", "shouting for" },
			{ "cast a", "fire off a" }, { "cast the", "fire off the" }, { "to cast", "to fire off" }, { "will cast", "will fire off" },
			{ "can cast", "can fire off" }, { "must cast", "must fire off" }, { "casting", "firing off" }, { "casts", "fires off" },
			{ "leave the", "bail on the" }, { "leave this", "bail on this" }, { "leave our", "bail on our" }, { "leave my", "bail on my" },
			{ "leave now", "bail now" }, { "leave early", "bail early" }, { "leaves the", "bails on the" }, { "leaving the", "bailing on the" },
			{ "leaving now", "bailing now" }, { "leaving early", "bailing early" }, { "left the", "bailed on the" },
			{ "food", "fuel" }, { "a drink", "a refill" }, { "the drink", "the refill" },
			{ "deep delve", "dungeon" }, { "deep delves", "dungeons" }, { "the deep delve", "the dungeon" },
			{ "a deep delve", "a dungeon" }, { "steed", "mount" }, { "chapel", "church" }, { "fowl", "bird" },
			{ "call forth", "summon" }, { "calls forth", "summons" }, { "called forth", "summoned" }, { "calling forth", "summoning" },

			-- frames
			{ "need help", "need backup" }, { "needs help", "needs backup" }, { "some help", "some backup" },
			{ "your help", "your clutch backup" }, { "my help", "my backup" }, { "the help", "the backup" },
			{ "for help", "for backup" }, { "any help", "any backup" }, { "more help", "more backup" },
			{ "help me", "back me up" }, { "help you", "back you up" }, { "help us", "back us up" },
			{ "help them", "back them up" }, { "help him", "back him up" }, { "help her", "back her up" },
			{ "meet me", "squad up with me" }, { "meet us", "squad up with us" }, { "meet you", "squad up with you" },
			{ "meet up", "squad up" }, { "meet at", "squad up at" }, { "meet in", "squad up in" },
			{ "meet here", "squad up here" }, { "meet there", "squad up there" },
			{ "give up", "tap out" }, { "gave up", "tapped out" }, { "giving up", "tapping out" }, { "gives up", "taps out" },
			{ "take care", "stay legendary" },
			{ "bring it", "BRING IT" },
			{ "go now", "charge in now" }, { "go first", "charge in first" }, { "go ahead", "charge in" },
			{ "let us go", "let's roll" }, { "let us run it", "let's send it" },
			{ "to be honest", "no cap" }, { "honestly", "no cap" },
			{ "we are back", "we're so back" }, { "we're back", "we're so back" },
			{ "a victory", "a massive W" }, { "victory", "the W" }, { "well played", "well played" }, { "good game", "good game" },
			{ "almost dead", "almost cooked" },
			-- raw "sure" is always pre-rewritten by the shared lexicon to "indeed" before this
			-- voice ever sees it, so both arrive here together.
			{ "indeed", "for sure" },
			{ "good luck", "go get 'em" }, { "congratulations", "HUGE congrats" }, { "congrats", "HUGE congrats" },
		},

		verbs = {
			-- combat
			{ root = "kill", to = { light = "delete", heavy = "OBLITERATE" }, sourceForms = { s = "kills", ing = "killing", ed = "killed" }, forms = { s = { light = "deletes", heavy = "OBLITERATES" }, ing = { light = "deleting", heavy = "OBLITERATING" }, ed = { light = "deleted", heavy = "OBLITERATED" } } },
			{ root = "slay", to = { light = "delete", heavy = "OBLITERATE" }, sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = { light = "deletes", heavy = "OBLITERATES" }, ing = { light = "deleting", heavy = "OBLITERATING" }, ed = { light = "deleted", heavy = "OBLITERATED" } } },
			{ root = "destroy", to = { light = "demolish", heavy = "OBLITERATE" }, regular = true, forms = { s = { light = "demolishes", heavy = "OBLITERATES" }, ing = { light = "demolishing", heavy = "OBLITERATING" }, ed = { light = "demolished", heavy = "OBLITERATED" } } },
			{ root = "defeat", to = "demolish", regular = true, forms = { s = "demolishes", ing = "demolishing", ed = "demolished" } },
			{ root = "fight", to = "throw down with", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "throws down with", ing = "throwing down with", ed = "threw down with" } },
			{ root = "win", to = { light = "win", heavy = "clutch" }, sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = { light = "wins", heavy = "clutches" }, ing = { light = "winning", heavy = "clutching" }, ed = { light = "won", heavy = "clutched" } } },
			{ root = "defend", to = "lock down", sourceForms = { s = "defends", ing = "defending", ed = "defended" }, forms = { s = "locks down", ing = "locking down", ed = "locked down" } },
			{ root = "protect", to = "shield", regular = true },

			-- movement
			{ root = "run", to = "sprint", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "sprints", ing = "sprinting", ed = "sprinted" } },
			{ root = "hurry", to = "sprint", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "sprints", ing = "sprinting", ed = "sprinted" } },
			{ root = "flee", to = "bail", regular = true, sourceForms = { s = "flees", ing = "fleeing", ed = "fled" } },
			{ root = "wait", to = "hold up", sourceForms = { s = "waits", ing = "waiting", ed = "waited" }, forms = { s = "holds up", ing = "holding up", ed = "held up" } },

			-- support / trade
			{ root = "heal", to = { light = "super-heal", heavy = "MEGA-heal" }, regular = true, forms = { s = { light = "super-heals", heavy = "MEGA-heals" }, ing = { light = "super-healing", heavy = "MEGA-healing" }, ed = { light = "super-healed", heavy = "MEGA-healed" } } },
			{ root = "give", to = "toss", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "tosses", ing = "tossing", ed = "tossed" } },
			{ root = "take", to = "grab", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "grabs", ing = "grabbing", ed = "grabbed" } },
			{ root = "find", to = { light = "find", heavy = "FIND" }, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = { light = "finds", heavy = "FINDS" }, ing = { light = "finding", heavy = "FINDING" }, ed = { light = "found", heavy = "FOUND" } } },
			{ root = "need", to = { light = "need", heavy = "NEED" }, sourceForms = { s = "needs", ing = "needing", ed = "needed" }, forms = { s = { light = "needs", heavy = "NEEDS" }, ing = { light = "needing", heavy = "NEEDING" }, ed = { light = "needed", heavy = "NEEDED" } } },
			{ root = "want", to = { light = "want", heavy = "WANT" }, sourceForms = { s = "wants", ing = "wanting", ed = "wanted" }, forms = { s = { light = "wants", heavy = "WANTS" }, ing = { light = "wanting", heavy = "WANTING" }, ed = { light = "wanted", heavy = "WANTED" } } },
			{ root = "come", to = "pull up", sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { s = "pulls up", ing = "pulling up", ed = "pulled up" } },
			{ root = "say", to = { light = "say", heavy = "SAY" }, sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = { light = "says", heavy = "SAYS" }, ing = { light = "saying", heavy = "SAYING" }, ed = { light = "said", heavy = "SAID" } } },
			{ root = "know", to = { light = "know", heavy = "KNOW" }, sourceForms = { s = "knows", ing = "knowing", ed = "knew" }, forms = { s = { light = "knows", heavy = "KNOWS" }, ing = { light = "knowing", heavy = "KNOWING" }, ed = { light = "knew", heavy = "KNEW" } } },
			{ root = "tell", to = { light = "tell", heavy = "TELL" }, sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = { light = "tells", heavy = "TELLS" }, ing = { light = "telling", heavy = "TELLING" }, ed = { light = "told", heavy = "TOLD" } } },
			{ root = "ask", to = { light = "ask", heavy = "ASK" }, regular = true, forms = { s = { light = "asks", heavy = "ASKS" }, ing = { light = "asking", heavy = "ASKING" }, ed = { light = "asked", heavy = "ASKED" } } },
			{ root = "bring", to = { light = "bring", heavy = "BRING" }, sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = { light = "brings", heavy = "BRINGS" }, ing = { light = "bringing", heavy = "BRINGING" }, ed = { light = "brought", heavy = "BROUGHT" } } },
			{ root = "follow", to = "trail", regular = true, forms = { s = "trails", ing = "trailing", ed = "trailed" } },
			{ root = "join", to = "team up with", obj = true, regular = true, forms = { s = "teams up with", ing = "teaming up with", ed = "teamed up with" } },
			{ root = "meet", to = "link up with", obj = true, sourceForms = { s = "meets", ing = "meetingx", ed = "met" }, forms = { s = "links up with", ing = "linking up with", ed = "linked up with" } },
			{ root = "buy", to = "snag", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "snags", ing = "snagging", ed = "snagged" } },
			{ root = "sell", to = "flip", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "flips", ing = "flipping", ed = "flipped" } },
			{ root = "eat", to = "chow down on", obj = true, sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "chows down on", ing = "chowing down on", ed = "chowed down on" } },
			{ root = "sleep", to = "crash", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "crashes", ing = "crashing", ed = "crashed" } },
			{ root = "start", to = "kick off", regular = true, forms = { s = "kicks off", ing = "kicking off", ed = "kicked off" } },
		},

		modifiers = {
			["anyone"] = { light = "anyone", heavy = "ANYBODY OUT THERE" },
			["someone"] = { light = "someone", heavy = "SOMEBODY" },
			["amusing"] = { light = "amusing", heavy = "HILARIOUS" },
			["tips"] = { light = "tips", heavy = "PRO TIPS" },
			["hard"] = { light = "hard", heavy = "SWEATY" },
			["tough"] = { light = "tough", heavy = "SWEATY" },
			["fun"] = { light = "fun", heavy = "A BLAST" },
			awful = { light = "rough", heavy = "absolutely cooked" },
			careful = { light = "careful", heavy = "LOCKED IN" },
			lot = { light = "lot", heavy = "TON" },
			good = { light = "sick", heavy = "GOATED" },
			great = { light = "legendary", heavy = "ABSOLUTELY LEGENDARY" },
			nice = { light = "clean", heavy = "unreal" }, mighty = "legendary", awesome = "unreal", amazing = "unreal", excellent = { light = "elite", heavy = "legendary" },
			wonderful = "unreal", fantastic = "unreal", perfect = "flawless", best = { light = "best", heavy = "BEST" },
			big = { light = "huge", heavy = "MASSIVE" },
			very = { light = "very", heavy = "INSANELY" }, really = { light = "really", heavy = "INSANELY" }, extremely = "absolutely",
			angry = "fired up", wrathful = "fired up", mad = "fired up", happy = "pumped", tired = "gassed",
			weary = "gassed", afraid = "shook", scared = "shook", rich = "loaded", lucky = "blessed",
			fast = "lightning fast", quickly = "lightning fast", dangerous = "spicy", crazy = "wild",
			strong = "jacked", weak = "nerfed", boring = "mid", dead = "cooked", brave = "fearless",
			ready = { light = "primed", heavy = "PRIMED" }, prepared = { light = "primed", heavy = "PRIMED" },
			bad = { light = "rough", heavy = "trash" }, small = { light = "tiny", heavy = "itty-bitty" }, slow = "laggy",
			new = "fresh", simple = { light = "easy", heavy = "EASY" }, terrible = "trash", horrible = "trash",
			sad = "bummed", sleepy = "gassed", hungry = "starving", cool = { light = "sick", heavy = "fire" },
		},

		guards = {
			{ word = "old", to = "OG", before = { "friend", "friends", "buddy", "pal", "mate", "ally", "allies", "legend", "legends", "champ", "guard", "school", "crew" } },
			{ word = "see", to = "spot", after = { "i'll", "we'll", "you'll", "they'll", "i", "we", "they", "you", "can", "could", "will", "would", "to", "may", "might", "must", "should", "not", "don't", "didn't", "cannot", "can't", "couldn't" }, notBefore = { "you", "ya", "later", "if", "what", "how", "why", "who", "where", "when", "whether", "soon", "tomorrow", "u" } },
			{ word = "saw", to = "spotted", after = { "i", "we", "they", "you", "he", "she", "just", "who" }, notBefore = { "you", "ya", "u" } },
			{ word = "think", to = "feel like", after = { "i", "we", "they", "you", "do", "don't", "didn't", "would", "will", "can", "should", "could" }, notBefore = { "so", "about", "of", "twice" } },
			{ word = "thought", to = "felt like", after = { "i", "we", "they", "you", "he", "she", "who", "just", "never", "always" }, notBefore = { "about", "of", "so", "it" } },
			{ word = "use", to = "pop", after = { "i'll", "we'll", "you'll", "they'll", "to", "will", "can", "could", "should", "must", "would", "i", "we", "they", "you", "let", "please", "don't", "not" }, notBefore = { "of", "to", "up" } },
			{ word = "drink", to = "chug", after = { "i'll", "we'll", "you'll", "they'll", "to", "will", "can", "could", "should", "must", "would", "i", "we", "they", "you", "let", "please", "don't", "not", "and" } },
			{ word = "drank", to = "chugged" },
			{ word = "drinking", to = "chugging", after = { "am", "are", "is", "was", "were", "been", "be", "i'm", "we're", "you're", "they're", "stop", "keep" } },
			{ word = "trade", to = "swap", after = { "i'll", "we'll", "you'll", "they'll", "to", "will", "can", "could", "should", "must", "would", "i", "we", "they", "you", "let", "please", "don't", "not" }, notBefore = { "chat", "skills", "skill", "channel", "window" } },
			{ word = "traded", to = "swapped", notBefore = { "chat" } },
			{ word = "lost", to = "fumbled", after = { "we", "i", "they", "you", "he", "she", "have", "had", "has", "just", "who", "already", "never" }, notBefore = { "in", "and", "my", "the", "cause" } },
			{ word = "left", to = "bailed on", after = { "i", "we", "they", "you", "he", "she", "just", "who", "already" }, before = { "the", "a", "my", "our", "this", "that", "your", "his", "her", "their", "it", "them", "him", "me", "us" } },
			{ word = "leave", to = "bail", after = { "will", "to", "can", "must", "should", "could", "would", "i'll", "we'll", "i", "we", "you", "they" }, atEnd = true },
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "snag", after = { "i'll", "we'll", "you'll", "they'll", "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			{ word = "coin", to = "bank", after = { "the", "some", "more", "my", "your", "our", "enough", "any", "that", "this", "no" } },
			{ word = "help", to = "back up", after = { "i'll", "we'll", "you'll", "they'll", "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "please" }, notBefore = { "me", "you", "us", "him", "her", "them", "with", "out", "up", "the", "a", "an", "all", "everyone", "everybody", "these", "those", "each", "every", "my", "our", "your", "their" } },
			{ word = "fight", to = "showdown", after = { "a", "the", "that", "this", "good", "big", "hard", "epic", "fine", "great", "last", "first", "next", "our", "your", "my" } },
			{ word = "fights", to = "showdowns", after = { "the", "these", "those", "many", "some", "all", "big", "hard", "epic" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- punctuation gets more excited at heavy (period forced to an exclamation), and
	-- the old heavy-only "thick" table (a couple of asides, plus "good"/"nice" dialed up).
	-- ===================================================================
	syntax = {
		-- hyphenated Lexicon renames can't be matched by phrase rules; syntax runs first
		{ pattern = "War%-band", replace = "Raid" }, { pattern = "war%-band", replace = "raid" },
		{ pattern = "What in the Nether", replace = "What the heck" }, { pattern = "what in the Nether", replace = "what the heck" },
		{ pattern = "Shield%-bearer", replace = "Tank" }, { pattern = "shield%-bearer", replace = "tank" },
		{ pattern = "%f[%a]([Aa])n bone%-tired", replace = "%1 totally gassed" },
		{ pattern = "bone%-tired", replace = "totally gassed" }, { pattern = "Bone%-tired", replace = "Totally gassed" },
		{ pattern = "%f[%a]([Aa])n bone%-weary", replace = "%1 totally gassed" },
		{ pattern = "bone%-weary", replace = "totally gassed" }, { pattern = "Bone%-weary", replace = "Totally gassed" },
		{ pattern = "^(.-[^.])%.$", replace = "%1, no cap!", minLevel = "heavy", sentenceType = "statement", chance = 0.5 },
		{ pattern = "^(.-[^.])%.$", replace = "%1, let's GO!", minLevel = "heavy", sentenceType = "statement", chance = 0.6 },
		{ pattern = "^(.+)!$", replace = "LET'S GO, %1!", minLevel = "heavy", sentenceType = "imperative", chance = 0.5 },
		{ pattern = "^(.-[^.!?])!$", replace = "%1, let's GO!", minLevel = "heavy", sentenceType = "exclamation", chance = 0.4 },
		{ pattern = "^(.-[^.])%.$", replace = "%1!", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will not%f[%A]", replace = "I won't", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] will%f[%A]", replace = "I'll", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e will not%f[%A]", replace = "we won't", minLevel = "heavy" },
		{ pattern = "%f[%a][Ww]e will%f[%A]", replace = "we'll", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that's", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers table).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 20,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "hey team, let's GO", "hey hey", "hey legend", "what's good, champ", "HEY HEY HEY", "yooo, what's up", "look who's here, let's GO", "heyyy, so good to see you", "hey superstar", "hi hi, ready to crush it", "hello, champ, you look ready" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "you've got this, bye", "stay awesome, bye", "later, champ", "catch you later, legend", "see you soon, go crush it", "bye for now, stay hyped", "peace out, superstar", "see ya, you're awesome", "bye, go win something", "later, team, be awesome" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "GOOD MORNING TEAM", "rise and grind", "morning, champ, let's GO", "GOOD MORNING, legend", "rise and shine, today's our day", "morning! Let's crush it", "good morning, superstar", "top of the morning, let's win today", "rise and shine, time to be awesome" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening, let's finish strong", "evening, champ, still going strong", "GOOD EVENING, team", "evening! Great day so far", "good afternoon, legend, keep it rolling", "evening, superstar, let's keep the energy up", "afternoon, team, we're killing it", "good evening, let's end today on a W" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night, champ, rest up", "sleep hard, win harder", "night, legend, big day tomorrow", "good night, superstar, dream big", "GOOD NIGHT, team", "sleep tight, we crush it tomorrow", "sleep well, champ", "good night, you earned this rest", "rest up, tomorrow's gonna be huge" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "what is up" }, phrases = { "what's the play, champ?", "what's the vibe, squad?", "what are we running?", "you locked in, legend?", "what's the move, team?" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "awesome to have you", "let's do great things together", "so glad you're here", "welcome to the team", "this is gonna be great" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going" }, phrases = { "how's it going, champ?", "how we feeling, legend?", "you doing great, squad?", "how's the energy, team?", "you feeling unstoppable, champ?" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "absolutely, no cap", "YES, 100%", "heck yes", "you know it", "totally, let's go", "for SURE", "yes yes yes", "100%, champ", "so true, no cap", "you got it, legend" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "alright", "very well", "all right" }, phrases = { "you got it" } },
			ofcourse = { mode = "replace", triggers = { "of course", "certainly" }, phrases = { "of course", "obviously" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "not this time, but good effort", "nope, but you're awesome", "nah, let's try something better", "no way, but love the energy", "not quite, champ", "nah, we can do better", "nope, but great try", "no, but we're still winning", "hard pass, friend", "nah, but keep that energy" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "appreciate you, no cap", "thanks, team!", "THANKS, you're the best", "thanks, you're legendary", "you rock, thanks", "huge thanks, champ", "love it, thanks", "thanks, you're amazing", "thank you SO much" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "thank YOU, team", "thanks, team!", "thank you SO much, legend", "massive thanks, champ", "I can't thank you enough", "thank you, you're the absolute best", "thanks a million, superstar", "you're a lifesaver, thank you", "so grateful, thank you" } },
			-- raw "sorry"/"my bad" are always pre-rewritten by the shared lexicon to "my
			-- apologies"/"my fault" before this voice ever sees them.
			apology = { mode = "replace", triggers = { "sorry", "my bad", "my fault", "i'm sorry", "i am sorry", "apologies", "my apologies" }, phrases = { "my bad, let's keep going", "sorry! Shake it off, let's go", "my bad, I'll nail it next time", "oops, sorry, back at it", "sorry, team, I got this", "my fault, coming back stronger", "sorry about that, champ", "apologies, let's turn it around", "my bad, no stress, we got this" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "sick fortune and sick fighting", "sick fortune, and may your blades stay sharp", "GOATED fortune and GOATED fighting", "GOATED fortune, and may your blades stay sharp" }, phrases = { "you've got this", "good luck, go crush it", "GOOD LUCK, champ", "go get 'em, legend", "you're gonna crush it", "luck's on your side, go win", "good luck, you're a star", "go show 'em what you've got", "good luck, we believe in you", "let's GO, good luck" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "grats", "gz", "gratz" }, phrases = { "CONGRATS, champ", "congratulations, you legend", "HUGE congrats, that was epic", "let's GOOO, congrats", "so proud of you", "congrats, that was massive", "you crushed it, congrats", "congratulations, that was legendary", "that's a massive W, congrats", "you earned it, congrats" } },
			-- raw "wow" is always pre-rewritten by the shared lexicon to "by the ancestors"/"by
			-- the spirits" before this voice ever sees it.
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "by the spirits", "great spirits" }, phrases = { "WOW", "oh my gosh" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" are always pre-rewritten by the shared lexicon to
			-- "curse it"/"bah"/"dung" before this voice ever sees them.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "ugh", "dang", "come on" } },
			-- raw "oh no" is always pre-rewritten by the shared lexicon to "alas"; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "oh no", "oh no no no" } },
			-- "hah" is the only one of these forms the shared lexicon leaves untouched; lol/ha/
			-- lmao/ha ha all funnel to "haha, love it" and hehe/heh to "haha" via other explicit
			-- vocabulary in the old voice, so they're split into their own intents below.
			laugh = { mode = "replace", triggers = { "hah" }, phrases = { "HAHA", "hahaha, no way", "*loses it*" } },
			laughHaha = { mode = "replace", triggers = { "lol", "haha", "ha", "lmao", "ha ha" }, phrases = { "haha, love it" } },
			laughHeh = { mode = "replace", triggers = { "hehe", "heh" }, phrases = { "haha" } },
			-- raw "awesome" is always pre-rewritten by the shared lexicon to "mighty".
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat", "mighty" }, phrases = { "LET'S GO", "huge", "that's insane", "sick" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "watch out", "careful, careful", "heads up" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "behind you, GO" } },
			-- "need healing" is always pre-rewritten by the shared lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "heals, heals", "heal me, let's go", "need healing, now" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "out of mana, hold up", "need mana, one sec" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "i'm BACK", "back, let's go" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "back in a sec", "be right back, hold the hype" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "wait", "hold up", "one sec" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "away a sec", "stepping away, keep the energy up" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "LET'S GO", "huge, well done", "massive" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "any time", "you got it", "anytime, champ", "no problem, legend", "of course, you're worth it", "happy to help, team", "my pleasure, superstar", "always, friend", "no sweat, we're a team" } },
			-- "not sure" is always pre-rewritten by the shared lexicon to "not certain".
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure", "not certain" }, phrases = { "no idea", "who knows, let's find out" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "maybe", "could be, could be" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no way", "NO WAY" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "really?", "wait, really?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "stop", "hold up" } },
			-- bare "hurry" is just vocabulary (see semantics.phrases); "let's move" gets
			-- uncontracted to "let us move" before this voice ever sees it (same trap the
			-- shared "let's go" group already defends against with "let us go").
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry up", "move out", "let's move", "let us move" }, phrases = { "LET'S GO", "come on, come on", "move, move" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "GET THEM", "attack, go, go", "hit it" } },
			-- bare "run" is just vocabulary (see semantics.phrases).
			run = { mode = "replace", triggers = { "flee", "run away", "get out" }, phrases = { "RUN", "go, go, go, out" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatever", "eh" } },
			-- raw "please" is always pre-rewritten by the shared lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "please", "come on, please" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help", "help, help", "need help here" } },
			ready = { mode = "replace", triggers = { "i'm ready", "i am ready" }, phrases = { "PRIMED", "locked in", "so ready" } },
			readyQ = { mode = "replace", triggers = { "are we ready", "you ready", "are you ready" }, phrases = { "we locked in?", "everyone primed?" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are you?", "where's everyone?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me", "on me, go" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way", "coming, coming" } },
			-- raw "incoming" is always pre-rewritten by the shared lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "INCOMING", "here they come" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "WELCOME BACK, let's GO", "you're back, let's go" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome", "welcome, let's go" } },
			-- raw "gotta go" is always pre-rewritten by the shared lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "i must go", "gotta go", "got to go" }, phrases = { "gotta go", "i'm out, peace" } },
			-- "let's fight" gets uncontracted to "let us fight" before this voice ever sees it
			-- (same trap the shared "let's go" group already defends against with "let us go").
			-- bare "fight" is left alone: it's just vocabulary, not a whole-remark reply.
			fight = { mode = "replace", triggers = { "let us fight", "to battle" }, phrases = { "LET'S FIGHT", "fight, fight" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "WHY?", "why though?", "why, champ?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "WHAT?", "what happened?", "what's the play?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long?", "how long till we run it?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that, legend?", "who is THAT?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone down to run it?", "anybody there?" } },

			-- Rare, context-triggered tags only (no stock openers/closers); each trigger lists the
			-- source and the translated wording since the pattern may match either.
			fightTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "fight", phrases = { "LET'S GO!", "no cap!" } },
			fightTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "showdown", phrases = { "LET'S GO!", "no cap!" } },
			winTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "clutch", phrases = { "we're so back!", "NO WAY!" } },
			winTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "victory", phrases = { "we're so back!", "NO WAY!" } },
		},
	},
})
