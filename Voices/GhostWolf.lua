-- Ghost Wolf form: a shaman bound to the wolf spirit. Unlike the druid forms, the shaman's mind
-- stays their own, so this reads as wind- and ancestor-touched speech, not animal grunting.
-- Normal: spirit vocabulary. Thick: commas become a trailing pause and the odd spirit-howl creeps in.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  _tails = { ", spirit-kin", ", *ears flat*" },
  yes = { "*huffs* yes", "yes, the spirits agree", "*nods* yes" },
  no = { "*growls low* no", "no, the spirits say no" },
  ok = { "*huffs* fine", "very well, the spirits allow" },
  nice = { "*tail wags* good", "the spirits are pleased", "*howls softly* good" },
  laugh = { "*huffs amused*", "*wolfish grin*", "*yips*" },
  careful = { "*ears prick* careful", "watch out, the spirits whisper danger", "careful, pack" },
  behind = { "*snarls* behind you" },
  heal = { "*whimpers* heal me", "the spirits wane, heal me", "*limps* heal" },
  mana = { "my spirit runs thin", "*pants* no mana" },
  back = { "*pads back* here", "the wolf returns" },
  brb = { "*fades* back soon", "back soon, pack" },
  afk = { "*lies down* away a moment", "the wolf rests a moment" },
  wp = { "*howls* well done", "good hunt, pack", "the spirits honor that" },
  yw = { "*huffs* welcome", "the pack provides" },
  idk = { "*tilts head*", "the spirits have not shown me" },
  agree = { "*nods* same", "the pack agrees", "*huffs* agreed" },
  maybe = { "perhaps, the winds shift", "maybe, *sniffs*" },
  ofcourse = { "of course, pack", "*huffs* of course" },
  noway = { "*growls* no way", "never, the spirits forbid" },
  really = { "*ears perk* really?", "truly?" },
  wow = { "*howls*", "by the spirits" },
  damn = { "*snarls*", "*growls*", "spirits curse it" },
  ohno = { "*whines* oh no", "the spirits warn, oh no" },
  stop = { "*growls* stop", "hold, pack" },
  go = { "*lopes ahead* let's go", "run with me", "*howls* come on" },
  attack = { "*lunges*", "*snarls* attack", "fangs out, pack" },
  run = { "*bolts* run", "scatter, pack", "flee, quickly" },
  whatever = { "*huffs* whatever", "the winds do not care" },
  friend = { "friend", "packmate", "brother", "sister" },
  friends = { "friends", "the pack" },
  please = { "*whines* please", "please, pack" },
  wait = { "*sits* wait", "hold, pack", "*waits* one moment" },
  help = { "*howls* help", "help, pack" },
  ready = { "*crouches* ready", "the wolf is ready", "ready, pack" },
  where = { "*sniffs* where are you?", "where is the pack?" },
  follow = { "*lopes off* follow", "run with me, pack" },
  omw = { "*padding over*", "the wolf comes" },
  inc = { "*snarls* incoming", "the spirits warn, incoming" },
  sorry = { "*ears droop* sorry", "*whines* sorry" },
  wb = { "*tail wags* welcome back", "the pack is whole again" },
  welcome = { "*huffs* welcome", "welcome to the pack" },
  goodluck = { "good hunting", "spirits run with you" },
  gtg = { "*fades* must go", "the wolf must run" },
  fight = { "*snarls* fight", "fangs out" },
  why = { "why?", "*whines* why?", "why, pack-mate?" },
  what = { "what?", "*ears up* what?", "what happen?" },
  howlong = { "how long?", "how long must the wolf wait?" },
  who = { "who dat?", "*sniffs the wind* who?" },
  anyone = { "anyone there?", "*howls* anyone?" },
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
  { "hello", { "the spirits greet you", "well met, spirit-kin" } },
  { "hello there", { "the spirits greet you", "well met, spirit-kin" } },
  { "hi", "hoy" }, { "hey", "hoy" }, { "greetings", "the spirits greet you" },
  { "goodbye", "run with the ancestors" }, { "farewell", "until the spirits call again" },
  { "bye", "run with the ancestors" },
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
  { "thank you", "my spirit thanks you" }, { "thanks", "my spirit thanks you" },
  { "sorry", "my apologies" }, { "my apologies", "my apologies" },
  { "good luck", "may the wind guide you" }, { "see you later", "until our paths cross the wind again" },
  { "wow", "the spirits stir" }, { "ha", "hah" }, { "ha ha", "hah" }, { "heh", "hah" },
  -- the world, spirit-touched
  { "friend", "packmate" }, { "friends", "packmates" }, { "enemy", "prey" }, { "enemies", "prey" },
  { "everyone", "the whole pack" }, { "people", "pack" }, { "guys", "pack" }, { "group", "pack" },
  { "home", "the spirit plains" }, { "house", "the spirit plains" }, { "fast", "swift as the wind" },
  { "quickly", "swift as the wind" }, { "run", "race the wind" }, { "walk", "pace the wind" },
  { "fight", "howl for battle" }, { "kill", "prey upon" }, { "angry", "snarling" }, { "mad", "snarling" },
  { "happy", "howling with joy" }, { "tired", "spirit-worn" }, { "weary", "spirit-worn" },
  { "gold", "trinkets" }, { "coin", "trinkets" }, { "money", "trinkets" },
  { "hurry", "run with the wind" }, { "afraid", "spirit-shaken" }, { "scared", "spirit-shaken" },
  { "danger", "peril" }, { "totem", "spirit anchor" },
  -- Lexicon pre-renames restored (farm/loot/tank/horse/house arrive renamed; angry as wrathful)
  { "wrathful", "snarling" }, { "an wrathful", "snarling" }, { "my hut", "my spirit plains" }, { "my home", "my spirit plains" }, { "my house", "my spirit plains" },
  { "hut", "the spirit plains" }, { "steed", "horse" }, { "spoils", "loot" }, { "shield-bearer the", "tank the" }, { "shield-bearer", "tank" },
})

local closers = {
  ["!"] = { "*howls*", "Awooo!", "*bares teeth to the wind*" },
  ["?"] = {},
  ["."] = { "The wind sighs.", "*ghostly howl*", "The spirits stir." },
}
local questionLeads = { "*ears perk to the wind*", "*tilts head*" }
local openers = { "The wind whispers.", "The spirits stir.", "The ancestors listen." }

-- Spirit-touched: questions put to the wind, exclamations a howl, suggestions guided by the pack.
local sentenceStyles = {
  question = { lead = { "The spirits ask:", "Tell me, packmate," }, chance = 0.2 },
  exclamation = { tail = { "The spirits howl!" }, chance = 0.15 },
  suggestive = { lead = { "I say we", "Let the pack: we should" }, chance = 0.2 },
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

  semantics = { phrases = rules },

  hooks = {
  postTranslate = function(text, level, ctx)
    local kind = E.SentenceType(text)
    local s = text
    local isThick = level == "heavy"
    -- the spirit trance drags: commas become a trailing pause on deeper trance (thick)
    if isThick and ctx.extras then
      s = s:gsub(",%s", function() return math.random() < 0.3 and "... " or ", " end)
    end
    if ctx.extras then s = E.ApplySentenceStyle(s, kind, sentenceStyles) end
    s = E.Tidy(s)
    if ctx.extras and isThick and math.random() < 0.15 then s = E.Pick(openers) .. " " .. s end
    if ctx.extras and math.random() < (isThick and 0.3 or 0.15) then
      local mark = s:match("([%.!%?])[\"']?$") or "."
      if mark == "?" then
        -- a trailing action would bury the question mark, so it leads instead
        s = E.Pick(questionLeads) .. " " .. s
      else
        if not E.EndsWithMark(s) then s = s .. "." end
        s = s .. " " .. E.Pick(closers[mark])
      end
    end
    return s
  end,
  addressForTarget = genderSwaps,
  },
})
