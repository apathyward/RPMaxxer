-- Cat form: sleek, curious, a little superior. Words are swapped for cat things (prey, sunbeams, shinies).
-- Light: haughty cat vocabulary. Heavy: also purrs, drags its s's and rolls its r's.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  _tails = { ", mrr", ", *flicks tail*" },
  yes = { "mrrp", "*nods* mrow", "yes, mrrp" },
  no = { "hss", "*flattens ears* no", "mrow, no" },
  ok = { "mrrp, fine", "*flicks tail* fine", "okay, mrow" },
  nice = { "purrrr", "*purrs*", "mrrow, nice", "*kneads happily*" },
  laugh = { "*chitters*", "mrrp mrrp", "*purrs amused*" },
  careful = { "*ears back* careful", "hss, careful", "watch out, mrow" },
  behind = { "*hisses* behind you" },
  heal = { "*mewls* heal me", "mrrow, hurt", "*licks wound* heal me" },
  mana = { "*pants* no mana", "mana low, mrow" },
  back = { "*pads back* here", "mrrp, back" },
  brb = { "*slips off* back soon", "back soon, mrow" },
  afk = { "*curls up* away a moment", "napping a moment" },
  wp = { "*purrs* good hunt", "mrrow, well done", "good pounce" },
  yw = { "*purrs*", "mrrp, welcome" },
  idk = { "*tilts head* don't know", "mrow? don't know" },
  agree = { "mrrp, same", "*nods* mrow" },
  maybe = { "maybe, mrrp", "*swishes tail* maybe" },
  ofcourse = { "mrrp, of course", "*purrs* of course" },
  noway = { "hss, no way", "*hisses* never" },
  really = { "mrow? really?", "*ears perk* really?" },
  wow = { "mrrrrow", "*wide eyes* mrow" },
  damn = { "hss", "*hisses*", "*growls*" },
  ohno = { "*ears flat* oh no", "hss, oh no" },
  stop = { "*growls* stop", "stop, hss" },
  go = { "*pounces* let's go", "mrow, come on", "*darts ahead* hurry" },
  attack = { "*pounces*", "claws out", "*hisses* attack" },
  run = { "*bolts* run", "run, mrow", "*scatters*" },
  whatever = { "*licks paw* whatever", "mrow, whatever" },
  friend = { "friend", "packmate", "tomcat", "queen" },
  friends = { "friends", "the pride" },
  please = { "*mewls* please", "mrrp, please" },
  wait = { "*sits* wait", "mrow, wait", "*tail twitch* hold on" },
  help = { "*yowls* help", "help, mrow" },
  ready = { "*crouches* ready", "ready, mrrp", "*tail lashes* ready" },
  where = { "*sniffs* where are you?", "mrow? where is everyone?" },
  follow = { "*flicks tail* follow", "follow, mrrp" },
  omw = { "*padding over*", "on my way, mrow" },
  inc = { "*hisses* incoming", "*ears back* incoming" },
  sorry = { "*ears droop* sorry", "mrow... sorry" },
  wb = { "*purrs* welcome back", "mrrp, back?" },
  welcome = { "mrrp, welcome", "*purrs* welcome" },
  goodluck = { "good hunting", "*purrs* good luck" },
  gtg = { "*stretches* must go", "gotta prowl, mrow" },
  fight = { "*hisses* fight", "claws out" },
  why = { "mrr, why?", "why?", "*flicks tail* why?" },
  what = { "what?", "mew? what?", "*ears perk* what?" },
  howlong = { "how long?", "how long, mrr?" },
  who = { "who dat?", "*sniffs* who?" },
  anyone = { "anyone there?", "*peers around* anyone?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "mrrp", "mrrow", "*flicks tail* hello", "prrt", "*stretches* hello", "mrow, you again" }
local greetBye = { "off to a sunbeam", "*tail flick* later", "mrrow, bye", "*slinks off*", "back to the warm spot" }
local greetMorning, greetEvening, greetNight = { "mrrp, the sun is warm", "good morning, *stretches*", "mrrp, time to stretch" }, { "mrrow, dusk. hunting time", "*yawns* the hunt begins soon" }, { "*curls up* good night", "mrrow, sleep time", "*curls into the warmth*" }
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
  { "thank you", "mrrp, thank you" }, { "thanks", "mrrp, thanks" },
  { "good luck", "good hunting" },
  { "well done", "well hunted" }, { "well fought", "well hunted" },
  { "sorry", "forgive me, I was grooming" }, { "my apologies", "forgive me, I was grooming" },
  { "oops", "I meant to do that" }, { "my bad", "I meant to do that" },
  { "ha", "mrrp-rp-rp" }, { "ha ha", "mrrp-rp-rp" }, { "hah", "mrrp-rp" }, { "heh", "mrrp-rp" },
  { "wow", "mrrow" }, { "yes", "naturally" }, { "aye", "naturally" }, { "very well", "if I must" },
  { "ok", "if I must" }, { "okay", "if I must" }, { "no", "absolutely not" },
  -- the world, as a cat sees it
  { "friend", "packmate" }, { "friends", "packmates" }, { "enemy", "prey" }, { "enemies", "prey" },
  -- "an" before a word that no longer starts with a vowel
  { "an enemy", "a prey" }, { "an idiot", "a clumsy fool" }, { "an fool", "a clumsy fool" }, { "an angry", "a hissing mad" },
  { "an afraid", "a wary" }, { "an ugly", "an unkempt" },
  -- "loot" arrives as "spoils"; the cat loots its own shinies
  { "spoils", "loot" },
  { "tired", "sleepy" },
  { "weary", "sleepy" }, { "food", "meal" },
  { "gold", "shinies" }, { "coin", "shinies" }, { "money", "shinies" }, { "treasure", "shinies" },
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
  { "boss", "alpha" }, { "champion", "big cat" }, { "people", "two-legs" }, { "everyone", "all two-legs" },
  { "bath", "torment" }, { "the danger", "the rustle in the grass" }, { "a danger", "a rustle in the grass" },
  { "tomorrow", "after the next nap" }, { "morning", "first sunbeam" }, { "night", "prowling hour" },
  -- heavy only: purrs, haughty indirection (light keeps the plain word)
  { "please", { light = "please", heavy = "pleeease" } }, { "so", { light = "so", heavy = "sooo" } },
  { "mine", { light = "mine", heavy = "mine, all mine" } },
  { "good", { light = "good", heavy = "purrfect" }, chance = 0.5 },
  { "perfect", { light = "perfect", heavy = "purrfect" } },
  { "great", { light = "great", heavy = "purrfect" }, chance = 0.5 },
  { "mighty", { light = "mighty", heavy = "purrfect" }, chance = 0.5 },
  { "of course", { light = "of course", heavy = "naturally, hsss" } },
  { "never", { light = "never", heavy = "never ever" } },
  { "stop", { light = "stop", heavy = "hsss, stop" } },
  { "come here", { light = "come here", heavy = "come hither" } },
  { "give me", { light = "give me", heavy = "bring me" } },
  { "i want", { light = "i want", heavy = "i demand" } }, { "i need", { light = "i need", heavy = "i demand" } },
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
  verb("find", "stalk", { s = "finds", ing = "finding", ed = "found" }, { s = "stalks", ing = "stalking", ed = "stalked" }, { obj = true }),
  verb("wait", "crouch", nil, { s = "crouches", ing = "crouching", ed = "crouched" }),
  verb("hurry", "dash", nil, { s = "dashes", ing = "dashing", ed = "dashed" }),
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

local lines = {
  ["!"] = { "Hsss!", "Mrrow!", "Rrrow!" },
  ["?"] = { "Mrrow?", "Mew?", "Mrrp?" },
  ["."] = { "*purr*", "Mrrp.", "*flicks tail*", "Mew.", "*slow blink*" },
}

-- Haughty and curious: a question gets a sly ask, a suggestion a lofty proposal.
local sentenceStyles = {
  question = { lead = { "mrrow, tell me," }, chance = 0.2 },
  suggestive = { lead = { "mrrp, I say we", "perhaps we should" }, chance = 0.2 },
}

-- Cat form, on the declarative Pipeline engine. The r-rolling, s-dragging and the openers and
-- closers are open-ended word/sentence passes, so they run in hooks.postTranslate.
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
      if ctx.extras then s = E.ApplySentenceStyle(s, kind, sentenceStyles) end
      s = E.Tidy(s)
      if ctx.extras then
        if isThick and math.random() < 0.2 then s = E.Pick({ "Mrrow.", "Mrrp.", "Prrr." }) .. " " .. s end
        if math.random() < (isThick and 0.4 or 0.12) then
          local mark = s:match("([%.!%?])[\"']?$") or "."
          if not E.EndsWithMark(s) then s = s .. "." end
          s = s .. " " .. E.Pick(lines[mark])
        end
      end
      return s
    end,
    addressForTarget = {
      female = { tomcat = "queen" },
      male = { queen = "tomcat" },
    },
  },
})
