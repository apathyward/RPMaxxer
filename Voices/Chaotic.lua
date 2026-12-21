-- Chaotic: a personality voice, selectable instead of a race/class/form on any channel.
-- Unpredictable, absurd, whimsical: the voice lives in random-feeling word swaps (several
-- alternatives per word, picked at random), not in stock openers/closers. Light: some swaps.
-- Heavy: many more swaps and the occasional rare non-sequitur.
local _, ns = ...
--
-- Rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua). `meta.kind ==
-- "personality"` makes it derive `.everyday` and `.overlay` from `pragmatics.intents`.

-- Phrase table built with helpers so every verb form / plural gets its own random alternatives.
local P = {}
local function add(from, to) P[#P + 1] = { from, to } end
-- src = { base, s, ing, ed [, participle] }; the rest are alternative lists per form.
local function verb(src, base, s, ing, ed)
	add(src[1], base); add(src[2], s); add(src[3], ing); add(src[4], ed)
	if src[5] then add(src[5], ed) end
end
local function same(list) for _, w in ipairs(list) do add(w, w) end end
local OBJ = { "me", "you", "us", "him", "her", "them", "it" }

-- movement / action verbs
verb({ "go", "goes", "going", "went" }, { "skedaddle", "zoom" }, { "skedaddles", "zooms" }, { "skedaddling", "zooming" }, { "skedaddled", "zoomed" })
same({ "going to", "go on", "go ahead", "go for it", "go wrong", "go without", "goes wrong", "went wrong", "going on" })
verb({ "run", "runs", "running", "ran" }, { "galumph", "scamper" }, { "galumphs", "scampers" }, { "galumphing", "scampering" }, { "galumphed", "scampered" })
same({ "run out of", "runs out of", "running out of", "ran out of", "run out", "runs out", "ran out" })
verb({ "wait", "waits", "waiting", "waited" }, { "marinate", "dawdle" }, { "marinates", "dawdles" }, { "marinating", "dawdling" }, { "marinated", "dawdled" })
add("wait up", "marinate a second")
add("hurry", { "scoot", "skedaddle" }); add("hurry up", { "scoot along", "skedaddle faster" })
verb({ "kill", "kills", "killing", "killed" }, { "gently defeat", "politely squish" }, { "gently defeats", "politely squishes" }, { "gently defeating", "politely squishing" }, { "gently defeated", "politely squished" })
verb({ "fight", "fights", "fighting", "fought" }, { "dance-battle", "snack-fight" }, { "dance-battles", "snack-fights" }, { "dance-battling", "snack-fighting" }, { "dance-battled", "snack-fought" })
verb({ "attack", "attacks", "attacking", "attacked" }, { "pounce-attack", "boop" }, { "pounce-attacks", "boops" }, { "pounce-attacking", "booping" }, { "pounce-attacked", "booped" })
add("an attack", "a pounce-attack"); add("the attack", "the pounce-attack")
verb({ "find", "finds", "finding", "found" }, { "unearth", "sniff-find" }, { "unearths", "sniff-finds" }, { "unearthing", "sniff-finding" }, { "unearthed", "sniff-found" })
same({ "find out", "finds out", "finding out", "found out" })
verb({ "bring", "brings", "bringing", "brought" }, { "schlep", "tote" }, { "schleps", "totes" }, { "schlepping", "toting" }, { "schlepped", "toted" })
verb({ "give", "gives", "giving", "gave", "given" }, { "bestow", "gift" }, { "bestows", "gifts" }, { "bestowing", "gifting" }, { "bestowed", "gifted" })
add("give up", "flop over dramatically"); add("gives up", "flops over dramatically"); add("giving up", "flopping over dramatically"); add("gave up", "flopped over dramatically")
verb({ "take", "takes", "taking", "took", "taken" }, { "snatch", "yoink" }, { "snatches", "yoinks" }, { "snatching", "yoinking" }, { "snatched", "yoinked" })
for _, part in ipairs({ "care", "it easy", "a break", "a look", "a seat", "cover", "damage", "over", "on", "out", "off", "part", "turns", "time", "a moment" }) do
	same({ "take " .. part, "takes " .. part, "taking " .. part, "took " .. part })
end
add("need", { "need", "truly need" }); add("needs", { "needs", "truly needs" }); add("needed", { "needed", "truly needed" })
same({ "the need", "no need", "in need" })
add("want", { "want", "crave" }); add("wants", { "wants", "craves" }); add("wanted", { "wanted", "craved" })
add("want to", "want to"); add("wants to", "wants to"); add("wanted to", "wanted to")
verb({ "drink", "drinks", "drinking", "drank" }, "slurp", "slurps", "slurping", "slurped")
add("a drink", { "a fizzy potion", "a bubbly beverage" }); add("the drink", "the fizzy potion")

-- helping and healing
for _, o in ipairs(OBJ) do
	add("help " .. o, "flap helpfully at " .. o); add("helps " .. o, "flaps helpfully at " .. o)
	add("helped " .. o, "flapped helpfully at " .. o); add("helping " .. o, "flapping helpfully at " .. o)
	add("heal " .. o, "glue " .. o .. " back together"); add("heals " .. o, "glues " .. o .. " back together")
	add("healed " .. o, "glued " .. o .. " back together"); add("healing " .. o, "gluing " .. o .. " back together")
end
add("help", { "flap helpfully", "pitch in wiggly-style" }); add("helps", "flaps helpfully")
add("helped", "flapped helpfully"); add("helping", "flapping helpfully")
for _, w in ipairs({ "need", "needs", "some", "your", "my", "the", "for", "any", "more", "no", "with", "without", "a little", "a bit of", "needed" }) do
	add(w .. " help", w .. " flappy help")
end
add("heal", { "glue-heal", "sticker-patch" }); add("heals", { "glue-heals", "sticker-patches" })
add("healed", { "glue-healed", "sticker-patched" }); add("healing", { "glue-healing", "sticker-patching" })
add("healer", { "glue wizard", "sticker nurse" }); add("healers", { "glue wizards", "sticker nurses" })
add("mender", { "glue wizard", "sticker nurse" }); add("menders", { "glue wizards", "sticker nurses" })

-- people (a/an are handled by always choosing consonant-initial alternatives)
add("friend", { "favorite goblin", "sock puppet", "gremlin" }); add("friends", { "favorite goblins", "sock puppets", "gremlins" })
add("dear friend", { "dearest sock puppet", "dearest gremlin" })
add("enemy", { "rival noodle", "grumpy goblin" }); add("an enemy", { "a rival noodle", "a grumpy goblin" })
add("enemies", { "rival noodles", "grumpy goblins" }); add("foe", { "rival noodle", "grumpy goblin" }); add("foes", { "rival noodles", "grumpy goblins" })
add("monster", { "critter", "big squishy menace" }); add("monsters", { "critters", "big squishy menaces" })
add("everyone", { "all the gremlins", "every last sock puppet" }); add("everybody", { "all the gremlins", "every last sock puppet" })
add("people", { "folks", "gremlins" })
add("you all", { "all of you", "you beautiful disasters", "the whole circus" })
add("my name is", { "they call me", "the name's", "you can call me", "folks know me as", "it's" })
-- the Lexicon turns "boss" into "champion" and "tank" into "shield-bearer"; map both forms
add("champion", { "big cheese", "Large Gentleman" }); add("champions", { "big cheeses", "Large Gentlemen" })
add("boss", { "big cheese", "Large Gentleman" }); add("bosses", { "big cheeses", "Large Gentlemen" })
add("shield-bearer", { "wobbly shield", "bonk magnet" }); add("shield-bearers", { "wobbly shields", "bonk magnets" })
add("band", { "conga line", "flock of gremlins" }); add("bands", { "conga lines", "flocks of gremlins" })
add("group", { "conga line", "flock of gremlins" }); add("groups", { "conga lines", "flocks of gremlins" })
add("party", { "conga line", "flock of gremlins" })

-- things and places
add("gold", { "shiny beans", "pocket moons" }); add("coin", { "shiny beans", "pocket moons" }); add("coins", { "shiny beans", "pocket moons" })
add("gold coins", { "shiny beans", "pocket moons" }); add("a coin", { "a shiny bean", "a pocket moon" })
add("money", { "jingle-beans", "squirrel bucks" })
add("spoils", { "shiny haul", "pile of trinkets" }); add("loot", { "shiny haul", "pile of trinkets" })
add("home", { "cozy burrow", "snuggle nest" }); add("hut", { "mushroom cottage", "pickle barrel" })
add("tavern", { "snack den", "jug palace" }); add("inn", { "snooze-barn", "soup palace" }); add("an inn", { "a snooze-barn", "a soup palace" })
add("town", { "pickle town", "muffin town" })
add("weapon", { "pointy thing", "wiggle-stick" }); add("weapons", { "pointy things", "wiggle-sticks" })
add("sword", { "pointy stick", "big pickle" }); add("swords", { "pointy sticks", "big pickles" })
add("battle", { "interpretive dance battle", "snack-fight" }); add("battles", { "interpretive dance battles", "snack-fights" })
add("a battle", { "an interpretive dance battle", "a snack-fight" })
add("a fight", { "an interpretive dance battle", "a snack-fight", "a pillow brawl" })
add("food", { "snacks", "nibbles" })
add("ale", { "bubble juice", "fizzy grog" }); add("an ale", { "a bubble juice", "a fizzy grog" })
add("deep delve", { "big spooky basement", "gremlin cellar" })
add("plan", { "scheme", "wobbly scheme" }); add("plans", { "schemes", "wobbly schemes" })

-- feelings and descriptions
add("good", { "spectacular", "fluffy" })
same({ "a fine fight", "fine fight", "good fight", "good game", "well played" })
add("happy", { "giddy", "bouncy" }); add("angry", { "cranky", "grumpy as a pickle" }); add("wrathful", { "cranky", "grumpy as a pickle" })
add("mad", { "cranky", "grumpy as a pickle" })
add("tired", { "floppy", "sleepy as a turnip" }); add("weary", { "floppy", "sleepy as a turnip" })
add("afraid", { "spooked", "jittery" }); add("scared", { "spooked", "jittery" })
add("fast", { "zippy", "zoomy" }); add("quickly", { "zoomily", "like a startled turnip" })

ns.RegisterVoiceV2({
	meta = {
		id = "chaotic",
		label = "Chaotic",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 0.75, randomFlavorChance = 0.02 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.05 },
		},
		disclaimer = "Chaotic rewrites your message with absurd, whimsical word swaps (goblins, shiny beans, snack-fights) as your main voice - check the preview, since it can come across as unhinged or confusing out of context, and group chat is not the place to find out the hard way. Layered on top of a race/class voice, it only adds the occasional random non-sequitur.",
	},

	morphology = {},

	semantics = {
		modifiers = {
			very = { light = "very", heavy = { "turnip-level", "kazoo-grade" } },
		},
		phrases = P,
		guards = {
			-- the noun is "shield-bearer" after the Lexicon, but the verb "tank" may survive
			{ word = "tank", to = "wobbly shield", after = { "the", "a", "our", "your", "my", "this", "that", "his", "her", "their", "good", "great", "bad", "new", "main", "off" } },
			{ word = "shield-bearer", to = "wobbly shield", after = { "the", "a", "our", "your", "my", "this", "that", "his", "her", "their", "good", "great", "bad", "new", "main", "off" } },
			{ word = "kill", to = "tidy defeat", after = { "the", "a", "that", "this", "my", "your", "his", "her", "their", "our", "first", "last", "final" } },
			{ word = "tank", to = "stand in front of", before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "a", "an", "all", "his", "her", "their", "its", "our", "your", "my" } },
			{ word = "tank", to = "be the wobbly shield", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "a", "an", "all", "his", "her", "their", "its", "our", "your", "my" } },
			{ word = "shield-bearer", to = "stand in front of", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" }, before = { "it", "this", "them", "the", "that", "these", "champion", "boss", "a", "an", "all", "his", "her", "their", "its", "our", "your", "my" } },
			{ word = "shield-bearer", to = "be the wobbly shield", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" }, notBefore = { "it", "this", "them", "the", "that", "these", "champion", "boss", "a", "an", "all", "his", "her", "their", "its", "our", "your", "my" } },
			-- the Lexicon turns the verb "loot" into "spoils" too
			{ word = "spoils", to = "snaffle", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
			-- noun uses of "fight"
			{ word = "fight", to = "snack-fight", after = { "the", "that", "this", "good", "great", "big", "hard", "epic", "fine", "another", "one", "our", "your", "my", "their", "his", "her" } },
			-- "home" stays put as an adverb after movement verbs
			{ word = "home", to = "home", after = { "go", "going", "went", "goes", "come", "coming", "came", "comes", "head", "heading", "get", "getting", "got", "hurry", "run", "walk", "ride", "fly", "bring", "take", "send", "back" } },
		},
	},

	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = {
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "well helloooo", "heyyy", "oh look who it is", "HELLO hello hello" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "ta-ta", "toodle-oo", "byyyee", "poof, gone" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "GOOD morning, is it though", "mooorning, chaos awaits" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good eeevening, the fun hour" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "nighty night, don't let the bedbugs win", "good night, sleep is optional" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "oh, just stirring the pot", "plotting something delightful", "nothing, yet", "the usual mayhem", "a little chaos, nothing major" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "ooh, fresh blood", "a new playmate, how fun", "delighted, truly", "oh, this'll be good", "wonderful, a new audience" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you doing", "how's it going", "hows it going" }, phrases = { "oh, I'm a riot", "never better, truly", "feeling delightfully unhinged", "fantastic, chaos agrees with me", "wonderful, who's laughing now" } },
			smalltalkToday = { mode = "replace", triggers = { "how are you today" }, phrases = { "oh, I'm a riot today", "never better today, truly", "feeling delightfully unhinged today", "fantastic today, chaos agrees with me", "wonderful today, who's laughing now" } },
			-- raw yes/yep/yup are pre-rewritten by the lexicon to "aye", and sure to "indeed".
			-- The old mid-sentence overrides beat the old everyday replies, so their text wins.
			agreement = { mode = "replace", triggers = { "yes", "aye" }, phrases = { "ohhh yes" } },
			agreementCasual = { mode = "replace", triggers = { "yeah", "yep", "yup" }, phrases = { "Yes! Or no! Yes", "YES, probably", "Yep, yep, yes" } },
			ok = { mode = "replace", triggers = { "ok", "okay" }, phrases = { "sure, why not, let's go" } },
			veryWell = { mode = "replace", triggers = { "very well" }, phrases = { "oh, very well then" } },
			alright = { mode = "replace", triggers = { "alright", "all right" }, phrases = { "alright, alright" } },
			sure = { mode = "replace", triggers = { "sure", "indeed" }, phrases = { "but of course" } },
			ofcourse = { mode = "replace", triggers = { "of course", "certainly" }, phrases = { "Of course, obviously, duh", "Sure, why not" } },
			disagreement = { mode = "replace", triggers = { "no" }, phrases = { "no? wrong answer" } },
			disagreementCasual = { mode = "replace", triggers = { "nope", "nah", "nay" }, phrases = { "No! Wait, no", "Nope, nuh uh, nope", "No, no, a thousand times, maybe" } },
			thanksFormal = { mode = "replace", triggers = { "thank you" }, phrases = { "oh, you flatter me" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "much obliged", "Thanks! Chaos approves." } },
			thanksMany = { mode = "replace", triggers = { "many thanks" }, phrases = { "Thanks! The chaos approves." } },
			-- raw "sorry"/"my bad" are pre-rewritten by the lexicon to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "my apologies" }, phrases = { "oops, my mistake, truly" } },
			apologyCasual = { mode = "replace", triggers = { "my bad", "my fault", "i'm sorry", "i am sorry", "apologies" }, phrases = { "Oops, sorry, not sorry, sorry", "My bad, probably" } },
			goodluck = { mode = "replace", triggers = { "good luck" }, phrases = { "you'll need it" } },
			goodFortune = { mode = "replace", triggers = { "good fortune" }, phrases = { "Luck! Chaos! Both" } },
			wow = { mode = "replace", triggers = { "wow" }, phrases = { "oh, delightful" } },
			wowCasual = { mode = "replace", triggers = { "whoa", "by the ancestors", "by the spirits", "great spirits", "omg" }, phrases = { "WOW", "Whoa, whoa, whoa" } },
			-- raw "damn"/"dammit"/"ugh"/"crap" -> "curse it"/"bah"/"dung" in the lexicon.
			damn = { mode = "replace", triggers = { "damn", "dammit", "ugh", "crap", "curse it", "bah", "dung" }, phrases = { "Oops", "Well, THAT happened", "Drat" } },
			-- raw "oh no" -> "alas" in the lexicon; "uh oh" is not.
			ohno = { mode = "replace", triggers = { "oh no", "uh oh", "alas" }, phrases = { "Oh no, oh yes, oh no", "Uh oh, fun" } },
			laugh = { mode = "replace", triggers = { "lol", "haha", "hehe", "lmao", "hah" }, phrases = { "AHAHAHA", "Hehehehe", "*cackles*" } },
			nice = { mode = "replace", triggers = { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" }, phrases = { "OOH shiny", "Nice, nice, nice", "Wheee", "Spicy" } },
			careful = { mode = "replace", triggers = { "careful", "watch out", "be careful", "look out" }, phrases = { "Careful! Or don't", "Watch out, or do, surprise", "Eyes everywhere" } },
			behind = { mode = "replace", triggers = { "behind you" }, phrases = { "BEHIND YOU, or in front, who knows" } },
			-- "need healing" is pre-rewritten by the lexicon to "need mending".
			heal = { mode = "replace", triggers = { "heal me", "need healing", "need mending", "need heals", "need a heal" }, phrases = { "Heal me, I'm leaking", "Ouch, ouch, heal, heal", "Fix me, please, fast" } },
			mana = { mode = "replace", triggers = { "need mana", "out of mana", "oom", "low on mana" }, phrases = { "Out of sparkly juice", "No mana, tragic" } },
			back = { mode = "replace", triggers = { "i'm back", "i am back", "back now" }, phrases = { "I'M BACK, did you miss the chaos", "Back, what did I miss, everything?" } },
			brb = { mode = "replace", triggers = { "back shortly", "back in a moment", "be right back", "i will return shortly" }, phrases = { "Back in a flash, or a bang", "Be right back, don't touch the explosives" } },
			afk = { mode = "replace", triggers = { "away for a moment", "stepping away a moment", "stepping away", "away from my post" }, phrases = { "Away a sec, don't blow anything up without me", "Stepping away, chaos pauses" } },
			wp = { mode = "replace", triggers = { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" }, phrases = { "Nicely chaotic", "Well done, surprisingly", "Good job, nobody died, right?" } },
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Welcome, welcome, welcome", "Any time, any place, any dimension" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "No idea, isn't it great", "Who knows! Not me" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Same, same, same", "Agreed, chaotically", "Yes, exactly, probably" } },
			maybe = { mode = "replace", triggers = { "maybe", "perhaps" }, phrases = { "Maybe, maybe not, maybe both", "Perhaps, flip a coin" } },
			noway = { mode = "replace", triggers = { "no way" }, phrases = { "No way, way, no way", "Never, unless" } },
			really = { mode = "replace", triggers = { "really", "seriously" }, phrases = { "Really? REALLY?", "Wait, what, really?" } },
			stop = { mode = "replace", triggers = { "stop", "halt" }, phrases = { "Stop! Or go! Stop", "Halt, maybe" } },
			-- bare "hurry"/"run"/"fight" stay vocabulary swaps (they won over the old replies).
			go = { mode = "replace", triggers = { "let's go", "let us go", "come on", "hurry up", "move out", "let's move" }, phrases = { "GO, GO, GO", "Let's gooo, this way, no that way", "Hurry, chaos waits for no one" } },
			attack = { mode = "replace", triggers = { "attack", "kill it", "get them" }, phrases = { "ATTACK EVERYTHING", "Get them, get them all", "Charge, randomly" } },
			run = { mode = "replace", triggers = { "flee", "run away", "get out" }, phrases = { "RUN, scatter, run", "Flee! In all directions" } },
			whatever = { mode = "replace", triggers = { "whatever", "i don't care", "i do not care" }, phrases = { "Whatever, wheee", "Eh, chaos" } },
			-- raw "please" is pre-rewritten by the lexicon to "if you would".
			please = { mode = "replace", triggers = { "please", "i beg you", "if you would" }, phrases = { "Please, please, please", "Pretty please with chaos on top" } },
			wait = { mode = "replace", triggers = { "wait", "hold on", "one moment", "hang on", "wait for me" }, phrases = { "Wait, wait, no, wait", "Hold on, hold on", "One sec, or two, or ten" } },
			help = { mode = "replace", triggers = { "help", "help me" }, phrases = { "HELP, fun kind", "Help me, help me, help" } },
			ready = { mode = "replace", triggers = { "ready", "i'm ready", "i am ready", "are we ready" }, phrases = { "Ready, so ready, too ready", "Ready! Probably" } },
			where = { mode = "replace", triggers = { "where are you", "where is everyone", "where are you all" }, phrases = { "Where are you? Where am I?", "Where did everyone go? Hide and seek?" } },
			follow = { mode = "replace", triggers = { "follow me" }, phrases = { "Follow me, I have no plan", "This way, trust me, don't" } },
			omw = { mode = "replace", triggers = { "on my way", "on the way" }, phrases = { "On my way, somehow", "Coming, zig zag style" } },
			-- raw "incoming" is pre-rewritten by the lexicon to "they approach".
			inc = { mode = "replace", triggers = { "incoming", "they approach" }, phrases = { "INCOMING, surprise", "Here they come, party time" } },
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back to the chaos", "You're back, things got weird" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome to the madness", "Welcome, welcome" } },
			-- raw "gotta go" is pre-rewritten by the lexicon to "got to go".
			gtg = { mode = "replace", triggers = { "i must be off", "i have to go", "gotta go", "got to go", "i must go" }, phrases = { "Gotta go, bye, bye, bye", "Poof, I'm gone" } },
			-- "let's fight" is uncontracted to "let us fight" before this voice sees it.
			fight = { mode = "replace", triggers = { "let's fight", "let us fight", "to battle" }, phrases = { "FIGHT, yay", "Let's fight, randomly" } },
			why = { mode = "replace", triggers = { "why", "why not", "but why" }, phrases = { "Why? Why not?", "WHY? Hahaha", "Why? Because, hehe" } },
			what = { mode = "replace", triggers = { "what", "what now", "what happened", "what is it" }, phrases = { "What? WHAT? Hehe", "What happened? Tell me everything", "What? Something exploded?" } },
			howlong = { mode = "replace", triggers = { "how long", "how much longer", "how long will this take" }, phrases = { "How long? Who cares, hehe", "How long? Forever and a day" } },
			who = { mode = "replace", triggers = { "who", "who is that", "who was that", "who are you" }, phrases = { "Who's that? Ooh, new friend", "Who? WHO? Hehe" } },
			anyone = { mode = "replace", triggers = { "anyone", "anybody", "anyone there", "anybody there" }, phrases = { "Anyone there? Hehe, hello", "Anybody? Hellooo? Hehe" } },

			-- Rare, context-free non-sequiturs (gated by randomFlavorChance and the long cooldown).
			laughTail = { mode = "suffix", sentenceTypes = { statement = true, exclamation = true }, phrases = { "Anyway, turnips.", "Somewhere, a kazoo weeps.", "Unrelated: pickle.", "*distant goose noises*", "The moon agrees." } },
			opener = { mode = "prefix", sentenceTypes = { statement = true }, phrases = { "Plot twist.", "*giggles*", "Hypothetically, soup.", "Behold, a kazoo." } },
		},
	},
})
