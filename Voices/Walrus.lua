-- Aquatic form: a walrus. Slow, heavy, content, fond of clams and cold water. Words are swapped for pod and ice things.
-- Normal: walrus vocabulary and slow "..." pauses. Thick: also a lazy drawl on longer words.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  _tails = { ", pod-mate", ", horf" },
  yes = { "hrrmph, yes", "*nods slowly* yes", "yes, hrrm" },
  no = { "hrrmph, no", "*grunts* no" },
  ok = { "hrrm, okay", "fine, hrrmph" },
  nice = { "hrrm, nice", "*claps flippers*", "good, good, hrrm" },
  laugh = { "HORF HORF", "*snorts*", "hrr hrr hrr" },
  careful = { "hrrm, careful", "*grunts* watch out" },
  behind = { "HORF, behind you" },
  heal = { "hrrmph, heal me", "*groans* heal", "blubber hurt, heal" },
  mana = { "hrrm, no mana", "mana low, hrrmph" },
  back = { "*flops back* here", "hrrm, back" },
  brb = { "*slides off* back soon", "hrrmph, back soon" },
  afk = { "*basks* away a moment", "sunning a moment" },
  wp = { "hrrm, well done", "*claps flippers* good job", "good work, hrrmph" },
  yw = { "hrrmph, welcome", "*nods* welcome" },
  idk = { "hrrm? don't know", "*blinks* don't know" },
  agree = { "hrrm, same", "*nods* agreed" },
  maybe = { "hrrm, maybe", "perhaps, hrrmph" },
  ofcourse = { "hrrm, of course", "of course, hrrmph" },
  noway = { "HORF, no way", "hrrmph, never" },
  really = { "hrrm? really?", "*blinks* really?" },
  wow = { "HOOORF", "*whiskers twitch* wow" },
  damn = { "HORF", "*grunts*", "hrrmph" },
  ohno = { "hrrm, oh no", "*groans* oh no" },
  stop = { "HORF, stop", "hrrmph, stop" },
  go = { "*lumbers* let's go", "hrrm, come on", "hurry, slowly" },
  attack = { "*bellows* attack", "tusks out", "HORF, attack" },
  run = { "*flops away* run", "hrrm, run", "waddle away" },
  whatever = { "hrrmph, whatever", "*yawns* whatever" },
  friend = { "friend", "podmate", "bull", "cow" },
  friends = { "friends", "the pod" },
  please = { "hrrm, please", "please, hrrmph" },
  wait = { "*flops* wait", "hrrm, wait", "hold on, hrrmph" },
  help = { "HORF, help", "hrrmph, help me" },
  ready = { "hrrm, ready", "*lifts tusks* ready" },
  where = { "hrrm? where are you?", "where is the pod?" },
  follow = { "*lumbers off* follow", "hrrm, follow me" },
  omw = { "*flopping over*", "hrrm, on my way, slowly" },
  inc = { "HORF, incoming", "hrrm, incoming" },
  sorry = { "hrrm... sorry", "*droops whiskers* sorry" },
  wb = { "hrrm, welcome back", "*grunts* back?" },
  welcome = { "hrrmph, welcome", "welcome to the pod" },
  goodluck = { "hrrm, good luck", "good fishing" },
  gtg = { "hrrm, must go", "*slides off* gotta go" },
  fight = { "HORF, fight", "tusks out" },
  why = { "horf, why?", "why?", "why, pod-mate?" },
  what = { "what?", "horf? what?", "what happen?" },
  howlong = { "how long?", "how long, pod-mate?" },
  who = { "who dat?", "*sniffs* who?" },
  anyone = { "anyone here?", "any pod-mates here?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "hoooorf", "orrk", "orrk, hello", "*flops over* hello", "orrk, you've arrived", "*blinks slowly* hello" }
local greetBye = { "fair tides", "orrk, fair tides", "back to the ice", "back under the waves", "*slides off the ice*" }
local greetMorning, greetEvening, greetNight = { "hoooorf, good morning", "orrk, the ice is bright today", "orrk, slow start to a good day" }, { "orrk, good evening, the tide turns", "the tide's turning, hrrm" }, { "fair tides, good night", "*flops onto the ice* night", "*settles onto the ice* goodnight" }
local greetWhatNews = { "what stirs the ice", "orrk?", "what's beneath the waves", "what brings the tide", "hoooorf?", "what's drifted in", "hrrm, speak up" }
local rules = E.Everyday(everyday, {
  { "you all", { "all of you", "the whole pod" } }, -- yall / y'all / you guys arrive here as "you all"
  { "hello there", greetHello }, { "hello", greetHello }, { "hi there", greetHello }, { "hi", greetHello }, { "hiya", greetHello }, { "hey there", greetHello }, { "hey", greetHello }, { "howdy", greetHello }, { "yo", greetHello }, { "greetings", greetHello }, { "hail", greetHello }, { "ho", greetHello }, { "well met", greetHello },
  { "goodbye", greetBye }, { "bye", greetBye }, { "farewell", greetBye }, { "see you later", greetBye }, { "see you", greetBye }, { "until next time", greetBye }, { "cya", greetBye },
  { "good morning", greetMorning }, { "good day", greetMorning }, { "good evening", greetEvening }, { "good afternoon", greetEvening }, { "good night", greetNight },
  { "what news", greetWhatNews }, { "how fare you", greetWhatNews },
  { "hello", { "hoooorf", "orrk" } }, { "hi", "orrk" }, { "hey", "orrk" }, { "greetings", "hoooorf" },
  { "goodbye", "fair tides" }, { "farewell", "fair tides" }, { "bye", "fair tides" },
  { "yes", "orrk" }, { "aye", "orrk" }, { "ok", "orrk" }, { "okay", "orrk" }, { "very well", "orrk" }, { "no", "nay" },
  { "thank you", "gratitude" }, { "thanks", "gratitude" },
  { "how are you", { "how fares the pod", "orrk, and you", "slow and content", "resting on the ice", "orrk, all is calm" } },
  { "how are you today", { "how fares the pod today", "orrk, and you", "slow and content today", "resting well today", "orrk, calm waters today" } },
  { "how are you doing", { "how fares the pod", "slow and content", "resting on the ice", "orrk, all is calm", "orrk, and you" } },
  { "how's it going", { "how fares the pod", "slow and content", "resting on the ice", "orrk, all is calm", "orrk, and you" } },
  { "what's up", { "what stirs the ice", "orrk?", "what's beneath the waves", "what brings the tide", "hoooorf?" } },
  { "nice to meet you", { "welcome to the pod", "orrk, good to meet", "fresh tusks, welcome", "glad tides, newcomer", "welcome to the ice" } },
  { "pleased to meet you", { "welcome to the pod", "orrk, good to meet", "fresh tusks, welcome", "glad tides, newcomer", "welcome to the ice" } },
  { "good luck", "fair seas" }, { "see you later", "until the tide returns" }, { "later", "when the tide turns" },
  { "why not", "why not" }, { "no problem", "smooth ice" }, { "sorry", "my flippers slipped" }, { "my apologies", "my flippers slipped" },
  { "oops", "my flippers slipped" }, { "ha", "orrk" }, { "ha ha", "orrk" }, { "heh", "orrk" },
  { "wow", "hoooorf" }, { "tomorrow", "when the tide turns" }, { "night", "the long dark" },
  -- the world, as a walrus sees it
  { "friend", "pod-mate" }, { "friends", "pod-mates" }, { "everyone", "the whole pod" }, { "people", "pod" },
  { "guys", "pod" }, { "group", "pod" }, { "band", "pod" }, { "guild", "herd" },
  { "water", "sea" }, { "swim", "glide" }, { "ocean", "sea" }, { "ice", "ice" }, { "cold", "pleasantly chilly" },
  { "hot", "too warm" }, { "warm", "too warm" }, { "home", "ice floe" }, { "house", "ice floe" }, { "hut", "ice floe" },
  { "fish", "tasty fish" }, { "food", "clams" }, { "eat", "munch" }, { "drink", "slurp" }, { "hungry", "hungry for clams" },
  { "gold", "clams" }, { "coin", "clams" }, { "money", "clams" },
  { "seal", "neighbor" }, { "boat", "floating log" }, { "island", "haul-out rock" },
  { "penguin", "funny neighbor" }, { "shark", "toothy hunter" },
  { "sleep", "doze on the ice" }, { "tired", "heavy" }, { "weary", "heavy" }, { "lazy", "restful" },
  { "hurry", "mosey" }, { "fast", "slow" }, { "quickly", "slowly" }, { "run", "waddle" }, { "walk", "waddle" },
  { "sit", "haul out" }, { "big", "hefty" }, { "fat", "well-blubbered" },
  { "enemy", "orca" }, { "enemies", "orcas" }, { "fight", "bellow" }, { "kill", "gore" }, { "danger", "polar bear" },
  { "angry", "grumpy" }, { "mad", "grumpy" }, { "scared", "spooked" }, { "afraid", "spooked" }, { "happy", "content" },
  { "love", "cherish" }, { "boring", "pleasantly calm" },
  { "mom", "cow" }, { "dad", "bull" }, { "boss", "bull" }, { "leader", "bull" }, { "kids", "pups" },
  { "kid", "pup" }, { "baby", "pup" }, { "children", "pups" }, { "younglings", "pups" }, { "youngling", "pup" },
  { "teeth", "tusks" }, { "tooth", "tusk" }, { "hands", "flippers" }, { "hand", "flipper" }, { "feet", "flippers" },
  -- unhurried hedging
  { "i guess", "so it seems" }, { "i suppose", "so it seems" }, { "whatever", "no matter" },
  { "i don't care", "makes no difference" }, { "i do not care", "makes no difference" },
  { "should", "might as well" }, { "must", "ought to" },
  -- Lexicon pre-renames restored (loot/tank arrive as spoils/shield-bearer; angry as wrathful)
  { "spoils", "loot" }, { "shield-bearer the", "tank the" }, { "shield-bearer", "tank" }, { "wrathful", "grumpy" }, { "an wrathful", "a grumpy" },
  { "greetings there", greetHello }, { "hail there", greetHello }, { "ho there", greetHello },
})

-- Heavy walrus drawls the first vowel of longer words.
local function drawl(w)
  if #w < 5 or math.random() > 0.35 then return nil end
  local lw = w:lower()
  if lw == "never" or lw == "cannot" or lw == "nothing" or lw == "nobody" or lw == "without" then return nil end
  return (w:gsub("([aeiouAEIOU])", "%1%1", 1))
end

local lines = {
  ["!"] = { "ORRK!", "*bellows*", "*slaps flippers*" },
  ["?"] = { "Orrk?", "Hrrm?", "Hoooorf?" },
  ["."] = { "Orrk.", "*blubbers contentedly*", "*splash*", "Hoooorf.", "*rolls onto ice*" },
}

-- Slow and unhurried: questions asked without rush, suggestions floated as a lazy plan.
local sentenceStyles = {
  question = { lead = { "orrk, tell me," }, chance = 0.2 },
  suggestive = { lead = { "orrk, I say we", "perhaps the pod should" }, chance = 0.2 },
}

local genderSwaps = {
  female = { bull = "cow" },
  male = { cow = "bull" },
}

ns.RegisterVoiceV2({
  meta = {
    id = "walrus",
    label = "Walrus (aquatic form)",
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
      local s = text
      -- allLower output is lowercased before the shield stash is restored; keep stashed words lowercase
      for i, v in ipairs(ctx.saved or {}) do
        if v:find("^%u[%a']*$") then ctx.saved[i] = v:lower() end
      end
      if level == "heavy" then s = E.MapWords(s, drawl) end
      -- walruses are in no hurry: a comma becomes a slow pause
      if ctx.extras then s = s:gsub(",%s", function() return math.random() < 0.25 and "... " or ", " end) end
      if ctx.extras then s = E.ApplySentenceStyle(s, kind, sentenceStyles) end
      s = E.Tidy(s)
      if ctx.extras and math.random() < (level == "heavy" and 0.35 or 0.15) then
        local mark = s:match("([%.!%?])[\"']?$") or "."
        if not E.EndsWithMark(s) then s = s .. "." end
        s = s .. " " .. E.Pick(lines[mark])
      end
      return s
    end,
    addressForTarget = genderSwaps,
  },
})
