-- Travel form for skyborne elves: a chicken. The voice is pun- and word-swap driven: egg and bird
-- puns ("egg-cellent", "yolking", "hatch a plan"), coop vocabulary, flock/hen/rooster for people.
-- Normal: puns and swaps and the odd stutter. Thick: more stutters, panicky clucks and rare flourishes.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  yes = { "egg-xactly", "yes, good egg", "yes, indeed" },
  no = { "no, not a feather", "no, not a chance", "no, I'd rather not hatch that" },
  ok = { "egg-kay", "sunny side up", "fine by me, hen" },
  nice = { "egg-cellent", "nicely done, good egg", "sunny side up" },
  laugh = { "I'm cracking up", "that's a real crack-up", "I'm egg-static" },
  careful = { "careful, walk on eggshells", "careful, mind the eggs", "watch your tail feathers" },
  behind = { "behind you, hen", "behind you, mind your tail feathers" },
  heal = { "preen my feathers", "a little preening, please", "tend my feathers" },
  mana = { "my nest is empty of mana", "mana's low, hen" },
  back = { "back in the nest", "back at the coop" },
  brb = { "back before the eggs hatch", "off to roost, back soon", "back soon, keep the nest warm" },
  afk = { "off the nest a moment", "away from the coop a moment", "gone to roost a moment" },
  wp = { "well hatched", "egg-cellent work", "well done, good egg" },
  yw = { "anytime, hen", "you're welcome, good egg", "no flap at all" },
  idk = { "no egg-dea", "I haven't an egg-dea", "no egg-dea, hen" },
  agree = { "egg-xactly", "same here, flockmate", "couldn't agree more, good egg" },
  maybe = { "maybe, maybe not", "we'll see what hatches", "perhaps, hen" },
  ofcourse = { "egg-xactly", "of course, good egg", "naturally, hen" },
  noway = { "no way, not a chance", "no way, not a feather of it" },
  really = { "really, hen?", "truly? no yolk?" },
  wow = { "holy hen", "egg-straordinary", "well, I'll be a plucked hen" },
  damn = { "fowl", "what a fowl turn", "egg on my face" },
  ohno = { "oh no, we're scrambled", "oh no, the sky is falling" },
  stop = { "stop right there, hen", "hold your wings", "hold it right there" },
  go = { "let's flock along", "off we flock", "let's waddle" },
  attack = { "peck them", "let's peck them to bits", "scramble them" },
  run = { "flap away", "scatter, flap away", "flap, flap away" },
  whatever = { "whatever, hen", "whatever floats your egg" },
  friend = { "friend", "flockmate", "hen", "good egg" },
  friends = { "friends", "flockmates", "the flock" },
  please = { "please, hen", "pretty please", "if you would, flockmate" },
  wait = { "hold your hens", "perch a moment", "hold your feathers" },
  help = { "help a hen out", "lend a wing here", "I'm in a flap, help" },
  ready = { "ready to hatch", "ready to fly the coop", "fully fledged and ready" },
  where = { "where are you, hen?", "where's the flock?" },
  follow = { "follow me, flock", "follow the leader, hen" },
  omw = { "winging it over", "on my way, flapping fast" },
  inc = { "incoming, take cover", "incoming, scatter" },
  sorry = { "I laid an egg there, sorry", "egg-scuse me", "my apologies, I laid an egg" },
  congrats = { "egg-cellent work", "cluck, well done", "a golden egg for you", "bawk, congratulations", "good scratching, flockmate" },
  disagree = { "bawk, no", "i disagree, cluck", "not so, flockmate", "this hen disagrees" },
  wb = { "welcome back to the roost", "welcome back, hen" },
  welcome = { "welcome to the coop", "welcome, flockmate" },
  thanks = { "you're a good egg, thanks", "egg-stra thanks", "thanks a whole clutch", "much obliged, flockmate" },
  goodluck = { "egg-cellent luck", "may your eggs hatch", "good luck, hen" },
  gtg = { "got to fly the coop", "off to roost, got to go", "got to fly" },
  fight = { "time for a scrap", "peck them", "let's rumble in the coop" },
  why = { "why, though?", "why on earth, hen?" },
  what = { "what's that, hen?", "what now, hen?" },
  howlong = { "how long, hen?", "how long until it hatches?" },
  who = { "who's that?", "who goes there, hen?" },
  anyone = { "anyone in the coop?", "anybody here, flock?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "hello", "hullo", "howdy", "cock-a-doodle-doo" }
local greetBye = { "off to roost", "fly safe", "see you at dawn", "good roosting", "until we flock again" }
local greetMorning, greetEvening, greetNight = { "rise and shine, early bird", "good morning, early bird", "the dawn is cracking" }, { "good roosting soon", "the coop's calling" }, { "good roosting", "sleep tight, hen", "good night, feathered friend" }
local greetWhatNews = { "what's hatching", "what's the flap", "what's the latest in the coop" }
local rules = E.Everyday(everyday, {
  { "you all", { "all of you", "the whole flock" } }, -- yall / y'all / you guys arrive here as "you all"
  { "hello there", greetHello }, { "hello", greetHello }, { "hi there", greetHello }, { "hi", greetHello }, { "hiya", greetHello }, { "hey there", greetHello }, { "hey", greetHello }, { "howdy", greetHello }, { "yo", greetHello }, { "greetings", greetHello }, { "hail", greetHello }, { "ho", greetHello }, { "well met", greetHello },
  { "goodbye", greetBye }, { "bye", greetBye }, { "farewell", greetBye }, { "see you later", greetBye }, { "see you", greetBye }, { "until next time", greetBye }, { "cya", greetBye },
  { "good morning", greetMorning }, { "good day", greetMorning }, { "good evening", greetEvening }, { "good afternoon", greetEvening }, { "good night", greetNight },
  { "what news", greetWhatNews }, { "how fare you", greetWhatNews },
  { "how are you", { "how's the roost treating you", "how are those feathers", "how's life in the coop" } },
  { "how are you today", { "how's the roost treating you today", "how are those feathers today", "how's life in the coop today" } },
  { "how are you doing", { "how's the roost treating you", "how are those feathers", "how's life in the coop" } },
  { "how's it going", { "how's the roost treating you", "how's life in the coop", "how's the flock" } },
  { "what's up", { "what's hatching", "what's the flap", "what's cracking" } },
  { "what is up", { "what's hatching", "what's the flap", "what's cracking" } },
  { "nice to meet you", { "a new beak in the coop, welcome", "pleased to meet you, new feathers", "welcome to the flock" } },
  { "pleased to meet you", { "a new beak in the coop, welcome", "pleased to meet you, new feathers", "welcome to the flock" } },
  -- the egg-prefix puns ("ex" words), thinned with the plain word so a long message stays readable
  { "exactly", { "egg-xactly", "egg-xactly", "exactly" } }, { "expert", { "egg-spert", "egg-spert", "expert" } },
  { "experts", { "egg-sperts", "experts" } }, { "extra", { "egg-stra", "egg-stra", "extra" } },
  { "example", { "egg-xample", "example" } }, { "except", { "egg-xcept", "except" } },
  { "exit", { "egg-xit", "exit" } }, { "explore", { "egg-xplore", "explore" } },
  { "exploring", { "egg-xploring", "exploring" } }, { "expect", { "egg-xpect", "expect" } },
  { "expected", { "egg-xpected", "expected" } }, { "explain", { "egg-xplain", "explain" } },
  { "excited", { "egg-cited", "excited" } }, { "exciting", { "egg-citing", "exciting" } },
  { "excuse me", { "egg-scuse me", "excuse me" } }, { "excuse", { "egg-scuse", "excuse" } },
  { "examine", { "egg-xamine", "examine" } }, { "experience", { "egg-sperience", "experience" } },
  { "exhausted", { "egg-hausted", "exhausted" } }, { "hilarious", { "egg-silarating", "hilarious" } },
  { "idea", "egg-dea" }, { "good idea", "egg-cellent idea" }, { "great idea", "egg-cellent idea" },
  { "a good idea", "an egg-cellent idea" }, { "a great idea", "an egg-cellent idea" }, { "a bad idea", "a fowl idea" }, { "bad idea", "fowl idea" },
  { "an idea", "an egg-dea" },
  -- jokes and idioms
  { "what are you joking about", { "what are you yolking about", "what are you yolking about", "what's the yolk" } },
  { "joking", "yolking" }, { "joke", "yolk" }, { "jokes", "yolks" }, { "kidding", "yolking" }, { "just kidding", "just yolking" },
  { "make a plan", "hatch a plan" }, { "making a plan", "hatching a plan" }, { "come up with a plan", "hatch a plan" },
  { "laughed", "cracked up" }, { "laughing", "cracking up" }, { "laugh", "crack up" }, { "laughs", "cracks up" },
  { "be careful", { "walk on eggshells", "tread on eggshells" } },
  { "do not assume", "do not count your chickens" }, { "do not count on it", "do not count your chickens" },
  { "improvise", "wing it" }, { "improvising", "winging it" }, { "improvised", "winged it" },
  { "foul", "fowl" }, { "foul play", "fowl play" },
  { "trapped", "cooped up" }, { "locked up", "cooped up" }, { "imprisoned", "cooped up" }, { "prison", "coop" }, { "jail", "coop" },
  { "hierarchy", "pecking order" }, { "chain of command", "pecking order" }, { "rank", "pecking order" },
  { "freedom", "free-range living" }, { "free time", "free-range time" },
  { "give up", "chicken out" }, { "gave up", "chickened out" }, { "giving up", "chickening out" }, { "back out", "chicken out" }, { "backed out", "chickened out" },
  { "coward", "chicken" }, { "cowards", "chickens" }, { "cowardly", "chicken-hearted" },
  { "run away", "flap away" }, { "ran away", "flapped away" }, { "running away", "flapping away" }, { "flee", "flap away" }, { "fled", "flapped away" }, { "fleeing", "flapping away" }, { "escape", "flap free" }, { "escaped", "flapped free" },
  { "retreat", "flap back" },
  { "confused", "scrambled" }, { "mixed up", "scrambled" }, { "messed up", "scrambled" }, { "chaos", "a scramble" },
  { "easy", "over easy" }, { "easily", "over easy" }, { "an easy", "an over-easy" }, { "a easy", "an over-easy" },
  { "happy", "sunny-side-up" }, { "glad", "sunny-side-up" }, { "cheerful", "sunny-side-up" },
  { "tough", "hard-boiled" }, { "lazy", { "lay-zy", "lazy" } }, { "shocked", "shell-shocked" },
  { "nutshell", "eggshell" }, { "savings", "nest egg" }, { "treasure", "nest egg" }, { "fortune", "nest egg" }, { "wealth", "nest egg" },
  { "broken", "cracked" }, { "encourage", "egg on" }, { "encouraged", "egged on" },
  { "hold on", "hold your hens" }, { "wait a moment", "hold your hens a moment" }, { "wait a minute", "hold your hens a minute" },
  { "morning person", "early bird" }, { "woke up early", "woke up like an early bird" }, { "up early", "up with the early birds" },
  { "shut up", "shut your beak" }, { "mouth", "beak" }, { "nose", "beak" }, { "mouths", "beaks" },
  { "hands", "wings" }, { "give me a hand", "lend me a wing" }, { "lend a hand", "lend a wing" }, { "a hand", "a wing" },
  { "hair", "feathers" }, { "feet", "talons" }, { "foot", "talon" },
  { "the help", "the helping wing" }, { "your help", "your helping wing" }, { "my help", "my helping wing" }, { "need help", "need a helping wing" }, { "some help", "a helping wing" },
  -- thanks, by word swap and phrasing
  { "thank you so much", { "thanks a whole clutch", "egg-stra thanks", "thank you a whole clutch" } },
  { "thanks so much", { "thanks a whole clutch", "egg-stra thanks" } }, { "thanks a lot", { "thanks a whole clutch", "egg-stra thanks" } },
  { "thank you for", { "you're a good egg for", "egg-stra thanks for", "much obliged for", "thank you for" } },
  { "thanks for", { "you're a good egg for", "egg-stra thanks for", "thanks a bunch for", "thanks for" } },
  { "thank you", { "thank you, good egg", "egg-stra thanks", "much obliged" } },
  { "thanks", { "egg-stra thanks", "thanks, good egg", "thanks a bunch" } },
  { "many thanks", { "egg-stra thanks", "a clutch of thanks" } }, { "grateful", "egg-stra grateful" },
  { "no problem", "no flap" }, { "good luck", "good scratching" },
  -- mistakes
  { "sorry", { "egg-scuse me", "I laid an egg there" } }, { "my apologies", { "my apologies, I laid an egg", "egg-scuse me", "my apologies, hen" } },
  { "oops", { "I laid an egg", "egg on my face" } }, { "mistake", "fowl-up" }, { "my bad", "fowl-up" }, { "my fault", "my fowl-up" },
  { "wow", { "holy hen", "wow" } },
  { "good morning", greetMorning }, { "morning", "dawn" }, { "tomorrow", "at the next dawn" },
  { "night", "roosting time" }, { "wake up", "rise and crow" }, { "early", "at dawn" },
  { "go home", "head back to the coop" }, { "went home", "headed back to the coop" }, { "going home", "heading back to the coop" }, { "come home", "come back to the coop" }, { "came home", "came back to the coop" }, { "get home", "get back to the coop" }, { "head home", "head back to the coop" }, { "back home", "back at the coop" }, { "at home", "at the coop" },
  { "let us rest", "let us roost" }, { "let's rest", "let's roost" }, { "should rest", "should roost" }, { "to rest", "to roost" }, { "need to rest", "need to roost" }, { "camp", "roost" },
  { "not ready", "not fully fledged" }, { "not prepared", "not fully fledged" }, { "am ready", "am fully fledged" }, { "are ready", "are fully fledged" },
  { "going to", "going to" }, { "go", { "waddle", "go" } }, { "goes", { "waddles", "goes" } }, { "went", { "waddled", "went" } }, { "going", { "waddling", "going" } },
  { "come here", "flock over here" }, { "come on", "flap along" },
  { "talk", { "cluck", "talk" } }, { "talking", { "clucking", "talking" } }, { "talked", { "clucked", "talked" } }, { "chat", "cluck" }, { "chatting", "clucking" },
  { "shout", "squawk" }, { "shouts", "squawks" }, { "shouted", "squawked" }, { "shouting", "squawking" },
  { "yell", "squawk" }, { "yelled", "squawked" }, { "yelling", "squawking" }, { "scream", "squawk" }, { "screamed", "squawked" }, { "screaming", "squawking" },
  { "brag", "crow" }, { "bragging", "crowing" }, { "boast", "crow" }, { "boasting", "crowing" },
  { "hit", "peck" }, { "hits", "pecks" }, { "hitting", "pecking" }, { "strike", "peck" }, { "strikes", "pecks" },
  { "attack", "peck" }, { "attacks", "pecks" }, { "attacked", "pecked" }, { "attacking", "pecking" }, { "an attack", "a peck" },
  { "kill", "peck" }, { "kills", "pecks" }, { "killed", "pecked" }, { "killing", "pecking" },
  { "slay", "scramble" }, { "slain", "scrambled" }, { "defeat", "scramble" }, { "defeated", "scrambled" }, { "destroy", "scramble" }, { "destroyed", "scrambled" },
  { "almost dead", "almost cooked" }, { "nearly dead", "nearly cooked" }, { "am dead", "am cooked" }, { "is dead", "is cooked" }, { "are dead", "are cooked" },
  { "will die", "will fall" }, { "would die", "would fall" }, { "to die", "to fall" }, { "not die", "not fall" },
  { "wait", { "perch", "wait" } }, { "waiting", { "perching", "waiting" } }, { "waited", { "perched", "waited" } },
  { "bring", "fetch" }, { "brings", "fetches" }, { "brought", "fetched" }, { "bringing", "fetching" },
  { "buddy", { "hen", "flockmate" } }, { "pal", { "hen", "flockmate" } }, { "mate", { "hen", "flockmate" } }, { "dude", "flockmate" }, { "bro", "flockmate" }, { "lady", "hen" }, { "ladies", "hens" }, { "madam", "hen" },
  { "party", "flock" }, { "guild", "flock" }, { "team", "flock" }, { "crew", "flock" }, { "captain", "head rooster" }, { "chief", "head rooster" },
  { "town", "barnyard" }, { "village", "farmyard" }, { "city", "big barnyard" },
  { "weapon", "spur" }, { "weapons", "spurs" }, { "battle", "scrap" }, { "battles", "scraps" },
  { "tavern", "henhouse" }, { "ale", "barley brew" }, { "an ale", "a barley brew" }, { "beer", "barley brew" },
  { "foe", "fox" }, { "foes", "foxes" },
  -- the world, as a chicken sees it
  { "friend", { "flockmate", "hen", "feathered friend" } }, { "friends", { "flockmates", "hens", "feathered friends" } }, { "everyone", "the whole flock" }, { "people", "birds" },
  { "guys", "flock" }, { "group", "flock" }, { "band", "flock" },
  { "food", { "grain", "feed" } }, { "drink", "sip" }, { "hungry", "peckish" },
  { "gold coin", "grain" }, { "gold coins", { "grain", "seeds" } }, { "why not", "why not" },
  { "grain coin", "grain" }, { "gold", "grain" }, { "coin", "grain" }, { "coins", { "grain", "seeds" } }, { "money", { "birdseed", "grain" } },
  { "good", { "egg-cellent", "good" } }, { "great", { "egg-cellent", "great" } }, { "perfect", "egg-cellent" }, { "excellent", "egg-cellent" },
  { "mighty", "egg-cellent" }, { "bad", "fowl" }, { "terrible", "fowl" }, { "awful", "fowl" }, { "worst", "fowlest" },
  { "run", "scurry" }, { "jump", "hop" }, { "hurry", "flap along" },
  { "scared", "in a flap" }, { "afraid", "in a flap" }, { "nervous", "in a flap" }, { "angry", "ruffled" },
  { "mad", "ruffled" }, { "crazy", "scatterbrained" }, { "stupid", "bird-brained" }, { "foolish", "bird-brained" },
  { "idiot", "bird-brain" }, { "enemy", "fox" }, { "enemies", "foxes" }, { "danger", "hawk overhead" },
  { "dangerous", "hawk-infested" }, { "fight", "scrap" }, { "fighting", "scrapping" }, { "fights", "scraps" }, { "fought", "scrapped" }, { "well fought", "well pecked" },
  { "snake", "slithering fox" }, { "wolf", "big fox" }, { "barn", "big coop" },
  { "farmer", "hand that feeds" }, { "worm", "treat" },
  { "home", "coop" }, { "house", "coop" }, { "hut", "coop" }, { "bed", "nest" }, { "sleep", "roost" },
  { "tired", "ready to roost" }, { "weary bones", "tired bones" }, { "weary", "ready to roost" },
  { "mom", "mother hen" }, { "dad", "rooster" }, { "boss", "rooster" }, { "leader", "rooster" },
  { "kids", "chicks" }, { "kid", "chick" }, { "baby", "chick" }, { "children", "chicks" },
  { "younglings", "chicks" }, { "youngling", "chick" }, { "girl", "hen" }, { "woman", "hen" },
  { "man", "rooster" }, { "boy", "young rooster" }, { "fly", "flutter" },
  -- jumpy hedging
  { "i think", "if my feathers are right" }, { "i guess", "if I had to guess" },
  { "maybe", "perhaps" }, { "i'm not sure", "I can't say for certain" }, { "i am not sure", "I cannot say for certain" },
  -- "a"/"an" fixed together with the swapped word
  { "a good", { "an egg-cellent", "a good" } }, { "a great", { "an egg-cellent", "a great" } }, { "a perfect", "an egg-cellent" }, { "a mighty", "an egg-cellent" },
  { "a excellent", "an egg-cellent" }, { "an excellent", "an egg-cellent" }, { "an idiot", "a bird-brain" }, { "an enemy", "a fox" },
  { "an angry", "a ruffled" }, { "an awful", "a fowl" }, { "an wrathful", "a ruffled" }, { "a wrathful", "a ruffled" },
  { "a eat", "a peck" }, { "an fool", "a bird-brain" },
  -- Lexicon pre-renames restored or punned (loot/tank/boss/bird/horse arrive as spoils/shield-bearer/champion/fowl/steed; angry as wrathful)
  { "the spoils", "the worms" }, { "my spoils", "my worms" }, { "your spoils", "your worms" }, { "all the spoils", "all the worms" }, { "spoils", "loot" },
  { "shield-bearer the", "tank the" }, { "shield-bearer", "tank" }, { "shield-bearers", "tanks" },
  { "champion", { "rooster", "head rooster" } }, { "champions", "roosters" },
  { "greetings there", greetHello }, { "hail there", greetHello }, { "ho there", greetHello }, { "fowl", { "bird", "feathered friend" } }, { "steed", "horse" }, { "wrathful", "ruffled" },
})

-- Expansion: verb idioms with controlled contexts, nouns and adjectives, appended as plain phrase rules.
local function add(from, to) rules[#rules + 1] = { from, to } end
local pronouns = { "me", "you", "us", "him", "her", "them" }
for _, p in ipairs(pronouns) do
  add("help " .. p, "lend " .. p .. " a wing"); add("helped " .. p, "lent " .. p .. " a wing"); add("helping " .. p, "lending " .. p .. " a wing")
  add("ask " .. p, "cluck at " .. p); add("asked " .. p, "clucked at " .. p)
  add("leave " .. p, "fly away from " .. p); add("left " .. p, "flew away from " .. p)
  add("make " .. p, "make " .. p); add("made " .. p, "made " .. p); add("making " .. p, "making " .. p)
  add("watch " .. p, "keep a beady eye on " .. p); add("watching " .. p, "keeping a beady eye on " .. p)
  add("meet " .. p, "flock with " .. p); add("see " .. p, "spot " .. p); add("saw " .. p, "spotted " .. p); add("seen " .. p, "spotted " .. p)
end
for _, d in ipairs({ "the", "a", "my", "your", "our", "his", "her", "their" }) do
  add("help " .. d, "lend a wing to " .. d); add("helped " .. d, "lent a wing to " .. d); add("helping " .. d, "lending a wing to " .. d)
  add("leave " .. d, "fly away from " .. d); add("left " .. d, "flew away from " .. d)
  add("watch " .. d, "keep a beady eye on " .. d); add("watching " .. d, "keeping a beady eye on " .. d)
  add("ask " .. d, "cluck at " .. d); add("asked " .. d, "clucked at " .. d)
  add("see " .. d, "spot " .. d); add("saw " .. d, "spotted " .. d); add("seen " .. d, "spotted " .. d)
end
add("see an", "spot an"); add("saw an", "spotted an"); add("seen an", "spotted an")
-- make/take/want stay phrase-level so causative and fixed uses ("make me laugh", "make sure") are kept.
add("make", "hatch"); add("makes", "hatches"); add("made", "hatched"); add("making", "hatching")
for _, p in ipairs({ "sure", "it", "of", "up", "out", "sense", "way", "do", "for", "from", "that", "this", "everyone" }) do
  add("make " .. p, "make " .. p); add("made " .. p, "made " .. p); add("making " .. p, "making " .. p)
end
add("take", "snatch"); add("takes", "snatches"); add("took", "snatched"); add("taking", "snatching"); add("taken", "snatched")
add("take care of", "look after"); add("take care", "mind your tail feathers"); add("take a break", "take a roost"); add("take a rest", "take a roost")
add("take a seat", "take a perch"); add("take it easy", "take it over easy"); add("take a look", "take a peek"); add("take off", "take wing")
add("take out", "peck out"); add("take down", "peck down"); add("take turns", "take turns"); add("take damage", "take damage")
add("take it", "take it"); add("take this", "take this"); add("take that", "take that"); add("take me", "take me"); add("take you", "take you")
add("take us", "take us"); add("take them", "take them"); add("take him", "take him"); add("take her", "take her"); add("take place", "take place")
add("want", "crave"); add("wants", "craves"); add("wanted", "craved"); add("wanting", "craving")
add("want to", "want to"); add("wants to", "wants to"); add("wanted to", "wanted to"); add("wanting to", "wanting to"); add("want it", "want it")
add("come up with", "hatch"); add("tell the truth", "cluck the truth"); add("told the truth", "clucked the truth")
add("join up", "flock together"); add("join in", "flock in"); add("joined up", "flocked together"); add("meet up", "flock together"); add("met up", "flocked together")
add("meet at", "flock at"); add("meet in", "flock in"); add("meet here", "flock here"); add("meet there", "flock there")
add("ask for", "cluck for"); add("asked for", "clucked for"); add("ask if", "cluck if"); add("asked if", "clucked if")
add("ask about", "cluck about"); add("asked about", "clucked about"); add("ask a question", "cluck a question"); add("ask questions", "cluck questions")
add("help with", "lend a wing with"); add("help out", "lend a wing"); add("helped out", "lent a wing")
add("leave early", "fly off early"); add("leave now", "fly off now"); add("leave soon", "fly off soon"); add("leave here", "fly off from here")
add("look at", "peer at"); add("looks at", "peers at"); add("looked at", "peered at"); add("looking at", "peering at")
add("look for", "scratch around for"); add("looks for", "scratches around for"); add("looked for", "scratched around for"); add("looking for", "scratching around for")
add("look out for", "keep a beady eye out for"); add("look out", "mind the hawks"); add("watch out for", "keep a beady eye out for"); add("watch out", "mind the hawks")
add("watch your back", "watch your tail feathers"); add("watch out", "mind the hawks")
add("ran", "scurried"); add("runs", "scurries"); add("running", "scurrying"); add("hurry up", "flap along"); add("hurried", "flapped along"); add("hurrying", "flapping along")
add("call forth", "hatch"); add("stop", "stop"); add("slow down", "ease off the flapping")
add("will die", "will fall")
-- nouns
add("player", "flockmate"); add("players", "flockmates"); add("person", "feathered soul"); add("men", "roosters"); add("women", "hens")
add("gentleman", "rooster"); add("king", "king rooster"); add("kings", "king roosters"); add("queen", "queen hen"); add("queens", "queen hens")
add("groups", "flocks"); add("parties", "flocks"); add("warband", "flock"); add("warbands", "flocks")
add("healer", "nurse hen"); add("healers", "nurse hens"); add("mender", "nurse hen"); add("menders", "nurse hens")
add("sword", "spur-blade"); add("swords", "spur-blades"); add("armor", "plumage"); add("armour", "plumage"); add("an armor", "a plumage"); add("an armour", "a plumage")
add("road", "dirt path"); add("roads", "dirt paths"); add("companion", "pet chick"); add("companions", "pet chicks")
add("task", "worm hunt"); add("tasks", "worm hunts"); add("an old man", "an old rooster"); add("old man", "old rooster"); add("old woman", "old hen")
add("day", "daybreak"); add("days", "daybreaks")
-- adjectives and smalltalk
add("big", "plump"); add("bigger", "plumper"); add("biggest", "plumpest"); add("small", "chick-sized"); add("tiny", "chick-sized")
add("strong", "hard-shelled"); add("stronger", "harder-shelled"); add("strongest", "hardest-shelled")
add("weak", "soft-shelled"); add("weaker", "softer-shelled"); add("weakest", "softest-shelled")
add("fast", "quick-winged"); add("faster", "quicker-winged"); add("new", "fresh-hatched")
add("was dead", "was cooked"); add("were dead", "were cooked"); add("be dead", "be cooked"); add("looks dead", "looks cooked")
add("great spirits", { "holy hen", "great spirits" })
add("if you would", { "pretty please", "if you would" }); add("if you would like", "if you would like")
-- heavy-only extras
add("together", { light = "together", heavy = "as a flock" }); add("everything", { light = "everything", heavy = "the whole nest" })
add("quickly", { light = "quickly", heavy = "at a flap" }); add("soon", { light = "soon", heavy = "before the eggs hatch" })
add("let's", { light = "let's", heavy = "let's flock and" }); add("alone", { light = "alone", heavy = "out of the flock" })
add("everybody", { light = "everybody", heavy = "the whole flock" }); add("someone", { light = "someone", heavy = "some feathered soul" })
add("reward", { light = "reward", heavy = "nest egg" }); add("chest", { light = "chest", heavy = "nest box" })
add("pack", { light = "pack", heavy = "flock" }); add("stuck", { light = "stuck", heavy = "cooped up" })
add("kicked", { light = "kicked", heavy = "pecked out" }); add("thief", { light = "thief", heavy = "egg thief" })
add("tips", { light = "tips", heavy = "pecking tips" }); add("lost", { light = "lost", heavy = "far from the nest" })
add("cave", { light = "cave", heavy = "dark roost" }); add("mob", { light = "mob", heavy = "fox" }); add("mobs", { light = "mobs", heavy = "foxes" })
add("safe", { light = "safe", heavy = "safe in the roost" }); add("finished", { light = "finished", heavy = "hatched out" })

-- Sound words and the compounds above are never stuttered.
local sounds = {
  egg = true, cellent = true, xactly = true, spert = true, sperts = true, stra = true, xample = true, xcept = true, xit = true,
  xplore = true, xploring = true, xpect = true, xpected = true, xplain = true, cited = true, citing = true, scuse = true,
  xamine = true, sperience = true, hausted = true, silarating = true, dea = true, kay = true, static = true, straordinary = true,
  cluck = true, bawk = true, flap = true, fowl = true, yolk = true, yolking = true,
}

local function peck(chance)
  return function(w)
    if #w < 5 or sounds[w:lower()] or math.random() > chance then return nil end
    return w:sub(1, 1) .. "-" .. w:sub(1, 1):lower() .. w:sub(2)
  end
end

-- Rare, context-triggered flourishes only: a startle when danger is mentioned, a puffed chest when
-- something is celebrated. Each kind has a long cooldown so it never becomes a stock opener or closer.
local flourishes = {
  panic = { "*flaps nervously*", "*ruffles feathers*", "*glances at the sky*" },
  proud = { "*puffs out chest*", "*struts*" },
}
local clock = GetTime or os.time
local lastFlourish = -1000

local function flourishFor(s)
  if s:find("fox") or s:find("hawk") or s:find("scatter") or s:find("flap away") or s:find("flap back") then return flourishes.panic end
  if s:find("egg%-cellent") or s:find("sunny") or s:find("well pecked") or s:find("good egg") then return flourishes.proud end
end

-- Jumpy and egg-minded: questions get an anxious ask, suggestions a hatched plan.
local sentenceStyles = {
  question = { lead = { "tell me, hen," }, chance = 0.08 },
  suggestive = { lead = { "let's hatch a plan:", "I say we" }, chance = 0.08 },
}

local genderSwaps = {
  female = { rooster = "hen" },
  male = { hen = "rooster" },
}

ns.RegisterVoiceV2({
  meta = {
    id = "chicken",
    label = "Chicken (travel form)",
    kind = "form",
    raceTokens = {},
    allLower = true,
    levelOrder = { "light", "heavy" },
    -- Vocabulary swaps are the whole voice, so the density budget never trips.
    levels = { light = { densityCap = 1000 }, heavy = { densityCap = 1000 } },
  },

  morphology = {},

  semantics = {
    phrases = rules,
    verbs = {
      { root = "come", to = "flock", sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { s = "flocks", ing = "flocking", ed = "flocked" } },
      { root = "give", to = "pass", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "passes", ing = "passing", ed = "passed" } },
      { root = "say", to = "cluck", sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = "clucks", ing = "clucking", ed = "clucked" } },
      { root = "tell", to = "cluck to", obj = true, sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = "clucks to", ing = "clucking to", ed = "clucked to" } },
      { root = "stay", to = "roost", sourceForms = { s = "stays", ing = "staying", ed = "stayed" }, forms = { s = "roosts", ing = "roosting", ed = "roosted" } },
      { root = "follow", to = "waddle after", sourceForms = { s = "follows", ing = "following", ed = "followed" }, forms = { s = "waddles after", ing = "waddling after", ed = "waddled after" } },
      { root = "join", to = "flock to", obj = true, sourceForms = { s = "joins", ing = "joining", ed = "joined" }, forms = { s = "flocks to", ing = "flocking to", ed = "flocked to" } },
      { root = "buy", to = "purchase", obj = true, sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "purchases", ing = "purchasing", ed = "purchased" } },
      { root = "sell", to = "barter {obj} away", obj = true, sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "barters {obj} away", ing = "bartering {obj} away", ed = "bartered {obj} away" } },
      { root = "die", to = "fall", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "falls", ing = "falling", ed = "fell" } },
      { root = "start", to = "hatch", sourceForms = { s = "starts", ing = "starting", ed = "started" }, forms = { s = "hatches", ing = "hatching", ed = "hatched" } },
      { root = "protect", to = "mother-hen", sourceForms = { s = "protects", ing = "protecting", ed = "protected" }, forms = { s = "mother-hens", ing = "mother-henning", ed = "mother-henned" } },
      { root = "defend", to = "hold the roost for", obj = true, sourceForms = { s = "defends", ing = "defending", ed = "defended" }, forms = { s = "holds the roost for", ing = "holding the roost for", ed = "held the roost for" } },
      { root = "heal", to = "preen", sourceForms = { s = "heals", ing = "healing", ed = "healed" }, forms = { s = "preens", ing = "preening", ed = "preened" } },
      { root = "find", to = "spot", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "spots", ing = "spotting", ed = "spotted" } },
      { root = "eat", to = "peck at", obj = true, sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "pecks at", ing = "pecking at", ed = "pecked at" } },
    },
  },

  hooks = {
    postTranslate = function(text, level, ctx)
    local kind = E.SentenceType(text)
    local isThick = level == "heavy"
    local s = text
    -- allLower output is lowercased before the shield stash is restored; keep stashed words lowercase
    for i, v in ipairs(ctx.saved or {}) do
      if v:find("^%u[%a']*$") then ctx.saved[i] = v:lower() end
    end
    s = E.MapWords(s, peck(isThick and 0.3 or 0.07))
    s = s:gsub("grain grain", "grain")
    -- panicked clucks replace the odd comma when thick
    if isThick and ctx.extras then s = s:gsub(",%s", function() return math.random() < 0.08 and ", cluck, " or ", " end) end
    if ctx.extras then s = E.ApplySentenceStyle(s, kind, sentenceStyles) end
    s = E.Tidy(s)
    if ctx.extras then
      local now = clock()
      local pool = flourishFor(s)
      if pool and now - lastFlourish > (isThick and 45 or 120) and math.random() < (isThick and 0.25 or 0.08) then
        lastFlourish = now
        if not E.EndsWithMark(s) then s = s .. "." end
        s = s .. " " .. E.Pick(pool)
      end
    end
    return s
    end,
    addressForTarget = genderSwaps,
  },
})
