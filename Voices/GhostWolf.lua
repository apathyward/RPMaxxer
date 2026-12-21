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
  mana = { "my spirit runs thin", "no spirit left in me" },
  back = { "the wolf returns", "back from the spirit-walk" },
  brb = { "back soon, pack", "the wolf steps into the mist" },
  afk = { "the wolf rests a moment", "away, the wolf sleeps beneath the moon" },
  wp = { "good hunt, pack", "the spirits honor that", "well hunted" },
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
  go = { "let's spirit-walk", "run with me", "come, the moon rises" },
  attack = { "fangs out, pack", "hunt them down", "pounce" },
  run = { "scatter, pack", "flee, quickly", "run before they catch the scent" },
  whatever = { "the winds do not care", "whatever, the moon will rise anyway" },
  friend = { "friend", "packmate", "brother", "sister" },
  friends = { "friends", "the pack" },
  please = { "please, pack", "if the spirits allow" },
  wait = { "hold, pack", "wait, the wolf lingers", "one moment, the wind is slow" },
  help = { "help, pack", "the pack is needed", "lend me a paw" },
  ready = { "the wolf is ready", "ready, pack", "ready, the moon is high" },
  where = { "where is the pack?", "where do you roam?" },
  follow = { "run with me, pack", "follow my scent" },
  omw = { "the wolf comes", "spirit-walking to you now" },
  inc = { "the spirits warn, incoming", "the pack's prey approaches" },
  sorry = { "my apologies, packmate", "forgive me, the spirits are watching" },
  wb = { "welcome back", "the pack is whole again" },
  welcome = { "welcome to the pack", "welcome, spirit-kin" },
  goodluck = { "good hunting", "spirits run with you" },
  gtg = { "the wolf must run", "the moon calls me away" },
  fight = { "fangs out", "the hunt begins" },
  why = { "why?", "why, pack-mate?", "why do the spirits ask it?" },
  what = { "what?", "what do you say, packmate?" },
  howlong = { "how long?", "how long must the wolf wait?" },
  who = { "who goes there?", "who is on the wind?" },
  anyone = { "anyone there?", "does anyone hear the pack?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "the spirits greet you", "well met, spirit-kin", "hoy", "the ancestors see you", "the wind carries your scent", "well found, packmate" }
local greetBye = { "run with the ancestors", "until the spirits call again", "the winds carry you", "go swift. the pack remembers" }
local greetMorning, greetEvening, greetNight = { "the sun spirit rises, good morning", "the sun spirit wakes with you" }, { "the spirits gather at dusk, good evening", "the pack gathers as the light fades" }, { "rest, the ancestors keep watch", "good night, spirit-kin", "the stars watch over the pack tonight" }
local greetWhatNews = { "what calls the spirit", "what stirs the wind", "what do the ancestors say", "speak, packmate", "what troubles the pack", "what does the pack need", "speak, the spirits are listening" }
local rules = E.Everyday(everyday, {
  { "why not", "why not" }, { "to see you", "to see you" }, { "to see u", "to see you" },
  { "the kill", "the prey" }, { "my kill", "my prey" }, { "your kill", "your prey" }, { "his kill", "his prey" }, { "her kill", "her prey" }, { "our kill", "our prey" }, { "a kill", "a prey" },
  { "you all", { "all of you", "the pack" } }, -- yall / y'all / you guys arrive here as "you all"
  { "hello there", greetHello }, { "hello", greetHello }, { "hi there", greetHello }, { "hi", greetHello }, { "hiya", greetHello }, { "hey there", greetHello }, { "hey", greetHello }, { "howdy", greetHello }, { "yo", greetHello }, { "greetings", greetHello }, { "hail", greetHello }, { "ho", greetHello }, { "well met", greetHello },
  { "goodbye", greetBye }, { "bye", greetBye }, { "farewell", greetBye }, { "see you later", greetBye }, { "see you", greetBye }, { "until next time", greetBye }, { "cya", greetBye },
  { "good morning", greetMorning }, { "good day", greetMorning }, { "good evening", greetEvening }, { "good afternoon", greetEvening }, { "good night", greetNight },
  { "what news", greetWhatNews }, { "how fare you", greetWhatNews },
  { "how are you", { "the spirit runs strong in me", "the wind carries me well", "steady as the wind", "the ancestors keep me well", "strong, and you" } },
  { "how are you today", { "the spirit runs strong today", "the wind carries me well today", "steady as the wind today", "the ancestors keep me well today", "strong today, and you" } },
  { "how are you doing", { "the spirit runs strong in me", "the wind carries me well", "steady as the wind", "the ancestors keep me well", "strong, and you" } },
  { "how's it going", { "the spirit runs strong in me", "the wind carries me well", "steady as the wind", "the ancestors keep me well", "strong, and you" } },
  { "what's up", { "what calls the spirit", "what stirs the wind", "what do the ancestors say", "speak, packmate", "what troubles the pack" } },
  { "what is up", { "what calls the spirit", "what stirs the wind", "what do the ancestors say", "speak, packmate", "what troubles the pack" } },
  { "nice to meet you", { "the spirits welcome you", "well met, packmate", "a good scent, new friend", "the pack grows", "welcome to the hunt" } },
  { "pleased to meet you", { "the spirits welcome you", "well met, packmate", "a good scent, new friend", "the pack grows", "welcome to the hunt" } },
  { "my name is", { "the spirits call me", "I run as", "the pack knows me as", "my name on the wind is", "call me" } },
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
  { "hurry", "run with the wind" }, { "afraid", "spirit-shaken" }, { "scared", "spirit-shaken" },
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
    },
  },

  hooks = {
  postTranslate = function(text, level, ctx)
    local s = text
    local isThick = level == "heavy"
    -- the spirit trance drags: commas become a trailing pause on deeper trance (thick)
    if isThick and ctx.extras then
      s = s:gsub(",%s", function() return math.random() < 0.3 and "... " or ", " end)
    end
    sinceHowl = sinceHowl + 1
    if ctx.extras and isThick and sinceHowl > 8 then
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
