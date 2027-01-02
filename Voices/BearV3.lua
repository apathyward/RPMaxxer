-- Bear form, on the declarative Pipeline engine (see Loom/Pipeline.lua).
-- Third person only, cave-man speech: no articles, no is/are/am/was/were/be, no plurals, no
-- adverbs. Everyone else is a cub.
--
-- Bear speaks of itself by the character's first name. A blueprint is compiled once, so the name
-- cannot be baked into the data: every phrase that needs it is written with the NAME sentinel
-- and wrapped by `dyn`, which turns it into a function rule resolved at speak time.
-- The open-ended word passes (plural/-ly stripping, dropping "to" after a verb) cannot be
-- expressed as dictionary data, so they run in hooks.postTranslate.
local _, ns = ...
local E = ns.Loom

local NAME = "@N@"

local function myName()
  local n = UnitName and UnitName("player")
  if type(n) ~= "string" or not n:find("^%a[%a']*$") then return "Bear" end
  return n
end

local function dyn(to)
  if type(to) == "table" then
    local out = {}
    for i, v in ipairs(to) do out[i] = dyn(v) end
    return out
  end
  if type(to) == "string" and to:find(NAME, 1, true) then
    return function() return (to:gsub(NAME, myName())) end
  end
  return to
end

local n = NAME

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  _tails = { ", cub" },
  yes = { "yes", "yes, cub", "beary sure", "yes, yes" },
  no = { "no", "bear say no", "no, cub", "not beary likely" },
  ok = { "okay", "fine", "fine, cub", "beary well" },
  nice = { "beary good", "good, good", "grizzly good", "good as honey" },
  laugh = { "huff huff", "ha, beary funny", "ha ha, cub", "heh" },
  careful = { "careful cub", "danger, cub", "watch out cub", "tread soft, cub" },
  behind = { "behind cub", "behind bear, cub" },
  heal = { "bear hurt. heal", "ow. heal bear", "heal bear now", "bear need mending" },
  mana = { "bear tired", "bear no magic", "bear out of blue juice" },
  back = { "bear back", "bear here again", "bear out of den again" },
  brb = { "bear go, come back soon", "bear back soon", "bear go sniff, back soon" },
  afk = { "bear go hibernate", "bear away bit", "bear nap, back soon" },
  wp = { "good hunt", "cub did good", "beary well done", "good maul, cub" },
  yw = { "cub welcome", "no trouble, cub", "bear glad to help", "anything for cub" },
  idk = { "bear not know", "bear no idea", "bear not sure, cub" },
  agree = { "same", "bear agree", "same here, cub" },
  maybe = { "maybe", "maybe, cub", "bear think maybe" },
  ofcourse = { "of course", "yes, yes", "of course, cub" },
  noway = { "no way", "never", "never, cub" },
  really = { "really?", "bear not believe. really?", "truly?" },
  wow = { "wow", "grizzly big", "paws-itively wow" },
  damn = { "grr", "bear mad", "un-bear-able" },
  ohno = { "oh no", "this un-bear-able", "bear not like this" },
  stop = { "stop", "stop, cub", "bear say stop" },
  go = { "go now", "come cub", "hurry cub", "lumber on, cub" },
  attack = { "bear maul", "maul it", "maul them, cub" },
  run = { "run cub", "run, run", "bolt, cub" },
  whatever = { "bear not care", "whatever, cub", "bear not bothered" },
  friend = { "cub", "brother", "sister" },
  friends = { "cubs", "all cubs" },
  please = { "please", "please cub" },
  wait = { "wait", "wait cub", "bear with bear, cub", "hold on, cub" },
  help = { "help bear", "help, cub", "lend bear paw" },
  ready = { "bear ready", "ready, cub" },
  where = { "where cub?", "where all cubs?" },
  follow = { "follow bear", "this way cub" },
  omw = { "bear coming", "bear come now", "bear lumber over" },
  inc = { "danger come", "danger lumber close", "enemy come" },
  sorry = { "sorry cub", "bear sorry", "bear feel un-bear-able sorry" },
  thanks = { "bear thank", "thank, cub", "beary thank", "owe cub honey", "bear glad. thank" },
  congrats = { "beary good work", "cub did great", "good maul, cub", "bear proud", "grizzly good job" },
  disagree = { "bear disagree", "no, cub", "bear not think so", "bear say no" },
  wb = { "cub back, good", "welcome back cub", "cub back in den, good" },
  welcome = { "welcome cub", "welcome to den" },
  goodluck = { "good hunt cub", "luck, cub", "good luck. bear hug" },
  gtg = { "bear go now", "bear must go", "bear must lumber off" },
  fight = { "fight", "maul time", "fight, cub" },
  why = { "why?", "bear not understand why", "why, cub?" },
  what = { "what?", "what happen?", "what, cub?" },
  howlong = { "how long?", "bear wait how long?", "bear can not bear wait. how long?" },
  who = { "who dat?", "who?", "who that, cub?" },
  anyone = { "anyone here?", "anybear here?" },
}

local rules = E.Everyday(everyday, {
  -- yall / y'all / you guys arrive here as "you all", handled by the deterministic
  -- "you all" -> "all cubs" rule further down (never a random choice, so it can never leak
  -- the untranslated "all of you" back out).
  -- Greetings in bear-speak, ahead of the lexicon's generic forms (greetings/ho/hail/farewell).
  { "why not", { "why not", "why not, cub" }, whole = true },
  { "hello there", { "hello cub", n .. " sniff cub, hello", "well met, cub", "hello, den-mate" } }, { "hello", { "hello cub", n .. " sniff cub, hello", n .. " sniff, hello cub", "beary good day, cub", "hello, den-mate" } },
  { "hi there", { "hello cub", "hello, den-mate" } }, { "hi", { "hello cub", "hello, den-mate", "beary good day, cub" } }, { "hiya", { "hello cub", "hello, den-mate" } },
  { "hey there", { "hello cub", "hello, den-mate" } }, { "hey", { "hello cub", "hey, cub", "hello, den-mate" } }, { "howdy", { "hello cub", "hello, den-mate" } },
  { "yo", { "hello cub", "hey, cub" } }, { "greetings", { "hello cub", "hello, den-mate" } }, { "hail", { "hello cub", "hello, den-mate" } }, { "ho", { "hello cub", "hey, cub" } }, { "well met", { "hello cub", n .. " sniff cub, hello" } },
  { "goodbye", { "bear go now", n .. " go den", "bye cub", n .. " hibernate now", "bear hug, cub. bye" } }, { "bye", { "bear go now", n .. " go den", "bye cub", n .. " go sniff now", "den call. bye cub" } }, { "farewell", { "bear go now", n .. " go den", "bye cub" } },
  { "see you later", { n .. " see cub later", "bear go now" } }, { "until next time", { n .. " see cub later", "bear go now" } }, { "cya", { "bear go now", n .. " go den" } },
  { "good morning", { "sun up. good", "good sun-up cub", n .. " smell sun. good", "sun up, cub up too" } }, { "good day", { "sun up. good", "good sun-up cub" } },
  { "good evening", { "sun go down soon", "dark come. good", "dark come. good, cub" } }, { "good afternoon", { "sun high. good", "good sun cub" } }, { "good night", { "dark time. sleep cub", n .. " sleep now. cub sleep too", n .. " go den. hibernate well cub", "dark now. dream of honey" } },
  { "what news", { "what cub smell?", "what cub bring " .. n .. "?" } },
  { "i will mine", n .. " dig" }, { "i can mine", n .. " can dig" }, { "mine the", "dig" },
  { "the mine", "the mine" }, { "a mine", "a mine" }, { "coin mine", "coin mine" }, { "old mine", "old mine" }, { "this mine", "this mine" },
  { "i am", n }, { "i will", n }, { "i shall", n }, { "i have", n }, { "i would", n .. " would" },
  { "i", n }, { "me", n }, { "my", n .. "'s" }, { "mine", n .. "'s" }, { "myself", n .. " self" },
  { "we", n .. " and cub" }, { "us", n .. " and cub" }, { "our", n .. " and cub's" },
  { "ours", n .. " and cub's" }, { "ourselves", n .. " and cub self" },
  { "let us go", "come cub, go" }, { "let us", n .. " and cub" },
  -- everyone else is a cub. Group forms of "you" come first so "you all"/"you guys" (which
  -- the lexicon has already turned into "you friends") become "cubs", not "cub cub".
  { "you all", "all cubs" }, { "all of you", "all cubs" }, { "you guys", "cubs" }, { "you friends", "cubs" },
  { "you people", "cubs" }, { "you folks", "cubs" }, { "you lot", "cubs" }, { "you two", "two cubs" },
  { "you both", "both cubs" }, { "both of you", "both cubs" },
  { "you", "cub" }, { "your", "cub's" }, { "yours", "cub's" }, { "yourself", "cub self" },
  { "he", "cub" }, { "she", "cub" }, { "him", "cub" }, { "her", "cub's" }, { "his", "cub's" },
  { "hers", "cub's" }, { "himself", "cub self" }, { "herself", "cub self" },
  { "they", "cubs" }, { "them", "cubs" }, { "their", "cubs'" }, { "theirs", "cubs'" },
  { "friends", "cubs" }, { "friend", "cub" }, { "buddy", "cub" }, { "dude", "cub" }, { "guys", "cubs" },
  { "folks", "cubs" },
  { "people", "cubs" }, { "everyone", "everybear" }, { "everybody", "everybear" },
  { "anyone", "anybear" }, { "anybody", "anybear" }, { "someone", "somebear" }, { "somebody", "somebear" },
  { "no one", "nobear" }, { "noone", "nobear" }, { "nobody", "nobear" }, { "nothing", "nobear" },
  { "do not", "not" }, { "does not", "not" }, { "did not", "not" }, { "cannot", "not can" },
  { "don't", "not" }, { "doesn't", "not" }, { "didn't", "not" }, { "can't", "not can" }, { "won't", "not" },
  { "can not", "not can" }, { "will not", "not" },
  -- the healer is a magic friend, mana is blue juice
  { "healer", "magic friend" }, { "healers", "magic friend" }, { "mender", "magic friend" },
  { "menders", "magic friend" }, { "priest", "magic friend" }, { "mana", "blue juice" },
  { "out of mana", "no blue juice" },
  -- "you are a friend" would otherwise come out "cub cub"
  { "you are a friend", n .. " like cub" }, { "you are my friend", n .. " like cub" },
  { "you are a good friend", n .. " like cub much" }, { "you are friend", n .. " like cub" },
  { "we are friends", n .. " like cub" }, { "you are friends", "cubs good cubs" },
  -- polite words keep the caveman as the speaker
  { "thank you very much", { n .. " thank cub beary much", n .. " thank cub much", n .. " owe cub honey" } },
  { "thank you", { n .. " thank cub", n .. " thank cub, beary much", n .. " thank cub. cub good cub", n .. " thank cub. cub worth honey" } },
  { "thanks", { n .. " thank", n .. " thank, beary much", n .. " owe cub honey", n .. " glad. thank" } }, { "my apologies", n .. " sorry" }, { "my apology", n .. " sorry" },
  { "sorry", n .. " sorry" }, { "pardon me", n .. " sorry" }, { "excuse me", n .. " sorry" },
  { "i think", n .. " think" }, { "i believe", n .. " think" }, { "i understand", n .. " understand" },
  { "i see", n .. " see" }, { "well fought", "good maul" }, { "fine fight", "good maul" },
  { "well done", "good work" }, { "back in a moment", n .. " back soon" }, { "back shortly", n .. " back soon" },
  { "back in moment", n .. " back soon" },
  { "see you", n .. " see cub" }, { "going to", "go to" },
  { "how are you", { "how cub feel", "cub strong", "cub good", n .. " feel good", "cub feel ok" } },
  { "how are you today", { "how cub feel today", "cub strong today", "cub good today", n .. " ok today", "cub feel ok today" } },
  { "how are you doing", { "how cub feel", "cub strong", "cub good", n .. " ok", "cub feel good" } },
  { "how's it going", { "how cub feel", "cub strong", "cub good", n .. " ok", "cub feel good" } },
  { "what are you all doing", { "what all cubs do", "all cubs do what", n .. " want know what all cubs do", "what all cubs up to" } },
  { "what are you guys doing", { "what cubs do", "cubs do what", n .. " want know what cubs do", "what cubs up to" } },
  { "what are you friends doing", { "what cubs do", "cubs do what", n .. " want know what cubs do", "what cubs up to" } },
  { "what are you doing", { "what cub do", "cub do what", n .. " want know what cub do", "what cub up to", "cub busy?" } },
  { "what are you up to", { "what cub do", "cub do what", n .. " want know what cub do", "what cub up to" } },
  { "what's up", { "what cub do", "cub do what", "what cub want", n .. " want know what cub need", "cub do what now" } },
  { "what is up", { "what cub do", "cub do what", "what cub want", n .. " want know what cub need", "cub do what now" } },
  { "nice to meet you", { n .. " like cub", n .. " happy, new cub", n .. " smell good cub", n .. " smell friend", "good, new cub" } },
  { "pleased to meet you", { n .. " like cub", n .. " happy, new cub", n .. " smell good cub", n .. " smell friend", "good, new cub" } },
  -- the bear's world: honey, caves, cubs, cold time
  { "for the help", { "for paw", "for help", "for good paw" } }, { "without you", { "without cub", "without cub's bear hug" } },
  { "wait for me", { "wait for " .. n, "bear with " .. n, "bear with " .. n .. " a bit" } },
  { "bear with", "bear with" }, { "can not stand", "not can bear" }, { "cannot stand", "not can bear" },
  { "very good", "beary good" }, { "very much", "beary much" }, { "very", { "beary", "beary", "very" } },
  { "barely", "bear-ly" }, { "definitely", "paws-itively" }, { "positively", "paws-itively" }, { "absolutely", "paws-itively" },
  { "unbearable", "un-bear-able" }, { "awful", "un-bear-able" }, { "terrible", "un-bear-able" },
  { "tough", "grizzly" }, { "brutal", "grizzly" }, { "gruesome", "grizzly" }, { "scary", "grizzly" }, { "grisly", "grizzly" },
  { "hibernate", "hibernate" }, { "nap", "hibernate" }, { "reward", "honey" }, { "rewards", "honey" }, { "spoils", "honey" }, { "treasure", "honey" },
  { "feast", "salmon feast" }, { "meal", "salmon" }, { "fish", "salmon" }, { "ale", "honey mead" }, { "a drink", "honey mead" }, { "drinks", "honey mead" },
  { "hair", "fur" }, { "coat", "fur" }, { "gear", "fur and claws" }, { "sword", "big claw" }, { "dagger", "small claw" },
  { "battle", "brawl" }, { "war", "big brawl" }, { "town", "den-town" }, { "city", "big den-town" }, { "village", "den-town" }, { "camp", "den" },
  { "food", { "honey", "salmon" } }, { "gold", { "shiny", "honey-coin" } }, { "coin", { "shiny", "shiny", "honey-coin" } }, { "money", { "shiny", "honey-coin" } }, { "home", "den" },
  { "house", "den" }, { "hut", "den" }, { "inn", "den" }, { "tavern", "den" },
  { "shop", "den of shiny" }, { "market", "shiny place" },
  { "look at", "sniff at" }, { "look for", "sniff for" }, { "look after", "guard" }, { "look out", "watch out" },
  { "look", "sniff" }, { "notice", "smell" },
  { "letter", "scratch" }, { "book", "paper" }, { "tome", "paper" },
  { "mom", "mama bear" }, { "mother", "mama bear" },
  { "dad", "papa bear" }, { "father", "papa bear" }, { "kids", "cubs" }, { "kid", "cub" }, { "baby", "cub" },
  { "children", "cubs" }, { "child", "cub" }, { "younglings", "cubs" }, { "youngling", "cub" },
  { "champion", { "big enemy", "grizzly foe" } }, { "boss", "big enemy" }, { "enemy", "enemy" }, { "tomorrow", "next sun" },
  { "yesterday", "last sun" }, { "morning", "sun-up" }, { "night", "dark time" }, { "winter", "cold time" },
  { "tired", "sleepy" }, { "weary", "sleepy" }, { "famished", { "need honey", "need salmon" } }, { "starving", { "need honey", "need salmon" } }, { "hungry", { "need honey", "need salmon" } },
  { "lol", n .. " laugh" }, { "ha", n .. " laugh" }, { "wow", "wow" }, { "ok", "ok" }, { "very well", "beary well" },
  { "mighty", "strong" }, { "great", { "strong", "beary good" } }, { "awesome", { "strong", "beary good" } }, { "dangerous", "danger" },
  { "dungeon", "deep den" }, { "raid", "big hunt" }, { "quest", "hunt" }, { "party", "pack" },
  { "group", "pack" }, { "band", "pack" }, { "guild", "clan" }, { "monster", "beast" }, { "monsters", "beast" },
  { "weapon", "claw" }, { "armor", "thick fur" }, { "potion", "magic juice" }, { "forest", "woods" },
  { "go home", "go to den" }, { "went home", "go to den" }, { "going home", "go to den" },
  { "right now", "now" }, { "give up", "quit" }, { "run away", "flee" }, { "of course", "sure" },
  -- more nouns: plurals are listed because the plural strip only runs after the swap
  { "leader", "alpha bear" }, { "leaders", "alpha bears" }, { "player", "cub" }, { "players", "cubs" },
  { "man", "two-leg" }, { "woman", "two-leg she" }, { "king", "bear king" }, { "queen", "bear queen" },
  { "lord", "big bear" }, { "road", "trail" }, { "roads", "trails" }, { "path", "trail" },
  { "day", "sun" }, { "days", "suns" }, { "weapons", "claws" }, { "swords", "big claws" },
  { "daggers", "small claws" }, { "dungeons", "deep dens" }, { "quests", "hunts" }, { "raids", "big hunts" },
  { "cities", "big den-towns" }, { "towns", "den-towns" }, { "homes", "dens" }, { "houses", "dens" },
  { "guilds", "clans" }, { "groups", "packs" }, { "bosses", "big enemies" }, { "enemies", "enemy" }, { "warband", "clan" }, { "warbands", "clans" },
  { "companion", "paw-friend" }, { "companions", "paw-friends" },
  { "foe", "foe" }, { "meals", "salmon" }, { "potions", "magic juice" }, { "forests", "woods" },
  { "wrathful", "mad" }, { "weak", "puny" }, { "happy", "honey-happy" },
  { "omg", { "oh bear", "wow, grr", "grizzly wow" } }, { "if you would", "please" },
  { "rest", "hibernate" }, { "sleep", "hibernate" }, { "afraid", "scared" },
  { "army", "big pack" }, { "enemy camp", "enemy den" }, { "base", "den" }, { "cave", "den" },
  { "tree", "big wood" }, { "trees", "big wood" }, { "rock", "stone" }, { "river", "salmon stream" },
  { "lake", "salmon water" },
  { "stranger", "new cub" }, { "strangers", "new cubs" }, { "traveler", "lumber cub" },
  -- Lexicon pre-renames (steed/spoils/glade/shield-bearer/bore the burden) that read badly in cave-man
  { "bore the burden", "carry" }, { "greetings there", { "hello cub", "hello, den-mate" } },
  { "ho there", { "hello cub", "hey, cub" } },
  { "the shield-bearer", "wall of fur" }, { "a shield-bearer", "wall of fur" }, { "shield-bearer", "hold line against" },
  { "need to steed", "need ride" }, { "need steed", "need ride" }, { "must steed", "must ride" },
  { "will steed", "ride" }, { "to steed", "ride" }, { "can steed", "can ride" },
  { "steed up", "ride" }, { "i steed", n .. " ride" }, { "i will steed", n .. " ride" },
  { "we steed", n .. " and cub ride" }, { "will glade", "park" }, { "to glade", "park" },
  { "i glade", n .. " park" }, { "will gather", "gather" },
})

for _, r in ipairs(rules) do r[2] = dyn(r[2]) end

-- Pure vocabulary swaps apply only some of the time, so the plain word still shows through
-- and light does not rewrite the whole message.
local SOMETIMES = {
  "battle", "war", "town", "city", "village", "camp", "food", "gold", "coin", "money", "home", "house",
  "hut", "inn", "tavern", "shop", "market", "reward", "rewards", "spoils", "treasure", "feast", "meal",
  "fish", "hair", "coat", "gear", "sword", "dagger", "weapon", "weapons", "armor", "potion", "potions",
  "forest", "dungeon", "dungeons", "raid", "raids", "quest", "quests", "party", "group", "groups", "band",
  "guild", "guilds", "monster", "monsters", "night", "morning", "tomorrow", "yesterday", "day", "days",
  "leader", "leaders", "player", "players", "road", "path", "tired", "weary", "great", "awesome", "mighty",
  "happy", "weak", "rest", "sleep", "cave", "base", "army", "river", "lake", "tree", "trees", "rock",
  "everyone", "everybody", "anyone", "anybody", "someone", "somebody", "letter", "book", "look",
  "mom", "mother", "dad", "father", "kids", "kid", "baby", "children", "child", "boss", "champion",
  "friend", "friends", "buddy", "dude", "guys", "folks", "people", "healer", "healers", "mender", "menders",
  "priest", "thanks", "sorry", "steed", "mana", "food", "hello", "goodbye", "bye", "nothing", "hungry",
  "enemy", "companion", "companions", "stranger", "strangers", "tough", "brutal", "scary", "dangerous",
}
local sometimes = {}
for _, k in ipairs(SOMETIMES) do sometimes[k] = true end
for _, r in ipairs(rules) do
  if type(r[1]) == "string" and sometimes[r[1]] and not r.chance then r.chance = 0.55 end
end

-- Past/-ing/-s forms of a verb all collapse to the base form in cave-man speech. Irregulars
-- supply their source forms; regular verbs get them from the engine's own heuristics.
local function verb(root, to, src, obj)
  local f = E.RegularVerbForms(root)
  return {
    root = root, to = to, obj = obj,
    sourceForms = src or { s = f.s, ing = f.ing, ed = f.ed },
    forms = { s = to, ing = to, ed = to },
  }
end

local function irregular(root, ed, ing, s, to)
  local f = E.RegularVerbForms(root)
  return verb(root, to or root, { s = s or f.s, ing = ing or f.ing, ed = ed })
end

local verbs = {
  irregular("go", "went", "going", "goes", "lumber"), irregular("come", "came", "coming"),
  irregular("see", "saw", "seeing"), irregular("eat", "ate", "eating"),
  irregular("have", "had", "having", "has"), irregular("do", "did", "doing", "does"),
  irregular("say", "said", "saying"), irregular("get", "got", "getting"),
  irregular("take", "took", "taking", nil, "grab"), irregular("make", "made", "making"),
  irregular("find", "found", "finding", nil, "sniff out"), irregular("give", "gave", "giving", nil, "share"),
  irregular("know", "knew", "knowing"), irregular("think", "thought", "thinking"),
  irregular("feel", "felt", "feeling"), irregular("run", "ran", "running"),
  irregular("fight", "fought", "fighting"), irregular("hear", "heard", "hearing"),
  irregular("hold", "held", "holding"), irregular("bring", "brought", "bringing", nil, "haul"),
  irregular("fall", "fell", "falling"), irregular("win", "won", "winning"),
  irregular("buy", "bought", "buying"),
  irregular("sell", "sold", "selling"), irregular("tell", "told", "telling"),
  irregular("sleep", "slept", "sleeping", nil, "hibernate"), irregular("sit", "sat", "sitting"),
  irregular("stand", "stood", "standing"), irregular("keep", "kept", "keeping"),
  irregular("drink", "drank", "drinking"), irregular("swim", "swam", "swimming"),
  irregular("begin", "began", "beginning"), irregular("die", "died", "dying"),
  irregular("hit", "hit", "hitting", nil, "swat"),
  irregular("leave", "left", "leaving"), irregular("meet", "met", "meeting"), irregular("pay", "paid", "paying"),
  irregular("send", "sent", "sending"), irregular("build", "built", "building"),
  irregular("steal", "stole", "stealing", nil, "snatch"),
  -- regular verbs; the object-taking ones read fine bare, so none needs `obj`
  verb("attack", "maul"), verb("kill", "maul"), verb("hunt", "hunt"), verb("heal", "heal"),
  verb("help", "help"), verb("hurt", "hurt"), verb("need", "need"), verb("want", "want"),
  verb("like", "like"), verb("love", "love"), verb("hate", "hate"), verb("fear", "fear"),
  verb("walk", "lumber"), verb("talk", "talk"), verb("wait", "wait"), verb("stay", "stay"),
  verb("follow", "follow"), verb("protect", "bear hug"), verb("defend", "guard"),
  verb("watch", "watch"), verb("listen", "listen"), verb("smell", "smell"),
  verb("look", "sniff"), verb("try", "try"), verb("use", "use"), verb("carry", "carry"),
  verb("move", "move"), verb("call", "call"), verb("ask", "ask"), verb("answer", "answer"),
  verb("jump", "jump"), verb("climb", "climb"), verb("rest", "hibernate"), verb("play", "play"),
  verb("work", "work"), verb("kick", "kick"), verb("bite", "bite"),
  verb("slay", "maul"), verb("destroy", "maul"), verb("scratch", "claw"),
  verb("join", "join"), verb("stop", "stop"), verb("start", "start"), verb("hurry", "hurry"),
  verb("defeat", "maul"), verb("crush", "maul"), verb("fix", "mend"),
  verb("save", "guard"), verb("rescue", "guard"), verb("guard", "guard"), verb("kiss", "nuzzle"),
  verb("share", "share"), verb("learn", "learn"), verb("remember", "remember"),
  verb("trade", "trade"), verb("open", "open"), verb("enter", "enter"), verb("explore", "sniff around"),
  verb("invite", "invite"), verb("visit", "visit"), verb("travel", "lumber"),
  verb("cook", "cook"),
}
-- a few verbs read better in bear dress ("growl" for say, "guzzle" for drink); the tests pin
-- heal/eat/run to themselves
for _, v in ipairs(verbs) do
  if v.root == "say" then v.to = "growl"; v.forms = { s = "growl", ing = "growl", ed = "growl" }
  elseif v.root == "drink" then v.to = "guzzle"; v.forms = { s = "guzzle", ing = "guzzle", ed = "guzzle" }
  elseif v.root == "kick" then v.to = "swat"; v.forms = { s = "swat", ing = "swat", ed = "swat" }
  end
end
-- "sniff out" ends in a bare particle and is transitive
for _, v in ipairs(verbs) do if v.root == "find" then v.obj = true end end

-- Words that are neither plain plural/-ly strips nor verbs: irregular forms and cave-man swaps.
local modifiers = {
  gone = "go", been = "", mice = "mouse", wolves = "wolf", men = "two-leg", women = "two-leg she",
  quickly = "fast", quick = "fast", slowly = "slow", terrible = "bad", horrible = "bad",
  awful = "bad", amazing = "good", wonderful = "good", huge = "big", enormous = "big",
  giant = "big", tiny = "small", little = "small", angry = "mad", furious = "mad",
  beautiful = "pretty", scared = "afraid", frightened = "afraid", injured = "hurt",
  wounded = "hurt", dead = "dead", soon = "soon",
  -- Lexicon pre-renames restored: loot/park/mounted came in as spoils/glade/astride.
  spoils = "loot", glade = "park", astride = "on steed",
}

-- Word-sense collisions on the Lexicon's pre-renames: "mount" arrives as "steed" and "farm" as
-- "gather". After a determiner they are nouns again; otherwise "steed" is the verb "ride".
local determiners = {
  "a", "an", "the", "my", "your", "his", "her", "its", "our", "their", "this", "that", "some",
  "bear's", "cub's", "cubs'", "good", "big", "new", "old", "own", "on",
}
local guards = {
  { word = "steed", notAfter = determiners, to = "ride" },
  { word = "steeds", notAfter = determiners, to = "ride" },
  { word = "gather", after = determiners, to = "farm" },
  { word = "gathers", after = determiners, to = "farm" },
}

local keep = {
  this = true, his = true, hers = true, its = true, ours = true, yours = true, was = true, has = true,
  does = true, yes = true, always = true, perhaps = true, sometimes = true, besides = true, towards = true,
  news = true, gas = true, lens = true, cubs = true, bears = true, us = true, as = true, is = true,
  only = true, family = true, early = true, reply = true, apply = true, supply = true, ally = true,
  holy = true, ugly = true, belly = true, daily = true, lonely = true, friendly = true, lovely = true,
  silly = true, likely = true, unlikely = true, jelly = true, bully = true, rally = true, assembly = true,
  july = true, italy = true, fly = true, lily = true, butterfly = true, anomaly = true,
  ["bear-ly"] = true, ["paws-itively"] = true, ["un-bear-able"] = true,
}

-- Words the caveman drops entirely.
local dropped = {
  a = true, an = true, the = true, is = true, are = true, am = true, was = true, were = true,
  be = true, been = true, being = true, will = true, shall = true,
  very = true, really = true, quite = true, just = true, actually = true, basically = true,
  totally = true, simply = true, literally = true, definitely = true, absolutely = true,
}

-- Caveman speech drops the "to" in an infinitive after these verbs: "need to eat" -> "need eat".
local toDropAfter = {
  need = true, needs = true, needed = true, want = true, wants = true, wanted = true,
  like = true, likes = true, liked = true, love = true, loves = true, try = true, tries = true,
  tried = true, have = true, has = true, had = true, go = true, goes = true, went = true,
}
local function dropTo(s)
  return (s:gsub("(%a+)(%s+)([Tt]o)(%s+)", function(prev, sp)
    if toDropAfter[prev:lower()] then return prev .. sp end
  end))
end

local function simple(w)
  if w:find("'") then return nil end
  local lw = w:lower()
  if dropped[lw] then return "" end
  if keep[lw] or #lw <= 3 then return nil end
  if #lw > 4 and lw:sub(-2) == "ly" then return "" end
  if lw:find("ss$") or lw:find("us$") or lw:find("is$") then return nil end
  local stem
  if lw:find("ies$") and #lw > 4 then stem = w:sub(1, -4) .. (w:sub(-3, -3):find("%u") and "Y" or "y")
  elseif lw:find("lves$") then stem = w:sub(1, -4) .. "f"
  elseif lw:find("wives$") or lw:find("knives$") then stem = w:sub(1, -4) .. "fe"
  elseif lw:find("[sxz]es$") or lw:find("[cs]hes$") or lw:find("oes$") then stem = w:sub(1, -3)
  elseif lw:find("s$") then stem = w:sub(1, -2) end
  return stem
end

-- A growl is a rare, context-triggered reaction (never a default wrapper): only on a line about
-- fighting or danger, and only once enough messages have passed since the last one.
local growlWords = { "maul", "danger", "enemy", "brawl", "grizzly" }
local growls = { "grr", "*growls low*", "*bares claws*" }
local sinceGrowl = 99

local function maybeGrowl(s)
  sinceGrowl = sinceGrowl + 1
  if sinceGrowl < 12 or math.random() >= 0.12 then return s end
  local hit = false
  for _, w in ipairs(growlWords) do if s:find(w, 1, true) then hit = true break end end
  if not hit then return s end
  sinceGrowl = 0
  if not E.EndsWithMark(s) then s = s .. "." end
  return s .. " " .. E.Pick(growls)
end

ns.RegisterVoiceV2({
  meta = {
    id = "bear",
    label = "Bear form",
    kind = "form",
    raceTokens = {},
    allLower = true,
    levelOrder = { "light" },
    -- Cave-man grammar is structural, not optional flavor, so the density budget never trips.
    levels = { light = { densityCap = 1000 } },
  },

  morphology = {},

  semantics = {
    verbs = verbs,
    modifiers = modifiers,
    phrases = rules,
    guards = guards,
  },

  hooks = {
    postTranslate = function(text, _, ctx)
      local kind = E.SentenceType(text)
      keep[myName():lower()] = true
      -- The engine lowercases allLower output before restoring the stash, so proper nouns the
      -- shield stage stashed would come back capitalized; a bear never capitalizes.
      for i, v in ipairs(ctx.saved or {}) do
        if v:find("^%u[%a']*$") then ctx.saved[i] = v:lower() end
      end
      local s = dropTo(text)
      s = E.MapWords(s, simple)
      s = E.Tidy(s)
      if ctx.extras and not s:find("%?%s*$") then s = maybeGrowl(s) end
      return s
    end,
    addressForTarget = {
      female = { brother = "sister" },
      male = { sister = "brother" },
    },
  },
})
