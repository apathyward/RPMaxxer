local _, ns = ...

-- Flirty: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Rewritten on the declarative Pipeline engine
-- (see Loom/Pipeline.lua); mined from the old hand-written Flirty.lua - restructured, not
-- reinvented. Leans on pet names and euphemism rather than grammar changes: "light" is a light
-- flirtatious touch, "heavy" is full-on, over-the-top flirting with more pet names and asides.
-- DISCLAIMER (shown in the settings UI): this voice dramatically rewrites tone and can turn an
-- ordinary line into something far more suggestive than intended, so it is not picked by
-- default for any channel and the UI nudges players to check the preview before using it.
--
-- `meta.kind == "personality"` makes Loom/Pipeline.lua also derive `.everyday` (a standalone
-- whole-remark reply table, used when this voice is layered as an overlay before the base
-- race/class voice's own translate) and `.overlay` (a tone-only pass - cadence/pragmatics only,
-- no vocabulary swap - run over the base voice's already-translated output) straight from the
-- `pragmatics.intents` table below, so nothing extra needs to be declared for that to work.
ns.RegisterVoiceV2({
	meta = {
		id = "flirty",
		label = "Flirty",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0.08 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.18 },
		},
		disclaimer = "Flirty rewrites your message with heavy pet names and euphemism as your main voice - check the preview before sending anything serious. Layered on top of a race/class voice, it only adds pet names, leads/tails and the occasional wink.",
	},

	morphology = {},

	-- ===================================================================
	-- VOCABULARY -- running mid-sentence word/phrase swaps, always applied (no grammar engine
	-- to carry the flavor otherwise, same convention as the animal-form voices).
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "run", to = "dash", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "dashes", ing = "dashing", ed = "dashed" } },
			{ root = "walk", to = { light = "stroll", heavy = "saunter" }, regular = true },
			{ root = "dance", to = "sway", regular = true },
			{ root = "stay", to = { light = "stay", heavy = "linger" }, regular = true, forms = { s = { light = "stays", heavy = "lingers" }, ing = { light = "staying", heavy = "lingering" }, ed = { light = "stayed", heavy = "lingered" } } },

			-- combat
			{ root = "fight", to = "tussle", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "tussles", ing = "tussling", ed = "tussled" } },
			{ root = "attack", to = "pounce on", obj = true, regular = true, forms = { s = "pounces on", ing = "pouncing on", ed = "pounced on" } },
			{ root = "defend", to = { light = "guard", heavy = "shield" }, regular = true, forms = { s = { light = "guards", heavy = "shields" }, ing = { light = "guarding", heavy = "shielding" }, ed = { light = "guarded", heavy = "shielded" } } },
			{ root = "protect", to = { light = "protect", heavy = "shelter" }, regular = true },

			-- support
			{ root = "heal", to = "mend", regular = true },
			{ root = "find", to = { light = "find", heavy = "uncover" }, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = { light = "finds", heavy = "uncovers" }, ing = { light = "finding", heavy = "uncovering" }, ed = { light = "found", heavy = "uncovered" } } },
			{ root = "bring", to = { light = "bring", heavy = "fetch" }, sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = { light = "brings", heavy = "fetches" }, ing = { light = "bringing", heavy = "fetching" }, ed = { light = "brought", heavy = "fetched" } } },
			{ root = "drink", to = "sip", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "sips", ing = "sipping", ed = "sipped" } },
			{ root = "want", to = { light = "desire", heavy = "crave" }, regular = true },

			-- giving, taking, trading (objects stay after the verb; "give/buy me|you|us" are phrases)
			{ root = "give", to = "offer", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "offers", ing = "offering", ed = "offered" } },
			{ root = "sell", to = "part with", obj = true, sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "parts with", ing = "parting with", ed = "parted with" } },

			-- speech

			-- coming and going
			{ root = "follow", to = "tag along with", obj = true, regular = true, forms = { s = "tags along with", ing = "tagging along with", ed = "tagged along with" } },
			{ root = "join", to = { light = "join", heavy = "slip in with" }, obj = true, regular = true, forms = { s = { light = "joins", heavy = "slips in with" }, ing = { light = "joining", heavy = "slipping in with" }, ed = { light = "joined", heavy = "slipped in with" } } },

			-- appetites and rest

			-- magic (past == present, so "casted" is the only separate source form)
			{ root = "cast", to = "weave", sourceForms = { s = "casts", ing = "casting", ed = "casted" }, forms = { s = "weaves", ing = "weaving", ed = "wove" } },
		},

		modifiers = {
			good = { light = "divine", heavy = "delicious" },
			great = { light = "divine", heavy = "dreamy" },
			nice = "lovely",
			cool = "dreamy",
			awesome = "breathtaking",
			amazing = "breathtaking",
			perfect = "flawless",
			beautiful = "gorgeous",
			pretty = "gorgeous",
			cute = "darling",
			smart = "dazzling",
			strong = "strapping",
			brave = "daring",
			scary = "thrilling",
			dangerous = "deliciously dangerous",
			hot = { light = "sizzling", heavy = "smoldering" },
			warm = { light = "toasty", heavy = "sultry" },
			cold = "chilly",
			fast = "swift",
			quick = "nimble",
			quickly = "breathlessly",
			angry = "fiery",
			wrathful = "fiery",
			mad = "fiery",
			happy = "radiant",
			tired = "sleepy",
			weary = "sleepy",
			afraid = "flustered",
			scared = "flustered",
			bored = "restless",
			hungry = "ravenous",
			thirsty = "parched",
			ready = "primed",
			prepared = "primed",
			really = { light = "truly", heavy = "positively" },
			bad = { light = "naughty", heavy = "wicked" },
			big = { light = "impressive", heavy = "formidable" },
			huge = "formidable",
			small = "dainty",
			tiny = "dainty",
			weak = "delicate",
			slow = { light = "unhurried", heavy = "languid" },
			slowly = { light = "unhurriedly", heavy = "languidly" },
			new = "fresh",
			old = "seasoned",
			simple = "effortless",
			dead = "lifeless",
			sad = "wistful",
		},

		guards = {
			{ word = "see", to = "spy", before = { "a", "an", "the", "this", "those", "these", "some", "another", "my", "your", "his", "her", "their", "our", "him", "them", "it" } },
			{ word = "use", to = "make good use of", before = { "the", "a", "an", "this", "that", "it", "them", "him", "her", "my", "your", "his", "their", "our", "these", "those", "some" } },
			{ word = "start", to = "kindle", before = { "the", "a", "an", "this", "that", "it", "another", "our", "your", "my", "their", "his", "her" } },
			{ word = "trade", to = "swap", before = { "with", "it", "them", "him", "her", "us" } },
			{ word = "watch", to = "eye", before = { "the", "my", "your", "his", "her", "their", "our", "him", "them", "you", "us", "these", "those" } },
			{ word = "like", to = "adore", before = { "you", "it", "this", "that", "him", "her", "them", "me", "the", "your", "my" } },
			{ word = "love", to = "adore", before = { "you", "it", "this", "that", "him", "her", "them", "the", "your" } },
			{ word = "tank", to = "take every blow for", after = { "will", "to", "can", "should", "must", "shall", "would", "could", "i", "you", "we", "they", "let's", "gonna" }, before = { "the", "this", "that", "it", "them", "him", "her", "me", "us" } },
			{ word = "tank", to = "take every blow", after = { "will", "to", "can", "should", "must", "shall", "would", "could", "i", "you", "we", "they", "let's", "gonna" }, notBefore = { "the", "this", "that", "it", "them", "him", "her", "me", "us" } },
			{ word = "shield-bearer", to = "take every blow for", after = { "will", "to", "can", "should", "must", "shall", "would", "could", "i", "you", "we", "they", "let's", "gonna" }, before = { "the", "this", "that", "it", "them", "him", "her", "me", "us" } },
			{ word = "shield-bearer", to = "take every blow", after = { "will", "to", "can", "should", "must", "shall", "would", "could", "i", "you", "we", "they", "let's", "gonna" }, notBefore = { "the", "this", "that", "it", "them", "him", "her", "me", "us" } },
		},

		phrases = {
			{ "you all", { "all of you darlings", "my darlings", "you lovely lot" } },
			{ "my name is", { "you may call me", "they call me", "the name's", "if you must know, it's", "darling, it's" } },

			-- address
			{ "friend", { "darling", "sweetheart" } }, { "friends", { "darlings", "sweethearts" } },
			{ "buddy", "handsome" }, { "mate", "handsome" }, { "dude", "handsome" }, { "bro", "handsome" },
			{ "guy", "handsome devil" }, { "guys", "gorgeous ones" }, { "girl", "beauty" },
			{ "everyone", "all you gorgeous people" }, { "everybody", "all you gorgeous people" }, { "people", "lovely people" },

			-- nouns
			{ "enemy", "wicked rival" }, { "enemies", "wicked rivals" },
			{ "champion", "burly, brawny brute" }, { "champions", "burly, brawny brutes" },
			{ "band", "cozy little band" },
			{ "coin", "shiny coin" }, { "coins", "shiny coins" }, { "gold", "shiny coin" }, { "money", "shiny coin" },
			{ "spoils", "sweet spoils" },
			{ "my home", "my cozy little nest" }, { "your home", "your cozy little nest" }, { "our home", "our cozy little nest" },
			{ "hut", "cozy little hideaway" },
			{ "the inn", "the candlelit inn" }, { "an inn", "a candlelit inn" },
			{ "tavern", "candlelit tavern" },
			{ "ale", "honeyed ale" }, { "an ale", "a honeyed ale" },
			{ "steed", "handsome steed" },
			{ "weapon", "favorite plaything" }, { "weapons", "favorite playthings" },
			{ "battle", "wicked little dance" }, { "battles", "wicked little dances" },
			{ "a fight", "a tussle" }, { "the fight", "the tussle" }, { "this fight", "this tussle" }, { "fights", "tussles" },
			{ "food", "tempting bites" },
			{ "the town", "the lovely little town" }, { "in town", "in our little town" }, { "to town", "to our little town" }, { "into town", "into our little town" },
			{ "afraid of", "flustered by" },

			-- more nouns (determiner-led where the bare word is also a verb or part of a compound)
			{ "sword", "sleek blade" }, { "swords", "sleek blades" },
			{ "armor", "snug armor" }, { "armour", "snug armor" },
			{ "city", "glittering city" }, { "cities", "glittering cities" },
			{ "road", "winding road" }, { "roads", "winding roads" },
			{ "cash", "shiny coin" },
			{ "a drink", "a sweet little nightcap" }, { "the drink", "the sweet little nightcap" },
			{ "dungeon", "shadowy dungeon" }, { "dungeons", "shadowy dungeons" },
			{ "dungeon run", "dungeon delve" }, { "dungeon runs", "dungeon delves" },
			{ "warband", "devoted warband" },
			{ "companion", "devoted companion" }, { "companions", "devoted companions" },
			{ "task", "tempting task" }, { "tasks", "tempting tasks" },
			{ "potion", "heady potion" }, { "potions", "heady potions" },
			{ "spell", "bewitching spell" }, { "spells", "bewitching spells" },
			{ "player", "playmate" }, { "players", "playmates" },
			{ "foe", "wicked rival" }, { "foes", "wicked rivals" },
			{ "ally", "dear ally" }, { "allies", "dear allies" },
			{ "stranger", "mysterious stranger" },
			{ "my mount", "my handsome steed" }, { "your mount", "your handsome steed" }, { "a mount", "a handsome steed" },
			{ "the mount", "the handsome steed" }, { "mounts", "handsome steeds" }, { "mount up", "saddle up" },
			{ "a home", "a cozy little home" }, { "the home", "the cozy little home" },
			{ "his home", "his cozy little home" }, { "her home", "her cozy little home" }, { "their home", "their cozy little home" },
			{ "the leader", "the dashing leader" }, { "our leader", "our dashing leader" }, { "your leader", "your dashing leader" },
			{ "my leader", "my dashing leader" }, { "a leader", "a dashing leader" }, { "their leader", "their dashing leader" },
			{ "a man", "a handsome man" }, { "the man", "the handsome man" }, { "that man", "that handsome man" },
			{ "a woman", "a lovely woman" }, { "the woman", "the lovely woman" }, { "that woman", "that lovely woman" },
			{ "kid", "cutie" }, { "kids", "cuties" },
			{ "the king", "the dashing king" }, { "a king", "a dashing king" },
			{ "the queen", "the stunning queen" }, { "a queen", "a stunning queen" },
			{ "the night", "the velvet night" }, { "at night", "after dark" }, { "all night", "all night long" }, { "every night", "every velvet night" },
			{ "all day", "all day long" }, { "every day", "every lovely day" }, { "this day", "this lovely day" }, { "one day", "one lovely day" },
			{ "some sleep", "some beauty rest" }, { "need sleep", "need some beauty rest" }, { "more sleep", "more beauty rest" }, { "enough sleep", "enough beauty rest" },
			{ "go to sleep", "turn in for the night" }, { "to sleep", "to dream" },
			-- noun senses of verbs the lexicon would otherwise swap
			{ "an attack", "a sudden pounce" }, { "the attack", "the pounce" }, { "this attack", "this pounce" }, { "that attack", "that pounce" },
			{ "attack on", "pounce on" },
			{ "the kill", "the conquest" }, { "my kill", "my conquest" }, { "your kill", "your conquest" }, { "a kill", "a conquest" },
			{ "a run", "a little dash" }, { "the run", "the dash" }, { "this run", "this dash" }, { "our run", "our dash" },

			-- adjective collocations
			{ "is hard", "takes some effort" }, { "was hard", "took some effort" }, { "are hard", "take some effort" }, { "were hard", "took some effort" },
			{ "a hard", "a demanding" },

			-- verb collocations that the plain verb swaps would break
			{ "going to the", "slipping away to the" }, { "going to a", "slipping away to a" }, { "going home", "slipping away home" },
			{ "going back", "slipping back" }, { "going in", "slipping in" }, { "going out", "slipping out" },
			{ "going to", "about to" },
			{ "get out", "slip out" }, { "get in", "slip in" }, { "get away", "slip away" },
			{ "give up", "surrender" }, { "gave up", "surrendered" }, { "giving up", "surrendering" }, { "sold out", "all gone" },
			{ "buy me", "treat me to" }, { "buy you", "treat you to" }, { "buy us", "treat us to" },
			{ "bought me", "treated me to" }, { "bought you", "treated you to" },
			{ "gave us", "treated us to" }, { "gave him", "offered him" }, { "gave her", "offered her" }, { "gave them", "offered them" },
			{ "stop it", "behave yourself" }, { "stop that", "behave yourself" },
			{ "leave me alone", "let me be" }, { "leave it", "let it be" }, { "leave you", "tear myself away from you" }, { "leaving you", "tearing myself away from you" },
			{ "helping you", "lending you a hand" }, { "helping me", "lending me a hand" }, { "helping us", "lending us a hand" },
			{ "helping him", "lending him a hand" }, { "helping her", "lending her a hand" }, { "helping them", "lending them a hand" },
			{ "help you out", "lend you a hand, sweetheart" }, { "help me out", "lend me a hand, handsome" }, { "help out", "lend a hand" },
			{ "helped us", "lent us a hand" }, { "helped him", "lent him a hand" }, { "helped her", "lent her a hand" }, { "helped them", "lent them a hand" },
			{ "come to me", "come closer to me" }, { "come and", "come closer and" }, { "come with us", "come along with us, darling" },
			{ "take your time", "take your sweet time" }, { "take it simple", "take it nice and easy" }, { "take a break", "steal a quiet moment" },
			{ "take a look", "take a long, lingering look" }, { "take care of", "look after" }, { "takes care of", "looks after" },
			{ "took care of", "looked after" }, { "taking care of", "looking after" },
			{ "make sure", "make quite sure" },
			{ "let me know", "let me know, handsome" }, { "let us know", "let us know, darling" },
			{ "think about", "dream about" }, { "thinking about", "dreaming about" }, { "think of", "dream of" }, { "thinking of", "dreaming of" },
			{ "i think", "I rather fancy" }, { "do you think", "do you suppose" }, { "i do not think", "I do not suppose" }, { "i thought", "I fancied" },
			{ "ask for", "beg sweetly for" }, { "asked for", "begged sweetly for" }, { "asking for", "begging sweetly for" },
			{ "look for", "hunt for" }, { "looks for", "hunts for" }, { "looked for", "hunted for" }, 			{ "looking for", "hunting for" }, { "looking for band", "hunting for a cozy little band" },
			{ "looking at", "gazing at" }, { "look around", "gaze around" }, { "look out for", "keep a sharp eye out for" },
			{ "look forward to", "long for" }, { "looks forward to", "longs for" }, { "looked forward to", "longed for" }, { "looking forward to", "longing for" },
			{ "watch out for", "mind" }, { "watching out for", "minding" }, { "watch out", "mind yourself" },
			{ "call for", "beckon for" }, { "calls for", "beckons for" }, { "called for", "beckoned for" }, { "calling for", "beckoning for" },
			{ "meet up", "get together" }, { "meet up with", "get together with" },
			{ "win the", "claim the" }, { "win this", "claim this" }, { "win that", "claim that" }, { "won the", "claimed the" }, { "won this", "claimed this" },

			-- smalltalk and sloppy-texting leftovers after the lexicon pre-renames
			{ "aye", "oh yes" }, { "greetings", "well hello" }, { "farewell", "until next time" }, { "my apologies", "do forgive me" },
			{ "by the ancestors", "oh my" }, { "great spirits", "oh my" }, { "what in the nether", "what on earth" },

			-- phrase-level wooing
			{ "thanks for", "you're too sweet for" }, { "thank you for", "you're too sweet for" },
			{ "thanks", "you're too sweet" }, { "thank you", "you're too sweet" },
			{ "the help", "the helping hand" },
			{ "help you", "lend you a hand, sweetheart" }, { "help me", "lend me a hand, handsome" }, { "help us", "lend us a hand, darling" },
			{ "help him", "lend him a hand" }, { "help her", "lend her a hand" }, { "help them", "lend them a hand" },
			{ "help with", "lend a hand with" }, { "helped you", "lent you a hand, sweetheart" }, { "helped me", "lent me a hand" },
			{ "without you", "without you by my side" },
			{ "meet me at", "meet me, just the two of us, at" }, { "meet me in", "meet me, just the two of us, in" },
			{ "meet me by", "meet me, just the two of us, by" }, { "meet me here", "meet me here, just the two of us" },
			{ "meet me there", "meet me there, just the two of us" },
			{ "wait for me at", "wait for me, handsome, at" }, { "wait for me", "wait for me, handsome" },
			{ "give me", "treat me to" }, { "give us", "treat us to" }, { "give you", "treat you to" },
			{ "gave me", "treated me to" }, { "gave you", "treated you to" },
			{ "take me to", "whisk me away to" }, { "take you to", "whisk you away to" }, { "take us to", "whisk us away to" },
			{ "take a seat", "get comfortable" }, { "sit down", "get comfortable" },
			{ "stay here", "stay right here with me" }, { "stay with me", "stay close to me" }, { "stay close", "stay close, darling" },
			{ "come here", "come closer" }, { "come over", "come closer" }, { "come with me", "come along with me, darling" },
			{ "go home", "slip away home" }, { "go ahead", "be my guest" },
			{ "go in", "slip in" }, { "go out", "slip out" }, { "go back", "slip back" },
			{ "go up", "slip up" }, { "go down", "slip down" }, { "go away", "slip away" },
			{ "look at", "gaze at" }, { "looks at", "gazes at" }, { "looked at", "gazed at" },
			{ "tell me", "whisper to me" }, { "tell you", "whisper to you" }, { "tell us", "whisper to us" },
			{ "whisper me", "whisper sweet nothings to me" },
			{ "call forth", "beckon" }, { "calls forth", "beckons" }, { "called forth", "beckoned" },
			{ "if you would", "pretty please" },
			{ "my apologies for", "do forgive me for" },
			{ "in the morning", "at first light" },
			{ "hurry up", "hurry along, handsome" },
			-- Playful, PG-13 innuendo: whole-clause only (bounded, see Voices/context.md), chance-
			-- gated so it stays occasional. Triggers use the uncontracted form ("that is") since
			-- the pipeline's uncontract stage runs before this one.
			{ "that is hard", { "Is it now? How intriguing, darling", "Oh? Do tell" }, whole = true, chance = 0.5 },
			{ "that is tough", { "Is it now? How intriguing, darling", "Oh? Do tell" }, whole = true, chance = 0.5 },
			{ "nice package", { "Why, thank you for noticing, darling", "Flattery will get you everywhere" }, whole = true, chance = 0.5 },
			{ "i have wood", { "Do you now? How convenient, darling", "Well, aren't you handy" }, whole = true, chance = 0.5 },
			{ "my staff broke", { "Oh dear, we'll have to find you a new one", "I'm sure it has some life left in it" }, whole = true, chance = 0.5 },
			{ "that is a big one", { "Is it now, darling", "My, my" }, whole = true, chance = 0.5 },
			{ "big pull", { "Ooh, aren't we ambitious", "I do love a bold move, darling" }, whole = true, chance = 0.5 },
		},
	},

	-- ===================================================================
	-- SYNTAX -- a few heavy-only clause asides (the old "thick" table).
	-- ===================================================================
	syntax = {
		{ pattern = "%f[%a][Ii] think%f[%A]", replace = "if my heart serves me right", minLevel = "heavy" },
		{ pattern = "%f[%a][Ii] believe%f[%A]", replace = "call it a hunch, darling", minLevel = "heavy" },
		{ pattern = "^I am (.+)", replace = "I am, darling, %1", minLevel = "heavy" },
		{ pattern = "^I will (.+)", replace = "I'll, just for you, %1", minLevel = "heavy" },
		{ pattern = "%f[%a][Yy]ou are%f[%A]", replace = "you, darling, are", minLevel = "heavy" },
		{ pattern = "%f[%a][Tt]hat is%f[%A]", replace = "that, darling, is", minLevel = "heavy" },
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (stand in for the old `everyday` table) and
	-- cooldown-gated tone flavor (stand in for the old sentenceStyles/openers).
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 8,
		cooldownSeconds = 90,
		intents = {
			greeting = { mode = "replace", triggers = { "hi", "hello", "hiya", "hey", "yo", "greetings", "ho", "sup", "howdy", "hello there", "hi there", "hey there", "well met" }, phrases = { "well hello", "well hello there", "hey there", "hey there, gorgeous", "well, hello, handsome", "hello, darling", "hey, you", "look who's here", "hi there, cutie", "well, well, hello", "hey, sweetheart", "hello, beautiful" } },
			parting = { mode = "replace", triggers = { "bye", "goodbye", "see you", "see ya", "cya", "later", "farewell", "night", "gn", "see you later", "until next time" }, phrases = { "until next time, darling", "until we meet again, gorgeous", "bye for now, cutie", "don't be a stranger", "see you soon, handsome", "leaving so soon? bye, darling", "parting is such sweet sorrow", "catch you later, gorgeous", "take care, sweetheart", "miss me while I'm gone", "bye, beautiful", "until then, darling" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "good morning, sunshine", "morning, gorgeous", "good morning, handsome", "rise and shine, darling", "good morning, beautiful", "morning, cutie", "what a lovely morning, now that you're here", "good morning, sweetheart", "top of the morning, gorgeous", "good morning, you", "a fine morning to see you" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good evening, darling", "good afternoon, gorgeous", "evening, handsome", "good evening, beautiful", "a lovely evening, now that you're here", "good afternoon, cutie", "good evening, sweetheart", "well, good evening", "afternoon, darling", "good afternoon, handsome" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "good night, sweet thing", "sweet dreams, cutie", "good night, gorgeous", "dream of me, darling", "sleep well, handsome", "good night, sweetheart", "sweet dreams, beautiful", "good night, darling", "goodnight, you", "sweet dreams, gorgeous" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "all the better now that you're here", "feeling quite charming, thanks for asking", "wonderful, especially now", "delightful, and you", "simply smitten today" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what's up", "whats up", "what is up", "sup" }, phrases = { "just thinking about you", "nothing much, just admiring the view", "oh, just being irresistible", "what's on your mind, handsome", "just here looking fabulous" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "the pleasure is all mine, darling", "what a sight you are", "charmed, truly", "what a delight you are", "finally, someone worth meeting" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "of course, darling", "yes, gorgeous", "mm, yes", "absolutely, handsome", "you bet, sweetheart", "yes, and gladly", "of course, cutie", "mm-hm, darling", "you know it", "yes, for you" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "alright", "very well" }, phrases = { "anything for you", "okay, darling", "sounds good, gorgeous", "alright, handsome", "if you insist", "as you wish, darling", "fine by me, cutie", "you've got it", "okay, sweetheart", "whatever you like" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "for you? always", "sure, darling", "certainly, gorgeous", "of course, handsome", "sure thing, sweetheart", "anything you like", "you got it, cutie", "happily", "with pleasure" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "i disagree", "not really" }, phrases = { "not today, sorry darling", "no, sweetheart", "sorry, handsome, no", "I'll have to say no, darling", "afraid not, gorgeous", "I don't think so, cutie", "I see it differently, darling", "no, but nicely asked", "nope, sorry gorgeous", "I disagree, sweetheart", "not this time, darling" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks", "thank you so much", "thank you very much", "thanks a lot", "thanks so much", "thanks very much" }, phrases = { "you flatter me", "thank you, darling", "thank you so much, gorgeous", "you're too kind, thank you", "thank you, handsome", "I'm truly grateful, sweetheart", "thank you, you're a dear", "many thanks, darling", "I owe you one, gorgeous", "you're wonderful, thank you" } },
			thanksCasual = { mode = "replace", triggers = { "thanks" }, phrases = { "much obliged, sweetheart", "oh, you're too kind", "such a charmer", "thanks, gorgeous", "thanks, darling", "you're a doll, thanks", "thanks, handsome", "you're sweet, thanks", "thanks, cutie", "I appreciate it, darling" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "gz", "grats", "gratz" }, phrases = { "congratulations, gorgeous", "congrats, handsome", "well deserved, darling", "so proud of you, sweetheart", "congratulations, you star", "bravo, darling", "congrats, cutie", "impressive, and congratulations", "congratulations, you've earned it", "you did it, gorgeous", "congratulations, beautiful" } },
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies" }, phrases = { "forgive me, darling", "sorry, gorgeous", "I'm so sorry, handsome", "my apologies, sweetheart", "forgive me, cutie", "oops, sorry darling", "I'm sorry, can you forgive me", "sorry, I'll make it up to you", "my bad, gorgeous", "pardon me, darling" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune", "good fortune and good fighting", "good fortune, and may your blades stay sharp", "best of luck", "break a leg" }, phrases = { "go get 'em, gorgeous", "good luck, handsome", "good luck, darling", "you'll be great, gorgeous", "best of luck, sweetheart", "knock 'em dead, cutie", "good luck, I'm rooting for you", "luck is on your side, darling", "good luck, you've got this", "go show them, handsome", "good luck, beautiful" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors", "great spirits", "what in the nether" }, phrases = { "my, my" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "heh, you're charming" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" }, phrases = { "ooh, I like that", "gorgeous", "now that's attractive", "mm, lovely" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "careful, I'd hate to see you hurt", "watch yourself, handsome", "easy there, darling" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "behind you, gorgeous" } },
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need heals", "need a heal" }, phrases = { "kiss it better? heal me", "I need a healer's touch", "heal me, darling" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "I'm spent, darling", "running low, sweetie" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "miss me? I'm back", "back, darling" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly", "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "don't go anywhere, back soon", "back in a moment, gorgeous" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "stepping away, think of me", "away a moment, darling" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "well done, handsome", "impressive, darling", "mm, nicely done", "nicely done, gorgeous", "you make it look easy", "well played, cutie", "good job, handsome", "bravo, darling", "I'm impressed, gorgeous", "that was hot, well done" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "any time, gorgeous", "for you? always", "you're welcome, darling", "my pleasure, handsome", "anything for you", "happy to, sweetheart", "no trouble at all, cutie", "you're very welcome, gorgeous", "the pleasure was mine", "always, darling", "you're welcome, beautiful" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "no idea, darling", "couldn't say, cutie" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "mm, agreed", "same, darling", "you read my mind" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "maybe, if you ask nicely", "perhaps, darling" } },
			ofcourse = { mode = "replace", triggers = { "of course" }, phrases = { "of course, darling", "obviously, gorgeous" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "no way, sweetie", "oh, never" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "really, darling?", "oh really?" } },
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap" }, phrases = { "ugh, darling", "oh, bother" } },
			ohno = { mode = "replace", triggers = { "oh no", "uh oh" }, phrases = { "oh no, sweetie", "oh dear, darling" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "stop, naughty", "easy, darling" } },
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry up", "move out", "let's move" }, phrases = { "come with me, gorgeous", "let's go, darling", "hurry, cutie" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "get them, handsome", "show me what you've got", "attack, darling" } },
			run = { mode = "replace", triggers = { "run", "flee", "run away", "get out" }, phrases = { "run, sweetie", "let's get out of here, darling" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "whatever you say, darling", "if you like, sweetie" } },
			please = { mode = "replace", triggers = { "please", "i beg you" }, phrases = { "please, darling", "pretty please" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "help a girl out", "help me, handsome", "I need you" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "ready when you are, darling", "ready, gorgeous" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "where are you, darling?", "where did everyone go, sweetie?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "follow me, gorgeous", "this way, darling" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "on my way, darling", "coming, sweetie" } },
			inc = { mode = "replace", triggers = { "incoming" }, phrases = { "incoming, darling", "company, gorgeous" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "welcome back, gorgeous", "missed you, darling" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, darling", "well, welcome" } },
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "i must go" }, phrases = { "I have to go, darling", "must dash, sweetie" } },
			fight = { mode = "replace", triggers = { "let's fight", "to battle" }, phrases = { "let's fight, gorgeous", "show me, darling" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "why, darling?", "oh, why?", "tell me why, sweetheart" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "what is it, love?", "what now, darling?", "yes, sweetheart?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "how long, darling?", "how much longer do I have to wait for you?" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "who's that, handsome?", "and who might you be, gorgeous?" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "anyone there, darling?", "is anybody lonely out there?" } },

			questionLead = { mode = "prefix", sentenceTypes = { question = true }, phrases = { "Tell me, darling:", "Between us:", "Just curious, sweetheart:" } },
			suggestiveLead = { mode = "prefix", sentenceTypes = { suggestive = true }, phrases = { "How about you and I", "Why don't we", "How about we" } },
			imperativeTail = { mode = "suffix", sentenceTypes = { imperative = true }, phrases = { "for me, darling?", "if you would, darling" } },
			exclamationTail = { mode = "suffix", sentenceTypes = { exclamation = true }, phrases = { "Swoon.", "*wink*", "You're trouble." } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Well hello there.", "*winks*", "Oh, hello darling.", "Mm, hello.", "There you are." } },
		},
	},
})
