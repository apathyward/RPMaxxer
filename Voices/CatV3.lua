-- Cat form: sleek, curious, a little superior. Words are swapped for cat things (prey, sunbeams, shinies).
-- Light: haughty cat vocabulary. Heavy: also purrs, drags its s's and rolls its r's.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  yes = { "mrrp", "yes, mrrp", "fur sure" },
  no = { "hss", "mrow, no", "hiss, no" },
  ok = { "mrrp, fine", "okay, mrow", "purr-fectly fine" },
  nice = { "purrrr", "mrrow, nice", "purr-fect", "claw-some" },
  laugh = { "mrrp mrrp", "mrrp-rp-rp", "*chitters*" },
  careful = { "hss, careful", "watch out, mrow", "tread softly" },
  behind = { "*hisses* behind you", "hiss, behind you" },
  heal = { "mrrow, hurt, heal me", "lick my wounds", "mew, heal me" },
  mana = { "no mana, mrow", "mana low, mrow" },
  back = { "mrrp, back", "back on the prowl" },
  brb = { "back soon, mrow", "off for a nap, back soon" },
  afk = { "away a moment", "napping a moment" },
  wp = { "mrrow, well done", "good pounce", "purr-fect pounce" },
  yw = { "mrrp, welcome", "my pleasure, kit" },
  idk = { "mrow? don't know", "don't know, don't care" },
  agree = { "mrrp, same", "fur sure, same" },
  maybe = { "maybe, mrrp", "purr-haps" },
  ofcourse = { "mrrp, of course", "fur sure, of course" },
  noway = { "hss, no way", "hiss, never" },
  really = { "mrow? really?", "fur real?" },
  wow = { "mrrrrow", "claw-some" },
  damn = { "hss", "*hisses*", "hiss" },
  ohno = { "hss, oh no", "oh no, furballs" },
  stop = { "stop, hss", "hiss, stop" },
  go = { "pounce, let's go", "mrow, come along", "let's prowl" },
  attack = { "pounce", "claws out", "hiss, attack" },
  run = { "run, mrow", "bolt", "scatter" },
  whatever = { "mrow, whatever", "whatever, i am napping" },
  friend = { "friend", "kit", "furriend" },
  friends = { "friends", "kits", "the clowder" },
  please = { "mrrp, please", "pretty please, kit" },
  wait = { "mrow, wait", "hold on, kit" },
  help = { "help, mrow", "lend a paw" },
  ready = { "ready, mrrp", "claws ready" },
  where = { "where are you?", "mrow? where is everyone?" },
  follow = { "follow, mrrp", "follow my tail" },
  omw = { "on my way, mrow", "prowling over" },
  inc = { "hiss, incoming", "incoming, ears back" },
  sorry = { "mrow... sorry", "sorry, kit" },
  thanks = { "much purr-ciated", "thank you, mrrp", "purr-fect, thanks", "mrow, thanks", "you are the cat's meow, thanks" },
  congrats = { "purr-fect work", "mrrp, well done", "cat-ch of the day", "mrow, congratulations", "paw-sitively good" },
  disagree = { "mrow, no", "i disagree, mrrp", "hiss, not so", "this cat disagrees" },
  wb = { "welcome back", "mrrp, back?" },
  welcome = { "mrrp, welcome", "welcome, kit" },
  goodluck = { "good hunting", "good luck, kit" },
  gtg = { "must go, mrow", "gotta prowl" },
  fight = { "claws out", "hiss, fight" },
  why = { "mrr, why?", "why?" },
  what = { "what?", "mew? what?" },
  howlong = { "how long?", "how long, mrr?" },
  who = { "who dat?", "who?" },
  anyone = { "anyone there?", "anyone, mrow?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "meow", "mrrow", "meow, kit", "prrt", "meow there", "mrow, you again" }
local greetBye = { "off to a sunbeam", "later, kit", "mrrow, bye", "back to the warm spot", "see you fur-ever" }
local greetMorning, greetEvening, greetNight = { "mrrp, the sun is warm", "good morning, kit", "mrrp, time to stretch" }, { "mrrow, dusk. hunting time", "good evening, the hunt begins soon" }, { "good night, nap well", "mrrow, sleep time", "sweet dreams, curl up warm" }
local greetWhatNews = { "what's the catch", "mrrp?", "what stirs the dust", "what's worth chasing", "mrrow?", "what moved in the grass", "mrrow, speak" }
local rules = E.Everyday(everyday, {
  { "why not", { "why not, mrr", "*flicks tail* why not" } },
  { "you all", { "all of you", "the whole pride" } }, -- yall / y'all / you guys arrive here as "you all"
  { "hello there", greetHello }, { "hello", greetHello }, { "hi there", greetHello }, { "hi", greetHello }, { "hiya", greetHello }, { "hey there", greetHello }, { "hey", greetHello }, { "howdy", greetHello }, { "yo", greetHello }, { "greetings", greetHello }, { "hail", greetHello }, { "ho", greetHello }, { "well met", greetHello },
  { "goodbye", greetBye }, { "bye", greetBye }, { "farewell", greetBye }, { "see you later", greetBye }, { "see you", greetBye }, { "until next time", greetBye }, { "cya", greetBye },
  { "good morning", greetMorning }, { "good day", greetMorning }, { "good evening", greetEvening }, { "good afternoon", greetEvening }, { "good night", greetNight },
  { "what news", greetWhatNews }, { "how fare you", greetWhatNews },
  { "how are you", { "mrrow, and you", "how goes the hunting", "content, as always", "mrrp, well enough", "basking well" } },
  { "how are you today", { "how goes the hunting today", "mrrow, and you", "content today", "mrrp, a fine day for sun", "basking well today" } },
  { "how are you doing", { "how goes the hunting", "content, as always", "mrrp, well enough", "basking well", "mrrow, and you" } },
  { "how's it going", { "how goes the hunting", "content, as always", "mrrp, well enough", "basking well", "mrrow, and you" } },
  { "what's up", { "what's the catch", "mrrp?", "what stirs the dust", "what's worth chasing", "mrrow?" } },
  { "nice to meet you", { "mrrp, a new packmate", "pleasure, mrrow", "a new scent, welcome", "mrrp, we shall see", "welcome to the territory" } },
  { "pleased to meet you", { "mrrp, a new packmate", "pleasure, mrrow", "a new scent, welcome", "mrrp, we shall see", "welcome to the territory" } },
  { "thank you so much", { "much purr-ciated indeed", "thank you ever so much, kit", "i am purr-ofoundly grateful" } },
  { "thanks so much", { "much purr-ciated indeed", "thanks ever so much, kit" } },
  { "thanks a lot", { "much purr-ciated", "thanks a whisker-load" } },
  { "thank you", { "much purr-ciated", "mrrp, thank you", "purr-fect, thank you" } },
  { "thanks", { "much purr-ciated", "mrrp, thanks", "paw-sitively thanks" } },
  { "good luck", "good hunting" },
  { "well done", { "well hunted", "purr-fectly done" } }, { "well fought", "well hunted" },
  { "sorry", "forgive me, i was grooming" }, { "my apologies", "forgive me, i was grooming" },
  { "oops", "i meant to do that" }, { "my bad", "i meant to do that" }, { "my fault", "i meant to do that" },
  { "ha", "mrrp-rp-rp" }, { "ha ha", "mrrp-rp-rp" }, { "hah", "mrrp-rp" }, { "heh", "mrrp-rp" },
  { "wow", "claw-some" }, { "yes", "naturally" }, { "aye", "naturally" }, { "very well", "if i must" },
  { "ok", "if i must" }, { "okay", "if i must" }, { "no", "absolutely not", whole = true },
  { "great spirits", { "mrrrow", "oh, furballs" } }, { "by the ancestors", { "mrrrow", "oh, furballs" } },
  -- the world, as a cat sees it
  { "take care", "stay sleek" },
  { "find out", "sniff out" }, { "finds out", "sniffs out" }, { "found out", "sniffed out" },
  { "for real", "fur real" }, { "forever", "fur-ever" }, { "positively", "paw-sitively" }, { "definitely", "paw-sitively" },
  { "an awesome", "a claw-some" }, { "awesome", "claw-some" }, { "an amazing", "a claw-some" }, { "amazing", "claw-some" },
  { "maybe", "purr-haps" }, { "perhaps", "purr-haps" },
  { "friend", { "kit", "furriend", "packmate" } }, { "friends", { "kits", "furriends", "packmates" } },
  { "enemy", "prey" }, { "enemies", "prey" }, { "foe", "prey" }, { "foes", "prey" },
  { "weapon", "claw" }, { "weapons", "claws" }, { "battle", "catfight" }, { "battles", "catfights" },
  { "band", "clowder" }, { "bands", "clowders" }, { "town", "alley" }, { "village", "yard" }, { "city", "alley" },
  { "trash", "litter" }, { "garbage", "litter" }, { "hair", "fur" }, { "ale", "cream" },
  { "shield-bearer", "guard cat" }, { "shield-bearers", "guard cats" },
  -- "an" before a word that no longer starts with a vowel
  { "an enemy", "a rival" }, { "an idiot", "a clumsy fool" }, { "an fool", "a clumsy fool" }, { "an angry", "a hissing mad" },
  { "an afraid", "a wary" }, { "an ugly", "an unkempt" },
  -- "loot" arrives as "spoils"; a cat calls it catnip
  { "spoils", "catnip" },
  { "tired", "sleepy" },
  { "weary", "sleepy" }, { "food", "kibble" },
  { "gold", "shinies" }, { "coin", "shinies" }, { "money", "shinies" }, { "treasure", "shinies" },
  { "reward", "catnip" }, { "rewards", "catnip" },
  { "home", "territory" }, { "house", "territory" }, { "hut", "den" }, { "bed", "cushion" },
  { "dog", "mutt" }, { "dogs", "mutts" }, { "bird", "snack" }, { "birds", "snacks" }, { "rat", "snack" },
  { "stupid", "clumsy" }, { "foolish", "clumsy" }, { "idiot", "clumsy fool" }, { "smart", "cunning" },
  { "boring", "dull" }, { "quickly", "swiftly" }, { "fast", "swift" }, { "slow", "sluggish" },
  { "quiet", "silent" }, { "loud", "yowling" }, { "afraid", "wary" }, { "scared", "wary" },
  { "angry", "hissing mad" }, { "mad", "hissing mad" }, { "happy", "purring" },
  { "cute", "adorable" }, { "ugly", "unkempt" }, { "beautiful", "graceful" },
  { "look at", "watch" },
  { "milk", "cream" }, { "fish", "fine catch" }, { "box", "throne" }, { "string", "plaything" },
  { "mouse", "squeaker" }, { "yarn", "plaything" },
  { "mom", "mother cat" }, { "kids", "kittens" }, { "kid", "kitten" }, { "baby", "kitten" },
  { "children", "kittens" }, { "younglings", "kittens" }, { "youngling", "kitten" },
  { "boss", "alpha" }, { "champion", "top cat" }, { "champions", "top cats" }, { "people", "two-legs" }, { "everyone", "all two-legs" },
  -- verb phrases: only the safe senses, so nouns like "need help" / "a look" stay plain
  { "go home", "slink back to the den" }, { "going home", "slinking back to the den" }, { "went home", "slunk back to the den" },
  { "go to", "prowl to" }, { "going to the", "prowling to the" }, { "went to", "prowled to" },
  { "go away", "scat" }, { "go back", "prowl back" }, { "went back", "prowled back" }, { "go with", "prowl with" },
  { "come with", "pad along with" }, { "come back", "slink back" }, { "came back", "slunk back" },
  { "come along", "pad along" }, { "came with", "padded along with" },
  { "help me", "lend me a paw" }, { "help you", "lend you a paw" }, { "help us", "lend us a paw" },
  { "help him", "lend him a paw" }, { "help her", "lend her a paw" }, { "help them", "lend them a paw" },
  { "helped me", "lent me a paw" }, { "helped you", "lent you a paw" }, { "helped us", "lent us a paw" },
  { "can help", "can lend a paw" }, { "could help", "could lend a paw" }, { "will help", "will lend a paw" },
  { "to help", "to lend a paw" }, { "give up", "yield" }, { "gave up", "yielded" }, { "giving up", "yielding" },
  { "get the", "fetch the" }, { "get a", "fetch a" }, { "get some", "fetch some" }, { "get me", "fetch me" },
  { "got the", "fetched the" }, { "got a", "fetched a" }, { "got some", "fetched some" },
  { "want a", "crave a" }, { "want the", "crave the" }, { "want some", "crave some" }, { "wants the", "craves the" },
  { "i think", "i suspect" }, { "think about", "ponder" }, { "thinking about", "pondering" }, { "thought about", "pondered" },
  { "see the", "spot the" }, { "see a", "spot a" }, { "see him", "spot him" }, { "see her", "spot her" },
  { "see them", "spot them" }, { "saw the", "spotted the" }, { "saw a", "spotted a" }, { "saw him", "spotted him" },
  { "saw her", "spotted her" }, { "saw them", "spotted them" },
  { "tell me", "mew at me" }, { "tell him", "mew at him" }, { "tell her", "mew at her" },
  { "tell them", "mew at them" }, { "tell us", "mew at us" }, { "told me", "mewed at me" },
  { "to leave", "to slink off" }, { "will leave", "will slink off" }, { "must leave", "must slink off" },
  { "leave the", "abandon the" }, { "left the", "abandoned the" }, { "leave it", "abandon it" },
  { "leaving now", "slinking off now" },
  { "stay here", "lounge here" }, { "stay there", "lounge there" }, { "stay behind", "lounge behind" },
  { "look for", "hunt for" }, { "looking for", "hunting for" }, { "looked for", "hunted for" },
  { "look around", "prowl around" }, { "watch the", "eye the" }, { "watch me", "eye me" },
  { "call for", "yowl for" }, { "calling for", "yowling for" }, { "called for", "yowled for" },
  { "meet me", "cross paths with me" }, { "meet you", "cross paths with you" }, { "meet up", "clowder up" },
  { "win the", "claim the" }, { "won the", "claimed the" }, { "we won", "we landed on our feet" },
  { "we win", "we land on our feet" }, { "lose the", "fumble the" }, { "lost the", "fumbled the" },
  { "lose a", "fumble a" }, { "lost a", "fumbled a" }, { "lost my", "fumbled my" },
  -- nouns
  { "party", "clowder" }, { "parties", "clowders" }, { "warband", "clowder" }, { "warbands", "clowders" },
  { "sword", "claw" }, { "swords", "claws" }, { "blade", "claw" }, { "blades", "claws" },
  { "dagger", "fang" }, { "daggers", "fangs" }, { "axe", "claw" }, { "axes", "claws" },
  { "armor", "thick pelt" }, { "armour", "thick pelt" }, { "road", "trail" }, { "roads", "trails" }, { "path", "trail" },
  { "task", "hunt" }, { "tasks", "hunts" }, { "dungeon", "lair" }, { "dungeons", "lairs" },
  { "leader", "top cat" }, { "leaders", "top cats" }, { "mender", "groomer" }, { "menders", "groomers" },
  { "companion", "familiar" }, { "companions", "familiars" },
  { "man", "tomcat" }, { "men", "toms" }, { "woman", "queen" }, { "women", "queens" },
  { "king", "lion" }, { "kings", "lions" }, { "day", "sunbeam" }, { "days", "sunbeams" },
  { "player", "cat" }, { "players", "cats" },
  -- adjectives ("an" before a word that no longer starts with a vowel)
  { "wrathful", "hissing mad" }, { "an wrathful", "a hissing mad" },
  { "bad", "hiss-worthy" }, { "big", "hefty" }, { "small", "kitten-sized" }, { "strong", "sinewy" },
  { "weak", "declawed" }, { "new", "fresh" }, { "old", "whiskered" }, { "an old", "a whiskered" },
  { "easy", "cushy" }, { "an easy", "a cushy" }, { "dead", "out of lives" }, { "if you would", "purr-lease" },
  { "bath", "torment" }, { "the danger", "the rustle in the grass" }, { "a danger", "a rustle in the grass" },
  { "tomorrow", "after the next nap" }, { "morning", "first sunbeam" }, { "night", "prowling hour" },
  -- heavy only: purrs, haughty indirection (light keeps the plain word)
  { "please", { light = "please", heavy = "pleeease" } }, { "so", { light = "so", heavy = "sooo" } },
  { "mine", { light = "mine", heavy = "mine, all mine" } },
  { "good", { light = "good", heavy = "purr-fect" }, chance = 0.8 },
  { "perfect", "purr-fect" },
  { "great", { light = "great", heavy = "claw-some" }, chance = 0.9 },
  { "mighty", { light = "mighty", heavy = "claw-some" }, chance = 0.9 },
  { "later", { light = "later", heavy = "after a nap" } },
  { "sure", { light = "sure", heavy = "fur sure" } },
  { "really", { light = "really", heavy = "fur real" } },
  { "soon", { light = "soon", heavy = "before the next nap" } },
  { "alone", { light = "alone", heavy = "solo, as a cat should be" } },
  { "together", { light = "together", heavy = "curled up together" } },
  { "tonight", { light = "tonight", heavy = "this prowling hour" } },
  { "today", { light = "today", heavy = "this sunbeam" } },
  { "slowly", { light = "slowly", heavy = "at a lazy stretch" } },
  { "again", { light = "again", heavy = "once more, mrrp" } },
  { "fun", { light = "fun", heavy = "purr-fectly fun" } },
  { "tired", { light = "sleepy", heavy = "ready for a nap" } },
  { "lazy", { light = "lazy", heavy = "nap-loving" } },
  { "hurry", { light = "hurry", heavy = "hurry, mrow" } },
  { "lucky", { light = "lucky", heavy = "landed on my paws" } },
  { "nice", { light = "nice", heavy = "purr-fect" } },
  { "hand", { light = "hand", heavy = "paw" } }, { "hands", { light = "hands", heavy = "paws" } },
  { "feet", { light = "feet", heavy = "paws" } },
  { "attack", { light = "attack", heavy = "pounce" } },
  { "of course", { light = "of course", heavy = "naturally, hsss" } },
  { "never", { light = "never", heavy = "never ever" } },
  { "stop", { light = "stop", heavy = "hsss, stop" } },
  { "come here", { light = "come here", heavy = "come hither" } },
  { "give me", { light = "give me", heavy = "bring me" } },
  { "i want", { light = "i want", heavy = "i desire" } }, { "i need", { light = "i need", heavy = "i require" } },
  { "cuddle", { light = "cuddle", heavy = "knead" } }, { "hug", { light = "hug", heavy = "knead" } },
  { "annoying", { light = "annoying", heavy = "hsss-worthy" } },
  { "i don't want to", { light = "i don't want to", heavy = "it is beneath me to" } },
  { "i do not want to", { light = "i do not want to", heavy = "it is beneath me to" } },
  { "i guess", { light = "i guess", heavy = "if i must" } }, { "i suppose", { light = "i suppose", heavy = "if i must" } },
  { "you should", { light = "you should", heavy = "you would be wise to" } },
  { "obviously", { light = "obviously", heavy = "clearly" } },
  { "whatever", { light = "whatever", heavy = "as you wish" } },
  { "i will", { light = "i will", heavy = "i shall deign to" } },
})

-- Verbs: transitive ones carry obj = true so a dangling "on"/"at"/"for" is stripped.
local function verb(root, to, src, forms, extra)
  local v = { root = root, to = to, sourceForms = src, forms = forms }
  for k, x in pairs(extra or {}) do v[k] = x end
  return v
end

local verbs = {
  verb("fight", "hunt", { s = "fights", ing = "fighting", ed = "fought" }, { s = "hunts", ing = "hunting", ed = "hunted" }),
  verb("kill", "pounce on", nil, { s = "pounces on", ing = "pouncing on", ed = "pounced on" }, { obj = true }),
  verb("run", "dash", { s = "runs", ing = "running", ed = "ran" }, { s = "dashes", ing = "dashing", ed = "dashed" }),
  verb("sleep", "nap", { s = "sleeps", ing = "sleeping", ed = "slept" }, { s = "naps", ing = "napping", ed = "napped" }),
  verb("eat", "devour", { s = "eats", ing = "eating", ed = "ate" }, { s = "devours", ing = "devouring", ed = "devoured" }, { obj = true }),
  verb("drink", "lap", { s = "drinks", ing = "drinking", ed = "drank" }, { s = "laps", ing = "lapping", ed = "lapped" }),
  verb("sneak", "stalk", { s = "sneaks", ing = "sneaking", ed = "snuck" }, { s = "stalks", ing = "stalking", ed = "stalked" }),
  verb("love", "purr for", nil, { s = "purrs for", ing = "purring for", ed = "purred for" }, { obj = true }),
  verb("hate", "hiss at", nil, { s = "hisses at", ing = "hissing at", ed = "hissed at" }, { obj = true }),
  verb("jump", "leap", nil, { s = "leaps", ing = "leaping", ed = "leaped" }),
  verb("climb", "scale", nil, { s = "scales", ing = "scaling", ed = "scaled" }, { obj = true }),
  verb("find", "sniff out", { s = "finds", ing = "finding", ed = "found" }, { s = "sniffs out", ing = "sniffing out", ed = "sniffed out" }, { obj = true }),
  verb("wait", "linger", nil, { s = "lingers", ing = "lingering", ed = "lingered" }),
  verb("hurry", "dash", nil, { s = "dashes", ing = "dashing", ed = "dashed" }),
  verb("walk", "prowl", nil, { s = "prowls", ing = "prowling", ed = "prowled" }),
  verb("rest", "nap", nil, { s = "naps", ing = "napping", ed = "napped" }),
  verb("attack", "pounce on", nil, { s = "pounces on", ing = "pouncing on", ed = "pounced on" }, { obj = true }),
  verb("charge", "pounce", nil, { s = "pounces", ing = "pouncing", ed = "pounced" }),
  verb("heal", "tend to", nil, { s = "tends to", ing = "tending to", ed = "tended to" }, { obj = true }),
  verb("take", "swipe", { s = "takes", ing = "taking", ed = "took" }, { s = "swipes", ing = "swiping", ed = "swiped" }, { obj = true, chance = 0.4 }),
  verb("bring", "drag", { s = "brings", ing = "bringing", ed = "brought" }, { s = "drags", ing = "dragging", ed = "dragged" }, { obj = true, chance = 0.5 }),
  verb("scratch", "claw", nil, { s = "claws", ing = "clawing", ed = "clawed" }, { obj = true }),
  verb("tank", "guard", nil, { s = "guards", ing = "guarding", ed = "guarded" }, { obj = true }),
  verb("give", "gift", { s = "gives", ing = "giving", ed = "gave" }, nil, { obj = true, chance = 0.6 }),
  verb("sell", "peddle", { s = "sells", ing = "selling", ed = "sold" }),
  verb("buy", "trade shinies for", { s = "buys", ing = "buying", ed = "bought" }, { s = "trades shinies for", ing = "trading shinies for", ed = "traded shinies for" }, { obj = true }),
  verb("say", "mew", { s = "says", ing = "saying", ed = "said" }, nil, { chance = 0.5 }),
  verb("follow", "tail", nil, { s = "tails", ing = "tailing", ed = "tailed" }),
  verb("join", "curl up with", nil, { s = "curls up with", ing = "curling up with", ed = "curled up with" }, { obj = true }),
  verb("protect", "shelter", nil, { s = "shelters", ing = "sheltering", ed = "sheltered" }, { obj = true }),
  verb("defend", "guard", nil, { s = "guards", ing = "guarding", ed = "guarded" }, { obj = true }),
  verb("stay", "lounge", nil, { s = "lounges", ing = "lounging", ed = "lounged" }, { chance = 0.5 }),
  verb("know", "sense", { s = "knows", ing = "knowing", ed = "knew" }, { s = "senses", ing = "sensing", ed = "sensed" }, { chance = 0.5 }),
  verb("die", "lose a life", { s = "dies", ing = "dying", ed = "died" }, { s = "loses a life", ing = "losing a life", ed = "lost a life" }),
  verb("like", { light = "like", heavy = "purr for" }, nil,
    { s = { light = "likes", heavy = "purrs for" }, ing = { light = "liking", heavy = "purring for" }, ed = { light = "liked", heavy = "purred for" } },
    { obj = true, chance = 0.4 }),
}

local function roll(w, chance)
  if #w < 4 or math.random() > chance then return nil end
  return (w:gsub("([^rR])([rR])([^rR])", "%1%2%2%3", 1))
end

-- thick cats drag a final s: "yesss", "thanksss"
local function drag(w)
  if #w >= 4 and w:lower():find("s$") and not w:lower():find("ss$") and math.random() < 0.2 then return w .. "ss" end
end

-- Cat form, on the declarative Pipeline engine. The r-rolling and s-dragging are open-ended
-- word passes, so they run in hooks.postTranslate; the voice itself lives in the word swaps.
ns.RegisterVoiceV2({
  meta = {
    id = "cat", label = "Cat form", kind = "form", raceTokens = {}, allLower = true,
    levelOrder = { "light", "heavy" },
    -- The cat lexicon is the whole voice, so the density budget never trips.
    levels = { light = { densityCap = 1000 }, heavy = { densityCap = 1000 } },
  },

  morphology = {},

  semantics = {
    verbs = verbs,
    phrases = rules,
    guards = {
      { word = "gather", after = { "a", "an", "the", "my", "your", "his", "her", "its", "our", "their", "this", "that", "some" }, to = "farm" },
      { word = "gathers", after = { "a", "an", "the", "my", "your", "his", "her", "its", "our", "their", "this", "that", "some" }, to = "farm" },
    },
  },

  hooks = {
    postTranslate = function(text, level, ctx)
      local kind = E.SentenceType(text)
      -- allLower output is lowercased before the stash is restored; keep stashed names lowercase.
      for i, v in ipairs(ctx.saved or {}) do
        if v:find("^%u[%a']*$") then ctx.saved[i] = v:lower() end
      end             local isThick = level == "heavy"
      local s = E.MapWords(text, function(w) return (isThick and drag(w)) or roll(w, isThick and 0.4 or 0.05) end)
      s = E.Tidy(s)
      -- heavy cats punctuate a plain statement with a purr
      if isThick and kind == "statement" and #s > 25 and s:find("[%.!]$") and not s:find("[,;:]") and not s:find("mr") and not s:find("purr") and math.random() < 0.45 then
        s = s:gsub("([%.!])$", ", " .. E.Pick({ "mrrp", "mrow", "purr" }) .. "%1")
      end
      return s
    end,
    addressForTarget = {
      female = { tomcat = "queen" },
      male = { queen = "tomcat" },
    },
  },
})
