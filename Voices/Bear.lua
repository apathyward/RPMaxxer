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
  _tails = { ", cub", ", rawr" },
  yes = { "yes", "rawr, yes", "*nods*" },
  no = { "no", "*grunts* no", "bear say no" },
  ok = { "okay", "fine", "*grunts* okay" },
  nice = { "good", "*happy rumble*", "good, good", "shiny" },
  laugh = { "huff huff", "*snorts*", "rawr ha" },
  careful = { "careful cub", "*sniffs* danger", "watch out cub" },
  behind = { "behind cub" },
  heal = { "bear hurt. heal", "ow. heal bear", "heal bear now" },
  mana = { "bear tired", "bear no magic" },
  back = { "bear back", "bear here again" },
  brb = { "bear go, come back soon", "bear back soon" },
  afk = { "bear go nap", "bear away bit" },
  wp = { "good hunt", "cub did good", "*approving grunt*" },
  yw = { "*grunts*", "cub welcome" },
  idk = { "bear not know", "*tilts head*" },
  agree = { "same", "bear agree", "*nods*" },
  maybe = { "maybe", "*shrugs*" },
  ofcourse = { "of course", "yes, yes" },
  noway = { "no way", "never" },
  really = { "really?", "*tilts head* really?" },
  wow = { "rawr", "*wide eyes*" },
  damn = { "grr", "*growls*" },
  ohno = { "oh no", "*whines*" },
  stop = { "stop", "*growls* stop" },
  go = { "go now", "come cub", "hurry cub" },
  attack = { "bear smash", "rawr, attack", "*charges*" },
  run = { "run cub", "run, run" },
  whatever = { "*shrugs*", "bear not care" },
  friend = { "cub", "brother", "sister" },
  friends = { "cubs", "all cubs" },
  please = { "please", "please cub" },
  wait = { "wait", "wait cub", "*sits* wait" },
  help = { "help bear", "help, cub" },
  ready = { "bear ready", "ready, rawr" },
  where = { "where cub?", "where all cubs?" },
  follow = { "follow bear", "this way cub" },
  omw = { "bear coming", "bear come now" },
  inc = { "danger come", "*growls* incoming" },
  sorry = { "sorry cub", "*ears droop* sorry" },
  wb = { "cub back, good", "welcome back cub" },
  welcome = { "welcome cub", "welcome to cave" },
  goodluck = { "good hunt cub", "luck, cub" },
  gtg = { "bear go now", "bear must go" },
  fight = { "fight", "rawr, fight" },
  why = { "why?", "bear not understand why", "why, cub?" },
  what = { "what?", "what happen?", "*tilts head* what?" },
  howlong = { "how long?", "bear wait how long?" },
  who = { "who dat?", "*sniffs* who?" },
  anyone = { "anyone here?", "*sniffs around* anyone?" },
}

local rules = E.Everyday(everyday, {
  -- yall / y'all / you guys arrive here as "you all", handled by the deterministic
  -- "you all" -> "all cubs" rule further down (never a random choice, so it can never leak
  -- the untranslated "all of you" back out).
  -- Greetings in bear-speak, ahead of the lexicon's generic forms (greetings/ho/hail/farewell).
  { "hello there", { "rawr, hello", "hello cub", n .. " sniff cub, hello", "*grunts* hello" } }, { "hello", { "rawr, hello", "hello cub", n .. " sniff cub, hello", "*grunts* hello", n .. " sniff, hello cub", "rawr, " .. n .. " here" } },
  { "hi there", { "rawr, hello", "hello cub" } }, { "hi", { "rawr, hello", "hello cub", "*grunts* hello" } }, { "hiya", { "rawr, hello", "hello cub" } },
  { "hey there", { "rawr, hello", "hello cub" } }, { "hey", { "rawr", "hello cub", "*grunts*" } }, { "howdy", { "rawr, hello", "hello cub" } },
  { "yo", { "rawr", "hello cub" } }, { "greetings", { "rawr, hello", "hello cub" } }, { "hail", { "rawr, hello", "hello cub" } }, { "ho", { "rawr", "hello cub" } }, { "well met", { "hello cub", n .. " sniff cub, hello" } },
  { "goodbye", { "bear go now", n .. " go cave", "rawr, bye cub", n .. " sleep now" } }, { "bye", { "bear go now", n .. " go cave", "rawr, bye cub", n .. " go sniff now", "cave call. bye cub" } }, { "farewell", { "bear go now", n .. " go cave", "rawr, bye cub" } },
  { "see you later", { n .. " see cub later", "bear go now" } }, { "until next time", { n .. " see cub later", "bear go now" } }, { "cya", { "bear go now", n .. " go cave" } },
  { "good morning", { "sun up. good", "good sun-up cub", n .. " smell sun. good", "sun up, cub up too" } }, { "good day", { "sun up. good", "good sun-up cub" } },
  { "good evening", { "sun go down soon", "dark come. good", "dark come. good, cub" } }, { "good afternoon", { "sun high. good", "good sun cub" } }, { "good night", { "dark time. sleep cub", n .. " sleep now. cub sleep too", n .. " go cave. sleep tight cub", "dark now. dream of honey" } },
  { "what news", { "what cub smell?", "what cub bring " .. n .. "?" } },
  { "i will mine", n .. " dig" }, { "i can mine", n .. " can dig" }, { "mine the", "dig" },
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
  { "thank you very much", n .. " thank cub much" }, { "thank you", n .. " thank cub" },
  { "thanks", n .. " thank" }, { "my apologies", n .. " sorry" }, { "my apology", n .. " sorry" },
  { "sorry", n .. " sorry" }, { "pardon me", n .. " sorry" }, { "excuse me", n .. " sorry" },
  { "i think", n .. " think" }, { "i believe", n .. " think" }, { "i understand", n .. " understand" },
  { "i see", n .. " see" }, { "well fought", "good fight" }, { "fine fight", "good fight" },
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
  { "food", "honey" }, { "gold", "shiny" }, { "coin", "shiny" }, { "money", "shiny" }, { "home", "cave" },
  { "house", "cave" }, { "hut", "cave" }, { "inn", "cave" }, { "tavern", "cave" },
  { "shop", "cave of shiny" }, { "market", "shiny place" },
  { "look at", "sniff at" }, { "look for", "sniff for" }, { "look after", "guard" }, { "look out", "watch out" },
  { "look", "sniff" }, { "notice", "smell" },
  { "letter", "scratch" }, { "book", "paper" }, { "tome", "paper" },
  { "mom", "mama bear" }, { "mother", "mama bear" },
  { "dad", "papa bear" }, { "father", "papa bear" }, { "kids", "cubs" }, { "kid", "cub" }, { "baby", "cub" },
  { "children", "cubs" }, { "child", "cub" }, { "younglings", "cubs" }, { "youngling", "cub" },
  { "champion", "big enemy" }, { "boss", "big enemy" }, { "enemy", "enemy" }, { "tomorrow", "next sun" },
  { "yesterday", "last sun" }, { "morning", "sun-up" }, { "night", "dark time" }, { "winter", "cold time" },
  { "tired", "sleepy" }, { "weary", "sleepy" }, { "famished", "need honey" }, { "hungry", "need honey" },
  { "lol", n .. " laugh" }, { "ha", n .. " laugh" }, { "wow", "rawr" }, { "ok", "ok" }, { "very well", "ok" },
  { "mighty", "strong" }, { "great", "strong" }, { "awesome", "strong" }, { "dangerous", "danger" },
  { "dungeon", "deep cave" }, { "raid", "big hunt" }, { "quest", "hunt" }, { "party", "pack" },
  { "group", "pack" }, { "guild", "clan" }, { "monster", "beast" }, { "monsters", "beast" },
  { "weapon", "claw" }, { "armor", "thick hide" }, { "potion", "magic juice" }, { "forest", "woods" },
  { "right now", "now" }, { "give up", "quit" }, { "run away", "flee" }, { "of course", "sure" },
  -- Lexicon pre-renames (steed/spoils/glade/bore the burden) that read badly in cave-man
  { "bore the burden", "carry" }, { "greetings there", { "rawr, hello", "hello cub" } },
  { "ho there", { "rawr", "hello cub" } },
  { "need to steed", "need ride" }, { "need steed", "need ride" }, { "must steed", "must ride" },
  { "will steed", "ride" }, { "to steed", "ride" }, { "can steed", "can ride" },
  { "steed up", "ride" }, { "i steed", n .. " ride" }, { "i will steed", n .. " ride" },
  { "we steed", n .. " and cub ride" }, { "will glade", "park" }, { "to glade", "park" },
  { "i glade", n .. " park" }, { "will gather", "gather" },
})

for _, r in ipairs(rules) do r[2] = dyn(r[2]) end

-- Past/-ing/-s forms of a verb all collapse to the base form in cave-man speech. Irregulars
-- supply their source forms; regular verbs get them from the engine's own heuristics.
local function verb(root, to, src)
  local f = E.RegularVerbForms(root)
  return {
    root = root, to = to,
    sourceForms = src or { s = f.s, ing = f.ing, ed = f.ed },
    forms = { s = to, ing = to, ed = to },
  }
end

local function irregular(root, ed, ing, s)
  local f = E.RegularVerbForms(root)
  return verb(root, root, { s = s or f.s, ing = ing or f.ing, ed = ed })
end

local verbs = {
  irregular("go", "went", "going", "goes"), irregular("come", "came", "coming"),
  irregular("see", "saw", "seeing"), irregular("eat", "ate", "eating"),
  irregular("have", "had", "having", "has"), irregular("do", "did", "doing", "does"),
  irregular("say", "said", "saying"), irregular("get", "got", "getting"),
  irregular("take", "took", "taking"), irregular("make", "made", "making"),
  irregular("find", "found", "finding"), irregular("give", "gave", "giving"),
  irregular("know", "knew", "knowing"), irregular("think", "thought", "thinking"),
  irregular("feel", "felt", "feeling"), irregular("run", "ran", "running"),
  irregular("fight", "fought", "fighting"), irregular("hear", "heard", "hearing"),
  irregular("hold", "held", "holding"), irregular("bring", "brought", "bringing"),
  irregular("fall", "fell", "falling"), irregular("win", "won", "winning"),
  irregular("buy", "bought", "buying"),
  irregular("sell", "sold", "selling"), irregular("tell", "told", "telling"),
  irregular("sleep", "slept", "sleeping"), irregular("sit", "sat", "sitting"),
  irregular("stand", "stood", "standing"), irregular("keep", "kept", "keeping"),
  irregular("drink", "drank", "drinking"), irregular("swim", "swam", "swimming"),
  irregular("begin", "began", "beginning"), irregular("die", "died", "dying"),
  irregular("hit", "hit", "hitting"),
  -- regular verbs; the object-taking ones read fine bare, so none needs `obj`
  verb("attack", "smash"), verb("kill", "kill"), verb("hunt", "hunt"), verb("heal", "heal"),
  verb("help", "help"), verb("hurt", "hurt"), verb("need", "need"), verb("want", "want"),
  verb("like", "like"), verb("love", "love"), verb("hate", "hate"), verb("fear", "fear"),
  verb("walk", "walk"), verb("talk", "talk"), verb("wait", "wait"), verb("stay", "stay"),
  verb("follow", "follow"), verb("protect", "guard"), verb("defend", "guard"),
  verb("watch", "watch"), verb("listen", "listen"), verb("smell", "smell"),
  verb("look", "sniff"), verb("try", "try"), verb("use", "use"), verb("carry", "carry"),
  verb("move", "move"), verb("call", "call"), verb("ask", "ask"), verb("answer", "answer"),
  verb("jump", "jump"), verb("climb", "climb"), verb("rest", "rest"), verb("play", "play"),
  verb("work", "work"), verb("kick", "kick"), verb("bite", "bite"),
}

-- Words that are neither plain plural/-ly strips nor verbs: irregular forms and cave-man swaps.
local modifiers = {
  gone = "go", been = "", mice = "mouse", wolves = "wolf", men = "man", women = "woman",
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

local closers = { "Rawr.", "*growl*", "*huffs*", "*grunts*" }
local openers = { "*grunts*", "Rawr.", "*huffs*" }

-- Bear keeps third-person self-reference, so only tails (no name-dependent lead-ins) are added.
local sentenceStyles = {
  question = { lead = { "*tilts head*" }, chance = 0.2 },
  exclamation = { tail = { "Rawr!" }, chance = 0.2 },
}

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
      if ctx.extras then s = E.ApplySentenceStyle(s, kind, sentenceStyles) end
      s = E.Tidy(s)
      if ctx.extras then
        if math.random() < 0.08 then s = E.Pick(openers) .. " " .. s end
        if math.random() < 0.15 and not s:find("%?%s*$") then
          if not E.EndsWithMark(s) then s = s .. "." end
          s = s .. " " .. E.Pick(closers)
        end
      end
      return s
    end,
    addressForTarget = {
      female = { brother = "sister" },
      male = { sister = "brother" },
    },
  },
})
