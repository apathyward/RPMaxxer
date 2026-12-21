-- Travel form for skyborne elves: a chicken. Cluck-heavy, easily startled, obsessed with grain. Words are swapped for coop things.
-- Normal: chicken vocabulary and the odd stutter. Thick: panicky stutters and clucks in place of commas.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  _tails = { ", buk", ", *ruffles feathers*" },
  yes = { "bwak, yes", "*bobs head* yes", "cluck, yes" },
  no = { "bwak, no", "*ruffles* no", "buk buk, no" },
  ok = { "cluck, okay", "bwak, fine" },
  nice = { "bwaaak, nice", "*flaps happily*", "cluck cluck, good" },
  laugh = { "buk buk buk", "*clucks madly*", "bwak hah" },
  careful = { "BWAK, careful", "*flaps* careful", "cluck, watch out" },
  behind = { "BWAK, behind you" },
  heal = { "bwak, heal me", "*squawks* heal", "cluck, hurt" },
  mana = { "bwak, no mana", "mana low, cluck" },
  back = { "*flutters back* here", "bwak, back" },
  brb = { "*scurries off* back soon", "bwak, back soon" },
  afk = { "*pecks at ground* away a moment", "roosting a moment" },
  wp = { "bwak, well done", "*flaps* good job", "cluck, good work" },
  yw = { "cluck, welcome", "*bobs* welcome" },
  idk = { "bwak? don't know", "*tilts head* cluck?" },
  agree = { "bwak, same", "*bobs head* agreed" },
  maybe = { "cluck, maybe", "bwak, maybe" },
  ofcourse = { "bwak, of course", "cluck, of course" },
  noway = { "BWAK, no way", "*squawks* never" },
  really = { "bwak? really?", "cluck? really?" },
  wow = { "BWAAAK", "*flaps wildly* wow" },
  damn = { "BWAK", "*squawks*", "buk buk, ugh" },
  ohno = { "BWAK, oh no", "*flaps in panic* oh no" },
  stop = { "BWAK, stop", "*squawks* stop" },
  go = { "*scurries* let's go", "bwak, come on", "cluck, hurry" },
  attack = { "*pecks furiously*", "BWAK, attack", "peck peck peck" },
  run = { "BWAAAK run", "*scatters* run", "flee, cluck" },
  whatever = { "cluck, whatever", "*pecks* whatever" },
  friend = { "friend", "flockmate", "rooster", "hen" },
  friends = { "friends", "the flock" },
  please = { "bwak, please", "cluck, please" },
  wait = { "*pecks* wait", "bwak, wait", "cluck, hold on" },
  help = { "BWAK, help", "*squawks* help me" },
  ready = { "bwak, ready", "*ruffles* ready", "cluck, ready" },
  where = { "bwak? where are you?", "cluck? where is everyone?" },
  follow = { "*waddles* follow", "bwak, follow me" },
  omw = { "*flutters over*", "bwak, on my way" },
  inc = { "BWAK, incoming", "*flaps* incoming" },
  sorry = { "bwak... sorry", "*droops* sorry, cluck" },
  wb = { "bwak, welcome back", "*flaps* back?" },
  welcome = { "cluck, welcome", "bwak, welcome" },
  goodluck = { "bwak, good luck", "cluck, good luck" },
  gtg = { "bwak, must go", "*scurries off* gotta go" },
  fight = { "BWAK, fight", "peck peck" },
  why = { "buk, why?", "why?", "*cocks head* why?" },
  what = { "what?", "buk? what?", "*cocks head* what?" },
  howlong = { "how long?", "how long, buk?" },
  who = { "who dat?", "*pecks* who?" },
  anyone = { "anyone here?", "*peeps* anyone?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "bawk", "cluck-cluck", "bawk-bawk, hello", "*pecks* hello", "*pecks the ground* hi", "bwak-bwak, you" }
local greetBye = { "off to roost", "bawk, bye", "*flaps off*", "cluck, off to the coop", "*scurries toward the barn*" }
local greetMorning, greetEvening, greetNight = { "cock-a-doodle-morning", "bawk, sun's up", "bawk, grain time soon" }, { "cluck, roosting time soon", "cluck, the coop's calling" }, { "off to roost, good night", "bawk, night", "*tucks head under wing* night" }
local greetWhatNews = { "what's the fuss", "bawk?", "what's the ruckus", "cluck, what is it", "bawk-bawk?", "what's got the flock clucking", "bawk? tell me" }
local rules = E.Everyday(everyday, {
  { "you all", { "all of you", "the whole flock" } }, -- yall / y'all / you guys arrive here as "you all"
  { "hello there", greetHello }, { "hello", greetHello }, { "hi there", greetHello }, { "hi", greetHello }, { "hiya", greetHello }, { "hey there", greetHello }, { "hey", greetHello }, { "howdy", greetHello }, { "yo", greetHello }, { "greetings", greetHello }, { "hail", greetHello }, { "ho", greetHello }, { "well met", greetHello },
  { "goodbye", greetBye }, { "bye", greetBye }, { "farewell", greetBye }, { "see you later", greetBye }, { "see you", greetBye }, { "until next time", greetBye }, { "cya", greetBye },
  { "good morning", greetMorning }, { "good day", greetMorning }, { "good evening", greetEvening }, { "good afternoon", greetEvening }, { "good night", greetNight },
  { "what news", greetWhatNews }, { "how fare you", greetWhatNews },
  { "hello", { "bawk", "cluck-cluck" } }, { "hi", "bawk" }, { "hey", "bawk" }, { "greetings", "bawk-bawk" },
  { "how are you", { "bawk? and you", "how's the scratching", "cluck, well enough", "fine grain today", "bawk-bawk, all good" } },
  { "how are you today", { "how's the scratching today", "bawk? and you", "cluck, fine grain today", "bawk-bawk, all good today", "fine day for scratching" } },
  { "how are you doing", { "how's the scratching", "cluck, well enough", "fine grain today", "bawk-bawk, all good", "bawk? and you" } },
  { "how's it going", { "how's the scratching", "cluck, well enough", "fine grain today", "bawk-bawk, all good", "bawk? and you" } },
  { "what's up", { "what's the fuss", "bawk?", "what's the ruckus", "cluck, what is it", "bawk-bawk?" } },
  { "nice to meet you", { "cluck, new to the flock", "bawk, welcome", "a new beak in the coop", "cluck-cluck, welcome", "bawk! fresh feathers" } },
  { "pleased to meet you", { "cluck, new to the flock", "bawk, welcome", "a new beak in the coop", "cluck-cluck, welcome", "bawk! fresh feathers" } },
  { "goodbye", "off to roost" }, { "farewell", "off to roost" }, { "bye", "off to roost" },
  { "yes", "cluck" }, { "aye", "cluck" }, { "ok", "cluck" }, { "okay", "cluck" }, { "very well", "cluck" },
  { "no", "bawk-bawk" }, { "no problem", "no flap" }, { "thank you", "cluck-cluck, thank you" }, { "thanks", "cluck-cluck, thanks" },
  { "good luck", "good scratching" }, { "see you later", "until we roost again" },
  { "sorry", "I flapped too soon" }, { "my apologies", "I flapped too soon" },
  { "oops", "fowl-up" }, { "mistake", "fowl-up" }, { "my bad", "fowl-up" },
  { "ha", "bwuk-bwuk" }, { "ha ha", "bwuk-bwuk" }, { "heh", "bwuk" }, { "wow", "bawk-bawk" },
  { "good morning", "cock-a-doodle-morning" }, { "morning", "dawn" }, { "tomorrow", "at the next dawn" },
  { "night", "roosting time" }, { "wake up", "rise and crow" }, { "early", "at dawn" },
  -- the world, as a chicken sees it
  { "friend", "flockmate" }, { "friends", "flockmates" }, { "everyone", "the whole flock" }, { "people", "flock" },
  { "guys", "flock" }, { "group", "flock" }, { "band", "flock" },
  { "food", "grain" }, { "eat", "peck at" }, { "drink", "sip" }, { "hungry", "peckish" },
  { "gold coin", "grain" }, { "gold coins", "grain" }, { "why not", "why not" },
  { "grain coin", "grain" }, { "gold", "grain" }, { "coin", "grain" }, { "money", "grain" },
  { "good", "egg-cellent" }, { "great", "egg-cellent" }, { "perfect", "egg-cellent" }, { "excellent", "egg-cellent" },
  { "mighty", "egg-cellent" }, { "bad", "fowl" }, { "terrible", "fowl" }, { "awful", "fowl" }, { "worst", "fowlest" },
  { "run", "scurry" }, { "jump", "hop" }, { "hurry", "flap along" }, { "fast", "quick" },
  { "scared", "in a flap" }, { "afraid", "in a flap" }, { "nervous", "in a flap" }, { "angry", "ruffled" },
  { "mad", "ruffled" }, { "crazy", "scatterbrained" }, { "stupid", "bird-brained" }, { "foolish", "bird-brained" },
  { "idiot", "bird-brain" }, { "enemy", "fox" }, { "enemies", "foxes" }, { "danger", "hawk overhead" },
  { "dangerous", "hawk-infested" }, { "kill", "peck apart" }, { "fight", "scrap" },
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
  { "a good", "an egg-cellent" }, { "a great", "an egg-cellent" }, { "a perfect", "an egg-cellent" }, { "a mighty", "an egg-cellent" },
  { "a excellent", "an egg-cellent" }, { "an excellent", "an egg-cellent" }, { "an idiot", "a bird-brain" }, { "an enemy", "a fox" },
  { "an angry", "a ruffled" }, { "an awful", "a fowl" }, { "an wrathful", "a ruffled" }, { "a wrathful", "a ruffled" },
  { "a eat", "a peck" }, { "an ok", "a cluck" }, { "an okay", "a cluck" }, { "an aye", "a cluck" },
  -- Lexicon pre-renames restored (loot/tank/bird/horse arrive as spoils/shield-bearer/fowl/steed; angry as wrathful)
  { "spoils", "loot" }, { "shield-bearer the", "tank the" }, { "shield-bearer", "tank" }, { "an fool", "a bird-brain" },
  { "greetings there", greetHello }, { "hail there", greetHello }, { "ho there", greetHello }, { "fowl", "bird" }, { "steed", "horse" }, { "wrathful", "ruffled" },
})

-- Sound words and the compounds above are never stuttered.
local sounds = { egg = true, cellent = true, cluck = true, bawk = true, bwuk = true, flap = true, fowl = true, buk = true }

local function peck(chance)
  return function(w)
    if #w < 5 or sounds[w:lower()] or math.random() > chance then return nil end
    return w:sub(1, 1) .. "-" .. w:sub(1, 1):lower() .. w:sub(2)
  end
end

local lines = {
  ["!"] = { "BAWK!", "BA-GAWK!", "*flaps wildly*" },
  ["?"] = { "Bawk?", "Cluck?", "Bwak-bwak?" },
  ["."] = { "Cluck.", "Bawk.", "*pecks the ground*", "*ruffles feathers*", "Buk-buk-bukaw." },
}

-- Jumpy and grain-minded: questions get an anxious ask, suggestions a cluck of a plan.
local sentenceStyles = {
  question = { lead = { "bawk, tell me," }, chance = 0.2 },
  suggestive = { lead = { "cluck, I say we", "bawk, let's" }, chance = 0.2 },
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

  semantics = { phrases = rules },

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
    s = s:gsub("g%-grain grain", "grain"):gsub("grain grain", "grain")
    -- panicked clucks replace some commas
    if isThick and ctx.extras then s = s:gsub(",%s", function() return math.random() < 0.2 and ", cluck, " or ", " end) end
    if ctx.extras then s = E.ApplySentenceStyle(s, kind, sentenceStyles) end
    s = E.Tidy(s)
    s = s:gsub("[Cc]luck%-cluck, cluck,", "Cluck-cluck,")
    if ctx.extras then
      if math.random() < (isThick and 0.3 or 0.1) then s = E.Pick({ "Bawk!", "Cluck." }) .. " " .. s end
      if math.random() < (isThick and 0.45 or 0.15) then
        local mark = s:match("([%.!%?])[\"']?$") or "."
        if not E.EndsWithMark(s) then s = s .. "." end
        s = s .. " " .. E.Pick(lines[mark])
      end
    end
    return s
    end,
    addressForTarget = genderSwaps,
  },
})
