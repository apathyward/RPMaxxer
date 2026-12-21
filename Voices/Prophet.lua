-- Prophet: a personality voice, selectable instead of a race/class/form on any channel, or
-- layered as a tone-only overlay on top of one. Written on the declarative Pipeline engine
-- (see Loom/Pipeline.lua). Cryptic and mystic: omens, prophecy and metaphor added around the
-- speaker's meaning, never replacing it. Affirmations stay definite (tests reject hedging).
-- Light: occasional omen flavor and a few word swaps. Heavy: dense metaphor and portents.
-- DISCLAIMER (shown in the settings UI): this voice swaps in cryptic metaphor, so it is not
-- picked by default for any channel and the UI nudges players to check the preview first.
local _, ns = ...
ns.RegisterVoiceV2({
	meta = {
		id = "prophet",
		label = "Prophet",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 0.40, randomFlavorChance = 0.02 },
			heavy = { densityCap = 0.70, randomFlavorChance = 0.05 },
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
			{ root = "come", to = "draw near", sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { s = "draws near", ing = "drawing near", ed = "drew near" } },
			{ root = "run", to = "race", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "races", ing = "racing", ed = "raced" } },
			{ root = "wait", to = "tarry", regular = true, forms = { s = "tarries", ing = "tarrying", ed = "tarried" } },

			-- combat
			{ root = "kill", to = { light = "slay", heavy = "end the thread of" }, obj = true, regular = true, forms = { s = { light = "slays", heavy = "ends the thread of" }, ing = { light = "slaying", heavy = "ending the thread of" }, ed = { light = "slew", heavy = "ended the thread of" } } },
			{ root = "fight", to = "clash with", obj = true, sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "clashes with", ing = "clashing with", ed = "clashed with" } },
			{ root = "attack", to = "strike", regular = true, forms = { s = "strikes", ing = "striking", ed = "struck" } },
			{ root = "die", to = { light = "perish", heavy = "pass beyond the veil" }, sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = { light = "perishes", heavy = "passes beyond the veil" }, ing = { light = "perishing", heavy = "passing beyond the veil" }, ed = { light = "perished", heavy = "passed beyond the veil" } } },

			-- support
			{ root = "help", to = "guide", regular = true, forms = { s = "guides", ing = "guiding", ed = "guided" } },
			{ root = "heal", to = "mend", regular = true, forms = { s = "mends", ing = "mending", ed = "mended" } },

			-- giving, taking, seeking
			{ root = "give", to = "grant", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "grants", ing = "granting", ed = "granted" } },
			{ root = "take", to = "bear", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "bears", ing = "bearing", ed = "bore" } },
			{ root = "bring", to = "carry", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "carries", ing = "carrying", ed = "carried" } },
			{ root = "find", to = "divine", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "divines", ing = "divining", ed = "divined" } },
			{ root = "need", to = "require", sourceForms = { s = "needs", ing = "needing", ed = "needed" }, forms = { s = "requires", ing = "requiring", ed = "required" } },
			{ root = "want", to = "desire", regular = true, forms = { s = "desires", ing = "desiring", ed = "desired" } },
		},

		modifiers = {
			happy = "blessed", angry = "wrathful", wrathful = "wrathful", sad = "sorrowful", tired = "weary",
			afraid = "dread-struck", scared = "dread-struck", rich = "fortune-blessed",
			dangerous = "fraught with omens", strange = "uncanny", lucky = "fate-favored",
			quickly = "ere the hour passes", very = { light = "very", heavy = "deeply" },
		},

		phrases = {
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
			{ "healer", "mender of threads" }, { "healers", "menders of threads" },
			{ "mender", "mender of threads" }, { "menders", "menders of threads" },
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
			{ "the battle", "the reckoning" }, { "this battle", "this reckoning" }, { "war", "the long reckoning" },
			{ "a fight", "a reckoning" }, { "the fight", "the clash foretold" }, { "this fight", "this reckoning" },
			{ "that fight", "that reckoning" }, { "fights", "reckonings" }, { "fine fight", "fine reckoning" },
			{ "good fight", "good reckoning" }, { "great fight", "great reckoning" }, { "hard fight", "hard reckoning" },
			{ "well fought", "a reckoning well met" }, { "fought well", "met the reckoning well" },
			{ "epic fight", "epic reckoning" }, { "big fight", "great reckoning" },
			{ "food", "sustenance" }, { "ale", "mead" }, { "an ale", "a horn of mead" },
			{ "a drink", "a draught" }, { "the drink", "the draught" }, { "drinks", "draughts" },
			{ "dungeon", "the deep places" }, { "dungeons", "the deep places" },
			{ "deep delve", "the deep places" }, { "the deep delve", "the deep places" },
			{ "a deep delve", "a descent into the deep" }, { "deep delves", "the deep places" },
			{ "death", "the long dark" }, { "danger", "coming storm" }, { "dangers", "coming storms" },
			{ "the kill", "the felling" }, { "the best", "the foretold finest" },
			{ "almost dead", "almost beyond the veil" }, { "am dead", "am beyond the veil" },
			{ "is dead", "is beyond the veil" }, { "are dead", "are beyond the veil" },

			-- time
			{ "now", "in this hour" }, { "right now", "in this very hour" }, { "just now", "but a moment past" },
			{ "from now on", "from this hour on" }, { "for now", "for this hour" },
			{ "soon", "ere the moon turns" }, { "how soon", "how soon" }, { "as soon as", "as soon as" },
			{ "tomorrow", "when the next dawn breaks" }, { "tonight", "beneath tonight's stars" },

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
			{ "take care", "take heed" }, { "take it easy", "take it easy" }, { "take a break", "take a break" },
			{ "take a look", "take a look" }, { "take over", "take over" }, { "take off", "take off" },
			{ "take place", "take place" }, { "took place", "took place" }, { "takes place", "takes place" },
			{ "taking place", "taking place" }, { "take turns", "take turns" }, { "take part", "take part" },
			{ "take down", "take down" }, { "take out", "take out" }, { "take up", "take up" },
			{ "take on", "take on" }, { "take a seat", "take a seat" }, { "take a moment", "take a moment" },
			{ "good luck", "good luck" },
		},

		guards = {
			-- "tank" the verb (the noun is pre-renamed by the Lexicon)
			{ word = "tank", to = "stand as the shield against", before = { "it", "this", "them", "the", "that", "these", "champion", "harbinger", "boss" } },
			{ word = "tank", to = "stand as the shield", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "harbinger", "boss" } },
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "claim", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			{ word = "fight", to = "reckoning", after = { "a", "the", "that", "this", "good", "great", "big", "hard", "epic", "fine" } },
			{ word = "drink", to = "draught", after = { "a", "the", "that", "this", "one", "another" } },
		},
	},

	-- Heavy-only effects; each output is guarded so it cannot re-match itself.
	syntax = {
		{ pattern = "%f[%a][Kk]indly%s*", replace = "", minLevel = "heavy" },
	},

	cadence = {
		stripSofteners = { "kindly" },
	},

	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "I foresaw your coming, traveler", "the threads of fate lead you here", "the stars bid you welcome, wanderer", "so it was written that we would meet" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "may the stars light your road", "our threads will cross again", "farewell, the omens favor your path", "until fate weaves us together once more" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "the dawn arrives as foretold", "a bright omen, the morning has come", "the sun rises, as it was written" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "the light wanes as foretold, good evening", "evening falls, as the signs said", "a gentle omen, the evening is here" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "may the stars guard your dreams", "sleep, and let the night reveal its visions", "the moon watches over you, good night" } },
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "the stars turn slowly, and you", "I read the signs and wait, what of you", "the omens are quiet, what tidings do you bring", "the winds whisper of change, and you", "I watch the threads of fate, and you" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "I have foreseen this meeting, well met", "so it was written, I am glad to meet you", "fate smiles upon our meeting", "the threads have drawn us together, well met", "a fine omen, I am pleased to meet you" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "hows it going" }, phrases = { "the omens are kind to me, and you", "I walk beneath calm stars, and you", "well enough, the signs are steady, and you", "the threads hold fast, and you", "my visions are clear, and you" } },
			agreement = { mode = "replace", triggers = { "yes", "yeah", "yep", "yup", "aye", "indeed" }, phrases = { "so it is written", "it is as I foresaw", "the signs say yes" } },
			ok = { mode = "replace", triggers = { "ok", "okay", "very well", "alright", "all right" }, phrases = { "the path is set", "so be it", "let it be as foretold" } },
			sure = { mode = "replace", triggers = { "sure", "certainly" }, phrases = { "it is certain, the stars agree", "as certain as the dawn", "the omens confirm it" } },
			disagreement = { mode = "replace", triggers = { "no", "nope", "nah", "nay" }, phrases = { "no, the omens forbid it", "no, that is not written", "no, the stars say otherwise" } },
			thanksFormal = { mode = "replace", triggers = { "thank you", "many thanks" }, phrases = { "fate will remember your kindness, thank you", "my thanks, the stars will repay you", "thank you, wanderer, I foresaw your grace" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "fate thanks you", "my thanks, wanderer", "the stars favor you, thanks" } },
			apology = { mode = "replace", triggers = { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "my apologies", "my fault" }, phrases = { "my apologies, I misread the signs", "the fault is mine, I did not heed the omens", "forgive me, the stars were clouded" } },
			goodluck = { mode = "replace", triggers = { "good luck", "good fortune" }, phrases = { "may fortune's stars shine upon you", "may the omens favor you, good luck", "good luck, the threads of fate are with you" } },
			wow = { mode = "replace", triggers = { "wow", "whoa", "omg", "by the ancestors" }, phrases = { "by the stars, behold", "the heavens themselves marvel", "an omen indeed, wow" } },
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "curse this ill omen", "a dark sign, curse it", "fate is cruel, bah" } },
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "alas, a shadow gathers", "alas, I feared this", "woe, the omens were true" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" }, phrases = { "ha, even fate has a jest", "haha, the stars are amused", "*laughs, eyes distant*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "mighty", "great", "amazing", "sweet", "neat" }, phrases = { "a fine omen", "the stars smile upon this", "fortune's gift, truly", "a good portent" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "beware, a shadow gathers", "tread softly, the omens are dark", "take care, a storm approaches" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "a shadow stands behind you, turn", "behind you, the omens warned of it", "look behind you, fate is at your back" } },
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "mend me, lest the prophecy fail", "heal me, my thread frays", "I need mending, the long dark nears" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "my well of power runs dry, I need mana", "the arcane tide has ebbed, I am out of mana", "out of mana, the stars have drained me" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I have returned, as foretold", "I am back, the wheel has turned", "I return, as the stars decreed" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "I will return ere the stars shift", "be right back, fate calls me briefly", "I shall return in but a moment" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "wait, the hour is not yet ripe", "hold, the omens ask for patience", "wait, let the signs unfold" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "I step beyond the veil for a moment", "away a moment, the stars call me", "I am away briefly, fate beckons" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "well done, as the stars foretold", "as foretold, a fine victory", "it was written that you would prevail", "well fought, the prophecy holds" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "you are welcome, it was fated", "no trouble, the threads aligned", "it was written that I would help" } },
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
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "welcome, fellow wanderer, the stars await you", "welcome, you were foretold", "welcome, fate has led you here" } },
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
