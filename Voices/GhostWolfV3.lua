-- Ghost Wolf form: a shaman bound to the wolf spirit. Unlike the druid forms, the shaman's mind
-- stays their own, so this reads as wind- and ancestor-touched speech, not animal grunting.
-- Normal: spirit vocabulary. Thick: commas become a trailing pause and the odd spirit-howl creeps in.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  yes = { "yes, the spirits agree", "aye, packmate", "yes, the ancestors nod" },
  no = { "no, the spirits say no", "nay, packmate", "no, the wind says no" },
  ok = { "very well, the spirits allow", "the spirits agree", "so it shall be" },
  nice = { "the spirits are pleased", "paw-sitively good", "a fine hunt" },
  laugh = { "ha, wolfish", "hah, the spirits chuckle", "ha, a wolf's grin" },
  careful = { "careful, the spirits whisper danger", "careful, pack", "mind the hunt" },
  behind = { "they stalk behind you", "prey behind you" },
  heal = { "the spirits wane, heal me", "mend me, shaman-kin", "heal me, my spirit thins" },
  mana = { "my spirit grows thin", "no spirit left in me" },
  back = { "the wolf returns", "back from the spirit-walk" },
  brb = { "back soon, pack", "the wolf steps into the mist" },
  afk = { "the wolf rests a moment", "away, the wolf sleeps beneath the moon" },
  wp = { "fine hunt, pack", "the spirits honor that", "well hunted" },
  yw = { "the pack provides", "the spirits share it freely" },
  idk = { "the spirits have not shown me", "the ancestors have not whispered it" },
  agree = { "the pack agrees", "same, the spirits agree", "agreed, packmate" },
  maybe = { "perhaps, the winds shift", "maybe, the spirits are silent" },
  ofcourse = { "of course, pack", "of course, the spirits know it" },
  noway = { "never, the spirits forbid", "no way, not even the ancestors would" },
  really = { "truly?", "really, packmate?" },
  wow = { "by the spirits", "the ancestors stir" },
  damn = { "spirits curse it", "ghost-bitten luck", "cursed moon" },
  ohno = { "the spirits warn, oh no", "oh no, the wind turns" },
  stop = { "hold, pack", "stop, the spirits say stop" },
  go = { "let's spirit-walk", "race with me", "come, the moon rises" },
  attack = { "fangs out, pack", "hunt them down", "pounce" },
  run = { "scatter, pack", "flee", "race on" },
  whatever = { "the winds do not care", "whatever, the moon will rise anyway" },
  friend = { "friend", "packmate", "brother", "sister" },
  friends = { "friends", "the pack" },
  please = { "please, pack", "if the spirits allow" },
  wait = { "hold, pack", "wait, the wolf lingers", "one moment, the wind is slow" },
  help = { "help, pack", "the pack is needed", "lend me a paw" },
  ready = { "the wolf is ready", "ready, pack", "ready, the moon is high" },
  where = { "where is the pack?", "where do you roam?" },
  follow = { "race with me, pack", "follow my scent" },
  omw = { "the wolf comes", "spirit-walking to you now" },
  inc = { "the spirits warn, incoming", "the pack's prey approaches" },
  sorry = { "my apologies, packmate", "forgive me, the spirits are watching" },
  thanks = { "i am grateful", "the pack thanks you", "thanks, packmate", "the wind carries my thanks", "my thanks, friend" },
  congrats = { "a fine hunt", "the pack is proud", "well run, packmate", "the spirits smile on you", "congratulations, packmate" },
  disagree = { "i disagree, packmate", "the wind says otherwise", "not so", "my nose says no" },
  wb = { "welcome back", "the pack is whole again" },
  welcome = { "welcome to the pack", "welcome, spirit-kin" },
  goodluck = { "good hunting", "spirits race beside you" },
  gtg = { "the wolf must dash", "the moon beckons me away" },
  fight = { "fangs out", "the hunt begins" },
  why = { "why?", "why, pack-mate?", "why do the spirits ask it?" },
  what = { "what?", "what do you say, packmate?" },
  howlong = { "how long?", "how long must the wolf wait?" },
  who = { "who goes there?", "who is on the wind?" },
  anyone = { "anyone there?", "does anyone hear the pack?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "the spirits greet you", "hoy, spirit-kin", "hoy", "the ancestors watch you", "the wind carries your scent", "good scent, packmate" }
local greetBye = { "race with the ancestors", "until the spirits hail again", "the winds carry you", "fare swift. the pack remembers" }
local greetMorning, greetEvening, greetNight = { "the sun spirit rises, good morning", "the sun spirit wakes with you" }, { "the spirits gather at dusk, good evening", "the pack gathers as the light fades" }, { "rest, the ancestors keep watch", "good night, spirit-kin", "the stars keep watch" }
local greetWhatNews = { "what moves the spirit", "what stirs the wind", "speak, packmate", "what troubles the pack", "what does the pack need", "speak, the spirits are listening" }
local rules = E.Everyday(everyday, {
  -- heavy only: deeper spirit-trance wording (light keeps the plain word)
  { "stuck", { light = "stuck", heavy = "snared" } },
  { "tips", { light = "tips", heavy = "scent-tips" } },
  { "items", { light = "items", heavy = "bones and trinkets" } },
  { "blessing", { light = "blessing", heavy = "spirit blessing" } },
  { "plan", { light = "plan", heavy = "hunt plan" } },
  { "graveyard", { light = "graveyard", heavy = "bone-yard" } },
  { "water", { light = "water", heavy = "spring water" } },
  { "helmet", { light = "helmet", heavy = "pelt helm" } },
  { "reward", { light = "reward", heavy = "spoils of the hunt" } },
  { "time", { light = "time", heavy = "moon-time" } },
  { "tomorrow", { light = "tomorrow", heavy = "at moonrise" } },
  { "thief", { light = "thief", heavy = "den-raider" } },
  { "rogue", { light = "rogue", heavy = "shadow-stalker" } },
  { "follow me", { light = "follow me", heavy = "follow me, pack" } },
  { "together", { light = "together", heavy = "as one pack" } },
  { "watch out", { light = "watch out", heavy = "the spirits warn you" } },
  { "strong", { light = "strong", heavy = "strong as the alpha" } },
  { "quiet", { light = "quiet", heavy = "quiet as a prowling wolf" } },
  { "chest", { light = "chest", heavy = "spirit cache" } },
  { "mana", { light = "mana", heavy = "spirit" } },
  { "safe", { light = "safe", heavy = "safe within the pack" } },
  { "lost", { light = "lost", heavy = "lost from the pack" } },
  { "herbs", { light = "herbs", heavy = "spirit herbs" } },
  { "cave", { light = "cave", heavy = "wolf den" } },
  { "nobody", { light = "nobody", heavy = "no wolf" } },
  { "blade", { light = "blade", heavy = "fang of steel" } },
  { "behind us", { light = "behind us", heavy = "at our backs" } },
  { "behind you", { light = "behind you", heavy = "at your back" } },
  { "behind me", { light = "behind me", heavy = "at my back" } },
  { "rest", { light = "rest", heavy = "rest in the den" } },
  { "group", { light = "group", heavy = "pack" } },
  { "please", { light = "please", heavy = "please, packmate" } },
  { "ready", { light = "ready", heavy = "ready for the hunt" } },
  { "damage", { light = "damage", heavy = "fang damage" } },
  { "yes", { light = "aye", heavy = "aye, by the ancestors" } },
  { "ok", { light = "the spirits agree", heavy = "the spirits agree, packmate" } },
  { "okay", { light = "the spirits agree", heavy = "the spirits agree, packmate" } },
  { "sorry", { light = "my apologies", heavy = "my apologies, spirit-kin" } },
  { "thank you", { light = "my spirit thanks you", heavy = "my spirit thanks you, alpha" } },
  { "good", { light = "good", heavy = "good as the hunt" }, chance = 0.5 },
  { "why not", "why not" }, { "to see you", "to see you" }, { "to see u", "to see you" },
  { "the kill", "the prey" }, { "my kill", "my prey" }, { "your kill", "your prey" }, { "his kill", "his prey" }, { "her kill", "her prey" }, { "our kill", "our prey" }, { "a kill", "a prey" },
  { "you all", { "all of you", "the pack" } }, -- yall / y'all / you guys arrive here as "you all"
  { "hello there", greetHello }, { "hello", greetHello }, { "hi there", greetHello }, { "hi", greetHello }, { "hiya", greetHello }, { "hey there", greetHello }, { "hey", greetHello }, { "howdy", greetHello }, { "yo", greetHello }, { "greetings", greetHello }, { "hail", greetHello }, { "ho", greetHello }, { "well met", greetHello },
  { "goodbye", greetBye }, { "bye", greetBye }, { "farewell", greetBye }, { "see you later", greetBye }, { "see you", greetBye }, { "until next time", greetBye }, { "cya", greetBye },
  { "good morning", greetMorning }, { "good day", greetMorning }, { "good evening", greetEvening }, { "good afternoon", greetEvening }, { "good night", greetNight },
  { "what news", greetWhatNews }, { "how fare you", greetWhatNews },
  { "how are you", { "the spirit burns strong in me", "the wind carries me well", "steady as the wind", "the ancestors keep me well", "strong, and you" } },
  { "how are you today", { "the spirit burns strong today", "the wind carries me well today", "steady as the wind today", "the ancestors keep me well today", "strong today, and you" } },
  { "how are you doing", { "the spirit burns strong in me", "the wind carries me well", "steady as the wind", "the ancestors keep me well", "strong, and you" } },
  { "how's it going", { "the spirit burns strong in me", "the wind carries me well", "steady as the wind", "the ancestors keep me well", "strong, and you" } },
  { "what's up", { "what moves the spirit", "what stirs the wind", "speak, packmate", "what troubles the pack", "what stirs tonight" } },
  { "what is up", { "what moves the spirit", "what stirs the wind", "speak, packmate", "what troubles the pack", "what stirs tonight" } },
  { "nice to meet you", { "the spirits welcome you", "a good scent, packmate", "a good scent, new friend", "the pack grows", "welcome to the hunt" } },
  { "pleased to meet you", { "the spirits welcome you", "a good scent, packmate", "a good scent, new friend", "the pack grows", "welcome to the hunt" } },
  { "my name is", { "the spirits name me", "I race as", "the pack knows me as", "my name on the wind is", "name me" } },
  { "yes", "aye" }, { "aye", "aye" }, { "ok", "the spirits agree" }, { "okay", "the spirits agree" },
  { "very well", "the spirits agree" }, { "alright", "the spirits agree" }, { "all right", "the spirits agree" },
  { "sure", "aye" }, { "indeed", "aye" }, { "no", "nay" }, { "no problem", "no trouble on the wind" },
  { "thank you", { "my spirit thanks you", "the ancestors thank you", "I am grateful, packmate", "you have my gratitude" } },
  { "thanks", { "my spirit thanks you", "the pack is grateful", "the ancestors thank you", "I am grateful" } },
  { "sorry", "my apologies" }, { "my apologies", "my apologies" },
  { "good luck", { "may the wind guide you", "good hunting" } },
  { "wow", "the spirits stir" }, { "ha", "hah" }, { "ha ha", "hah" }, { "heh", "hah" },
  -- the world, spirit-touched
  { "friend", "packmate" }, { "friends", "packmates" }, { "enemy", "prey" }, { "enemies", "prey" },
  { "everyone", "the whole pack" }, { "people", "pack" }, { "guys", "pack" }, { "party", "pack" }, { "team", "pack" }, { "raid", "great pack" },
  { "leader", "alpha" }, { "champion", "alpha" }, { "champions", "alphas" }, { "band", "pack" },
  { "home", "the den" }, { "go home", "return to the den" }, { "going home", "returning to the den" }, { "house", "den" }, { "town", "den-town" }, { "city", "great den" },
  { "inn", "howling den" }, { "tavern", "howling den" },
  { "weapon", "fang" }, { "weapons", "fangs" }, { "sword", "fang of steel" }, { "battle", "hunt" }, { "battles", "hunts" },
  { "food", "meat" }, { "dinner", "a feast of meat" },
  { "boss", "alpha" }, { "bosses", "alphas" }, { "dungeon", "dark den" }, { "quest", "hunt" },
  { "fast", "swift as the wind" }, { "quickly", "swift as the wind" },
  { "angry", "snarling" }, { "mad", "snarling" }, { "happy", "howling with joy" },
  { "tired", "spirit-worn" }, { "weary", "spirit-worn" },
  { "gold", "trinkets" }, { "coin", "trinkets" }, { "money", "trinkets" },
  { "hurry", "race with the wind" }, { "afraid", "spirit-shaken" }, { "scared", "spirit-shaken" },
  { "spooky", "ghostly" }, { "creepy", "ghostly" }, { "dark", "moonless" }, { "danger", "peril" }, { "totem", "spirit anchor" },
  { "positive", "paw-sitive" }, { "definitely", "paw-sitively" }, { "absolutely", "paw-sitively" },
  { "by myself", "as a lone wolf" }, { "on my own", "as a lone wolf" },
  { "at night", "by moonlight" }, { "tonight", "this moonlit night" },
  { "you are wrong", "you bark up the wrong tree" }, { "liar", "one who cries wolf" },
  { "i heard", "the spirits whisper" }, { "i hear", "the spirits whisper" }, { "rumor", "whisper of the spirits" }, { "rumors", "whispers of the spirits" },
  { "teamwork", "pack mentality" }, { "ancestor", "ancestor spirit" },
  { "let us eat", "let us wolf down some meat" }, { "let's eat", "let's wolf down some meat" },
  { "call forth", "howl forth" },
  -- Lexicon pre-renames restored (loot/tank/horse/house/gold arrive renamed)
  { "wrathful", "snarling" }, { "an wrathful", "snarling" }, { "my hut", "my den" },
  -- verb idioms the verb table cannot carry
  { "want to", "hunger to" }, { "wants to", "hungers to" }, { "wanted to", "hungered to" }, { "wanting to", "hungering to" },
  { "try to", "strive to" }, { "tries to", "strives to" }, { "tried to", "strove to" }, { "trying to", "striving to" },
  { "come here", "come to me" }, { "come with me", "race with me" }, { "come on", "come, pack" },
  { "a drink", "a draught" }, { "the drink", "the draught" }, { "good drink", "good draught" },
  { "go to", "prowl to" }, { "goes to", "prowls to" }, { "went to", "prowled to" }, { "go with", "prowl with" }, { "go there", "prowl there" },
  { "go away", "prowl away" }, { "go out", "prowl out" }, { "go in", "prowl in" }, { "go back", "prowl back" }, { "go ahead", "prowl ahead" }, { "go now", "prowl now" },
  { "look for", "sniff for" }, { "looks for", "sniffs for" }, { "looked for", "sniffed for" }, { "looking for", "sniffing for" },
  { "look at", "peer at" }, { "looks at", "peers at" }, { "looked at", "peered at" }, { "looking at", "peering at" },
  { "is called", "is named" }, { "are called", "are named" }, { "was called", "was named" }, { "be called", "be named" },
  { "to sleep", "to slumber" }, { "some sleep", "some slumber" }, { "go to sleep", "curl up and slumber" },
  -- nouns (an->a fixes for vowel-initial sources, which the engine does not repair)
  { "an enemy", "a foe" }, { "an armor", "a thick pelt" }, { "an old", "a grizzled" }, { "an easy", "a simple" }, { "an evil", "a foul" },
  { "armor", "thick pelt" }, { "armour", "thick pelt" }, { "armors", "thick pelts" },
  { "kid", "pup" }, { "kids", "pups" }, { "youngling", "pup" }, { "younglings", "pups" },
  { "man", "two-leg" }, { "men", "two-legs" }, { "woman", "two-leg" }, { "women", "two-legs" },
  { "king", "alpha king" }, { "kings", "alpha kings" },
  { "night elf", "night elf" }, { "night elves", "night elves" }, { "night", "moonlit night" }, { "nights", "moonlit nights" },
  { "day", "sunlit day" }, { "days", "sunlit days" },
  { "player", "wanderer" }, { "players", "wanderers" }, { "healer", "spirit-mender" }, { "healers", "spirit-menders" },
  { "road", "trail" }, { "roads", "trails" }, { "path", "trail" }, { "paths", "trails" },
  { "companion", "pup" }, { "companions", "pups" },
  { "warband", "pack" }, { "warbands", "packs" }, { "task", "hunt" }, { "tasks", "hunts" },
  { "swords", "fangs of steel" }, { "ale", "spirit-brew" },
  { "hut", "den" }, { "steed", "horse" }, { "spoils", "bounty" }, { "shield-bearer", "guard" }, { "tank", "guard" },
})

-- Rare, context-triggered howl: only on heavy-trance exclamations, with a long gap between uses.
local howls = { "The spirits howl!", "Awooo!", "The moon hears us!" }
local sinceHowl = 99
local sentenceStyles = {
  exclamation = { tail = howls, chance = 0.04 },
}

local genderSwaps = {
  female = { brother = "sister" },
  male = { sister = "brother" },
}

ns.RegisterVoiceV2({
  meta = {
    id = "ghostwolf",
    label = "Ghost Wolf form",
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
      { root = "travel", to = "spirit-walk", regular = true },
      { root = "walk", to = "pad", regular = true },
      { root = "kill", to = "hunt down", obj = true, regular = true, forms = { s = "hunts down", ing = "hunting down", ed = "hunted down" } },
      { root = "fight", to = "hunt", regular = true },
      { root = "attack", to = "pounce on", obj = true, regular = true, forms = { s = "pounces on", ing = "pouncing on", ed = "pounced on" } },
      { root = "find", to = "track", regular = true, sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { ed = "tracked" } },
      { root = "search", to = "sniff out", obj = true, regular = true, forms = { s = "sniffs out", ing = "sniffing out", ed = "sniffed out" } },
      { root = "shout", to = "howl", regular = true },
      { root = "yell", to = "howl", regular = true },
      { root = "scream", to = "howl", regular = true },
      { root = "help", to = "aid", regular = true },
      { root = "heal", to = "mend", regular = true },
      { root = "bring", to = "fetch", regular = true, sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { ed = "fetched" } },
      { root = "give", to = "grant", regular = true, sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { ed = "granted" } },
      { root = "take", to = "claim", regular = true, sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { ed = "claimed" } },
      { root = "wait", to = "linger", regular = true },
      { root = "run", to = "dash", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "dashes", ing = "dashing", ed = "dashed" } },
      { root = "say", to = "growl", sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = "growls", ing = "growling", ed = "growled" } },
      { root = "tell", to = "howl to", obj = true, sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { s = "howls to", ing = "howling to", ed = "howled to" } },
      { root = "think", to = "sense", sourceForms = { s = "thinks", ing = "thinking", ed = "thought" }, forms = { s = "senses", ing = "sensing", ed = "sensed" } },
      { root = "see", to = "spot", sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = { s = "spots", ing = "spotting", ed = "spotted" } },
      { root = "leave", to = "slip out of", obj = true, sourceForms = { s = "leaves", ing = "leaving", ed = "left" }, forms = { s = "slips out of", ing = "slipping out of", ed = "slipped out of" } },
      { root = "stay", to = "bide", regular = true, forms = { s = "bides", ing = "biding", ed = "bided" } },
      { root = "follow", to = "trail", regular = true },
      { root = "join", to = "run with", obj = true, regular = true, forms = { s = "runs with", ing = "running with", ed = "ran with" } },
      { root = "use", to = "wield", regular = true, forms = { s = "wields", ing = "wielding", ed = "wielded" } },
      { root = "buy", to = "barter for", obj = true, sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "barters for", ing = "bartering for", ed = "bartered for" } },
      { root = "sell", to = "barter {obj} away", obj = true, sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "barters {obj} away", ing = "bartering {obj} away", ed = "bartered {obj} away" } },
      { root = "die", to = "fall", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "falls", ing = "falling", ed = "fell" } },
      { root = "win", to = "triumph at", obj = true, sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = "triumphs at", ing = "triumphing at", ed = "triumphed at" } },
      { root = "defend", to = "guard", regular = true },
      { root = "protect", to = "shelter", regular = true },
      { root = "drink", to = "lap", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "laps", ing = "lapping", ed = "lapped" } },
      { root = "eat", to = "devour", obj = true, sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "devours", ing = "devouring", ed = "devoured" } },
      { root = "sleep", to = "curl up", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "curls up", ing = "curling up", ed = "curled up" } },
      { root = "stop", to = "halt", regular = true },
      { root = "start", to = "begin", sourceForms = { s = "starts", ing = "starting", ed = "started" }, forms = { s = "begins", ing = "beginning", ed = "began" } },
      { root = "call", to = "hail", regular = true },
      { root = "meet", to = "cross paths with", obj = true, sourceForms = { s = "meets", ing = "meeting", ed = "met" }, forms = { s = "crosses paths with", ing = "crossing paths with", ed = "crossed paths with" } },
    },
    modifiers = {
      good = "keen", great = "mighty", bad = "foul", big = "great", small = "pup-sized",
      strong = "fierce", weak = "frail", slow = "plodding", dead = "slain", easy = "simple",
      hard = "harsh", new = "fresh", old = "grizzled", sad = "mournful", hungry = "ravenous",
      brave = "fearless", stupid = "dull-witted", smart = "cunning", wounded = "bloodied",
      dangerous = "deadly", beautiful = "moon-bright", pretty = "moon-bright", rich = "laden",
    },
  },

  hooks = {
  postTranslate = function(text, level, ctx)
    local s = text
    -- allLower output is lowercased before the stash is restored; keep stashed names lowercase
    for i, v in ipairs(ctx.saved or {}) do
      if v:find("^%u[%a']*$") then ctx.saved[i] = v:lower() end
    end
    local isThick = level == "heavy"
    -- the deeper trance addresses the pack at the end of questions and shouts
    if isThick and ctx.extras and #s >= 24 and not s:find("pack") then
      if s:find("%a%?$") and math.random() < 0.7 then s = s:gsub("%?$", ", packmate?")
      elseif s:find("%a!+$") and math.random() < 0.7 then s = s:gsub("!+$", ", pack!") end
    end
    -- the spirit trance drags: commas become a trailing pause on deeper trance (thick)
    if isThick and ctx.extras then
      local pauses = 0
      s = s:gsub(",%s", function()
        if pauses < 1 and math.random() < 0.3 then pauses = pauses + 1 return "... " end
        return ", "
      end)
    end
    sinceHowl = sinceHowl + 1
    if ctx.extras and isThick and sinceHowl > 8 and #s >= 24 then
      local kind = E.SentenceType(s)
      local styled = E.ApplySentenceStyle(s, kind, sentenceStyles)
      if styled ~= s then sinceHowl = 0 end
      s = styled
    end
    return E.Tidy(s)
  end,
  addressForTarget = genderSwaps,
  },
})
