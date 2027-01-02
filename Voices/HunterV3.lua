local _, ns = ...

-- Hunter voice (a class, not a race -- available to any Horde hunter regardless of race),
-- rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua).
-- Mined from the old hand-written Hunter.lua: terse trail-talk, wilderness and pack-bond
-- vocabulary, "trail-mate"/"quarry"/"pelts and coin" idiom, pronoun-dropping "thick" level,
-- call-outs framed as hunt orders -- restructured, not reinvented.
-- This voice has no phonological sound-shift (no dialect spelling); its accent is carried by
-- vocabulary/register and syntax rather than a sound shift, so morphology/phonology are lean
-- here by design, not by omission (matches the old file's plain pronoun-dropping "thick" pass,
-- which never touched spelling either).
-- No `_tails` suffix is appended to the canned greeting/farewell replies below -- the old file's
-- own comment and Voices/context.md both flag that a generic "trail-mate" suffix glued onto a
-- "trail"-themed greeting reply produced the doubled "trail trail-mate" bug. The fix here is
-- architectural: pragmatics `mode = "replace"` intents short-circuit the pipeline (see
-- Loom/Pipeline.lua), so these canned phrases can never be further word-substituted afterward.
-- A second, subtler instance of that same doubled-phrase bug class was found and fixed during
-- this migration: "friend" -> "trail-mate" collided with the shared Lexicon's own "mate" ->
-- "friend" slang normalization (Lexicon/Texting.lua), since the hyphen in "trail-mate" reads as
-- a word boundary -- a user typing "trail-mate" back at the bot would get globally normalized
-- to "trail-friend" *before* this voice ever ran, then re-matched by "friend" -> "trail-mate"
-- into "trail-trail-mate". The address term was changed to the two-word "trail companion"
-- (no hyphen, and neither word is itself a Lexicon-normalized synonym of "friend") to close
-- that loophole structurally rather than special-casing it.

ns.RegisterVoiceV2({
	meta = {
		id = "hunter",
		label = "Hunter",
		kind = "class",
		allLower = false,
		levelOrder = { "light", "heavy" },
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.22, randomFlavorChance = 0 },
			heavy = { densityCap = 0.65, randomFlavorChance = 0.02 },
		},
	},

	-- ===================================================================
	-- MORPHOLOGY -- lean by design (see header note). The old file's "thick"
	-- level dropped leading pronouns/softeners rather than shifting sounds;
	-- that effect is reproduced below via syntax patterns instead, since
	-- Pipeline's morphology tables are for per-word substitution, not for
	-- dropping words outright.
	-- ===================================================================
	morphology = {
		pronouns = {},
		auxiliaries = {},
		modals = {},
		negatives = {},
		articles = {},
		prepositions = {},
		determiners = {},
	},

	-- ===================================================================
	-- SEMANTICS: VERBS -- movement, combat, healing, social, trade, callouts, cognition.
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = { light = "go", heavy = "move out" }, sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = { light = "goes", heavy = "moves out" }, ing = "going", ed = { light = "went", heavy = "moved out" } } }, -- "going" kept so "going to <verb>" stays grammatical
			{ root = "walk", to = "tread", regular = true },
			{ root = "run", to = { light = "run", heavy = "dash" }, sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = { light = "runs", heavy = "dashes" }, ing = { light = "running", heavy = "dashing" }, ed = { light = "ran", heavy = "dashed" } } },
			{ root = "climb", to = "scale", regular = true },
			{ root = "jump", to = "leap", sourceForms = { s = "jumps", ing = "jumping", ed = "jumped" }, forms = { s = "leaps", ing = "leaping", ed = "leapt" } },
			{ root = "move", to = "shift", regular = true },
			{ root = "wait", to = "hold up", regular = true, forms = { s = "holds up", ing = "holding up", ed = "held up" } },
			{ root = "stop", to = "halt", regular = true },
			{ root = "leave", to = "break camp", sourceForms = { s = "leaves", ing = "leaving", ed = "left" }, forms = { s = "breaks camp", ing = "breaking camp", ed = "broke camp" } },
			{ root = "arrive", to = "come into camp", regular = true, forms = { s = "comes into camp", ing = "coming into camp", ed = "came into camp" } },
			-- "return" removed: transitive too ("return the sword"), and "back" phrasals get rewritten by the "back" guard.
			{ root = "enter", to = "slip into camp", regular = true, forms = { s = "slips into camp", ing = "slipping into camp", ed = "slipped into camp" } },
			{ root = "hide", to = "go to ground", sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { s = "goes to ground", ing = "going to ground", ed = "went to ground" } },
			{ root = "mount", to = "saddle up", regular = true, forms = { s = "saddles up", ing = "saddling up", ed = "saddled up" } },
			{ root = "dismount", to = "swing down", regular = true, forms = { s = "swings down", ing = "swinging down", ed = "swung down" } },
			{ root = "fly", to = "take wing", sourceForms = { s = "flies", ing = "flying", ed = "flew" }, forms = { s = "takes wing", ing = "taking wing", ed = "took wing" } },
			{ root = "fall", to = "go down", sourceForms = { s = "falls", ing = "falling", ed = "fell" }, forms = { s = "goes down", ing = "going down", ed = "went down" } },
			{ root = "lead", to = "take point for", obj = true, sourceForms = { s = "leads", ing = "leading", ed = "led" }, forms = { s = "takes point for", ing = "taking point for", ed = "took point for" } },
			{ root = "scout", to = "scout ahead", regular = true, forms = { s = "scouts ahead", ing = "scouting ahead", ed = "scouted ahead" } },
			{ root = "explore", to = "range", regular = true },
			{ root = "travel", to = "range", regular = true },
			-- "camp" removed: too ambiguous with the common noun ("the camp", "near the camp") for a
			-- word-level verb swap, which has no neighbor-guard support unlike semantics.guards;
			-- see Lexicon/Gaming.lua's chance = 0 note on the same ambiguity.

			-- combat
			{ root = "fight", to = "hunt", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "hunts", ing = "hunting", ed = "hunted" } },
			{ root = "attack", to = "strike", regular = true },
			{ root = "kill", to = "bring {obj} down", obj = true, regular = true, forms = { s = "brings {obj} down", ing = "bringing {obj} down", ed = "brought {obj} down" } },
			{ root = "die", to = "fall", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "falls", ing = "falling", ed = "fell" } },
			{ root = "dodge", to = "sidestep", regular = true },
			{ root = "parry", to = "turn it aside for", regular = true, obj = true, forms = { s = "turns it aside for", ing = "turning it aside for", ed = "turned it aside for" } },
			{ root = "charge", to = "close the distance on", regular = true, obj = true, forms = { s = "closes the distance on", ing = "closing the distance on", ed = "closed the distance on" } },
			{ root = "retreat", to = "fall back to the tree line", sourceForms = { s = "retreats", ing = "retreating", ed = "retreated" }, forms = { s = "falls back to the tree line", ing = "falling back to the tree line", ed = "fell back to the tree line" } },
			{ root = "defend", to = "hold the line for", regular = true, obj = true, forms = { s = "holds the line for", ing = "holding the line for", ed = "held the line for" } },
			{ root = "guard", to = "keep watch over", regular = true, obj = true, forms = { s = "keeps watch over", ing = "keeping watch over", ed = "kept watch over" } },
			{ root = "shoot", to = "loose a shot at", obj = true, sourceForms = { s = "shoots", ing = "shooting", ed = "shot" }, forms = { s = "looses a shot at", ing = "loosing a shot at", ed = "loosed a shot at" } },
			{ root = "throw", to = "fling", sourceForms = { s = "throws", ing = "throwing", ed = "threw" }, forms = { s = "flings", ing = "flinging", ed = "flung" } },
			{ root = "win", to = "take", sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = "takes", ing = "taking", ed = "took" } }, -- was "take the hunt": doubled with a trailing "the fight"
			-- "lose" removed: "lost" is also an adjective ("I am lost") and a verb swap can't tell; see phrases.
			{ root = "cast", to = "loose", sourceForms = { s = "casts", ing = "casting", ed = "cast" }, forms = { s = "looses", ing = "loosing", ed = "loosed" } },
			{ root = "hit", to = { light = "hit", heavy = "strike" }, sourceForms = { s = "hits", ing = "hitting", ed = "hit" }, forms = { s = { light = "hits", heavy = "strikes" }, ing = { light = "hitting", heavy = "striking" }, ed = { light = "hit", heavy = "struck" } } },
			{ root = "slay", to = "bring {obj} down", obj = true, sourceForms = { s = "slays", ing = "slaying", ed = "slew" }, forms = { s = "brings {obj} down", ing = "bringing {obj} down", ed = "brought {obj} down" } },
			{ root = "destroy", to = "put an end to", obj = true, regular = true, forms = { s = "puts an end to", ing = "putting an end to", ed = "put an end to" } },
			{ root = "defeat", to = "best", regular = true },
			{ root = "capture", to = "snare", regular = true },
			{ root = "avoid", to = "steer clear of", obj = true, regular = true, forms = { s = "steers clear of", ing = "steering clear of", ed = "steered clear of" } },
			{ root = "escape", to = "slip clear of", obj = true, regular = true, forms = { s = "slips clear of", ing = "slipping clear of", ed = "slipped clear of" } },
			{ root = "survive", to = "weather", regular = true },

			-- healing / support
			{ root = "heal", to = { light = "heal", heavy = "patch {obj} up" }, obj = true, regular = true, forms = { s = { light = "heals", heavy = "patches {obj} up" }, ing = { light = "healing", heavy = "patching {obj} up" }, ed = { light = "healed", heavy = "patched {obj} up" } } },
			{ root = "cure", to = "mend", regular = true },
			{ root = "bandage", to = "tend", regular = true },
			{ root = "protect", to = "shield", regular = true },
			{ root = "rescue", to = "retrieve", regular = true }, -- plain single-word swap: the "pull {obj} clear"/"pull clear" phrasal reads as retreating once the
			-- object collapses away or trails as a full noun phrase, not rescuing (the exact "pull clear" gotcha
			-- documented in Loom/context.md) -- "retrieve" needs no {obj} at all and stays unambiguous in all three shapes.
			{ root = "revive", to = "rouse", regular = true }, -- was "bring back round": two trailing particles ("back round") can't
			-- safely take the {obj} placeholder (which only works before a single trailing particle) and the bare phrase
			-- breaks the same way "pull clear" does once an object collapses away or a full noun phrase trails it.
			{ root = "rest", to = "rest up", regular = true, forms = { s = "rests up", ing = "resting up", ed = "rested up" } },
			{ root = "calm", to = "settle", regular = true },

			-- social / cognition
			{ root = "think", to = "reckon", regular = true },
			{ root = "believe", to = "reckon", regular = true },
			{ root = "know", to = "know", sourceForms = { s = "knows", ing = "knowing", ed = "knew" }, forms = { ed = "knew" } },
			{ root = "understand", to = "grasp", sourceForms = { s = "understands", ing = "understanding", ed = "understood" }, forms = { s = "grasps", ing = "grasping", ed = "grasped" } },
			{ root = "see", to = "see", sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = { ed = "saw" } },
			-- "look" removed: "look at/good/like" broke under a bare "eye" swap; see phrases.
			{ root = "watch", to = "keep an eye on", regular = true, obj = true, forms = { s = "keeps an eye on", ing = "keeping an eye on", ed = "kept an eye on" } },
			{ root = "hear", to = "catch", sourceForms = { s = "hears", ing = "hearing", ed = "heard" }, forms = { s = "catches", ing = "catching", ed = "caught" } },
			{ root = "shout", to = "call out", regular = true, forms = { s = "calls out", ing = "calling out", ed = "called out" } },
			{ root = "whisper", to = "speak low", regular = true, forms = { s = "speaks low", ing = "speaking low", ed = "spoke low" } },
			{ root = "laugh", to = "chuckle", regular = true },
			{ root = "smile", to = "grin", regular = true },
			{ root = "greet", to = "hail", regular = true },
			{ root = "trust", to = "trust", regular = true },
			{ root = "worry", to = "fret", regular = true },
			{ root = "relax", to = "ease up", regular = true, forms = { s = "eases up", ing = "easing up", ed = "eased up" } },
			{ root = "sleep", to = "bed down", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "beds down", ing = "bedding down", ed = "bedded down" } },
			{ root = "wake", to = "rouse", sourceForms = { s = "wakes", ing = "waking", ed = "woke" }, regular = true },
			{ root = "agree", to = "agree", regular = true },
			{ root = "joke", to = "jest", regular = true },
			{ root = "complain", to = "grumble", regular = true },
			{ root = "welcome", to = "welcome", regular = true },
			{ root = "wave", to = "wave", regular = true },
			{ root = "scare", to = "spook", regular = true },
			{ root = "annoy", to = "rile", regular = true },
			{ root = "praise", to = "give credit to", regular = true, obj = true, forms = { s = "gives credit to", ing = "giving credit to", ed = "gave credit to" } },

			-- trade / crafting
			{ root = "buy", to = "trade for", obj = true, sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "trades for", ing = "trading for", ed = "traded for" } },
			{ root = "sell", to = { light = "sell", heavy = "trade {obj} off" }, obj = true, sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = { light = "sells", heavy = "trades {obj} off" }, ing = { light = "selling", heavy = "trading {obj} off" }, ed = { light = "sold", heavy = "traded {obj} off" } } },
			{ root = "trade", to = "trade", regular = true },
			{ root = "give", to = { light = "give", heavy = "hand" }, sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = { light = "gives", heavy = "hands" }, ing = { light = "giving", heavy = "handing" }, ed = { light = "gave", heavy = "handed" } } },
			{ root = "carry", to = "tote", regular = true },
			{ root = "steal", to = "poach", sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, regular = true },
			{ root = "craft", to = "fashion", regular = true }, -- was "work up": that particle broke on a trailing object ("work up you"); "fashion" is a plain
			-- single-word swap (shaping arrows/traps/tools), no particle to displace the words that already follow it.
			{ root = "repair", to = "fix", regular = true }, -- was "patch up": that duplicated heal's own "patch {obj} up" particle construction
			-- (and its displacement bug) for an unrelated verb; a plain word keeps repair distinct from heal/cure.

			-- misc social / party
			{ root = "meet", to = "cross trails with", obj = true, sourceForms = { s = "meets", ing = "meeting", ed = "met" }, forms = { s = "crosses trails with", ing = "crossing trails with", ed = "crossed trails with" } },
			{ root = "join", to = "fall in with", obj = true, sourceForms = { s = "joins", ing = "joining", ed = "joined" }, forms = { s = "falls in with", ing = "falling in with", ed = "fell in with" } },
			{ root = "quit", to = "pack it in", regular = true, forms = { s = "packs it in", ing = "packing it in", ed = "packed it in" } }, -- intransitive idiom by design (quit is not
			-- naturally used with a personal object in English, unlike fail/finish/kill, so no {obj}/trailing-preposition
			-- rework is needed here -- see Loom/context.md's object-attachment note, which only applies to verbs that
			-- are genuinely transitive in ordinary English).
			{ root = "finish", to = "finish {obj} off", obj = true, regular = true, forms = { s = "finishes {obj} off", ing = "finishing {obj} off", ed = "finished {obj} off" } },
			{ root = "continue", to = "press on", regular = true, forms = { s = "presses on", ing = "pressing on", ed = "pressed on" } },
			{ root = "practice", to = "drill", regular = true },
			{ root = "learn", to = "pick {obj} up", obj = true, sourceForms = { s = "learns", ing = "learning", ed = "learned" }, forms = { s = "picks {obj} up", ing = "picking {obj} up", ed = "picked {obj} up" } },
			{ root = "teach", to = "show the ropes to", obj = true, sourceForms = { s = "teaches", ing = "teaching", ed = "taught" }, forms = { s = "shows the ropes to", ing = "showing the ropes to", ed = "showed the ropes to" } },

			-- everyday verbs
			{ root = "bring", to = { light = "bring", heavy = "fetch" }, sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = { light = "brings", heavy = "fetches" }, ing = { light = "bringing", heavy = "fetching" }, ed = { light = "brought", heavy = "fetched" } } },
			{ root = "stay", to = "hold", regular = true, forms = { s = "holds", ing = "holding", ed = "held" } },
			{ root = "build", to = "raise", sourceForms = { s = "builds", ing = "building", ed = "built" }, forms = { s = "raises", ing = "raising", ed = "raised" } },
			{ root = "burn", to = "scorch", regular = true },
			{ root = "kick", to = "boot", regular = true },
			{ root = "push", to = "shove", regular = true },
		},

		-- ===================================================================
		-- MODIFIERS -- adjectives/adverbs, mined from the old "normal" table
		-- (fast/tired/angry/happy/afraid) plus a standard descriptive set
		-- restated in trail-talk register, kept consistent with that flavor.
		-- ===================================================================
		modifiers = {
			fast = "quick as a stalking cat",
			quickly = "quick as a stalking cat",
			slow = "slow off the mark",
			slowly = "slow off the mark",
			tired = "trail-worn",
			weary = "trail-worn",
			angry = { light = "on edge", heavy = "riled" },
			mad = "on edge",
			happy = "glad",
			afraid = { light = "wary", heavy = "spooked" },
			scared = "wary",
			brave = { light = "steady-nerved", heavy = "wolf-hearted" },
			cowardly = "yellow-bellied",
			strong = { light = "sturdy", heavy = "bear-strong" },
			weak = { light = "soft", heavy = "fawn-weak" },
			good = "sound",
			bad = { light = "ill", heavy = "foul" },
			great = "fine",
			terrible = { light = "rotten", heavy = "wretched" },
			awesome = { light = "mighty", heavy = "grand" },
			cool = "fine",
			nice = "clean",
			beautiful = "fair",
			pretty = "fair",
			handsome = "fair",
			ugly = "rough-looking",
			tough = "grim",
			stupid = "witless",
			crazy = "touched in the head",
			cold = "bitter cold",
			freezing = "frozen through",
			hot = "sweltering",
			warm = "fire-warm",
			very = "",
			really = "",
			sad = "down",
			excited = "fired up",
			bored = "restless",
			hungry = "hollow",
			thirsty = "dry-throated",
			drunk = "well in his cups",
			sober = "clear-headed",
			rich = "flush with pelts and coin",
			poor = "coin-poor",
			big = { light = "hulking", heavy = "massive" },
			huge = "towering",
			small = "slight",
			tiny = "slight",
			new = "fresh",
			wrathful = "on edge",
			furious = "fit to bite",
			dirty = "trail-dirty",
			filthy = "rank",
			clean = "clean",
			proud = "rightly proud",
			quiet = "still as the brush",
			loud = "mighty loud",
			noisy = "mighty loud",
			dangerous = "risky",
			safe = "safe",
			easy = "easy",
			hard = "rough", -- was "a hard go": broke as an adverb ("hit hard")
			smart = "sharp",
			clever = "sharp",
			dumb = "witless",
			silly = "witless",
			serious = "dead serious",
			honest = "straight-dealing",
			loyal = "true as a good hound",
			funny = "good for a laugh",
			boring = "dull",
			interesting = "worth a look",
			lucky = "lucky",
			unlucky = "dogged by bad sign",
			strange = "odd",
			weird = "odd",
			wild = "wild",
			gentle = "gentle-handed",
			kind = "kind",
			cruel = "cold-hearted",
			generous = "open-handed",
			greedy = "grasping",
			wise = "trail-wise",
			foolish = "witless",
			early = "up with the birds",
			late = "dragging in late off the trail",
			far = "a long way off",
			near = "close by",
			sharp = "honed",
			blunt = "dull as a used knife",
			ancient = "old as the hills",
			rare = "hard to come by",
			common = "common as game trails",
			expensive = "dear",
			cheap = "a bargain",
			valuable = "worth the haul",
			full = "full up",
			empty = "bare",
			broken = "busted",
			sturdy = "built to last",
			healthy = "fit",
			sick = "poorly",
			wounded = "bleeding bad",
			alive = "still kicking",
			dead = "dead",
			friendly = "friendly",
			hostile = "spoiling for a fight",
			suspicious = "wary",
			polite = "mannerly",
			rude = "ill-mannered",
			fake = "not the real thing",
			real = "the real thing",
			ready = "primed and ready",
			eager = "itching to move",
			reluctant = "not keen on it",
			annoying = "a real pain",
			pleasant = "pleasant",
			comfortable = "comfortable",
			uncomfortable = "not settled right",
			peaceful = "quiet as the deep woods",
			stubborn = "set in his ways",
			patient = "steady",
			impatient = "chomping at the bit",
		},

		-- ===================================================================
		-- PHRASES -- idioms and multi-word (or single standout noun) swaps.
		-- ===================================================================
		phrases = {
			{ "my pet", "my companion" },
			{ "my friend", "my trail partner" },
			{ "friend", "trail partner" },
			{ "friends", "trail partners" },
			{ "buddy", "partner" },
			{ "go home", "head home" },
			{ "went home", "headed home" },
			{ "goes home", "heads home" },
			{ "going home", "heading home" },
			{ "the attack", { light = "the attack", heavy = "the assault" } },
			{ "an attack", { light = "an attack", heavy = "an assault" } },
			{ "find out", { light = "find out", heavy = "learn" } },
			{ "found out", { light = "found out", heavy = "learned" } },
			{ "finds out", { light = "finds out", heavy = "learns" } },
			{ "finding out", { light = "finding out", heavy = "learning" } },
			{ "thanks for the help", "thanks for the hand" },
			{ "thank you for the help", "thanks for the hand" },
			{ "the help", "the hand" },
			{ "your help", "your hand" },
			{ "my help", "my hand" },
			{ "some help", "a hand" },
			{ "for help", "for a hand" },
			{ "need help", "need a hand" },
			{ "group", "hunting party" },
			{ "groups", "hunting parties" },
			{ "weapon", { light = "weapon", heavy = "bow" } },
			{ "weapons", { light = "weapons", heavy = "bows and blades" } },
			{ "battle", { light = "battle", heavy = "clash" } },
			{ "battles", { light = "battles", heavy = "clashes" } },
			{ "food", { light = "food", heavy = "provisions" } },
			{ "town", "settlement" },
			{ "champion", "mighty beast" },
			{ "champions", "mighty beasts" },
			{ "spoils", "pelts and spoils" },
			-- NOTE: no bare "mate" entry here, and the target is "trail companion" rather than
			-- a hyphenated "trail-mate" -- see the file-header comment for why (the shared
			-- Lexicon normalizes "mate" -> "friend", which would re-trigger this very rule on
			-- its own output through a hyphen boundary). "friend"/"my friend"/"buddy" already
			-- cover the synonym need.
			{ "stranger", "stranger on the trail" },
			{ "enemy", "quarry" },
			{ "enemies", "quarry" },
			{ "everyone", { light = "everyone", heavy = "the whole camp" } },
			{ "people", { light = "people", heavy = "the camp" } },
			{ "money", { light = "money", heavy = "pelts and coin" } },
			{ "herbs", { light = "herbs", heavy = "forage" } },
			{ "leader", { light = "leader", heavy = "pack leader" } },
			{ "war party", { light = "war party", heavy = "hunting party" } },
			{ "hound", { light = "hound", heavy = "trail hound" } },
			{ "pets", { light = "pets", heavy = "companions" } },
			{ "forest", { light = "forest", heavy = "wild forest" } },
			{ "zone", { light = "zone", heavy = "wild lands" } },
			{ "blessing", { light = "blessing", heavy = "blessing of the moon" } },
			{ "murlocs", { light = "murlocs", heavy = "wild murlocs" } },
			{ "murloc", { light = "murloc", heavy = "wild murloc" } },
			{ "wolves", { light = "wolves", heavy = "pack wolves" } },
			{ "bear", { light = "bear", heavy = "wild bear" } },
			{ "bears", { light = "bears", heavy = "wild bears" } },
			{ "spiders", { light = "spiders", heavy = "trail spiders" } },
			{ "tomorrow", { light = "tomorrow", heavy = "at sunup" } },
			{ "in the morning", { light = "in the morning", heavy = "at sunup" } },
			{ "monster", { light = "monster", heavy = "beast" } },
			{ "monsters", { light = "monsters", heavy = "beasts" } },
			{ "foe", { light = "foe", heavy = "quarry" } },
			{ "foes", { light = "foes", heavy = "quarry" } },
			{ "animals", { light = "animals", heavy = "beasts" } },
			{ "guildmates", { light = "guildmates", heavy = "packmates" } },
			{ "mender", { light = "mender", heavy = "field medic" } },
			{ "menders", { light = "menders", heavy = "field medics" } },
			{ "elite", { light = "elite", heavy = "apex beast" } },
			{ "creature", { light = "creature", heavy = "wild creature" } },
			{ "creatures", { light = "creatures", heavy = "wild creatures" } },
			{ "dragon", { light = "dragon", heavy = "great beast" } },
			{ "boars", { light = "boars", heavy = "wild boars" } },
			{ "map", { light = "map", heavy = "trail map" } },
			{ "task", { light = "task", heavy = "trail task" } },
			{ "tasks", { light = "tasks", heavy = "trail tasks" } },
			{ "guild", { light = "guild", heavy = "pack" } },
			{ "steed", { light = "steed", heavy = "trail steed" } },
			{ "night", { light = "night", heavy = "moonlit night" } },
			{ "prey", { light = "prey", heavy = "wild prey" } },
			{ "thief", { light = "thief", heavy = "poacher" } },
			{ "loot", { light = "loot", heavy = "pelts and loot" } },
			{ "plan", { light = "plan", heavy = "hunting plan" } },
			{ "inn", { light = "inn", heavy = "roadhouse" } },
			{ "tonight", { light = "tonight", heavy = "when the moon's up" } },
			{ "dangerous", { light = "dangerous", heavy = "thick with predators" } },
			{ "risky", { light = "risky", heavy = "chancy" } },
			{ "dungeon", { light = "dungeon", heavy = "deep den" } },
			{ "cave", { light = "cave", heavy = "den" } },
			{ "chest", { light = "chest", heavy = "cache" } },
			{ "healer", { light = "healer", heavy = "field medic" } },
			{ "ready", { light = "ready", heavy = "primed" } },
			{ "congrats", { light = "congrats", heavy = "well hunted" } },
			{ "day", { light = "day", heavy = "sunup" } },
			{ "nobody", { light = "nobody", heavy = "not a soul" } },
			{ "gold", "pelts and coin" },
			{ "gold coins", "pelts and coin" },
			{ "treasure", "good haul" },
			{ "shut up", "quiet, now" },
			{ "calm down", "ease up" },
			{ "be quiet", "hush, quiet now" },
			{ "good luck", "good hunting" },
			{ "bad luck", "bad sign" },
			{ "watch out", "eyes open" },
			{ "a watch", "a timepiece" },
			{ "my watch", "my timepiece" },
			{ "look out", "eyes open" },
			{ "be careful", "mind your step" },
			{ "take care", "safe hunting" },
			{ "no problem", "no trouble" },
			{ "it's fine", "it's fine, good trail" },
			{ "it is fine", "it is fine, good trail" },
			{ "don't worry", "don't fret" },
			{ "do not worry", "do not fret" },
			{ "no worries", "no trouble" },
			{ "of course", "of course" },
			{ "for sure", "sure thing" },
			{ "right now", "right now" },
			{ "a lot of", { light = "a lot of", heavy = "a good haul of" } },
			{ "a little bit", { light = "a little bit", heavy = "a touch" } },
			{ "a little", { light = "a little", heavy = "a touch" } },
			{ "by the way", { light = "by the way", heavy = "mind you" } },
			{ "in my opinion", "way I see it" },
			{ "to be honest", "truth be told" },
			{ "honestly", "truth be told" },
			{ "oh well", "ah well" },
			{ "come on", "come on then" },
			{ "let's go", "let's move" },
			{ "lets go", "let's move" },
			{ "let us go", "let us move" },
			{ "let's do this", "let's hunt" },
			{ "lets do this", "let's hunt" },
			{ "let us do this", "let us hunt" },
			{ "good job", "good hunting" },
			{ "well done", "well shot" },
			{ "nice work", "clean work" },
			{ "good game", "good hunt" },
			{ "my bad", "my mistake" },
			{ "it's my fault", "that one's on me" },
			{ "it is my fault", "that one's on me" },
			{ "not my fault", "not my doing" },
			{ "i'm hungry", "my belly's hollow" },
			{ "i am hungry", "my belly's hollow" },
			{ "i'm starving", "I could eat a whole boar" },
			{ "i am starving", "I could eat a whole boar" },
			{ "i'm tired", "I'm trail-worn" },
			{ "i am tired", "I'm trail-worn" },
			{ "i'm cold", "I'm chilled through" },
			{ "i am cold", "I'm chilled through" },
			{ "i'm bored", "I'm restless, itching to move" },
			{ "i am bored", "I'm restless, itching to move" },
			{ "long story short", "short of it is" },
			{ "to make a long story short", "short of it is" },
			{ "at the end of the day", "when all's said and done" },
			{ "right away", "straight off" },
			{ "as soon as possible", "quick as I can" },
			{ "once and for all", "once and for all" },
			{ "little by little", "bit by bit" },
			{ "step by step", "bit by bit" },
			{ "piece of cake", "no trouble at all" },
			{ "easy as pie", "easy as tracking fresh sign" },
			{ "hard as a rock", "hard as stone" },
			{ "once upon a time", "a long while back" },
			{ "the whole thing", "the whole of it" },
			{ "the whole place", "the whole camp" },
			{ "the whole world", "the whole wilds" },
			{ "the best", "the finest" },
			{ "the worst", "the sorriest" },
			{ "thank goodness", "thank the spirits" },
			{ "thank god", "thank the spirits" },
			{ "oh my god", "by the spirits" },
			{ "oh my goodness", "by the spirits" },
			{ "for goodness sake", "for the love of the wilds" },
			{ "good grief", "by the ancestors" },
			{ "gut feeling", "hunter's instinct" },
			{ "sixth sense", "hunter's instinct" },
			{ "rule of thumb", "rule of the trail" },
			{ "break a leg", "good hunting" },
			{ "cross your fingers", "hope the wind holds" },
			{ "knock on wood", "touch the bow for luck" },
			{ "better safe than sorry", "better wary than sorry" },
			{ "actions speak louder than words", "tracks tell more than talk" },
			{ "out of nowhere", "out of the brush" },
			{ "out of the blue", "out of the brush" },
			{ "once more", "once more" },
			{ "one more time", "one more time" },
			{ "time will tell", "the trail will tell" },
			{ "only time will tell", "only the trail will tell" },
			{ "sooner or later", "sooner or later" },
			{ "from now on", "from here on" },
			{ "once in a while", "now and again" },
			{ "every now and then", "now and again" },
			{ "all the time", "forever and a day" },
			{ "most of the time", "most of the time" },
			{ "the whole time", "the whole time" },
			{ "my companion", "my companion" },
			{ "my name is", "they call me" },
			-- collocations that a bare verb swap would garble
			{ "look at", "eye" },
			{ "looks at", "eyes" },
			{ "looked at", "eyed" },
			{ "looking at", "eyeing" },
			{ "look for", "hunt for" },
			{ "looks for", "hunts for" },
			{ "looked for", "hunted for" },
			{ "looking for", "hunting for" },
			{ "look around", "scout around" },
			{ "give up", "pack it in" },
			{ "gave up", "packed it in" },
			{ "gives up", "packs it in" },
			{ "giving up", "packing it in" },
			{ "come back", "double back" },
			{ "came back", "doubled back" },
			{ "comes back", "doubles back" },
			{ "coming back", "doubling back" },
			{ "come here", "come this way" },
			{ "come with me", "fall in beside me" },
			{ "hurry up", "step lively" },
			{ "hurries up", "steps lively" },
			{ "hurried up", "stepped lively" },
			{ "hurrying up", "stepping lively" },
			{ "get ready", "make ready" },
			{ "got ready", "made ready" },
			{ "getting ready", "making ready" },
			{ "get out", "clear out" },
			{ "get away", "slip away" },
			{ "needed to", "had to" },
			{ "try to", "aim to" },
			{ "tries to", "aims to" },
			{ "tried to", "aimed to" },
			{ "trying to", "aiming to" },
			{ "hit hard", "strike hard" },
			{ "hits hard", "strikes hard" },
			{ "hit it hard", "strike it hard" },
			{ "lose the fight", "lose the day" },
			{ "lost the fight", "lost the day" },
			{ "very well", "right then" },
			{ "what in the nether", "what in the wilds" },
			{ "thanks", "thanks" },
			-- nouns (post-Lexicon forms: group->band, quest->task, guild->warband, child->youngling, bird->fowl)
			{ "band", "hunting party" },
			{ "bands", "hunting parties" },
			{ "sword", "blade" },
			{ "swords", "blades" },
			{ "armor", "hide and mail" },
			{ "gear", "kit" },
			{ "my home", "my den" },
			{ "your home", "your den" },
			{ "our home", "our den" },
			{ "city", "walled town" },
			{ "cities", "walled towns" },
			{ "road", "trail" },
			{ "roads", "trails" },
			{ "my mount", "my steed" },
			{ "your mount", "your steed" },
			{ "the mount", "the steed" },
			{ "a mount", "a steed" },
			{ "mounts", "steeds" },
			{ "pet", "animal companion" },
			{ "pets", "animal companions" },
			{ "warband", "pack" },
			{ "leader", "pathfinder" },
			{ "leaders", "pathfinders" },
			{ "player", "hunter" },
			{ "players", "hunters" },
			{ "kid", "cub" },
			{ "kids", "cubs" },
			{ "youngling", "cub" },
			{ "younglings", "cubs" },
			{ "fowl", "game bird" },
			{ "a man", "a fellow" },
			{ "the man", "the fellow" },
			{ "that man", "that fellow" },
			{ "that woman", "that lass" },
			{ "a woman", "a lass" },
			{ "the woman", "the lass" },
			-- NOTE: no bare "kill"/"fight" phrase entries here -- both are already full
			-- `semantics.verbs` roots with proper conjugation/object handling. A stale
			-- single-word phrase entry that duplicates a verb root fires one stage earlier
			-- (phrases run before the verb lexicon pass), producing literal output text that
			-- then gets *re-scanned* by the verb lexicon stage -- "fight" -> "take the shot"
			-- as a phrase left a bare "shot" in the text for the "shoot" verb's own irregular
			-- past-tense form to immediately re-match and mangle into "take the loosed a shot
			-- at". Removed; the verb entries below already cover both words correctly.
		},

		-- ===================================================================
		-- GUARDS -- single ambiguous words, resolved by immediate neighbor.
		-- Allow-lists (after/before) preferred over block-lists; where the
		-- neighbor window can't resolve it, the word is left untransformed.
		-- ===================================================================
		-- Note: "shot"/"camp"/"scout"/"watch"/"run" are deliberately NOT guarded here even
		-- though they are ambiguous in English, because each is also a `semantics.verbs` root
		-- (or an irregular source form of one, e.g. "shot" is "shoot"'s past tense) -- the verb
		-- lexicon pass always runs before guards (stage 60: "lexicon then guards"), so a guard
		-- on one of those words would only ever see its own already-substituted output and risk
		-- double-mangling it. Per the allow-list-over-block-list rule, "hold" only gets the
		-- unambiguous "grip" sense below; the "wait"/idiom sense of "hold on" can't be resolved
		-- by a 1-word neighbor window reliably, so it is left untransformed.
		guards = {
			-- NOTE: no "point" -> "lead" guard here. "take point" is already this voice's own
			-- flavored rendering of the `lead` verb (see semantics.verbs above); a guard that
			-- converts "point" back to "lead" right after "take"/"took" would just unwind that
			-- verb's own output when it happens to be followed by a word the density-budget
			-- check lets the guard pass on, producing an inconsistent "take lead for you" vs.
			-- "take point for." split depending on sentence length. Removed as redundant/harmful.
			{ word = "tank", to = "hold the line against", before = { "it", "this", "them", "the", "that", "these", "champion", "mighty", "beast" } },
			{ word = "tank", to = "hold the line", notBefore = { "it", "this", "them", "the", "that", "these", "champion", "mighty", "beast" } },
			{ word = "point", to = "spot", before = { "on", "nearby" } },
			{ word = "hold", to = "grip", after = { "a", "your", "keep" } },
			{ word = "call", to = "summon", before = { "my pet", "the pet", "companion" } },
			{ word = "call", to = "name", before = { "it", "them", "him", "her" } },
			{ word = "range", to = "shooting distance", after = { "in", "out of", "within" } },
			{ word = "range", to = "the wilds", before = { "over", "across" } },
			{ word = "trap", to = "snare it", before = { "it", "them" } },
			{ word = "trap", to = "snare", before = { "a", "the" } },
			{ word = "track", to = "pursue", before = { "it", "them", "him", "her" } },
			{ word = "track", to = "sign", after = { "lost the", "found the", "on the" } },
			{ word = "mark", to = "target", before = { "it", "them", "the" } },
			{ word = "mark", to = "notice", after = { "i", "we", "you" } },
			{ word = "game", to = "prey", after = { "good", "fresh", "the" } },
			{ word = "back", to = "support", after = { "i", "we" } },
			{ word = "back", to = "return", after = { "get", "go", "come", "head", "turn" } },
			{ word = "drop", to = "loot", after = { "boss", "the" } },
			{ word = "pull", to = "aggro", before = { "the", "it", "them" } },
			{ word = "spot", to = "notice", after = { "i", "you", "we" } },
			{ word = "spot", to = "location", before = { "is", "marked" } },
			{ word = "bow", to = "weapon", before = { "is", "was", "string" } },
			{ word = "bow", to = "greeting", after = { "take", "took", "gave" } },
			{ word = "sign", to = "tracks", after = { "the", "fresh", "no" } },
			{ word = "sign", to = "signature", before = { "here", "below" } },
			{ word = "catch", to = "understand", after = { "i", "you", "we" } },
			{ word = "catch", to = "capture", before = { "it", "them", "him", "her" } },
		},
	},

	-- ===================================================================
	-- SYNTAX -- clause / sentence-structure reshaping. Hunter does not set
	-- keepContractions, so the uncontract stage runs before syntax; patterns
	-- below target the uncontracted form (both are listed where cheap, to be
	-- resilient, mirroring the established convention in Voices/PaladinV3.lua).
	-- ===================================================================
	syntax = {
		{ pattern = "^(.-[^.])%.$", replace = "%1, friend.", unless = "friend", minLevel = "heavy", sentenceType = "statement", chance = 0.5 },
		{ pattern = "^I am going to track (.+)", replace = "I'm on the trail of %1", sentenceType = "statement" },
		{ pattern = "^I am going to (.+)", replace = "I'm set to %1", minLevel = "heavy", sentenceType = "statement" },
		{ pattern = "^I am not (.+)", replace = "Not %1", minLevel = "heavy" },
		{ pattern = "^I am (.+)", replace = "%1", unless = "^I am not", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^I will not (.+)", replace = "Will not %1", minLevel = "heavy" },
		{ pattern = "^I will (.+)", replace = "Will %1", minLevel = "heavy" },
		{ pattern = "^I would (.+)", replace = "Would %1", minLevel = "heavy" },
		{ pattern = "^I think (.+)", replace = "I reckon %1", chance = 0.7 },
		{ pattern = "^I guess (.+)", replace = "I reckon %1", chance = 0.6 },
		{ pattern = "^I suppose (.+)", replace = "I reckon %1", chance = 0.5 },
		{ pattern = "^I do not know (.+)", replace = "Couldn't tell you %1", minLevel = "heavy" },
		{ pattern = "^do you know (.+)%?$", replace = "you know %1?", sentenceType = "question" },
		{ pattern = "^do you want (.+)%?$", replace = "fancy %1?", sentenceType = "question", chance = 0.5 },
		{ pattern = "^would you like (.+)%?$", replace = "fancy %1?", sentenceType = "question", chance = 0.5 },
		{ pattern = "^can you (.+)%?$", replace = "can you %1?", sentenceType = "question" },
		{ pattern = "^could you (.+)%?$", replace = "could you %1?", sentenceType = "question" },
		{ pattern = "^will you (.+)%?$", replace = "will you %1?", sentenceType = "question" },
		{ pattern = "^are you (.+)%?$", replace = "are you %1?", sentenceType = "question" },
		{ pattern = "^why do not we (.+)%?$", replace = "why don't we %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^why do not you (.+)%?$", replace = "why don't you %1?", minLevel = "heavy", sentenceType = "question" },
		{ pattern = "^what do you think about (.+)%?$", replace = "what's your read on %1?", sentenceType = "question" },
		{ pattern = "^how about we (.+)%?$", replace = "I say we %1?", sentenceType = "suggestive" },
		{ pattern = "^how about (.+)%?$", replace = "how about %1?", sentenceType = "suggestive" },
		{ pattern = "^maybe we should (.+)", replace = "maybe we'd best %1", sentenceType = "suggestive", chance = 0.6 },
		{ pattern = "^we should (.+)", replace = "we'd best %1", sentenceType = "suggestive", chance = 0.5 },
		{ pattern = "^you should (.+)", replace = "you'd best %1", sentenceType = "suggestive", chance = 0.5 },
		{ pattern = "^let us (.+)", replace = "plan is, we %1", sentenceType = "suggestive", chance = 0.4 },
		{ pattern = "^can you please (.+)%?$", replace = "could you %1?", sentenceType = "question" },
		{ pattern = "^go (.+)!$", replace = "move out and %1!", sentenceType = "imperative", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^stop (.+)!$", replace = "hold, %1!", sentenceType = "imperative", minLevel = "heavy", chance = 0.5 },
		{ pattern = "^look out!?$", replace = "eyes open!", sentenceType = "exclamation" },
		{ pattern = "^watch out!?$", replace = "eyes open!", sentenceType = "exclamation" },
		{ pattern = "^if I (.+), then (.+)", replace = "if I %1, then %2", sentenceType = "statement" },
		{ pattern = "^if you (.+), I will (.+)", replace = "if you %1, I'll %2", minLevel = "heavy" },
		{ pattern = "^even if (.+)", replace = "even if %1, come what may", chance = 0.3 },
		{ pattern = "^unless (.+)", replace = "unless %1, mind you", chance = 0.3 },
		{ pattern = "^kind of (.+)", replace = "a touch %1", minLevel = "heavy" },
		{ pattern = "^sort of (.+)", replace = "a touch %1", minLevel = "heavy" },
		{ pattern = "^this is so (.+)", replace = "this is mighty %1", minLevel = "heavy" },
		{ pattern = "^that is so (.+)", replace = "that's mighty %1", minLevel = "heavy" },
		{ pattern = "^in the morning", replace = "come first light", chance = 0.4 },
		{ pattern = "^at night", replace = "come nightfall", chance = 0.4 },
		{ pattern = "^right now, (.+)", replace = "this very moment, %1" },
		{ pattern = "^over here!?$", replace = "over here!", sentenceType = "exclamation", minLevel = "heavy" },
		{ pattern = "^over there!?$", replace = "over there, mark it!", sentenceType = "exclamation", minLevel = "heavy" },
		{ pattern = "^heal me!?$", replace = "patch me up!", sentenceType = "exclamation" },
		{ pattern = "^focus the healer!?$", replace = "mark the healer!", sentenceType = "imperative" },
		{ pattern = "^we need a shield%-bearer", replace = "we lack a shield-bearer", minLevel = "heavy" },
		{ pattern = "^we need a healer", replace = "we lack a healer", minLevel = "heavy" },
		{ pattern = "^does anyone need (.+)%?$", replace = "does anybody need %1?", sentenceType = "question" },
	},

	-- ===================================================================
	-- PHONOLOGY -- none (see header note: no dialect sound-shift here).
	-- ===================================================================
	phonology = {
		rules = {},
		exclude = {},
	},

	-- ===================================================================
	-- CADENCE -- punctuation / filler shaping. Mirrors the old file's
	-- "thick" pass dropping "please"/"really"/"just" and its terse() helper.
	-- ===================================================================
	cadence = {
		stripSofteners = { "please", "really", "just" },
		punctuation = {
			exclamationChance = 0.2,
		},
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies and cooldown-gated flavor lines.
	-- Trigger lists below account for the global Lexicon pre-normalizing
	-- many short remarks before this voice ever sees them (e.g. brb/bbl/bbs
	-- become "back shortly"/"back in a moment"/"back later"/"back soon"/
	-- "I will return shortly"/"I will return later"/"I will return soon";
	-- hi/hello/hiya become "greetings"; hey/yo become "ho"; please becomes
	-- "if you would"; damn/dammit become "curse it"; sorry becomes "my
	-- apologies"; my bad becomes "my fault"; not sure becomes "not certain";
	-- awesome becomes "mighty"; oh no becomes "alas"; inc becomes "incoming";
	-- wow becomes "by the spirits"/"by the ancestors"). Raw forms are kept
	-- alongside the normalized ones for resilience, same as Voices/PaladinV3.lua.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 6,
		cooldownSeconds = 60,
		intents = {
			greeting = {
				mode = "replace",
				triggers = { "hi", "hello", "hiya", "hey", "yo", "greetings", "ho", "howdy", "well met", "hail", "hello there", "hi there", "hey there", "heya", "hullo", "hi all", "hi everyone", "hello everyone", "hey everyone", "hey guys" },
				phrases = { "Well met.", "Hey there.", "Hello. Good to see you.", "Hail. Quiet trail today.", "Ho there.", "Hey, glad you made it.", "Look who tracked us down.", "Howdy.", "Hello, friend.", "Hey. Keep low, game's close.", "Good to see a friendly face.", "Hello. Stay downwind of the deer." },
			},
			parting = {
				mode = "replace",
				triggers = { "bye", "goodbye", "see you", "see ya", "see you later", "see you around", "see you soon", "cya", "later", "laters", "farewell", "until next time", "take care", "so long", "catch you later", "bye bye", "bye, see you later", "see you later, bye" },
				phrases = { "Safe hunting.", "Good trail to you.", "See you on the trail.", "Keep downwind.", "Watch your back out there.", "Catch you later.", "Take care of yourself.", "Keep your arrows dry.", "I'll be out in the brush if you need me.", "Mind the wolves.", "Bye. Don't let anything get the drop on you.", "Until next time, friend." },
			},
			greetingMorning = {
				mode = "replace",
				triggers = { "good morning", "good day", "morning", "gm", "mornin" },
				phrases = { "Morning. Tracks are fresh.", "Up with the birds, I see. Good morning.", "Morning. Dew's still on the grass.", "Good morning. Sleep well?", "Morning. Fire's still warm if you want it.", "Morning. Good light for hunting.", "Good morning. Game's up early today.", "Morning. Been out since first light." },
			},
			greetingEvening = {
				mode = "replace",
				triggers = { "good evening", "good afternoon", "evening", "afternoon" },
				phrases = { "Good evening. The prey comes out at dusk.", "Evening. Check your traps.", "Dusk's good hunting. You know it.", "Good evening. Pull up a log by the fire.", "Evening. Light's going, so watch your footing.", "Afternoon. Quiet out there today.", "Good afternoon. Found any sign?", "Evening. Supper's on the spit." },
			},
			greetingNight = {
				mode = "replace",
				triggers = { "good night", "night", "gn", "nighty night", "sleep well", "sweet dreams" },
				phrases = { "Good night. The camp is yours to watch.", "Rest up. We track at dawn.", "Bank the fire, mind the dark.", "Night. Keep one ear open.", "Good night. Don't let the wolves find you.", "Sleep well. I'll take first watch.", "Night. See you at first light.", "Good night. Keep your bow close." },
			},
			whatNews = {
				mode = "replace",
				triggers = { "what news", "what tidings", "how fare you" },
				phrases = { "What's the sign.", "Spotted something.", "What do you track.", "What's the quarry." },
			},
			smalltalk = {
				mode = "replace",
				triggers = { "how are you", "how are you today", "how are you doing", "how's it going", "how is it going", "hows it going", "what's up", "what is up", "whats up", "sup" },
				phrases = { "Tracking well, and you.", "On the trail, steady.", "Fit and sharp-eyed.", "Good hunt lately.", "Steady on the trail, and yourself." },
			},
			niceMeet = {
				mode = "replace",
				triggers = { "nice to meet you", "pleased to meet you" },
				phrases = { "Good to cross trails.", "Well met on the hunt.", "Glad to run with you.", "Welcome to the hunt.", "Well met, trail companion." },
			},
			agreement = {
				mode = "replace",
				triggers = { "yes", "yeah", "yep", "yup", "aye", "ok", "okay", "alright", "all right", "very well", "indeed", "sure", "ya", "yea", "k", "sounds good", "will do", "fine by me", "got it", "right then" },
				phrases = { "Yep, friend.", "Aye.", "Sure thing.", "Sounds good.", "Will do.", "You bet.", "Fine by me.", "Right.", "Got it.", "Yeah, okay.", "Works for me.", "That'll do." },
			},
			ofcourse = {
				mode = "replace",
				triggers = { "of course" },
				phrases = { "Of course.", "Sure." },
			},
			agree = {
				mode = "replace",
				triggers = { "agreed", "agree", "same", "i agree", "exactly", "true", "good point", "fair enough", "me too", "i think so too" },
				phrases = { "Agreed.", "Same here.", "Yep, same.", "Now that's true.", "Couldn't have said it better.", "You're right.", "That's how I see it too.", "Fair point.", "Can't argue with that.", "Hard to argue with that." },
			},
			disagreement = {
				mode = "replace",
				triggers = { "no", "nope", "nah", "never", "no way", "not happening", "i disagree", "disagree", "i dont think so", "i don't think so", "absolutely not", "hard pass" },
				phrases = { "Nope.", "No.", "Not happening.", "Don't see it that way.", "I'd say otherwise.", "Can't agree with that.", "No way.", "That's not how I read it.", "Doesn't sit right with me.", "Afraid not.", "Doesn't add up to me.", "I'll pass." },
			},
			maybe = {
				mode = "replace",
				triggers = { "maybe", "could be", "not sure", "not certain" },
				phrases = { "Maybe.", "Could be." },
			},
			really = {
				mode = "replace",
				triggers = { "really", "that so" },
				phrases = { "Really?", "That so?" },
			},
			wow = {
				mode = "replace",
				triggers = { "wow", "whoa", "woah", "omg", "by the spirits", "by the ancestors" },
				phrases = { "Well, would you look at that.", "Huh." },
			},
			damn = {
				mode = "replace",
				triggers = { "damn", "dammit", "curse it" },
				phrases = { "Bah.", "Blast." },
			},
			ohno = {
				mode = "replace",
				triggers = { "oh no", "alas", "that's not good", "that is not good", "thats not good" },
				phrases = { "Oh no.", "That's not good." },
			},
			warning = {
				mode = "replace",
				triggers = { "watch out", "look out", "careful", "danger", "incoming", "inc", "they approach" },
				phrases = { "Hold.", "Stop, quiet.", "Eyes open." },
			},
			go = {
				mode = "replace",
				triggers = { "go", "lets go", "let's go", "let us go", "lets move", "let's move", "let us move", "come on" },
				phrases = { "Let's move.", "Move up.", "Move out, quietly." },
			},
			battlecry = {
				mode = "replace",
				triggers = { "attack", "charge", "fight" },
				phrases = { "Loose!", "Take the shot!", "Sic 'em!" },
			},
			run = {
				mode = "replace",
				triggers = { "run", "fall back", "scatter" },
				phrases = { "Run!", "Fall back to the tree line!", "Scatter!" },
			},
			whatever = {
				mode = "replace",
				triggers = { "whatever", "dont care", "don't care", "do not care" },
				phrases = { "Whatever.", "Don't care." },
			},
			thanks = {
				mode = "replace",
				triggers = { "thanks", "thank you", "thx", "ty", "thankyou", "tysm", "tyvm", "thanks a lot", "thank you so much", "thanks so much", "many thanks", "thanks a ton", "cheers", "thank you very much", "thanks everyone", "thanks all", "thanks for the help", "thanks a lot for the help", "appreciate it", "much appreciated" },
				phrases = { "Thanks.", "Thanks, I owe you one.", "Appreciate it.", "Thanks, friend.", "Much appreciated.", "Thanks for the hand.", "Good of you. Thanks.", "Thanks, that saved me a trip.", "I owe you a pelt for that.", "Thanks. I'll cover you next time.", "Cheers.", "Thanks, you're a good partner on the trail." },
			},
			apology = {
				mode = "replace",
				triggers = { "sorry", "my bad", "my apologies", "apologies", "my fault", "sry", "mb", "sorry about that", "my mistake", "i'm sorry", "im sorry", "i am sorry", "so sorry", "sorry guys", "sorry everyone", "oops", "whoops", "sorry, my bad" },
				phrases = { "Sorry about that.", "My mistake.", "That one's on me.", "Sorry, my bad.", "My fault. Won't happen again.", "Sorry. Lost my head there.", "Sorry, I misjudged that.", "I messed up. Sorry.", "Sorry, that's on me.", "Oops. My bad.", "Sorry, I fumbled that one.", "Sorry. I'll do better." },
			},
			wait = {
				mode = "replace",
				triggers = { "wait", "hold on", "hold up", "one sec", "give me a sec" },
				phrases = { "Wait.", "Hold up.", "Hold on a sec." },
			},
			brb = {
				mode = "replace",
				triggers = {
					"brb", "afk",
					"back shortly", "back in a moment", "back later", "back soon",
					"i will return shortly", "i will return later", "i will return soon",
				},
				phrases = { "Back shortly, checking the traps.", "A moment, back soon.", "Stepping into the brush a moment." },
			},
			resources = {
				mode = "replace",
				triggers = { "low on mana", "oom", "no mana", "out of mana", "running low" },
				phrases = { "Running low.", "Need a breather, low on mana." },
			},
			heal = {
				mode = "replace",
				triggers = { "heal me", "need healing", "i'm hurt", "i am hurt" },
				phrases = { "Took a hit, heal me.", "Need patching up.", "I'm hurt, healer." },
			},
			readyCheck = {
				mode = "replace",
				triggers = { "im ready", "i am ready", "ready check" },
				phrases = { "Ready.", "Bow's ready.", "Locked on, ready." },
			},
			idk = {
				mode = "replace",
				triggers = { "idk", "i dont know", "i don't know", "i do not know", "dunno" },
				phrases = { "Couldn't tell you.", "No idea.", "Lost the trail on that one." },
			},
			lol = {
				mode = "replace",
				triggers = { "lol", "lmao", "haha", "hahaha", "rofl" },
				phrases = { "Heh.", "Ha.", "*chuckles*" },
			},
			wp = {
				mode = "replace",
				triggers = { "wp", "well played", "good game", "gg", "well done", "well fought", "good job", "nice work", "good work" },
				phrases = { "Good hunting.", "Clean kill.", "Well shot.", "Nice work out there.", "That went well.", "Well played.", "Good fight.", "Couldn't have done it better.", "That's how it's done.", "Solid work, all of you.", "Good hunt, everyone.", "Fine work." },
			},
			congrats = {
				mode = "replace",
				triggers = { "gz", "gratz", "grats", "congrats", "congratz", "congratulations", "congratulations on the win", "gz on the win", "nice one", "well earned" },
				phrases = { "Congratulations, friend.", "Nice one, congrats.", "Well earned. Congrats.", "Gz, that was a fine piece of work.", "Congrats, you earned it.", "Hell of a result. Congrats.", "Good on you. Congratulations.", "Congrats. That's no small thing.", "Gz, friend.", "Now that's worth a toast. Congrats.", "Congrats. You've earned a night by the fire.", "Heh, congrats. First round's on you." },
			},
			nice = {
				mode = "replace",
				triggers = { "nice", "nice shot", "good shot" },
				phrases = { "Nice shot.", "Good hunting.", "Clean.", "Not bad." },
			},
			where = {
				mode = "replace",
				triggers = { "where", "where are you", "where is everyone", "where'd everyone go", "wheres everyone" },
				phrases = { "Where are you?", "Where'd everyone go?" },
			},
			follow = {
				mode = "replace",
				triggers = { "follow me", "follow", "this way" },
				phrases = { "Follow me.", "Stay on my tracks.", "This way." },
			},
			omw = {
				mode = "replace",
				triggers = { "omw", "on my way" },
				phrases = { "On my way.", "Tracking to you." },
			},
			wb = {
				mode = "replace",
				triggers = { "wb", "welcome back" },
				phrases = { "Welcome back, friend.", "Good, you're back.", "There you are.", "Back already? Good.", "Took your time. Glad you're back." },
			},
			welcome = {
				mode = "replace",
				triggers = { "welcome", "np", "no problem", "no trouble", "you are welcome", "you're welcome", "youre welcome", "yw", "anytime", "any time", "my pleasure", "dont mention it", "don't mention it", "no worries", "glad to help", "happy to help" },
				phrases = { "You're welcome.", "Any time.", "No trouble.", "Glad to help.", "Don't mention it.", "That's what partners do.", "Happy to lend a hand.", "Anytime, friend.", "No problem at all.", "I've got your back out here.", "It was nothing.", "Any time. Happy to help." },
			},
			goodluck = {
				mode = "replace",
				triggers = { "good luck", "goodluck", "good fortune", "gl", "gl hf", "good luck everyone", "good luck all", "good luck guys", "good luck to you", "best of luck", "good luck out there" },
				phrases = { "Good hunting.", "Good luck out there.", "Good luck. Shoot straight.", "Luck to you.", "Keep your head down, and good luck.", "Hope the wind's with you.", "May the trail be kind.", "Best of luck. Watch your back.", "Shoot straight and come back in one piece.", "Luck to you. You'll need it.", "Go get 'em, and good luck." },
			},
			gtg = {
				mode = "replace",
				triggers = { "gtg", "got to go", "gotta go" },
				phrases = { "Gotta go.", "Trail's calling, I'm off." },
			},
			why = {
				mode = "replace",
				triggers = { "why", "why's that", "whys that", "what for" },
				phrases = { "Why?", "Why's that?", "What for?" },
			},
			what = {
				mode = "replace",
				triggers = { "what", "what now" },
				phrases = { "What?", "What'd you spot?", "What now?" },
			},
			howlong = {
				mode = "replace",
				triggers = { "how long", "how much longer" },
				phrases = { "How long?", "How long do we wait in the brush?" },
			},
			who = {
				mode = "replace",
				triggers = { "who", "who's that", "who is that", "whos that", "who's out there", "who is out there" },
				phrases = { "Who's that?", "Who's out there?" },
			},
			anyone = {
				mode = "replace",
				triggers = { "anyone", "anyone out there", "anyone there" },
				phrases = { "Anyone out there?", "Anyone?" },
			},
			careful = {
				mode = "replace",
				triggers = { "behind", "behind you" },
				phrases = { "Behind you." },
			},
			annoyed = {
				mode = "prefix",
				triggers = { "ugh", "argh", "grr", "bah" },
				phrases = { "Bah, " },
			},
			-- No stock opener/closer wrappers: the voice comes from word choice. Only a rare
			-- hunter's call on shouted combat lines.
			exclaimTail = {
				mode = "suffix",
				sentenceTypes = { exclamation = true },
				requiresCombatVerb = true,
				combatPattern = "fight",
				phrases = { "Loose!", "Mark your target!", "Steady, and loose!" },
			},
		},
	},

	hooks = {
		addressForTarget = {
			female = { brother = "sister" },
			male = { sister = "brother" },
		},
	},
})
