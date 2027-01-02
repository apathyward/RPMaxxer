-- Chaotic: a personality voice, selectable instead of a race/class/form on any channel.
-- Unpredictable, absurd, whimsical: the voice lives in random-feeling word swaps (several
-- alternatives per word, picked at random), not in stock openers/closers. Light: some swaps.
-- Heavy: many more swaps and the occasional rare non-sequitur.
local _, ns = ...
--
-- Rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua).

-- Phrase table built with helpers so every verb form / plural gets its own random alternatives.
local P = {}
P[#P + 1] = { "cost", { light = "cost", heavy = "spoon cost" } }
P[#P + 1] = { "deal", { light = "deal", heavy = "cheese deal" } }
P[#P + 1] = { "thing", { light = "thing", heavy = "wobble thing" } }
P[#P + 1] = { "lot", { light = "lot", heavy = "biscuit lot" } }
P[#P + 1] = { "match", { light = "match", heavy = "soup match" } }
P[#P + 1] = { "guild", { light = "guild", heavy = "sock guild" } }
P[#P + 1] = { "weapon", { light = "wiggle-stick", heavy = "spoon weapon" } }
P[#P + 1] = { "cash", { light = "cash", heavy = "sock cash" } }
P[#P + 1] = { "silver", { light = "silver", heavy = "pickle silver" } }
P[#P + 1] = { "hour", { light = "hour", heavy = "noodle hour" } }
P[#P + 1] = { "map", { light = "map", heavy = "llama map" } }
P[#P + 1] = { "item", { light = "item", heavy = "biscuit item" } }
P[#P + 1] = { "kill", { light = "zap", heavy = "banana-squish" } }
P[#P + 1] = { "blade", { light = "blade", heavy = "spoon blade" } }
P[#P + 1] = { "tonight", { light = "tonight", heavy = "banana night" } }
P[#P + 1] = { "tomorrow", { light = "tomorrow", heavy = "soup tomorrow" } }
P[#P + 1] = { "dark", { light = "dark", heavy = "pickle dark" } }
P[#P + 1] = { "dangerous", { light = "dangerous", heavy = "pigeon dangerous" } }
P[#P + 1] = { "rare", { light = "rare", heavy = "biscuit rare" } }
P[#P + 1] = { "damage", { light = "damage", heavy = "wobbly damage" } }
P[#P + 1] = { "pack", { light = "pack", heavy = "pigeon pack" } }
P[#P + 1] = { "night", { light = "moonlit gremlin hours", heavy = "sock night" } }
P[#P + 1] = { "minute", { light = "minute", heavy = "biscuit minute" } }
P[#P + 1] = { "auction hall", { light = "auction hall", heavy = "noodle auction" } }
P[#P + 1] = { "backup", { light = "backup", heavy = "squirrel backup" } }
P[#P + 1] = { "yes", { light = "yes", heavy = "yes, pickle" } }
P[#P + 1] = { "sorry", { light = "sorry", heavy = "sorry, spoon" } }
P[#P + 1] = { "thanks", { light = "thankies", heavy = "thanks, banana" } }
P[#P + 1] = { "please", { light = "please", heavy = "please, cheese" } }
P[#P + 1] = { "fight", { light = "dance-battle", heavy = "noodle fight" } }
P[#P + 1] = { "mana", { light = "mana", heavy = "soup mana" } }
P[#P + 1] = { "way", { light = "way", heavy = "wobbly way" } }
P[#P + 1] = { "home", { light = "cozy burrow", heavy = "sock nest" } }
P[#P + 1] = { "food", { light = "nibbles", heavy = "soup" } }
P[#P + 1] = { "reward", { light = "reward", heavy = "biscuit reward" } }
P[#P + 1] = { "potion", { light = "potion", heavy = "noodle potion" } }
P[#P + 1] = { "bag", { light = "bag", heavy = "sock bag" } }
P[#P + 1] = { "town", { light = "muffin town", heavy = "squirrel town" } }
P[#P + 1] = { "hub", { light = "hub", heavy = "soup hub" } }
P[#P + 1] = { "blade", { light = "blade", heavy = "spoon blade" } }
P[#P + 1] = { "hard", { light = "hard", heavy = "wobbly" } }
P[#P + 1] = { "boss", { light = "large gentleman", heavy = "noodle boss" } }
P[#P + 1] = { "loot", { light = "pile of trinkets", heavy = "sock loot" } }
P[#P + 1] = { "mender", { light = "noodle nurse", heavy = "pickle nurse" } }
P[#P + 1] = { "menders", { light = "noodle nurses", heavy = "pickle nurses" } }
P[#P + 1] = { "champion", { light = "big cheese", heavy = "big cheese" } }
P[#P + 1] = { "champions", { light = "big cheeses", heavy = "big cheeses" } }
P[#P + 1] = { "shield-bearer", { light = "wobble shield", heavy = "wobble shield" } }
P[#P + 1] = { "shield-bearers", { light = "wobble shields", heavy = "wobble shields" } }
P[#P + 1] = { "coins", { light = "pocket pickles", heavy = "spoon coins" } }
P[#P + 1] = { "teacher", { light = "teacher", heavy = "noodle teacher" } }
P[#P + 1] = { "bandages", { light = "bandages", heavy = "noodle bandages" } }
P[#P + 1] = { "flasks", { light = "flasks", heavy = "soup flasks" } }
P[#P + 1] = { "cast", { light = "cast", heavy = "spoon cast" } }
P[#P + 1] = { "blacksmithing", { light = "blacksmithing", heavy = "wobbly blacksmithing" } }
P[#P + 1] = { "herbs", { light = "herbs", heavy = "leafy herbs" } }
P[#P + 1] = { "mother", { light = "mother", heavy = "mama llama" } }
P[#P + 1] = { "stuck", { light = "stuck", heavy = "sock-stuck" } }
P[#P + 1] = { "thief", { light = "thief", heavy = "pigeon thief" } }
P[#P + 1] = { "tips", { light = "tips", heavy = "noodle tips" } }
P[#P + 1] = { "graveyard", { light = "graveyard", heavy = "pickle graveyard" } }
P[#P + 1] = { "creature", { light = "creature", heavy = "squirrel creature" } }
P[#P + 1] = { "connection", { light = "connection", heavy = "noodle connection" } }
P[#P + 1] = { "helmet", { light = "helmet", heavy = "sock helmet" } }
P[#P + 1] = { "stack", { light = "stack", heavy = "pickle stack" } }
P[#P + 1] = { "junk", { light = "junk", heavy = "sock junk" } }
P[#P + 1] = { "prices", { light = "prices", heavy = "biscuit prices" } }
P[#P + 1] = { "elite", { light = "elite", heavy = "llama elite" } }
P[#P + 1] = { "stone", { light = "stone", heavy = "pickle stone" } }
P[#P + 1] = { "health", { light = "health", heavy = "banana health" } }
P[#P + 1] = { "blessing", { light = "blessing", heavy = "cheese blessing" } }
P[#P + 1] = { "portal", { light = "portal", heavy = "noodle portal" } }
P[#P + 1] = { "hound", { light = "hound", heavy = "pigeon hound" } }
P[#P + 1] = { "dragon", { light = "dragon", heavy = "banana dragon" } }
P[#P + 1] = { "water", { light = "water", heavy = "soup water" } }
P[#P + 1] = { "battleground", { light = "battleground", heavy = "spoon battleground" } }
P[#P + 1] = { "cave", { light = "mud burrow", heavy = "banana cave" } }
P[#P + 1] = { "gate", { light = "llama gate", heavy = "llama gate" } }
P[#P + 1] = { "herbs", { light = "herbs", heavy = "noodle herbs" } }
P[#P + 1] = { "merchant", { light = "merchant", heavy = "pigeon merchant" } }
P[#P + 1] = { "chest", { light = "chest", heavy = "sock chest" } }
P[#P + 1] = { "mage", { light = "mage", heavy = "squirrel mage" } }
P[#P + 1] = { "drop", { light = "drop", heavy = "biscuit drop" } }
P[#P + 1] = { "road", { light = "noodle trail. anyway, turnips", heavy = "wobble road" } }
P[#P + 1] = { "nobody", { light = "nobody", heavy = "not one squirrel" } }
P[#P + 1] = { "anyone", { light = "anyone", heavy = "any llama" } }
P[#P + 1] = { "gold", { light = "pocket pickles", heavy = "spoon coins" } }
P[#P + 1] = { "coin", { light = "pocket pickles", heavy = "spoon coins" } }
P[#P + 1] = { "adds", { light = "adds", heavy = "pickle adds" } }
P[#P + 1] = { "steed", { light = "grumpy llama", heavy = "biscuit goose" } }
local function add(from, to) P[#P + 1] = { from, to } end
-- src = { base, s, ing, ed [, participle] }; the rest are alternative lists per form.
local function verb(src, base, s, ing, ed)
	add(src[1], base); add(src[2], s); add(src[3], ing)
	if src[4] then add(src[4], ed) end
	if src[5] then add(src[5], ed) end
end
local function same(list) for _, w in ipairs(list) do add(w, w) end end
local OBJ = { "me", "you", "us", "him", "her", "them", "it" }

-- movement / action verbs
verb({ "go", "goes", "going", "went" }, { "skedaddle", "zoom" }, { "skedaddles", "zooms" }, { "skedaddling", "zooming" }, { "skedaddled", "zoomed" })
same({ "going to", "go on", "go ahead", "go for it", "go wrong", "go without", "goes wrong", "went wrong", "going on" })
verb({ "run", "runs", "running", "ran" }, { "galumph", "scamper" }, { "galumphs", "scampers" }, { "galumphing", "scampering" }, { "galumphed", "scampered" })
same({ "run out of", "runs out of", "running out of", "ran out of", "run out", "runs out", "ran out" })
verb({ "wait", "waits", "waiting", "waited" }, { "linger", "loiter" }, { "lingers", "loiters" }, { "lingering", "loitering" }, { "lingered", "loitered" })
add("wait up", "hang on a second")
add("hurry", { "scoot", "skedaddle" }); add("hurry up", { "scoot along", "skedaddle faster" })
verb({ "kill", "kills", "killing", "killed" }, { "squish", "zap" }, { "squishes", "zaps" }, { "squishing", "zapping" }, { "squished", "zapped" })
verb({ "fight", "fights", "fighting", "fought" }, { "dance-battle", "snack-fight" }, { "dance-battles", "snack-fights" }, { "dance-battling", "snack-fighting" }, { "dance-battled", "snack-fought" })
verb({ "attack", "attacks", "attacking", "attacked" }, { "pounce-attack", "bonk" }, { "pounce-attacks", "bonks" }, { "pounce-attacking", "bonking" }, { "pounce-attacked", "bonked" })
add("an attack", "a pounce-attack"); add("the attack", "the pounce-attack")
verb({ "find", "finds", "finding", "found" }, { "unearth", "sniff-find" }, { "unearths", "sniff-finds" }, { "unearthing", "sniff-finding" }, { "unearthed", "sniff-found" })
same({ "find out", "finds out", "finding out", "found out" })
verb({ "bring", "brings", "bringing", "brought" }, { "schlep", "tote" }, { "schleps", "totes" }, { "schlepping", "toting" }, { "schlepped", "toted" })
verb({ "give", "gives", "giving", "gave", "given" }, { "bestow", "gift" }, { "bestows", "gifts" }, { "bestowing", "gifting" }, { "bestowed", "gifted" })
add("give up", "throw in the towel"); add("gives up", "throws in the towel"); add("giving up", "throwing in the towel"); add("gave up", "threw in the towel")
verb({ "take", "takes", "taking", "took", "taken" }, { "snatch", "yoink" }, { "snatches", "yoinks" }, { "snatching", "yoinking" }, { "snatched", "yoinked" })
for _, part in ipairs({ "care", "it easy", "a break", "a look", "a seat", "cover", "damage", "over", "on", "out", "off", "part", "turns", "time", "a moment" }) do
	same({ "take " .. part, "takes " .. part, "taking " .. part, "took " .. part })
end
add("want", { "want", "crave" }); add("wants", { "wants", "craves" }); add("wanted", { "wanted", "craved" })
add("want to", "want to"); add("wants to", "wants to"); add("wanted to", "wanted to")
verb({ "drink", "drinks", "drinking", "drank" }, "slurp", "slurps", "slurping", "slurped")
add("a drink", { "a fizzy potion", "a bubbly beverage" }); add("the drink", "the fizzy potion")

-- helping and healing
for _, o in ipairs(OBJ) do
	add("heal " .. o, "glue-heal " .. o); add("heals " .. o, "glue-heals " .. o)
	add("healed " .. o, "glue-healed " .. o); add("healing " .. o, "glue-healing " .. o)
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
for _, w in ipairs({ "to", "will", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" }) do add(w .. " loot", w .. " snaffle") end
for _, w in ipairs({ "the", "a", "that", "this", "these", "those", "all", "my", "your", "it", "them", "everything" }) do add("loot " .. w, "snaffle " .. w) end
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
add("happy", { "giddy", "bouncy" }); add("angry", { "cranky", "grumpy" }); add("wrathful", { "cranky", "grumpy" })
add("mad", { "cranky", "grumpy" })
add("tired", { "floppy", "pooped" }); add("weary", { "floppy", "pooped" })
add("tired of", { "fed up with", "sick to the pickles of" }); add("sick of", { "fed up with", "sick to the pickles of" })
add("afraid", { "spooked", "jittery" }); add("scared", { "spooked", "jittery" })
add("fast", { "zippy", "zoomy" }); add("quickly", { "zoomily", "like a startled turnip" })

-- ===== expansion: more verbs (each keeps the original verb's grammar frame) =====
local function split(s, sep)
	local t = {}
	for w in s:gmatch("[^" .. sep .. "]+") do t[#t + 1] = w end
	return t
end
-- vv("see,sees,seeing,saw,seen", "spot|spots|spotting|spotted", ...): one alternative per "base|s|ing|ed" string.
local function vv(srcs, ...)
	local src, B, S, I, E = split(srcs, ","), {}, {}, {}, {}
	for _, a in ipairs({ ... }) do
		local f = split(a, "|")
		B[#B + 1], S[#S + 1], I[#I + 1], E[#E + 1] = f[1], f[2], f[3], f[4]
	end
	verb(src, B, S, I, E)
end
-- keep("go", "to sleep", ...): protect fixed collocations from the one-word rule.
local function keep(forms, ...)
	for _, f in ipairs(split(forms, ",")) do
		for _, p in ipairs({ ... }) do same({ f .. " " .. p }) end
	end
end
local DET = { "a", "the", "my", "your", "our", "his", "her", "their", "this", "that", "some", "another", "one", "no", "every", "any" }
-- noun uses of a word that is also a verb ("a try", "the watch")
local function nounkeep(w, ...)
	for _, d in ipairs(DET) do same({ d .. " " .. w }) end
	for _, x in ipairs({ ... }) do same({ x .. " " .. w }) end
end

vv("come,comes,coming,came", "scuttle|scuttles|scuttling|scuttled", "waddle|waddles|waddling|waddled")
keep("have,has,had,having", "come"); keep("come", "on", "true", "up with", "across", "about")
nounkeep("go", "have a")
vv("die,dies,dying,died", "keel over|keels over|keeling over|keeled over", "croak|croaks|croaking|croaked")
nounkeep("win", "big", "easy", "first")
vv("sleep,sleeps,sleeping,slept", "hibernate|hibernates|hibernating|hibernated", "snooze|snoozes|snoozing|snoozed")
for _, w in ipairs({ "some", "more", "good", "no", "enough", "much", "deep", "beauty", "my", "your", "the", "a", "need", "needs", "get", "getting", "little", "any", "our", "to", "in", "at" }) do same({ w .. " sleep" }) end
vv("eat,eats,eating,ate,eaten", "chomp|chomps|chomping|chomped", "gobble|gobbles|gobbling|gobbled")
add("the drinks", "the fizzy potions"); add("some drinks", "some fizzy potions"); add("more drinks", "more fizzy potions"); add("free drinks", "free fizzy potions")
vv("protect,protects,protecting,protected", "bubble-wrap|bubble-wraps|bubble-wrapping|bubble-wrapped", "cuddle-guard|cuddle-guards|cuddle-guarding|cuddle-guarded")
vv("defend,defends,defending,defended", "blanket-fort|blanket-forts|blanket-forting|blanket-forted", "pillow-guard|pillow-guards|pillow-guarding|pillow-guarded")
-- "cast" has no distinct past, so only swap it where the tense is clear
for _, a in ipairs({ "will", "to", "can", "must", "should", "would", "could", "shall", "may", "might", "not", "please", "can not", "will not" }) do
	add(a .. " cast", { a .. " hurl", a .. " fling" })
end
add("casts", { "hurls", "flings" }); add("casting", { "hurling", "flinging" })
same({ "cast time", "cast bar", "the cast", "a cast", "have cast", "has cast", "had cast" })
vv("join,joins,joining,joined", "wiggle-join|wiggle-joins|wiggle-joining|wiggle-joined", "cannonball-join|cannonball-joins|cannonball-joining|cannonball-joined")
vv("follow,follows,following,followed", "duckling-follow|duckling-follows|duckling-following|duckling-followed", "conga-follow|conga-follows|conga-following|conga-followed")
same({ "the following", "as follows", "following orders" })
keep("used", "to"); keep("use", "to"); keep("get,got,getting,gets,am,are,is,was,were,be", "used to")
nounkeep("use", "of", "in", "for", "its", "much", "little")
nounkeep("try", "good", "worth a"); same({ "few tries", "more tries", "many tries", "some tries", "two tries", "three tries", "no tries", "your tries", "a few tries" })
vv("start,starts,starting,started", "kick off|kicks off|kicking off|kicked off", "kaboom-start|kaboom-starts|kaboom-starting|kaboom-started")
nounkeep("start", "fresh", "head", "good", "bad", "late", "early", "false", "clean")
keep("start", "over", "again")
vv("stop,stops,stopping,stopped", "screech-stop|screech-stops|screech-stopping|screech-stopped", "emergency-stop|emergency-stops|emergency-stopping|emergency-stopped")
nounkeep("stop", "bus", "pit", "last", "full", "non", "next"); same({ "non-stop" })
nounkeep("stay", "short", "long", "overnight")
nounkeep("leave", "sick", "maternity", "on")
vv("buy,buys,buying,bought", "snag|snags|snagging|snagged", "yoink-buy|yoink-buys|yoink-buying|yoink-bought")
vv("sell,sells,selling,sold", "hawk|hawks|hawking|hawked", "fling-sell|fling-sells|fling-selling|fling-sold")
vv("trade,trades,trading,traded", "swappity-swap|swappity-swaps|swappity-swapping|swappity-swapped", "barter-bonk|barter-bonks|barter-bonking|barter-bonked")
nounkeep("trade", "fair", "good", "bad", "even", "free"); same({ "trading post", "trading card", "trade chat", "trade skill", "trade skills", "trade goods", "trade route", "trade channel", "trade district" })
vv("see,sees,seeing,saw,seen", "spot|spots|spotting|spotted", "eyeball|eyeballs|eyeballing|eyeballed")
keep("see", "you", "ya", "if", "what", "how", "who", "where", "why", "when", "whether", "which", "about", "to", "that", "red", "stars", "things", "ghosts")
same({ "i see", "oh i see", "ah i see", "you see", "as you see", "let us see", "let me see", "we shall see", "will see", "to see", "can see" })
vv("say,says,saying,said", "blurt|blurts|blurting|blurted", "squawk|squawks|squawking|squawked")
keep("say", "no more", "so", "that", "hello", "when", "the word", "goodbye"); same({ "let us say", "to say", "i would say", "i will say", "that is to say" })
vv("ask,asks,asking,asked", "squeak-ask|squeak-asks|squeak-asking|squeak-asked")
nounkeep("ask", "big")
same({ "you know", "i know", "do you know", "known as", "well known", "i knew" })
keep("think,thinks,thinking,thought", "about", "of", "so", "not", "twice", "over", "through", "ahead")
nounkeep("thought", "second", "first", "last", "random"); same({ "thoughts", "my thoughts", "your thoughts", "our thoughts", "any thoughts", "some thoughts", "no thoughts", "all thoughts" })
add("thought of", "thought of")

-- "make" and "get" only when an object noun phrase follows (they have too many other senses)
keep("have,has,had", "got")

-- "look", "watch", "call" and "meet" only in clear senses
add("look at", { "goggle at", "squint at" }); add("looks at", { "goggles at", "squints at" })
add("looking at", { "goggling at", "squinting at" }); add("looked at", { "goggled at", "squinted at" })
add("look for", { "snoop for", "sniff around for" }); add("looks for", { "snoops for", "sniffs around for" })
add("looking for", { "snooping for", "sniffing around for" }); add("looked for", { "snooped for", "sniffed around for" })
same({ "look like", "looks like", "looking like", "looked like", "look out for", "look out", "looks good", "look good", "looks bad", "look bad" })
nounkeep("look", "quick", "good", "new", "first", "last", "hard", "long", "close")
keep("watch,watches,watching", "out", "your", "my", "for", "it", "the"); keep("watched", "over")
nounkeep("watch", "night", "city", "death", "wrist", "pocket")
add("watch over", "keep a googly eye on"); add("watching over", "keeping a googly eye on"); add("watched over", "kept a googly eye on")
add("call forth", "holler into being"); add("calls forth", "hollers into being")
add("calling forth", "hollering into being"); add("called forth", "hollered into being")
add("call out", { "holler out", "yodel out" }); add("calls out", { "hollers out", "yodels out" })
add("calling out", { "hollering out", "yodeling out" }); add("called out", { "hollered out", "yodeled out" })
keep("call,calls,calling,called", "me", "it", "him", "her", "them", "us", "you", "for", "a", "off", "of"); nounkeep("call", "close", "last", "roll", "phone", "judgment")
keep("is,are,was,were", "called"); same({ "so called", "so-called" })
vv("meet,meets,meeting,met", "bump-meet|bump-meets|bump-meeting|bump-met")
keep("meet,meets,meeting,met", "up", "me", "you", "us", "at", "in", "with", "the", "again"); same({ "meet up" })
nounkeep("meeting", "a", "the", "team", "staff", "guild"); same({ "meeting point", "meeting place", "nice to meet" })
nounkeep("run", "dungeon", "good", "great", "quick", "nice", "fun", "first", "last", "next", "bad", "long", "clean", "fast", "speed", "short")
same({ "on the run", "in the long run", "in the run" })

-- "give me the letter": the indirect object needs a verb that takes two objects
for _, o in ipairs({ "me", "you", "us", "him", "her", "them" }) do
	add("give " .. o, "gift " .. o); add("gives " .. o, "gifts " .. o)
	add("gave " .. o, "gifted " .. o); add("giving " .. o, "gifting " .. o)
end

-- ===== nouns =====
add("ally", { "sidekick goblin", "buddy gremlin" }); add("allies", { "sidekick goblins", "buddy gremlins" })
add("an ally", { "a sidekick goblin", "a buddy gremlin" })
add("team", { "gremlin squad", "circus troupe" }); add("teams", { "gremlin squads", "circus troupes" })
add("teammate", { "squad gremlin", "troupe mate" }); add("teammates", { "squad gremlins", "troupe mates" })
add("armor", { "tin-can suit", "pillow-fort suit" }); add("armour", { "tin-can suit", "pillow-fort suit" }); add("an armor", { "a tin-can suit", "a pillow-fort suit" })
add("city", { "pickle metropolis", "muffin metropolis" }); add("cities", { "pickle metropolises", "muffin metropolises" })
add("road", { "wiggly path", "noodle trail" }); add("roads", { "wiggly paths", "noodle trails" })
add("dungeon", { "spooky basement", "gremlin cellar" }); add("dungeons", { "spooky basements", "gremlin cellars" })
add("cave", { "mud burrow", "echo pit" }); add("caves", { "mud burrows", "echo pits" })
add("steed", { "rideable goose", "grumpy llama" }); add("steeds", { "rideable geese", "grumpy llamas" })
for _, d in ipairs({ "a", "the", "my", "your", "our", "his", "her", "their" }) do add(d .. " mount", { d .. " rideable goose", d .. " grumpy llama" }) end
add("mounts", { "rideable geese", "grumpy llamas" })
add("companion", { "fuzzy sidekick", "pocket gremlin" }); add("companions", { "fuzzy sidekicks", "pocket gremlins" })
add("task", { "silly mission", "mischief errand" }); add("tasks", { "silly missions", "mischief errands" })
add("war-band", { "stampede of gremlins", "mega conga line" })
add("warband", { "goblin collective", "gremlin clubhouse" }); add("warbands", { "goblin collectives", "gremlin clubhouses" })
add("leader", { "head gremlin", "big noodle" }); add("leaders", { "head gremlins", "big noodles" })
add("player", { "contestant", "gameplay goblin" }); add("players", { "contestants", "gameplay goblins" })
for _, d in ipairs({ "a", "the", "that", "this", "one", "another", "some", "any", "old", "young", "strange", "big", "tall", "little" }) do
	add(d .. " man", { d .. " gentleman-shaped goon", d .. " mustachioed goblin" })
	add(d .. " woman", { d .. " lady-shaped menace", d .. " spiffy goblin" })
end
add("men", { "gentleman-shaped goons", "mustachioed goblins" }); add("women", { "lady-shaped menaces", "spiffy goblins" })
add("youngling", { "tiny gremlin", "pocket-sized menace" }); add("younglings", { "tiny gremlins", "pocket-sized menaces" })
add("kid", { "tiny gremlin", "pocket-sized menace" }); add("kids", { "tiny gremlins", "pocket-sized menaces" })
add("king", { "crowned pickle", "Royal Large Gentleman" }); add("queen", { "crowned turnip", "Royal Noodle" })
add("kings", { "crowned pickles", "Royal Large Gentlemen" }); add("queens", { "crowned turnips", "Royal Noodles" })
same({ "night elf", "night elves", "night elven", "good night", "tonight", "night watch" })
add("night", { "moonlit gremlin hours", "spooky dark-o'clock" })
add("day", { "banana cycle", "sunshine chunk" }); add("days", { "banana cycles", "sunshine chunks" })
same({ "good day", "day off" })

-- ===== adjectives =====
add("strong", { "beefy", "muscly" }); add("stronger", { "beefier", "musclier" }); add("strongest", { "beefiest", "musclest" })
add("weak", { "wibbly", "noodle-armed" }); add("weaker", { "more wibbly", "more noodle-armed" }); add("weakest", { "most wibbly", "most noodle-armed" })
add("big", { "chonky", "gargantuan" }); add("bigger", { "chonkier", "more gargantuan" }); add("biggest", { "chonkiest", "most gargantuan" })
add("small", { "teensy", "pocket-sized" }); add("smaller", { "teensier", "more pocket-sized" }); add("smallest", { "teensiest", "most pocket-sized" })
add("great", { "stupendous", "kerplunk-tastic" })
same({ "great spirits", "great deal", "great hall" })
add("bad", { "rotten", "soggy" }); add("worse", { "rottener", "soggier" }); add("worst", { "rottenest", "soggiest" })
add("faster", { "zippier", "zoomier" }); add("fastest", { "zippiest", "zoomiest" })
add("slow", { "sluggish", "snail-paced" }); add("slower", { "more sluggish", "more snail-paced" }); add("slowest", { "most sluggish", "most snail-paced" })
add("slowly", { "sluggishly", "like a sleepy snail" })
add("exhausted", { "pancake-flat", "flopped-out" }); add("an exhausted", { "a pancake-flat", "a flopped-out" })
add("simple", { "pudding-simple", "pie-easy" }); add("easy", { "pudding-simple", "pie-easy" })
add("an easy", { "a pudding-simple", "a pie-easy" })
add("an old", { "a crusty", "a fossilized" })
for _, w in ipairs({ "the", "a", "my", "your", "our", "his", "her", "their", "this", "that", "some", "very", "so", "too", "quite", "pretty", "really", "is", "was", "are", "were", "be", "get", "getting", "grow", "growing" }) do
	add(w .. " old", { w .. " crusty", w .. " fossilized" })
	add(w .. " new", { w .. " shiny", w .. " fresh-from-the-oven" })
end
for _, w in ipairs({ "a", "too", "so", "is", "was", "are", "were", "be", "pretty", "quite", "really", "extra" }) do
	add(w .. " hard", { w .. " spicy", w .. " bonkers-tough" })
end
add("hard to", { "spicy to", "bonkers-tough to" })
same({ "hard work", "hard hit", "hard time", "hard drive", "hit hard", "try hard", "work hard", "hardly" })
add("ready", { "primed", "kaboom-ready" }); add("ready to", { "primed to", "kaboom-ready to" })
add("dead", { "extra flat", "very horizontal" })
same({ "dead end", "dead serious", "dead zone", "dead on", "the dead" })

-- ===== smalltalk and sloppy texting =====
add("aye", { "ohhh yes", "yesyesyes", "oh absolutely" })
add("maybe", { "maaaybe", "mebbe" }); add("perhaps", { "mayhaps", "perchance-ish" })
add("thanks", { "thankies", "big thanks" })
add("if you would", { "pretty please", "pretty please with sprinkles" })
same({ "if you would like", "if you would rather", "if you would not", "if you would be so kind" })
add("very well", { "okey-dokey", "sure sure" })
same({ "did very well", "do very well", "done very well", "fought very well", "played very well", "went very well", "very well done", "very well made", "know very well", "knew very well" })
add("my fault", { "my oopsie", "my whoopsie" })
add("greetings", { "heyyy", "well helloooo", "hello hello" }); add("farewell", { "toodle-oo", "ta-ta" })
add("ha", { "AHAHA", "hehehe" })
add("by the ancestors", { "oh my goblins", "great gravy" }); add("what in the nether", { "what in the pickle", "what in the banana-verse" })
add("back shortly", { "back in a bananasecond", "back in a blink or a bang" })
add("stepping away a moment", { "wandering off a bit", "doing a mystery errand" }); add("away for a moment", { "off wandering for a bit", "away on a mystery errand" })
add("stepping away", { "wandering off", "slipping off" })
add("to stepping away a moment", { "to wander off a bit", "to run a mystery errand" }); add("to stepping away", { "to wander off", "to slip off" })
add("group up", { "huddle up", "conga up" }); add("grouping up", { "huddling up", "conga-ing up" }); add("grouped up", { "huddled up", "conga-ed up" })
for _, w in ipairs({ "everyone", "everybody" }) do
	add(w .. " is", "all the gremlins are"); add(w .. " was", "all the gremlins were"); add(w .. " has", "all the gremlins have")
	add(w .. " needs", "all the gremlins need"); add(w .. " wants", "all the gremlins want"); add(w .. " does", "all the gremlins do")
end

ns.RegisterVoiceV2({
	meta = {
		id = "chaotic",
		label = "Chaotic",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.3, randomFlavorChance = 0.06 },
			heavy = { densityCap = 1000, randomFlavorChance = 0.4 },
		},
		disclaimer = "Chaotic rewrites your message with absurd, whimsical word swaps (goblins, shiny beans, snack-fights) as your main voice - check the preview, since it can come across as unhinged or confusing out of context, and group chat is not the place to find out the hard way. Layered on top of a race/class voice, it only adds the occasional random non-sequitur.",
	},

	morphology = {},

	syntax = {
		-- the Lexicon emits "an" before consonant-initial renames and "I am my apologies" for "I am sorry"
		{ pattern = "%f[%a]([Aa])n (mighty)%f[%A]", replace = "%1 %2" },
		{ pattern = "%f[%a]([Aa])n (simple)%f[%A]", replace = "%1 %2" },
		{ pattern = "%f[%a]([Aa])n (wrathful)%f[%A]", replace = "%1 %2" },
		{ pattern = "%f[%a]([Aa])n bone%-tired%f[%A]", replace = "%1 floppy" },
		{ pattern = "%f[%a]([Aa])n bone%-weary%f[%A]", replace = "%1 floppy" },
		{ pattern = "%f[%a]bone%-tired%f[%A]", replace = "pancake-flat" },
		{ pattern = "%f[%a]bone%-weary%f[%A]", replace = "pancake-flat" },
		{ pattern = "%f[%a]war%-bands%f[%A]", replace = "stampedes of gremlins" },
		{ pattern = "%f[%a]war%-band%f[%A]", replace = "stampede of gremlins" },
		{ pattern = "%f[%a]([Ii]) am so my apologies", replace = "%1 am so sorry" },
		{ pattern = "%f[%a]([Ii]) am my apologies", replace = "%1 am sorry" },
		{ pattern = "%f[%a]([Ww])e are my apologies", replace = "%1e are sorry" },
	},

	semantics = {
		modifiers = {
			very = { light = "very", heavy = { "turnip-level", "kazoo-grade" } },
		},
		phrases = (function()
			-- everyday words the light level leaves plain; heavy swaps them
			local plain = {}
			for w in ("friend friends buddy enemy enemies monster monsters mob mobs people guys group party team town tavern "
				.. "battle food problem idea potion help attack drink meal"):gmatch("%S+") do plain[w] = true end
			for i, p in ipairs(P) do
				if type(p[2]) ~= "table" or not p[2].light then
					if plain[p[1]] then P[i] = { p[1], { light = p[1], heavy = p[2] } } end
				end
			end
			return P
		end)(),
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
			{ word = "loot", to = "snaffle", after = { "will", "to", "can", "should", "must", "would", "could", "i", "we", "they", "you", "let", "let's", "please" } },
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
			greeting = { mode = "replace", triggers = { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met" }, phrases = { "well helloooo", "heyyy", "oh look who it is", "HELLO hello hello", "hello, hello, hi", "oh hi, fancy seeing you", "ooh, a visitor, hi", "hiya, hiya, hiya", "well, well, hello", "hello there, friend or foe", "hi! it's happening", "hey hey hey" } },
			parting = { mode = "replace", triggers = { "goodbye", "bye", "farewell", "see you later", "see you", "until next time", "cya" }, phrases = { "ta-ta", "toodle-oo", "byyyee", "poof, gone", "bye bye, don't explode", "see you later, alligator", "off I go, bye", "catch you on the flip side", "bye, try not to miss me", "until next time, chaos awaits", "bye for now, more later", "ta-ta for now" } },
			morning = { mode = "replace", triggers = { "good morning", "good day" }, phrases = { "GOOD morning, is it though", "mooorning, chaos awaits", "morning, sunshine, or whatever", "rise and shine, or just rise", "good morning, let's cause trouble", "mornin', who's awake", "morning! the day is ours", "ooh, it's morning, hi", "good day, what shall we break" } },
			evening = { mode = "replace", triggers = { "good evening", "good afternoon" }, phrases = { "good eeevening, the fun hour", "evening, the night is young", "afternoon! snack time, surely", "good afternoon, what did I miss", "evening, time for mischief", "ooh, evening, hello", "good evening, let's stir things up", "afternoon, is it nap time yet" } },
			nightTime = { mode = "replace", triggers = { "good night" }, phrases = { "nighty night, don't let the bedbugs win", "good night, sleep is optional", "nighty night, sweet chaos", "sleep tight, or don't", "good night, dream weird", "off to bed, goodnight", "nighty night, see you at dawn", "goodnight, don't let the gremlins bite" } },
			-- "what news"/"how fare you" get pre-rewritten by the shared lexicon to "what tidings"
			-- before this voice ever sees them, and "sup"/"wassup" to "how fare you" - list every
			-- raw and post-lexicon form so the intent actually fires.
			whatsup = { mode = "replace", triggers = { "what news", "how fare you", "what tidings", "what's up", "what is up", "sup", "wassup", "whassup", "wazzup" }, phrases = { "oh, just stirring the pot", "plotting something delightful", "nothing, yet", "the usual mayhem", "a little chaos, nothing major" } },
			nicetomeet = { mode = "replace", triggers = { "nice to meet you", "pleased to meet you" }, phrases = { "ooh, fresh blood", "a new playmate, how fun", "delighted, truly", "oh, this'll be good", "wonderful, a new audience" } },
			smalltalk = { mode = "replace", triggers = { "how are you", "how are you doing", "how's it going", "hows it going" }, phrases = { "oh, I'm a riot", "never better, truly", "feeling delightfully unhinged", "fantastic, chaos agrees with me", "wonderful, who's laughing now" } },
			smalltalkToday = { mode = "replace", triggers = { "how are you today" }, phrases = { "oh, I'm a riot today", "never better today, truly", "feeling delightfully unhinged today", "fantastic today, chaos agrees with me", "wonderful today, who's laughing now" } },
			-- raw yes/yep/yup are pre-rewritten by the lexicon to "aye", and sure to "indeed".
			-- The old mid-sentence overrides beat the old everyday replies, so their text wins.
			agreement = { mode = "replace", triggers = { "yes", "aye" }, phrases = { "ohhh yes", "yes yes yes", "absolutely, yes", "oh, definitely yes", "yes, a thousand times yes", "yes, obviously", "oh yes, yes, yes", "yes! finally, a good question", "yesss", "yes, and also yes" } },
			agreementCasual = { mode = "replace", triggers = { "yeah", "yep", "yup" }, phrases = { "Yes! Or no! Yes", "YES, probably", "Yep, yep, yes", "Yeah, totally", "Yeah yeah yeah", "Yup, yup, yup", "Yep, sounds right", "Oh yeah", "Yeah, why not", "Yep, for sure" } },
			ok = { mode = "replace", triggers = { "ok", "okay" }, phrases = { "sure, why not, let's go" } },
			veryWell = { mode = "replace", triggers = { "very well" }, phrases = { "oh, very well then" } },
			alright = { mode = "replace", triggers = { "alright", "all right" }, phrases = { "alright, alright" } },
			sure = { mode = "replace", triggers = { "sure", "indeed" }, phrases = { "but of course" } },
			ofcourse = { mode = "replace", triggers = { "of course", "certainly" }, phrases = { "Of course, obviously, duh", "Sure, why not" } },
			disagreement = { mode = "replace", triggers = { "no" }, phrases = { "no? wrong answer", "no, absolutely not", "nooo, no, no", "no, but make it dramatic", "hard no", "no, and that's final", "nope, not a chance", "oh no, no, no", "no, I'd rather not", "no, nope, nuh-uh" } },
			disagreementCasual = { mode = "replace", triggers = { "nope", "nah", "nay" }, phrases = { "No! Wait, no", "Nope, nuh uh, nope", "No, no, a thousand times, maybe", "Nah, not today", "Nope, that's wrong", "Nah, no way", "Nope, try again", "Nah, I don't think so", "Nay, nay, nay", "Nope, nope, nope" } },
			thanksFormal = { mode = "replace", triggers = { "thank you" }, phrases = { "oh, you flatter me", "thank you, truly", "thank you, you're a star", "oh, thank you, how kind", "thank you, I'm touched", "thank you, most appreciated", "thank you, you absolute gem", "aww, thank you", "thank you, friend" } },
			thanksCasual = { mode = "replace", triggers = { "thanks", "thx", "ty", "thankyou", "tysm" }, phrases = { "much obliged", "Thanks! Chaos approves.", "thankies", "thanks a bunch", "cheers, thanks", "thanks, you're the best", "thanks, I owe you one", "ooh, thanks", "thanks, that helped", "big thanks" } },
			thanksMany = { mode = "replace", triggers = { "many thanks" }, phrases = { "Thanks! The chaos approves.", "many thanks, truly", "thanks a million", "oh, many thanks", "thanks ever so much", "many many thanks", "thanks, you're wonderful", "thanks a ton" } },
			-- raw "sorry"/"my bad" are pre-rewritten by the lexicon to "my apologies"/"my fault".
			apology = { mode = "replace", triggers = { "sorry", "my apologies" }, phrases = { "oops, my mistake, truly", "sorry, sorry, sorry", "oh dear, sorry about that", "my apologies, that was silly", "sorry, I didn't mean to", "sorry, that one's on me", "whoops, sorry", "sorry, I got carried away", "apologies, chaos happens" } },
			apologyCasual = { mode = "replace", triggers = { "my bad", "my fault", "i'm sorry", "i am sorry", "apologies" }, phrases = { "Oops, sorry, not sorry, sorry", "My bad, probably", "my bad, totally my bad", "sorry, my oopsie", "I'm sorry, truly, ish", "oops, that was me", "sorry, I'll fix it, maybe", "my fault, sorry", "oh, sorry, my whoopsie" } },
			goodluck = { mode = "replace", triggers = { "good luck", "gl", "gl hf", "good fortune and good fighting", "spectacular fortune and spectacular snack-fighting", "spectacular fortune, and may your blades stay sharp", "fluffy fortune and fluffy snack-fighting", "fluffy fortune, and may your blades stay sharp", "good fortune, and may your blades stay sharp", "good fortune and fight well" }, phrases = { "good luck, you've got this", "luck and chaos to you", "go get them, good luck", "may the odds be ever wobbly", "good luck, break a leg", "knock them dead, good luck", "good luck, have fun", "fingers crossed for you", "good luck out there", "may chaos be on your side", "go forth and be lucky", "good luck, don't explode" } },
			goodFortune = { mode = "replace", triggers = { "good fortune" }, phrases = { "Luck! Chaos! Both", "good fortune to you, friend", "fortune favors the weird", "may fortune find you", "good fortune, go be brilliant", "fortune smile upon you", "all the luck in the world", "good fortune, be chaotic" } },
			congrats = { mode = "replace", triggers = { "congratulations", "congrats", "grats", "gz", "gratz" }, phrases = { "congratulations, you wonderful mess", "congrats! confetti for everyone", "yay, congrats", "well done, congratulations", "woohoo, congrats", "congrats, that was amazing", "congratulations, truly", "you did it, congrats", "congrats, party time", "look at you, congratulations" } },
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
			yw = { mode = "replace", triggers = { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" }, phrases = { "Welcome, welcome, welcome", "Any time, any place, any dimension", "you're welcome, friend", "no problem, happy to help", "anytime, truly", "don't mention it, seriously", "my pleasure, chaos agrees", "you're welcome, you beautiful disaster", "no worries, it was fun", "welcome, welcome, any time" } },
			idk = { mode = "replace", triggers = { "i do not know", "i don't know", "no idea", "not sure" }, phrases = { "No idea, isn't it great", "Who knows! Not me" } },
			agree = { mode = "replace", triggers = { "i agree", "agreed", "me too", "same", "same here" }, phrases = { "Same, same, same", "Agreed, chaotically", "Yes, exactly, probably", "I agree, wholeheartedly", "Agreed, one hundred percent", "Exactly what I was thinking", "Same here, wow", "Couldn't agree more", "Me too, me too", "Right? Totally agreed" } },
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
			wb = { mode = "replace", triggers = { "welcome back" }, phrases = { "Welcome back to the chaos", "You're back, things got weird", "welcome back, we missed you", "oh, you're back, hooray", "welcome back, what did you bring", "back already? wonderful", "welcome back, the chaos waited", "ooh, welcome back, hi" } },
			welcome = { mode = "replace", triggers = { "welcome" }, phrases = { "Welcome to the madness", "Welcome, welcome", "welcome, make yourself at home", "welcome, mind the chaos", "ooh, welcome, come in", "welcome, friend, sit anywhere", "welcome, it's a party", "welcome, we've been expecting you" } },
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
