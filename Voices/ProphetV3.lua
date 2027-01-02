-- Prophet: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Cryptic and mystic: omens, prophecy and metaphor added around the
-- speaker's meaning, never replacing it. Affirmations stay definite (tests reject hedging).
-- Light: occasional omen flavor and a few word swaps. Heavy: dense metaphor and portents.
-- DISCLAIMER (shown in the settings UI): this voice swaps in cryptic metaphor, so it is not
-- picked by default for any channel and the UI nudges players to check the preview first.
local _, ns = ...

-- "go kill" / "come help" / "help me find" read as broken once the verbs are swapped, so
-- these shapes get a connector first ("go and kill", "help me to find").
local chainVerbs = { "kill", "find", "get", "fight", "help", "see", "ask", "check", "buy", "sell", "heal", "fetch", "grab", "save", "rescue", "tell", "talk", "look", "clear", "defend", "protect", "join", "watch", "eat", "drink", "sleep" }
local helpVerbs = { "kill", "find", "get", "fight", "carry", "move", "clear", "defeat", "win", "heal", "finish", "beat", "stop", "see", "understand", "make", "take", "bring", "protect", "defend", "run", "go", "reach", "survive", "escape", "gather", "plunder" }
local chainSyntax = {}
for _, v in ipairs(chainVerbs) do
	chainSyntax[#chainSyntax + 1] = { pattern = "%f[%a]([Gg]o)%s+(" .. v .. ")%f[%A]", replace = "%1 and %2" }
	chainSyntax[#chainSyntax + 1] = { pattern = "%f[%a]([Cc]ome)%s+(" .. v .. ")%f[%A]", replace = "%1 and %2" }
end
local helpWho = { me = true, us = true, you = true, him = true, her = true, them = true, everyone = true, everybody = true }
for _, v in ipairs(helpVerbs) do
	chainSyntax[#chainSyntax + 1] = {
		pattern = "%f[%a]([Hh]elp)%s+(%a+)%s+(" .. v .. ")%f[%A]",
		replace = function(h, who, verb) if helpWho[who:lower()] then return h .. " " .. who .. " to " .. verb end end,
	}
end
chainSyntax[#chainSyntax + 1] = { pattern = "^No([,%.!])", replace = "Nay%1" }
chainSyntax[#chainSyntax + 1] = { pattern = "^no([,%.!])", replace = "nay%1" }
chainSyntax[#chainSyntax + 1] = { pattern = "^Thanks([,!])", replace = "My thanks%1" }
chainSyntax[#chainSyntax + 1] = { pattern = "%f[%a][Kk]indly%s*", replace = "", minLevel = "heavy" }
chainSyntax[#chainSyntax + 1] = { pattern = "%f[%a]([Ii]) will not%f[%A]", replace = "%1 shall not" }
chainSyntax[#chainSyntax + 1] = { pattern = "%f[%a]([Ii]) will%f[%A]", replace = "%1 shall" }
chainSyntax[#chainSyntax + 1] = { pattern = "%f[%a]([Ww]e) will%f[%A]", replace = "%1 shall" }
chainSyntax[#chainSyntax + 1] = { pattern = "%f[%a]([Yy]ou) will%f[%A]", replace = "%1 shall" }
chainSyntax[#chainSyntax + 1] = { pattern = "%f[%a]([Tt]hey) will%f[%A]", replace = "%1 shall", minLevel = "heavy" }

ns.RegisterVoiceV2({
	meta = {
		id = "prophet",
		label = "Prophet",
		kind = "personality",
		register = "formal",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.40, randomFlavorChance = 0.02 },
			heavy = { densityCap = 0.70, randomFlavorChance = 0.25 },
		},
		disclaimer = "Prophet rewrites your message in cryptic omens and metaphor as your main voice - check the preview before sending anything that has to be taken seriously. Layered on top of a race/class voice, it only adds omen leads/tails and portentous punctuation.",
	},

	-- The voice comes from swapped words (omens, fate, the veil), not stock wrappers.
	morphology = {
		-- keep the future auxiliary "going to" from being read as the verb "go"
		determiners = {
			["going to"] = { light = "going to", heavy = "going to" },
		},
	},

	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = { light = "walk", heavy = "walk the path" }, sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = { light = "walks", heavy = "walks the path" }, ing = { light = "walking", heavy = "walking the path" }, ed = { light = "walked", heavy = "walked the path" } } },
			{ root = "wait", to = "tarry", regular = true, forms = { s = "tarries", ing = "tarrying", ed = "tarried" } },

			-- combat
			{ root = "kill", to = { light = "slay", heavy = "end the thread of" }, obj = true, regular = true, forms = { s = { light = "slays", heavy = "ends the thread of" }, ing = { light = "slaying", heavy = "ending the thread of" }, ed = { light = "slew", heavy = "ended the thread of" } } },
			{ root = "attack", to = "strike", regular = true, forms = { s = "strikes", ing = "striking", ed = "struck" } },
			{ root = "die", to = { light = "perish", heavy = "pass beyond the veil" }, sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = { light = "perishes", heavy = "passes beyond the veil" }, ing = { light = "perishing", heavy = "passing beyond the veil" }, ed = { light = "perished", heavy = "passed beyond the veil" } } },

			-- support
			{ root = "heal", to = "mend", regular = true, forms = { s = "mends", ing = "mending", ed = "mended" } },

			-- giving, taking, seeking
			{ root = "give", to = "grant", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "grants", ing = "granting", ed = "granted" } },
			{ root = "bring", to = { light = "bring", heavy = "carry" }, sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = { light = "brings", heavy = "carries" }, ing = { light = "bringing", heavy = "carrying" }, ed = { light = "brought", heavy = "carried" } } },
			{ root = "need", to = { light = "need", heavy = "require" }, sourceForms = { s = "needs", ing = "needing", ed = "needed" }, forms = { s = { light = "needs", heavy = "requires" }, ing = { light = "needing", heavy = "requiring" }, ed = { light = "needed", heavy = "required" } } },
			{ root = "want", to = { light = "want", heavy = "desire" }, regular = true, forms = { s = { light = "wants", heavy = "desires" }, ing = { light = "wanting", heavy = "desiring" }, ed = { light = "wanted", heavy = "desired" } } },

			-- perception, speech and thought
			{ root = "see", to = { light = "see", heavy = "behold" }, sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = { s = { light = "sees", heavy = "beholds" }, ing = { light = "seeing", heavy = "beholding" }, ed = { light = "saw", heavy = "beheld" } } },
			{ root = "look", to = { light = "look", heavy = "gaze" }, regular = true, forms = { s = { light = "looks", heavy = "gazes" }, ing = { light = "looking", heavy = "gazing" }, ed = { light = "looked", heavy = "gazed" } } },
			{ root = "say", to = { light = "declare", heavy = "proclaim" }, sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = { light = "declares", heavy = "proclaims" }, ing = { light = "declaring", heavy = "proclaiming" }, ed = { light = "declared", heavy = "proclaimed" } } },
			{ root = "tell", to = "relate", sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = "relates", ing = "relating", ed = "related" } },
			{ root = "ask", to = "inquire of", obj = true, regular = true, forms = { s = "inquires of", ing = "inquiring of", ed = "inquired of" } },
			{ root = "meet", to = "encounter", sourceForms = { s = "meets", ing = "meeting", ed = "met" }, forms = { s = "encounters", ing = "encountering", ed = "encountered" } },

			-- movement and staying
			{ root = "leave", to = "depart", regular = true, forms = { s = "departs", ing = "departing", ed = "departed" } },
			{ root = "stay", to = "abide", regular = true, forms = { s = "abides", ing = "abiding", ed = "abided" } },
			{ root = "follow", to = "trail", regular = true, forms = { s = "trails", ing = "trailing", ed = "trailed" } },
			{ root = "hurry", to = "make haste", regular = true, forms = { s = "makes haste", ing = "making haste", ed = "made haste" } },
			{ root = "stop", to = { light = "stop", heavy = "cease" }, regular = true, forms = { s = { light = "stops", heavy = "ceases" }, ing = { light = "stopping", heavy = "ceasing" }, ed = { light = "stopped", heavy = "ceased" } } },
			{ root = "start", to = { light = "start", heavy = "commence" }, regular = true, forms = { s = { light = "starts", heavy = "commences" }, ing = { light = "starting", heavy = "commencing" }, ed = { light = "started", heavy = "commenced" } } },
			{ root = "sleep", to = "slumber", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "slumbers", ing = "slumbering", ed = "slumbered" } },

			-- trying, trading, winning
			{ root = "try", to = { light = "try", heavy = "attempt" }, regular = true, forms = { s = { light = "tries", heavy = "attempts" }, ing = { light = "trying", heavy = "attempting" }, ed = { light = "tried", heavy = "attempted" } } },
			{ root = "buy", to = "procure", sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "procures", ing = "procuring", ed = "procured" } },
			{ root = "trade", to = { light = "trade", heavy = "exchange" }, regular = true, forms = { s = { light = "trades", heavy = "exchanges" }, ing = { light = "trading", heavy = "exchanging" }, ed = { light = "traded", heavy = "exchanged" } } },
			{ root = "win", to = "prevail", sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = "prevails", ing = "prevailing", ed = "prevailed" } },

			-- guarding, eating, drinking
			{ root = "defend", to = "shield", regular = true, forms = { s = "shields", ing = "shielding", ed = "shielded" } },
			{ root = "protect", to = "ward", regular = true, forms = { s = "wards", ing = "warding", ed = "warded" } },
			{ root = "drink", to = "quaff", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "quaffs", ing = "quaffing", ed = "quaffed" } },
		},

		modifiers = {
			["awful"] = { light = "awful", heavy = "dire" },
			["lot"] = { light = "lot", heavy = "great deal" },
			["thanks"] = { light = "thanks", heavy = "my gratitude" },
			["because"] = { light = "because", heavy = "since" },
			["bandage"] = { light = "bandage", heavy = "healing cloth" },
			["busy"] = { light = "busy", heavy = "taken up" },
			["bring"] = { light = "bring", heavy = "fetch" },
			["silver"] = { light = "silver", heavy = "silver coins" },
			["almost"] = { light = "almost", heavy = "nigh" },
			["whole"] = { light = "whole", heavy = "entire" },
			["first"] = { light = "first", heavy = "ordained" },
			["away"] = { light = "away", heavy = "far hence" },
			["anyone"] = { light = "anyone", heavy = "any soul" },
			["someone"] = { light = "someone", heavy = "some soul" },
			happy = "blessed", angry = "wrathful", wrathful = "wrathful", sad = "sorrowful", tired = "weary",
			afraid = "dread-struck", scared = "dread-struck", rich = "fortune-blessed",
			dangerous = "fraught with omens", strange = "uncanny", lucky = "fate-favored",
			quickly = "ere the hour passes", very = { light = "very", heavy = "deeply" },
			good = { light = "fair", heavy = "fate-favored" }, bad = { light = "ill", heavy = "ill-omened" },
			great = "grand", big = "vast", small = "humble", strong = "stout", weak = "frail",
			stronger = "stouter", weaker = "frailer", bigger = "vaster", smaller = "humbler",
			fast = "swift", faster = "swifter", slow = "sluggish", slower = "more sluggish",
			simple = "plain", hard = "arduous", harder = "more arduous", new = "newfound", old = "ancient",
			ready = "prepared", dead = "fallen",
			maybe = "perchance", perhaps = "perchance", really = "truly", again = "once more",
			forever = "until the final dawn", nothing = "naught", nobody = "no soul",
			someone = "a soul", somebody = "a soul", anyone = "any soul", anybody = "any soul",
			everything = "all things", luck = "fortune", news = "tidings", world = "realm",
			dream = "vision", dreams = "visions", potion = "elixir", potions = "elixirs",
			spell = "incantation", spells = "incantations", health = "vitality",
			lol = "ha", lmao = "ha", rofl = "ha", haha = "ha",
		},

		phrases = {
			{ "gate", { light = "gate", heavy = "gate of fate" } },
			{ "cave", { light = "cave of omens", heavy = "cave of omens" } },
			{ "chest", { light = "chest of fate", heavy = "chest of portents" } },
			{ "herbs", { light = "herbs", heavy = "herbs of the vision" } },
			{ "merchant", { light = "merchant", heavy = "herald of coin" } },
			{ "plan", { light = "plan", heavy = "foretold plan" } },
			{ "creature", { light = "creature of omens", heavy = "creature of ill omen" } },
			{ "weather", { light = "weather", heavy = "weather, an omen" } },
			{ "priest", { light = "priest", heavy = "priest and herald" } },
			{ "elite", { light = "elite", heavy = "elite, a portent" } },
			{ "rogue", { light = "rogue", heavy = "rogue of ill omen" } },
			{ "stuck", { light = "stuck", heavy = "stuck, as fate decreed" } },
			{ "water", { light = "water", heavy = "water, a sign of life" } },
			{ "battleground", { light = "battleground", heavy = "battleground of destiny" } },
			{ "close call", { light = "close call, a sign", heavy = "close call, a portent" } },
			{ "mother", { light = "mother", heavy = "mother, herald of supper" } },
			{ "guidance", { light = "guidance, a sign", heavy = "guidance, a sign" } },
			{ "teacher", { light = "teacher", heavy = "teacher of the prophecy" } },
			{ "auction hall", { light = "auction hall", heavy = "auction hall of fate" } },
			{ "bag", { light = "bag", heavy = "bag, as foretold" } },
			{ "rare", { light = "rare", heavy = "rare, a portent" } },
			{ "hound", { light = "hound", heavy = "hound of omens" } },
			{ "sunset", { light = "sunset", heavy = "sunset, a sign" } },
			{ "dungeon", { light = "dungeon", heavy = "dungeon of fate" } },
			{ "raid", { light = "raid", heavy = "raid foretold" } },
			{ "tips", { light = "tips", heavy = "signs and counsel" } },
			{ "blade", { light = "blade", heavy = "blade of destiny" } },
			{ "mage", { light = "mage", heavy = "seer of the arcane" } },
			{ "great", { light = "grand", heavy = "destined" } },
			{ "drop", { light = "drop", heavy = "boon of fate" } },
			{ "road", { light = "road of fate", heavy = "road of destiny" } },
			{ "nobody", { light = "no soul", heavy = "no soul, as foretold" } },
			{ "mount", { light = "steed", heavy = "steed of the prophecy" } },
			{ "steed", { light = "steed", heavy = "steed of the prophecy" } },
			{ "boss", { light = "herald", heavy = "harbinger of doom" } },
			{ "champion", { light = "herald", heavy = "herald of ruin" } },
			{ "you all", { "all you wanderers", "all of you" } },
			{ "my name is", { "I am called", "the name I bear is", "I am known as" } },

			-- people
			{ "friend", "kindred soul" }, { "friends", "kindred souls" }, { "a friend", "a kindred soul" },
			{ "dear friend", "dear kindred soul" }, { "buddy", "kindred soul" }, { "pal", "kindred soul" },
			{ "enemy", "adversary" }, { "enemies", "adversaries" }, { "an enemy", "an adversary" },
			{ "monster", "dark creature" }, { "monsters", "creatures of the dark" }, { "a monster", "a dark creature" },
			-- the shared Lexicon renders a boss as "champion" and a tank as "shield-bearer"
			{ "boss", "harbinger" }, { "bosses", "harbingers" }, { "a boss", "a harbinger" },
			{ "champion", "harbinger" }, { "champions", "harbingers" }, { "a champion", "a harbinger" },
			{ "shield-bearer", "bulwark" }, { "shield-bearers", "bulwarks" }, { "a shield-bearer", "a bulwark" },
			{ "healer", { light = "mender", heavy = "mender of threads" } }, { "healers", { light = "menders", heavy = "menders of threads" } },
			{ "mender", { light = "mender", heavy = "mender of threads" } }, { "menders", { light = "menders", heavy = "menders of threads" } },
			{ "leader", "guide of the gathered" }, { "traitor", "oathbreaker" }, { "coward", "shadow-fearer" },
			{ "everyone", "all who walk this road" }, { "everybody", "all who walk this road" },
			{ "people", "souls" }, { "youngling", "young soul" }, { "younglings", "young souls" },
			{ "guards", "wardens" }, { "the guards", "the wardens" },
			{ "my guild", "my fellowship" }, { "the guild", "the fellowship" }, { "guild", "fellowship" },
			{ "party", "fellowship" }, { "team", "fellowship" },
			-- the shared Lexicon renders group as "band"
			{ "band", "gathering" }, { "bands", "gatherings" }, { "the band", "the gathered" }, { "a band", "a gathering" },
			{ "the group", "the gathered" }, { "group", "gathering" }, { "groups", "gatherings" },

			-- offerings and spoils (the Lexicon renders gold as "coin")
			{ "gold", { "offerings", "tribute" } }, { "coin", { "offerings", "tribute" } }, { "coins", "offerings" },
			{ "gold coins", "offerings" }, { "money", { "tribute", "offerings" } },
			{ "spoils", "bounty" }, { "reward", "boon" }, { "rewards", "boons" }, { "loot", "bounty" },
			{ "treasure", "fate's gift" }, { "price", "toll" }, { "prices", "tolls" },

			-- places and things
			{ "go home", "return to the hearth" }, { "going home", "returning to the hearth" },
			{ "went home", "returned to the hearth" }, { "get home", "reach the hearth" },
			{ "come home", "return to the hearth" }, { "coming home", "returning to the hearth" },
			{ "at home", "at the hearth" }, { "my home", "my hearth" }, { "your home", "your hearth" },
			{ "our home", "our hearth" }, { "the home", "the hearth" }, { "a home", "a hearth" },
			{ "hut", "dwelling" }, { "a hut", "a dwelling" }, { "my hut", "my dwelling" },
			{ "tavern", "wayhouse" }, { "a tavern", "a wayhouse" }, { "the tavern", "the wayhouse" },
			{ "inn", "wayhouse" }, { "the inn", "the wayhouse" }, { "an inn", "a wayhouse" },
			{ "the town", "the settlement" }, { "a town", "a settlement" }, { "in town", "in the settlement" },
			{ "town", "settlement" }, { "city", "great city" },
			{ "weapon", "instrument of war" }, { "weapons", "instruments of war" }, { "a weapon", "an instrument of war" },
			{ "sword", "blade of fate" },
			{ "battle", "reckoning" }, { "battles", "reckonings" }, { "a battle", "a reckoning" },
			{ "the battle", "the reckoning" }, { "this battle", "this reckoning" },
			{ "a fight", "a reckoning" }, { "the fight", "the clash foretold" }, { "this fight", "this reckoning" },
			{ "that fight", "that reckoning" }, { "fights", "reckonings" }, { "fine fight", "fine reckoning" },
			{ "good fight", "good reckoning" }, { "great fight", "great reckoning" }, { "hard fight", "hard reckoning" },
			{ "well fought", "a reckoning well met" }, { "fought well", "met the reckoning well" },
			{ "epic fight", "epic reckoning" }, { "big fight", "great reckoning" },
			{ "food", "sustenance" }, { "ale", "mead" }, { "an ale", "a horn of mead" },
			{ "a drink", "a draught" }, { "the drink", "the draught" }, { "another drink", "another draught" },
			{ "some drinks", "some draughts" }, { "the drinks", "the draughts" }, { "free drinks", "free draughts" },
			{ "dungeon", "catacomb" }, { "dungeons", "catacombs" },
			{ "deep delve", "catacomb" }, { "the deep delve", "the catacomb" },
			{ "a deep delve", "a catacomb" }, { "deep delves", "catacombs" },
			{ "death", "the long dark" }, { "danger", "coming storm" }, { "dangers", "coming storms" },
			{ "the kill", "the felling" }, { "the best", "the foretold finest" },
			{ "almost dead", "almost beyond the veil" }, { "am dead", "am beyond the veil" },
			{ "is dead", "is beyond the veil" }, { "are dead", "are beyond the veil" },

			-- time
			{ "now", "in this hour" }, { "right now", "in this very hour" }, { "just now", "but a moment past" },
			{ "from now on", "from this hour on" }, { "for now", "for this hour" },
			{ "soon", "ere the moon turns" }, { "how soon", "how soon" }, { "as soon as", "as soon as" },
			{ "tomorrow", "when the next dawn breaks" }, { "tonight", "beneath tonight's stars" },

			-- more people (the Lexicon renders guys/dude/bro as friend/brother)
			{ "player", "wanderer" }, { "players", "wanderers" }, { "a player", "a wanderer" },
			{ "person", "soul" }, { "persons", "souls" }, { "a person", "a soul" },
			{ "guys", "wanderers" }, { "you guys", "you wanderers" },
			{ "men", "mortals" }, { "women", "mortal women" },
			{ "woman", "mortal woman" }, { "a woman", "a mortal woman" },
			{ "kid", "young soul" }, { "kids", "young souls" }, { "a kid", "a young soul" },
			{ "king", "sovereign" }, { "kings", "sovereigns" }, { "the king", "the sovereign" },
			{ "leaders", "guides of the gathered" }, { "a leader", "a guide of the gathered" },
			{ "ally", "kindred ally" }, { "an ally", "a kindred ally" }, { "allies", "kindred allies" },
			{ "someone else", "another soul" }, { "anyone else", "any other soul" }, { "no one", "no soul" },
			{ "everyone else", "all the others" },

			-- more places and things
			{ "armor", "warded mail" }, { "armour", "warded mail" }, { "an armor", "a warded mail" }, { "an armour", "a warded mail" },
			{ "swords", "blades of fate" }, { "a sword", "a blade of fate" },
			{ "cities", "great cities" }, { "road", "path" }, { "roads", "paths" }, { "the road", "the path" }, { "a road", "a path" },
			{ "trip", "journey" }, { "trips", "journeys" },
			{ "mount", "steed" }, { "mounts", "steeds" }, { "a mount", "a steed" }, { "mount up", "saddle up" },
			{ "companion", "familiar" }, { "companions", "familiars" }, { "a companion", "a familiar" },
			{ "task", "destined task" }, { "tasks", "destined tasks" }, { "a task", "a destined task" },
			{ "warband", "fellowship" }, { "warbands", "fellowships" }, { "my warband", "my fellowship" },
			{ "the warband", "the fellowship" }, { "a warband", "a fellowship" },
			{ "a run", "a venture" }, { "the run", "the venture" }, { "this run", "this venture" }, { "our run", "our venture" },
			{ "problem", "ill omen" }, { "problems", "ill omens" }, { "a problem", "an ill omen" }, { "no problem", "no trouble" },
			{ "the problem", "the ill omen" },
			{ "info", "knowledge" }, { "information", "knowledge" }, { "message", "missive" }, { "messages", "missives" },
			{ "a message", "a missive" }, { "a heal", "a mending" }, { "the attack", "the onslaught" },
			{ "an attack", "an onslaught" }, { "this attack", "this onslaught" }, { "that attack", "that onslaught" },
			{ "a thought", "a musing" }, { "the thought", "the musing" }, { "thoughts", "musings" },
			{ "a meeting", "a gathering" }, { "the meeting", "the gathering" }, { "our meeting", "our gathering" },
			{ "this meeting", "this gathering" }, { "meetings", "gatherings" },
			{ "a win", "a victory" }, { "the win", "the victory" }, { "big win", "great victory" }, { "easy win", "plain victory" },
			{ "a look", "a glimpse" }, { "a look at", "a glimpse of" }, { "trading post", "marketplace" },
			{ "trade skill", "craft" }, { "trade skills", "crafts" },
			{ "the following", "the next" }, { "no hurry", "no haste" }, { "in a hurry", "in haste" },
			{ "bad luck", "ill fortune" }, { "good news", "glad tidings" }, { "bad news", "ill tidings" },
			{ "the world", "the realm" }, { "the future", "the days yet unwritten" },
			{ "low health", "low vitality" }, { "full health", "full vitality" },

			-- time words
			{ "today", "this day" }, { "yesterday", "the day past" }, { "at night", "in the dark of night" },
			{ "last night", "in the night past" }, { "all night", "through the long night" },
			{ "all day", "through the long day" }, { "every day", "each day that dawns" },
			{ "every night", "each night beneath the stars" }, { "one day", "upon a day yet unwritten" },
			{ "years old", "winters old" },

			-- smalltalk the Lexicon already normalised
			{ "by the ancestors", "by the stars" }, { "great spirits", "great stars" },
			{ "what in the nether", "what in the name of fate" }, { "away from my post", "away from my vigil" },
			{ "thanks for", "my gratitude for" }, { "thanks again", "my gratitude again" },
			{ "thanks so much", "my deepest gratitude" }, { "thanks a lot", "my deepest gratitude" },
			{ "thanks to", "owing to" }, { "no thanks", "no, I decline" }, { "thanks all", "my gratitude, all" },
			{ "thanks everyone", "my gratitude, all" },
			{ "sorry for", "my apologies for" }, { "sorry about", "my apologies about" },

			-- movement and action collocations
			{ "go away", "begone" }, { "go back", "return" }, { "went back", "returned" }, { "going back", "returning" }, { "goes back", "returns" },
			{ "go ahead", "proceed" }, { "went ahead", "proceeded" }, { "going ahead", "proceeding" },
			{ "go in", "enter" }, { "go out", "venture out" }, { "went out", "ventured out" }, { "going out", "venturing out" },
			{ "go to sleep", "seek slumber" }, { "going to sleep", "seeking slumber" }, { "went to sleep", "sought slumber" },
			{ "go to bed", "seek slumber" },
			{ "come on", "be swift" }, { "come with", "walk with" }, { "came with", "walked with" }, { "coming with", "walking with" },
			{ "come here", "draw near" }, { "came here", "drew near" }, { "come over", "draw near" },
			{ "hurry up", "make haste" }, { "hurries up", "makes haste" }, { "hurried up", "made haste" }, { "hurrying up", "making haste" },
			{ "stop by", "pass by" }, { "stop here", "pause here" }, { "stop at", "pause at" },
			{ "look at", "gaze upon" }, { "looks at", "gazes upon" }, { "looking at", "gazing upon" }, { "looked at", "gazed upon" },
			{ "look for", "seek" }, { "looks for", "seeks" }, { "looking for", "seeking" }, { "looked for", "sought" },
			{ "look like", "seem like" }, { "looks like", "seems like" }, { "looked like", "seemed like" }, { "looking like", "seeming like" },
			{ "looks good", "seems fair" }, { "look good", "seem fair" }, { "looks bad", "seems ill-omened" },
			{ "look out", "beware" }, { "look into", "delve into" }, { "look around", "gaze about" },
			{ "look forward to", "await" }, { "looking forward to", "awaiting" }, { "looks forward to", "awaits" }, { "looked forward to", "awaited" },
			{ "watch out for", "beware" }, { "watch out", "beware" }, { "watch your", "guard your" },
			{ "call for", "cry out for" }, { "called for", "cried out for" }, { "call out", "cry out" }, { "called out", "cried out" },
			{ "make sure", "ensure" }, { "made sure", "ensured" }, { "makes sure", "ensures" }, { "making sure", "ensuring" },
			{ "ask if", "inquire whether" }, { "ask whether", "inquire whether" }, { "asked if", "inquired whether" },
			{ "ask about", "inquire of" }, { "asked about", "inquired of" }, { "ask for", "beseech" }, { "asked for", "besought" },
			{ "ask what", "inquire what" }, { "ask who", "inquire who" }, { "ask how", "inquire how" }, { "ask why", "inquire why" },
			{ "ask where", "inquire where" },
			{ "tell me to", "bid me" }, { "tell you to", "bid you" }, { "tell him to", "bid him" }, { "tell her to", "bid her" },
			{ "tell them to", "bid them" }, { "tell us to", "bid us" }, { "told me to", "bade me" }, { "told you to", "bade you" },
			{ "told him to", "bade him" }, { "told her to", "bade her" }, { "told them to", "bade them" }, { "told us to", "bade us" },
			{ "tell me", "reveal to me" }, { "tell you", "reveal to you" }, { "tell us", "reveal to us" },
			{ "told me", "revealed to me" }, { "told you", "revealed to you" }, { "told you so", "foretold it to you" },
			{ "let me know", "send me word" }, { "let us know", "send us word" }, { "let him know", "send him word" },
			{ "let her know", "send her word" }, { "let them know", "send them word" }, { "let you know", "send you word" },
			{ "think about", "ponder" }, { "thinking about", "pondering" }, { "thought about", "pondered" }, { "think of", "ponder" },
			{ "think so", "sense it is so" }, { "thought so", "sensed it was so" },
			{ "know about", "discern" }, { "i see", "I perceive" },
			{ "see if", "discern whether" }, { "see what", "discern what" }, { "see who", "discern who" }, { "see how", "discern how" },
			{ "win the fight", "prevail in the reckoning" }, { "win this fight", "prevail in this reckoning" },
			{ "win the battle", "prevail in the reckoning" }, { "won the fight", "prevailed in the reckoning" },
			{ "won the battle", "prevailed in the reckoning" },
			{ "get ready", "make ready" }, { "getting ready", "making ready" }, { "got ready", "made ready" }, { "ready up", "make ready" },
			{ "ready check", "call of readiness" },
			{ "get here", "arrive here" }, { "get there", "arrive there" }, { "got here", "arrived here" }, { "got there", "arrived there" },
			{ "get back", "return" }, { "got back", "returned" }, { "get out", "withdraw" }, { "get out of", "withdraw from" }, { "got out of", "withdrew from" }, { "get away", "flee" },
			{ "get in", "enter" }, { "get up", "rise" }, { "got up", "rose" },
			{ "leave me alone", "let me be" }, { "leave me", "forsake me" }, { "leave us", "forsake us" },
			{ "left me", "forsook me" }, { "left us", "forsook us" },
			{ "slow down", "slacken" }, { "hits hard", "strikes with force" }, { "hit hard", "strike with force" },
			{ "work hard", "labor with resolve" }, { "try hard", "strive with resolve" },
			{ "afraid of", "in dread of" }, { "scared of", "in dread of" }, { "am afraid that", "fear that" }, { "am scared that", "fear that" },
			{ "good at", "skilled at" }, { "good with", "adept with" }, { "good for", "fit for" }, { "good enough", "enough" },
			{ "good to go", "ready to depart" }, { "feel good", "feel well" }, { "feeling good", "feeling well" },
			{ "bad at", "unskilled at" }, { "too bad", "a pity" }, { "hard to", "arduous to" },

			-- frames: keep the swapped verbs grammatical
			{ "need help", "need guidance" }, { "needs help", "needs guidance" }, { "some help", "some guidance" },
			{ "your help", "your guidance" }, { "my help", "my guidance" }, { "the help", "the guidance" },
			{ "for help", "for guidance" }, { "any help", "any guidance" }, { "more help", "more guidance" },
			{ "thanks for the help", "gratitude for the guidance" }, { "thank you for the help", "gratitude for the guidance" },
			{ "need to", "must" }, { "needs to", "must" }, { "needed to", "was bound to" },
			{ "do not need to", "have no need to" }, { "don't need to", "have no need to" },
			{ "does not need to", "has no need to" }, { "doesn't need to", "has no need to" },
			{ "meet me", "seek me" }, { "meet us", "seek us" }, { "meet you", "seek you" },
			{ "meet up", "gather" }, { "meet at", "gather at" }, { "meet in", "gather in" },
			{ "meet here", "gather here" }, { "meet there", "gather there" },
			{ "find out", "discern" }, { "found out", "discerned" }, { "finds out", "discerns" }, { "finding out", "discerning" },
			{ "find me", "seek me" }, { "find us", "seek us" },
			{ "come back", "return" }, { "came back", "returned" }, { "coming back", "returning" }, { "comes back", "returns" },
			{ "give up", "yield" }, { "gave up", "yielded" }, { "giving up", "yielding" }, { "gives up", "yields" },
			{ "take care", "take heed" }, { "take it easy", "rest easy" }, { "take a break", "rest a while" },
			{ "take a look", "spare a glance" }, { "take over", "seize control" }, { "take off", "depart" },
			{ "take place", "unfold" }, { "took place", "unfolded" }, { "takes place", "unfolds" },
			{ "taking place", "unfolding" }, { "take turns", "alternate" }, { "take part", "partake" },
			{ "take down", "fell" }, { "take out", "remove" }, { "take up", "assume" },
			{ "take on", "face" }, { "take a seat", "be seated" }, { "take a moment", "spare a moment" },
			{ "good luck", "fair fortune" },
			{ "taken", "borne" }, { "given", "granted" }, { "seen", "beheld" }, { "gone", "departed" },
		},

		guards = {
			-- "tank" the verb (the noun is pre-renamed by the Lexicon)
			{ word = "tank", to = "stand as the shield against", before = { "it", "this", "them", "the", "that", "these", "champion", "harbinger", "boss" } },
			{ word = "tank", to = "stand as the shield", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "harbinger", "boss" } },
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "claim", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			{ word = "fight", to = "reckoning", after = { "a", "the", "that", "this", "good", "great", "big", "hard", "epic", "fine" } },
			-- ambiguous words: only swap when the neighbors show the verb sense
			{ word = "get", to = "obtain", before = { "a", "an", "the", "some", "more", "my", "your", "our", "his", "her", "their", "this", "that", "these", "those", "any", "another", "two", "three", "four", "five", "ten" } },
			{ word = "gets", to = "obtains", before = { "a", "an", "the", "some", "more", "my", "your", "our", "his", "her", "their", "this", "that", "any", "another" } },
			{ word = "getting", to = "obtaining", before = { "a", "an", "the", "some", "more", "my", "your", "our", "his", "her", "their", "this", "that", "any", "another" } },
			{ word = "got", to = "obtained", before = { "a", "an", "the", "some", "more", "my", "your", "our", "his", "her", "their", "this", "that", "these", "those", "any", "another" } },
			{ word = "make", to = "weave", before = { "a", "an", "the", "some", "more", "this", "that", "your", "my", "our", "his", "her", "their", "any", "another" } },
			{ word = "makes", to = "weaves", before = { "a", "an", "the", "some", "more", "this", "that", "your", "my", "our", "his", "her", "their", "any" } },
			{ word = "making", to = "weaving", before = { "a", "an", "the", "some", "more", "this", "that", "your", "my", "our", "his", "her", "their", "any" } },
			{ word = "made", to = "wove", before = { "a", "an", "the", "some", "more", "this", "that", "your", "my", "our", "his", "her", "their", "any" } },
			{ word = "call", to = "summon", before = { "the", "a", "my", "your", "our", "more", "some", "reinforcements", "backup", "everyone", "everybody", "allies" } },
			{ word = "calls", to = "summons", before = { "the", "a", "my", "your", "our", "more", "some", "reinforcements", "backup", "everyone", "allies" } },
			{ word = "calling", to = "summoning", before = { "the", "a", "my", "your", "our", "more", "some", "reinforcements", "backup", "everyone", "allies" } },
			{ word = "called", to = "summoned", before = { "the", "a", "my", "your", "our", "more", "some", "reinforcements", "backup", "everyone", "allies" } },
			{ word = "use", to = "harness", after = { "to", "will", "can", "should", "must", "would", "could", "let", "please", "i", "we", "you", "they", "and", "not", "never", "then", "shall", "may", "just", "also", "always", "only" } },
			{ word = "uses", to = "harnesses" }, { word = "using", to = "harnessing" },
			{ word = "used", to = "harnessed", notBefore = { "to" } },
			{ word = "cast", to = "weave", after = { "will", "to", "can", "should", "must", "would", "could", "let", "please", "i", "we", "you", "they", "and", "then", "shall", "may", "not", "never" } },
			{ word = "cast", to = "weave", atStart = true },
			{ word = "casts", to = "weaves" }, { word = "casting", to = "weaving" },
			{ word = "lost", to = "forfeited", after = { "i", "we", "you", "he", "she", "they", "who", "have", "has", "had", "just", "already" } },
			{ word = "left", to = "departed", after = { "i", "we", "you", "he", "she", "they", "who", "it", "have", "has", "had", "already", "just" } },
			{ word = "man", to = "mortal man", after = { "a", "the", "this", "that", "old", "young", "dead", "strong", "good", "bad", "wise", "one", "every", "another" } },
			{ word = "war", to = "long reckoning", after = { "the", "a", "this", "that", "our", "their", "my", "every", "total", "civil" }, before = { "is", "was", "will", "has", "had", "are", "were", "and", "between", "against", "with", "in", "on", "of", "for", "to", "that", "we", "you", "they", "it", "can", "would", "never", "still", "rages", "begins", "ends" } },
			{ word = "war", to = "the long reckoning", notAfter = { "the", "a", "this", "that", "our", "their", "my", "every", "total", "civil" }, before = { "is", "was", "will", "has", "had", "are", "were", "and", "between", "against", "with", "in", "on", "of", "for", "to", "that", "we", "you", "they", "it", "can", "would", "never", "still", "rages", "begins", "ends" } },
		},
	},

	-- Heavy-only effects; each output is guarded so it cannot re-match itself.
	syntax = chainSyntax,

	cadence = {
		stripSofteners = { "kindly" },
	},

	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "I foresaw your coming, traveler", "greetings, traveler", "well met, friend", "the stars bid you welcome, wanderer", "hello, friend, I am glad you came", "greetings, wanderer", "welcome, traveler", "it is good to see you, friend", "so it was written that we would meet", "well met, wanderer", "fate leads you here, welcome", "greetings, and well met" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "may the stars light your road", "our threads will cross again", "farewell, the omens favor your path", "farewell, friend", "farewell, and safe travels", "until we meet again", "goodbye, wanderer", "go safely, friend", "until next time, traveler", "may fate guide your steps", "farewell for now", "until fate brings us together again" } },
			morning = { mode = "replace", triggers = { "good morning", "good day", "gm", "morning" }, phrases = { "good morning", "good morning, friend", "good morning, wanderer", "a fine morning to you", "the dawn arrives as foretold, good morning", "a bright omen, the morning has come", "good day to you, friend", "good morning, traveler", "the sun rises, good morning" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening", "good evening, friend", "good evening, wanderer", "a fine evening to you", "good afternoon, friend", "evening falls, good evening", "a gentle omen, good evening", "good evening, traveler", "good evening, and well met" } },
			nightTime = { mode = "replace", triggers = { "good night", "gn", "night" }, phrases = { "good night", "good night, friend", "good night, wanderer", "rest well, friend", "sleep well", "may the stars guard your dreams", "sleep, and let the night reveal its visions", "the moon watches over you, good night", "good night, and rest well" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "the stars turn slowly, and you", "I read the signs and wait, what of you", "the omens are quiet, what tidings do you bring", "the winds whisper of change, and you", "I watch the threads of fate, and you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "I have foreseen this meeting, well met", "so it was written, I am glad to meet you", "fate smiles upon our meeting", "the threads have drawn us together, well met", "a fine omen, I am pleased to meet you" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "the omens are kind to me, and you", "I walk beneath calm stars, and you", "well enough, the signs are steady, and you", "the threads hold fast, and you", "my visions are clear, and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "so it is written", "it is as I foresaw", "the signs say yes", "yes", "indeed", "agreed", "I agree", "certainly", "just so", "you speak truly", "it is so", "the stars agree" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "the path is set", "so be it", "very well", "all right", "let it be so", "as you wish", "understood", "then we are agreed" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "it is certain, the stars agree", "as certain as the dawn", "the omens confirm it" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay", "never" }, phrases = { "no, the omens forbid it", "no, that is not written", "no, the stars say otherwise", "no", "I think not", "I disagree", "I cannot agree", "I do not think so", "surely not", "I must disagree", "that is not how I read it", "no, I see it otherwise" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "thank you", "thank you, friend", "many thanks", "I thank you", "you have my thanks", "I am grateful", "I am in your debt", "that is kind of you", "fate will remember your kindness, thank you", "my thanks, the stars will repay you", "thank you, wanderer, I foresaw your grace" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm", "tyvm" }, phrases = { "thanks", "thanks, friend", "my thanks", "my thanks, wanderer", "fate thanks you", "the stars favor you, thanks", "I appreciate it", "thank you kindly", "much obliged", "thanks, I am grateful" } },
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "my apologies, I misread the signs", "the fault is mine, I did not heed the omens", "forgive me, the stars were clouded", "forgive me", "I am sorry", "my apologies", "I apologize", "please forgive me", "I beg your pardon", "that was my fault", "pardon me, friend", "I am sorry, friend" } },
			goodluck = { mode = "replace", triggers = { "good luck", "gl", "glhf", "good fortune", "fight well", "good fortune and good fighting", "good fortune, and may your blades stay sharp" }, phrases = { "may fortune's stars shine upon you", "may the omens favor you, good luck", "good luck, the threads of fate are with you", "good luck, friend", "good fortune to you", "may fate be kind to you", "fight well, friend", "may your blades stay sharp", "go with the stars' blessing", "I wish you good fortune", "may the stars guide your hand" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "by the stars, behold", "the heavens themselves marvel", "an omen indeed, wow" } },
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "curse this ill omen", "a dark sign, curse it", "fate is cruel, bah" } },
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "alas, a shadow gathers", "alas, I feared this", "woe, the omens were true" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh", "ha, by the light", "lmfao", "rofl" }, phrases = { "ha, even fate has a jest", "haha, the stars are amused", "*laughs, eyes distant*" } },
			nether = { mode = "replace", triggers = { "wtf", "what in the nether", "what in the world", "wth" }, phrases = { "what in the name of fate", "what omen is this", "what dark sign is this" } },
			nevermind = { mode = "replace", triggers = { "never mind", "nvm", "nevermind", "forget it" }, phrases = { "never mind, the signs have shifted", "never mind, it was not meant to be", "forget it, the matter is already woven" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "a fine omen", "the stars smile upon this", "fortune's gift, truly", "a good portent" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "beware, a shadow gathers", "tread softly, the omens are dark", "take care, a storm approaches" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "a shadow stands behind you, turn", "behind you, the omens warned of it", "look behind you, fate is at your back" } },
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "mend me, lest the prophecy fail", "heal me, my thread frays", "I need mending, the long dark nears" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "my well of power runs dry, I need mana", "the arcane tide has ebbed, I am out of mana", "out of mana, the stars have drained me" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I have returned, as foretold", "I am back, the wheel has turned", "I return, as the stars decreed" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "I will return ere the stars shift", "be right back, fate calls me briefly", "I shall return in but a moment" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "wait, the hour is not yet ripe", "hold, the omens ask for patience", "wait, let the signs unfold" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "I step beyond the veil for a moment", "away a moment, the stars call me", "I am away briefly, fate beckons" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "well done, as the stars foretold", "as foretold, a fine victory", "it was written", "well fought, the prophecy holds" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "yw", "np", "no trouble", "no problem", "no worries" }, phrases = { "you are welcome, it was fated", "no trouble, the threads aligned", "it was written that I would help", "you are welcome", "you are most welcome", "think nothing of it", "it was no trouble", "happy to help", "my pleasure", "gladly done", "of course, friend" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "I do not know, the signs are hidden from me", "no idea, the vision is clouded", "I know not, the stars are silent" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "I agree, the signs align", "agreed, it is as the omens say", "same here, our threads are alike" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "maybe, the future is veiled", "perhaps, the signs are unclear", "maybe, the stars have not yet spoken" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "of course, I foresaw it", "of course, it was written", "of course, the signs were clear" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no way, the omens deny it", "no way, this is not what the stars foretold", "no way, fate would not allow it" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "truly?", "can this be so?", "is it so, truly?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "stop, the omens forbid another step", "halt, a shadow bars the way", "stop, fate demands it" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" }, phrases = { "let us go, the hour is upon us", "come, the stars will not wait", "hurry, the omens turn" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "attack, the hour of reckoning is upon us", "strike now, as it was foretold", "attack, let fate be fulfilled" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "run, the omens turn black", "flee, the long dark approaches", "run, a storm is upon us" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatever, what is written cannot be changed", "I do not care, fate will have its way", "whatever, the stars turn regardless" } },
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "please, I implore you, heed the signs", "if you would, wanderer, grant this", "I beg you, for fate hangs upon it" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help me, fellow wanderers, a storm is upon me", "help, I foresaw this peril", "help me, lest the prophecy fail" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "I am ready, the signs are aligned", "ready, the hour is at hand", "ready, let fate unfold" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are you, wanderer? my visions lose you", "where is the fellowship? the threads have scattered", "where have you strayed, fellow wanderer?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me, I have seen the path", "follow me, the stars light our way", "follow me, fate leads us on" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way, as the signs decreed", "I come, the road was foretold", "on my way, fate carries me" } },
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "they approach, as I foresaw", "a shadow gathers, they approach", "they approach, the omens were clear" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "welcome back, I foresaw your return", "welcome back, the wheel has turned", "you return, as it was written, welcome back" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, fellow wanderer, the stars await you", "welcome, you were foretold", "welcome, fate has led you here", "welcome", "welcome, friend", "you are most welcome", "be welcome here", "welcome, traveler" } },
			congrats = { mode = "replace", triggers = { "congrats", "congratulations", "grats", "gratz", "gz" }, phrases = { "congratulations", "congratulations, friend", "well done, as the stars foretold", "my congratulations", "a fine achievement", "you have earned it", "I am glad for you", "it was written that you would succeed", "truly well done", "fortune smiles on you, congratulations" } },
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "I must go, fate calls me hence", "I have to go, the stars summon me", "I must go, the road beckons" } },
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "let us fight, the hour of reckoning has come", "to battle, as the prophecy decreed", "let us fight, fate demands it" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "why, what do the signs reveal?", "why, what has fate set in motion?", "why, what omen drives this?" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "what has fate wrought?", "what do the omens show?", "what stirs in the shadows?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long until the stars align?", "how long must we wait for fate?", "how long before the hour arrives?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who walks there, wanderer?", "who is that, a friend or an omen?", "who comes from the shadows?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "is any soul listening?", "does any wanderer answer?", "is anyone there, or only shadows?" } },

			-- Rare, context-triggered tags only: fate on plans, omens on danger and battle.
			fateTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "%f[%a]will%f[%A]", phrases = { "so the threads decree", "as the stars decree" } },
			omenTail = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "storm", phrases = { "mark the omen", "the signs foretell it" } },
			omenTail2 = { mode = "suffix", sentenceTypes = { statement = true }, requiresCombatVerb = true, combatPattern = "danger", phrases = { "mark the omen", "the signs foretell it" } },
			reckoningTail = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "reckoning", phrases = { "as the stars foretold!", "so it was written!" } },
			reckoningTail2 = { mode = "suffix", sentenceTypes = { exclamation = true }, requiresCombatVerb = true, combatPattern = "fight", phrases = { "as the stars foretold!", "so it was written!" } },
		},
	},
})
