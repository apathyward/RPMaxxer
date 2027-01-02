-- Aquatic form: a walrus. Slow, heavy, content, fond of clams and cold water. Words are swapped for pod and ice things.
-- Normal: walrus vocabulary and slow "..." pauses. Thick: also a lazy drawl on longer words.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  _tails = { ", pod-mate", ", horf" },
  yes = { "hrrmph, yes", "yes, hrrm", "yorrr word on it, yes" },
  no = { "hrrmph, no", "no, hrrmph", "no, not on my ice" },
  ok = { "hrrm, okay", "fine, hrrmph" },
  nice = { "hrrm, nice", "good, good, hrrm", "tusk-tastic" },
  laugh = { "HORF HORF", "hrr hrr hrr", "blubber-ly funny, horf" },
  careful = { "hrrm, careful", "hrrmph, watch the ice" },
  behind = { "HORF, behind you" },
  heal = { "hrrmph, heal me", "my blubber hurts, heal me", "mend my blubber" },
  mana = { "hrrm, no mana", "mana low, hrrmph" },
  back = { "hrrm, back on the ice", "hrrm, back" },
  brb = { "back soon, off to the water", "hrrmph, back soon" },
  afk = { "away a moment", "sunning a moment" },
  wp = { "hrrm, well done", "good job, hrrmph", "good work, hrrmph", "orr-some work" },
  yw = { "hrrmph, welcome", "no tusk too big, welcome", "smooth ice, welcome" },
  idk = { "hrrm? don't know", "don't know, hrrm" },
  agree = { "hrrm, same", "agreed, hrrm" },
  maybe = { "hrrm, maybe", "perhaps, hrrmph" },
  ofcourse = { "hrrm, of courrrse", "of courrrse, hrrmph" },
  noway = { "HORF, no way", "hrrmph, never" },
  really = { "hrrm? really?", "walrus-ly?" },
  wow = { "HOOORF", "wow, hrrm" },
  damn = { "HORF", "hrrmph" },
  ohno = { "hrrm, oh no", "oh no, hrrmph" },
  stop = { "HORF, stop", "hrrmph, stop" },
  go = { "let's lumber on", "hrrm, come along", "hurry, slowly" },
  attack = { "tusks out", "HORF, tusk-charge" },
  run = { "waddle away", "hrrm, waddle" },
  whatever = { "hrrmph, whatever", "no matter" },
  friend = { "friend", "podmate", "bull", "cow" },
  friends = { "friends", "the pod" },
  please = { "hrrm, please", "please, hrrmph" },
  wait = { "hrrm, wait", "hold on, hrrmph" },
  help = { "HORF, help", "hrrmph, help me" },
  ready = { "hrrm, ready", "tusks ready" },
  where = { "hrrm? where are you?", "where is the pod?" },
  follow = { "hrrm, follow me", "follow me, slowly" },
  omw = { "on my way, slowly", "hrrm, on my way, slowly" },
  inc = { "HORF, incoming", "hrrm, incoming" },
  sorry = { "hrrm... sorry", "sorry, hrrm" },
  thanks = { "thank you, pod-mate", "much obliged, hoooorf", "thanks, friend of the ice", "my gratitude, pod-mate", "hrrm, thanks" },
  congrats = { "well done, pod-mate", "hoooorf, congratulations", "a fine catch", "orrk, good work", "the ice is proud" },
  disagree = { "hrrm, no", "i disagree, pod-mate", "not so, friend", "orrk, disagree" },
  wb = { "hrrm, welcome back", "welcome back to the ice" },
  welcome = { "hrrmph, welcome", "welcome to the pod" },
  goodluck = { "hrrm, good luck", "good fishing" },
  gtg = { "hrrm, must go", "gotta go, back to the water" },
  fight = { "HORF, fight", "tusks out" },
  why = { "horf, why?", "why?", "why, pod-mate?" },
  what = { "what?", "horf? what?", "what happen?" },
  howlong = { "how long?", "how long, pod-mate?" },
  who = { "who dat?", "hrrm, who?" },
  anyone = { "anyone here?", "any pod-mates here?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "hoooorf", "orrk", "orrk, hello", "ice to meet you", "orrk, you've arrived", "hello on the ice" }
local greetBye = { "fair tides", "orrk, fair tides", "back to the ice", "back under the waves", "see you on the floe" }
local greetMorning, greetEvening, greetNight = { "hoooorf, good morrrning", "orrk, the ice is bright today", "orrk, slow start to a good day" }, { "orrk, good evening", "the tide's turning, hrrm" }, { "fair tides, good night", "night on the ice", "goodnight, hrrm" }
local greetWhatNews = { "what stirs the ice", "orrk?", "what's beneath the waves", "what brings the tide", "hoooorf?", "what's drifted in", "hrrm, speak up" }
local rules = E.Everyday(everyday, {
  -- heavy only: deeper walrus wording (light keeps the plain word)
  { "cave", { light = "cave", heavy = "icy cave" } },
  { "blade", { light = "blade", heavy = "tusk blade" } },
  { "boss", { light = "boss", heavy = "great bull" } },
  { "inn", { light = "inn", heavy = "tideside inn" } },
  { "gate", { light = "gate", heavy = "icy gate" } },
  { "loot", { light = "loot", heavy = "haul" } },
  { "rest", { light = "rest", heavy = "rest on the ice" } },
  { "hard", { light = "hard", heavy = "hard as ice" } },
  { "you all", { "all of you", "the whole pod" } }, -- yall / y'all / you guys arrive here as "you all"
  { "hello there", greetHello }, { "hello", greetHello }, { "hi there", greetHello }, { "hi", greetHello }, { "hiya", greetHello }, { "hey there", greetHello }, { "hey", greetHello }, { "howdy", greetHello }, { "yo", greetHello }, { "greetings", greetHello }, { "hail", greetHello }, { "ho", greetHello }, { "well met", greetHello },
  { "goodbye", greetBye }, { "bye", greetBye }, { "farewell", greetBye }, { "see you later", greetBye }, { "see you", greetBye }, { "until next time", greetBye }, { "cya", greetBye },
  { "good morning", greetMorning }, { "good day", greetMorning }, { "good evening", greetEvening }, { "good afternoon", greetEvening }, { "good night", greetNight },
  { "what news", greetWhatNews }, { "how fare you", greetWhatNews },
  { "hello", { "hoooorf", "orrk" } }, { "hi", "orrk" }, { "hey", "orrk" }, { "greetings", "hoooorf" },
  { "goodbye", "fair tides" }, { "farewell", "fair tides" }, { "bye", "fair tides" },
  { "yes", "orrk" }, { "aye", "orrk" }, { "ok", "orrk" }, { "okay", "orrk" }, { "very well", "orrk" }, { "no", "nay" },
  { "thank you so much", { "my deepest gratitude", "i owe you a clam", "a thousand clams of thanks" } },
  { "thanks so much", { "my deepest gratitude", "i owe you a clam", "a thousand clams of thanks" } },
  { "thanks a lot", { "my deepest gratitude", "i owe you a clam" } },
  { "thank you", { "gratitude", "my gratitude", "much obliged", "i owe you a clam", "many thanks" } },
  { "thanks", { "gratitude", "my gratitude", "much obliged", "i owe you a clam", "many thanks" } },
  { "how are you", { "how fares the pod", "orrk, and you", "slow and content", "resting on the ice", "orrk, all is calm" } },
  { "how are you today", { "how fares the pod today", "orrk, and you", "slow and content today", "resting well today", "orrk, calm waters today" } },
  { "how are you doing", { "how fares the pod", "slow and content", "resting on the ice", "orrk, all is calm", "orrk, and you" } },
  { "how's it going", { "how fares the pod", "slow and content", "resting on the ice", "orrk, all is calm", "orrk, and you" } },
  { "what's up", { "what stirs the ice", "orrk?", "what's beneath the waves", "what brings the tide", "hoooorf?" } },
  { "nice to meet you", { "welcome to the pod", "orrk, good to meet", "fresh tusks, welcome", "glad tides, newcomer", "welcome to the ice" } },
  { "pleased to meet you", { "welcome to the pod", "orrk, good to meet", "fresh tusks, welcome", "glad tides, newcomer", "welcome to the ice" } },
  { "good luck", "fair seas" }, { "see you later", "until the tide returns" }, { "later", "when the tide turns" },
  { "why not", "why not" }, { "sorry", "my flippers slipped" }, { "my apologies", "my flippers slipped" },
  { "oops", "my flippers slipped" }, { "ha", "orrk" }, { "ha ha", "orrk" }, { "heh", "orrk" },
  { "wow", "hoooorf" }, { "tomorrow", "when the tide turns" }, { "night", "dark" }, { "nights", "darks" }, { "day", "sun-tide" }, { "days", "sun-tides" },
  -- the world, as a walrus sees it
  { "friend", "pod-mate" }, { "friends", "pod-mates" }, { "everyone", "the whole pod" }, { "people", "pod" },
  { "guys", "pod" }, { "group", "pod" }, { "band", "pod" }, { "guild", "herd" },
  { "water", "sea" }, { "swim", "glide" }, { "ocean", "sea" }, { "ice", "ice" }, { "cold", "pleasantly chilly" },
  { "hot", "sweltering" }, { "home", "home on the ice" }, { "house", "ice floe" }, { "hut", "ice floe" },
  { "fish", "tasty fish" }, { "food", "clams" }, { "eat", "munch" }, { "drink", "slurp" }, { "hungry", "hungry for clams" },
  { "gold", "clams" }, { "coin", { "clams", "clams", "shiny clams" } }, { "money", "clams" }, { "weapon", "tusk" }, { "weapons", "tusks" },
  { "battle", "tusk-clash" }, { "town", "colony" }, { "city", "great colony" }, { "ale", "brine" }, { "haul", "haul" },
  { "tusk", "tusk" }, { "tusks", "tusks" }, { "blubber", "blubber" }, { "flipper", "flipper" },
  { "tsk tsk", "tusk tusk" }, { "tsk", "tusk" }, { "no problem", { "no tusk too big", "smooth ice" } },
  { "awesome", { "orr-some", "tusk-tastic" } }, { "amazing", { "orr-some", "tusk-tastic" } }, { "great", { "great", "tusk-tastic" } },
  { "totally", { "blubber-ly", "totally" } }, { "completely", { "blubber-ly", "completely" } }, { "really", { "really", "walrus-ly" } },
  { "mighty", "hefty" }, { "strong", { "strong", "tusky" } }, { "heavy", "blubbery" }, { "snow", "snow" },
  { "seal", "neighbor" }, { "boat", "floating log" }, { "island", "haul-out rock" },
  { "penguin", "funny neighbor" }, { "shark", "toothy hunter" },
  { "tired", "drowsy" }, { "weary", "drowsy" }, { "lazy", "restful" },
  { "hurry up", "mosey along" }, { "fast", "flipper-quick" }, { "quick", "flipper-quick" }, { "quickly", "in a flurry" }, { "slow", "unhurried" }, { "run", "waddle" }, { "walk", "waddle" },
  { "sit down", "haul out" }, { "sit", "haul out" }, { "big", "hefty" }, { "fat", "well-blubbered" },
  { "enemy", "orca" }, { "enemies", "orcas" }, { "danger", "polar-bear peril" },
  { "an ale", "a brine" }, { "an island", "a haul-out rock" }, { "an ocean", "a sea" }, { "an old", "an aged" },
  { "no one", "no pod-mate" }, { "nobody", "no pod-mate" }, { "i guess so", "so it seems" }, { "go home", "waddle home on the ice" },
  { "good", { "good", "fine", "tusk-fine" } }, { "bad", "rotten" }, { "small", "pup-sized" }, { "weak", "flabby" }, { "dead", "belly-up" },
  { "easy", "effortless" }, { "new", "fresh" }, { "old", "aged" }, { "ready", { "tusk-ready", "ready" } },
  { "man", "bull" }, { "men", "bulls" }, { "woman", "cow" }, { "women", "cows" }, { "king", "tusk-king" }, { "queen", "tusk-queen" },
  { "player", "swimmer" }, { "players", "swimmers" }, { "healer", "mender" }, { "armor", "blubber plating" }, { "armour", "blubber plating" },
  { "road", "ice trail" }, { "roads", "ice trails" }, { "dungeon", "ice cave" }, { "dungeons", "ice caves" }, { "task", "fishing trip" }, { "tasks", "fishing trips" },
  { "companion", "pod-pup" }, { "companions", "pod-pups" }, { "steed", "sled-beast" }, { "steeds", "sled-beasts" }, { "warband", "herd" },
  { "angry", "grumpy" }, { "mad", "grumpy" }, { "scared", "spooked" }, { "afraid", "spooked" }, { "happy", "content" },
  { "boring", "pleasantly calm" },
  { "mom", "cow" }, { "dad", "bull" }, { "champion", "bull" }, { "leader", "bull" }, { "kids", "pups" },
  { "kid", "pup" }, { "baby", "pup" }, { "children", "pups" }, { "younglings", "pups" }, { "youngling", "pup" },
  { "teeth", "tusks" }, { "tooth", "tusk" }, { "hands", "flippers" }, { "hand", "flipper" }, { "feet", "flippers" },
  -- unhurried hedging
  { "i guess", "so it seems" }, { "i suppose", "so it seems" }, { "whatever", "no matter" },
  { "i don't care", "makes no difference" }, { "i do not care", "makes no difference" },
  { "should", "ought to" }, { "must", "ought to" },
  -- Lexicon pre-renames restored (loot/tank arrive as spoils/shield-bearer; angry as wrathful)
  { "spoils", "haul" }, { "tank the", "stand blubber-first against the" }, { "tank", "blubber wall" }, { "wrathful", "grumpy" }, { "an wrathful", "a grumpy" },
  { "find out", "learn" }, { "give up", "yield" }, { "want to", "hunger to" }, { "need to", "have to" },
  { "greetings there", greetHello }, { "hail there", greetHello }, { "ho there", greetHello },
})

-- Heavy walrus drawls the first vowel of longer words.
local function drawl(w)
  if #w < 5 or w:find("rr") or w:find("(%a)%1%1") or math.random() > 0.35 then return nil end
  local lw = w:lower()
  if lw == "never" or lw == "cannot" or lw == "nothing" or lw == "nobody" or lw == "without" then return nil end
  return (w:gsub("([aeiouAEIOU])", "%1%1", 1))
end

-- Ordinary words with an "or" sound, stretched into walrus "orrr". Matched whole-word and
-- case-preserving; plurals and -ed/-ing/-er/-ly forms are derived from the stem.
local orWords = {
  ["for"] = "forrr", more = "morrr", before = "beforrr", your = "yorrr", yours = "yorrrs", door = "doorrr", doors = "doorrrs",
  sword = "swoorrd", swords = "swoorrds", port = "porrrt", north = "norrrth", northern = "norrrthern", horn = "horrrn",
  story = "storrry", stories = "storrries", short = "shorrrt", storm = "storrrm", important = "imporrrtant", morning = "morrrning",
  afford = "afforrrd", born = "borrrn", warm = "warrrm", word = "worrrd", world = "worrrld", work = "worrrk", worry = "worrry",
  sort = "sorrrt", force = "forrrce", forget = "forrrget", forgot = "forrrgot", forgive = "forrrgive", ["or"] = "orrr",
  forward = "forrrward", forever = "forrrever", forest = "forrrest", fort = "forrrt", corner = "corrrner", order = "orrrder",
  score = "scorrre", core = "corrre", floor = "floorrr", poor = "poorrr", normal = "norrrmal", form = "forrrm", support = "supporrrt",
  report = "reporrrt", sport = "sporrrt", record = "recorrrd", bored = "borrred", board = "boarrrd", lord = "lorrrd",
  ignore = "ignorrre", explore = "explorrre", store = "storrre", towards = "towarrrds", toward = "towarrrd", horrible = "horrrible",
  course = "courrrse", fortune = "forrrtune", organize = "orrrganize", transport = "transporrrt", shore = "shorrre", sore = "sorrre",
  ["or"] = "orrr", torn = "torrrn", corn = "corrrn", cord = "corrrd", horde = "horrrde", wore = "worrre", worn = "worrrn",
  morrow = "morrrrow", fork = "forrrk", pork = "porrrk", cork = "corrrk", thorn = "thorrrn", sworn = "sworrrn", tore = "torrre",
  perform = "perforrrm", inform = "inforrrm", effort = "efforrrt", comfort = "comforrrt", sorrow = "sorrrrow", borrow = "borrrow",
  morally = "morrrally", bore = "borrre", chore = "chorrre", lore = "lorrre", pour = "pourrr", fourth = "fourrrth",
  four = "fourrr", forth = "forrrth", forge = "forrrge", forty = "forrrty", forbid = "forrrbid", fortress = "forrrtress", torch = "torrrch",
  porch = "porrrch", worse = "worrrse", worst = "worrrst", worth = "worrrth", worm = "worrrm", worship = "worrrship", war = "warrr",
  warn = "warrrn", warning = "warrrning", warrior = "warrrrior", warriors = "warrrriors", horse = "horrrse", horses = "horrrses",
  horror = "horrrorrr", mortal = "morrrtal", portal = "porrrtal", corpse = "corrrpse", resource = "resorrrce", resources = "resorrrces",
  orb = "orrrb", orbs = "orrrbs", orange = "orrrange", border = "borrrder", ordinary = "orrrdinary", organ = "orrrgan", origin = "orrrigin",
  platform = "platforrrm", uniform = "uniforrrm", reform = "reforrrm", restore = "restorrre", adore = "adorrre", roar = "rorrr", soar = "sorrr",
  oar = "orrr", outdoor = "outdoorrr", indoor = "indoorrr", yourself = "yorrrself", according = "accorrrding", airport = "airporrrt",
  torment = "torrrment", sorcerer = "sorrrcerer", sorcery = "sorrrcery", tornado = "torrrnado", fortunately = "forrrtunately",
  unfortunately = "unforrrtunately", ["import"] = "imporrrt", moreover = "morrreover", afterward = "afterwarrrd", reward = "rewarrrd",
}
local orSuffixes = { "s", "es", "ed", "d", "ing", "er", "ers", "ly" }
local function orWord(w)
  local lw = w:lower()
  local to = orWords[lw]
  if not to then
    for _, suf in ipairs(orSuffixes) do
      if #lw > #suf + 2 and lw:sub(-#suf) == suf then
        local stem = orWords[lw:sub(1, -#suf - 1)]
        if stem then
          to = stem .. suf
          break
        end
      end
    end
  end
  return to and E.MatchCase(w, to) or nil
end

-- Heavy swaps every "or" word; light swaps most of them. Plain text (no extras) swaps all.
local function orSwap(s, level, extras)
  local chance = (not extras or level == "heavy") and 1 or 0.7
  return (E.MapWords(s, function(w)
    if chance < 1 and math.random() > chance then return w end
    return orWord(w) or w
  end))
end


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

  semantics = {
    phrases = rules,
    verbs = {
      { root = "go", to = "lumber", sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = "lumbers", ing = "going", ed = "lumbered" }, chance = 0.6 },
      { root = "kill", to = "gore", regular = true, forms = { s = "gores", ing = "goring", ed = "gored" } },
      { root = "fight", to = "tusk-fight", sourceForms = { s = "fights", ing = "fighting", ed = "fought" }, forms = { s = "tusk-fights", ing = "tusk-fighting", ed = "tusk-fought" } },
      { root = "attack", to = "tusk-charge", regular = true, forms = { s = "tusk-charges", ing = "tusk-charging", ed = "tusk-charged" } },
      { root = "heal", to = "blubber-mend", regular = true },
      { root = "run", to = "waddle", sourceForms = { s = "runs", ing = "running", ed = "ran" }, forms = { s = "waddles", ing = "waddling", ed = "waddled" } },
      { root = "wait", to = "linger", regular = true },
      { root = "give", to = "slide", sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = "slides", ing = "sliding", ed = "slid" }, chance = 0.6 },
      { root = "bring", to = "haul", sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = "hauls", ing = "hauling", ed = "hauled" } },
      { root = "find", to = "sniff out", sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = "sniffs out", ing = "sniffing out", ed = "sniffed out" } },
      { root = "come", to = "drift", sourceForms = { s = "comes", ing = "coming", ed = "came" }, forms = { s = "drifts", ing = "drifting", ed = "drifted" }, chance = 0.6 },
      { root = "take", to = "clasp", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "clasps", ing = "clasping", ed = "clasped" }, chance = 0.6 },
      { root = "think", to = "reckon", sourceForms = { s = "thinks", ing = "thinking", ed = "thought" }, forms = { s = "reckons", ing = "reckoning", ed = "reckoned" }, chance = 0.5 },
      { root = "see", to = "spy", sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = { s = "spies", ing = "spying", ed = "spied" }, chance = 0.6 },
      { root = "say", to = "bellow", sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { s = "bellows", ing = "bellowing", ed = "bellowed" }, chance = 0.5 },
      { root = "leave", to = "slip off", sourceForms = { s = "leaves", ing = "leaving", ed = "left" }, forms = { s = "slips off", ing = "slipping off", ed = "slipped off" }, chance = 0.6 },
      { root = "stay", to = "bask", regular = true, forms = { s = "basks", ing = "basking", ed = "basked" } },
      { root = "follow", to = "trail", regular = true },
      { root = "try", to = "strive", sourceForms = { s = "tries", ing = "trying", ed = "tried" }, forms = { s = "strives", ing = "striving", ed = "strove" }, chance = 0.6 },
      { root = "buy", to = "trade clams for", obj = true, sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { s = "trades clams for", ing = "trading clams for", ed = "traded clams for" } },
      { root = "sell", to = "peddle", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "peddles", ing = "peddling", ed = "peddled" } },
      { root = "die", to = "perish", sourceForms = { s = "dies", ing = "dying", ed = "died" }, forms = { s = "perishes", ing = "perishing", ed = "perished" } },
      { root = "win", to = "conquer", sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = "conquers", ing = "conquering", ed = "conquered" } },
      { root = "defend", to = "guard", regular = true },
      { root = "protect", to = "shelter", regular = true },
      { root = "drink", to = "slurp", sourceForms = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { s = "slurps", ing = "slurping", ed = "slurped" } },
      { root = "eat", to = "munch", sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = { s = "munches", ing = "munching", ed = "munched" } },
      { root = "sleep", to = "doze", sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" }, forms = { s = "dozes", ing = "dozing", ed = "dozed" } },
      { root = "hurry", to = "mosey", sourceForms = { s = "hurries", ing = "hurrying", ed = "hurried" }, forms = { s = "moseys", ing = "moseying", ed = "moseyed" } },
    },
    -- "help" is also a noun ("thanks for the help"), so it only becomes a verb after a subject or modal;
    -- "need"/"want" only take "hunger for" before an object, never at the end of a clause
    guards = {
      { word = "look", to = "peer", before = { "at", "around", "over", "into", "out", "for" }, chance = 0.7 },
      { word = "looking", to = "peering", before = { "at", "around", "over", "into", "for" }, chance = 0.7 },
      { word = "watch", to = "keep an eye on", before = { "me", "you", "him", "her", "them", "us", "the", "my", "our", "your", "this" }, chance = 0.7 },
      { word = "ask", to = "query", before = { "me", "you", "him", "her", "them", "us" }, chance = 0.7 },
      { word = "meet", to = "huddle with", after = { "i", "we", "you", "they", "will", "to", "can", "should", "must", "let's" }, before = { "me", "you", "him", "her", "them", "us", "the" }, chance = 0.7 },
      { word = "love", to = "cherish", after = { "i", "we", "you", "they", "to", "will", "would", "really", "just" }, chance = 0.7 },
      { word = "help", to = "lend a flipper to", after = { "i", "we", "you", "they", "will", "can", "could", "would", "should", "to", "please" }, before = { "me", "you", "him", "her", "them", "us", "the", "my", "our", "your" }, chance = 0.7 },
      { word = "need", to = "hunger for", before = { "a", "an", "the", "some", "more", "my", "your", "our", "this", "that", "any", "all", "me", "you", "him", "her", "them", "us", "it" }, chance = 0.6 },
      { word = "want", to = "hunger for", before = { "a", "an", "the", "some", "more", "my", "your", "our", "this", "that", "any", "all", "me", "you", "him", "her", "them", "us", "it" }, chance = 0.6 },
    },
  },

  hooks = {
    postTranslate = function(text, level, ctx)
      local s = text
      -- allLower output is lowercased before the shield stash is restored; keep stashed words lowercase
      for i, v in ipairs(ctx.saved or {}) do
        if v:find("^%u[%a']*$") then ctx.saved[i] = v:lower() end
      end
      -- the lexicon's "shield-bearer" (renamed tank) survives as one hyphenated token, so map it here
      s = s:gsub("shield%-bearer the", "stand blubber-first against the"):gsub("shield%-bearer", "blubber wall")
      s = orSwap(s, level, ctx.extras)
      if level == "heavy" then s = E.MapWords(s, drawl) end
      -- walruses are in no hurry: a comma becomes a slow pause
      if ctx.extras then
        local pauses = 0
        s = s:gsub(",%s", function()
          if pauses < 1 and math.random() < 0.15 then pauses = pauses + 1 return "... " end
          return ", "
        end)
      end
      return E.Tidy(s)
    end,
    addressForTarget = genderSwaps,
  },
})
