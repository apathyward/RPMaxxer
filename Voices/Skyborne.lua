-- Skyborne Elf: refined, aristocratic, never slangy; no contractions. Words are swapped for more elevated ones.
-- Normal: courtly wording. Thick: "shall", "wish", "require", open disdain and a few Thalassian words.
-- Thalassian is kept to the few well-known words (Quel'Thalas, Anar'alah belore, Dath'Remar).
-- Skyborne trace their line to the Highborne of Eldre'Thalas, not the Sunwell: their blessings
-- lean on wind and open sky rather than sun and light, so a few lines nod to that (Eldre'Thalas,
-- the wind's favor) alongside the Thalassian every quel'dorei voice shares.
local _, ns = ...
local E = ns.Loom

-- Everyday replies in this voice's idiom; E.Everyday maps them onto the common triggers
-- (yes/no, lol, brb, gg, heal me, wait...) and the lexicon's neutral forms of them.
local everyday = {
  _tails = { ", naturally", ", if you must know" },
  yes = { "Yes", "Indeed", "Quite so" },
  no = { "No", "I think not", "Certainly not" },
  ok = { "Very well", "As you wish", "Fine, fine" },
  nice = { "Splendid", "Exquisite", "How refined", "Quite good" },
  laugh = { "Ha, how amusing", "*laughs lightly*", "Hah" },
  careful = { "Do be careful", "Mind yourself", "Watch yourself, dear" },
  behind = { "Behind you" },
  heal = { "I require healing", "Mend me, if you please", "A healer, quickly" },
  mana = { "My mana wanes", "I thirst for magic", "Low on mana" },
  back = { "I have returned", "Back, at last" },
  brb = { "Back in a moment", "Excuse me a moment" },
  afk = { "Away a moment", "I must step out" },
  wp = { "Well done", "Splendidly done", "Adequate work", "Most impressive" },
  yw = { "You are welcome", "Think nothing of it", "Naturally" },
  idk = { "I do not know", "I could not say", "I haven't the faintest" },
  agree = { "Agreed", "Quite right", "Just so" },
  maybe = { "Perhaps", "Possibly" },
  ofcourse = { "Of course", "Naturally", "But of course" },
  noway = { "Absolutely not", "Never" },
  really = { "Really?", "Is that so?" },
  wow = { "My word", "Anar'alah", "Remarkable" },
  damn = { "Blast", "How tiresome", "Bah" },
  ohno = { "Oh dear", "Belore preserve us" },
  stop = { "Stop", "Hold" },
  go = { "Let us go", "Come along", "Do hurry" },
  attack = { "Strike", "Attack", "Selama ashal'anore" },
  run = { "Fall back", "Retreat", "Away, quickly" },
  whatever = { "Whatever you like", "It matters not" },
  friend = { "friend", "lord", "lady" },
  friends = { "friends", "everyone" },
  please = { "Please", "If you would" },
  wait = { "Wait", "One moment", "Patience" },
  help = { "Help", "I require assistance", "Aid me" },
  ready = { "Ready", "I am ready", "Quite ready" },
  where = { "Where are you?", "Where has everyone gone?" },
  follow = { "Follow me", "This way" },
  omw = { "On my way", "I am coming" },
  inc = { "Incoming", "They approach" },
  sorry = { "My apologies", "Forgive me", "Pardon me" },
  wb = { "Welcome back", "You return" },
  welcome = { "Welcome", "Be welcome" },
  goodluck = { "Good fortune", "Belore guide you", "May the wind favor your path" },
  gtg = { "I must take my leave", "I must be off" },
  fight = { "To battle", "Let us fight" },
  why = { "Why?", "Pray, why?", "For what reason?" },
  what = { "What is it?", "What has occurred?", "Do explain" },
  howlong = { "How long?", "How much longer must I endure this?" },
  who = { "Who is that?", "And who might you be?" },
  anyone = { "Is anyone present?", "Anyone?" },
}
-- Greetings and partings in this voice's own idiom. They go first in the table so they win
-- over the lexicon's generic forms (hello/hi -> greetings, hey/yo -> ho/hail, bye -> farewell).
local greetHello = { "Greetings, friend of Quel'Thalas", "Anu belore dela'na", "Bal'a dash, malanore", "Well met", "Selama ashal'anore", "The wind favors our meeting", "Well met beneath open sky", "May the wind find you well" }
local greetBye = { "Anar'alah belore", "Al diel shala", "Until we meet again", "Shorel'aran", "May the wind carry you safely", "Until the sky brings us together again", "May the open sky keep you", "Until the wind brings us together again" }
local greetMorning, greetEvening, greetNight = { "Good morning. The sun guides us", "A fine morning, is it not", "The wind rises with the morning" }, { "Good evening", "A pleasant evening to you" }, { "Good night. May the sun rise on you again", "Al diel shala; rest well", "Rest; the wind watches" }
local greetWhatNews = { "what occupies you", "what troubles your thoughts", "what business is this", "what do you require", "what brings you here", "what business brings you to me now" }
local normal = E.Compile(E.Everyday(everyday, {
  { "you all", { "all of you", "the lot of you" } }, -- yall / y'all / you guys arrive here as "you all"
  { "hello there", greetHello }, { "hello", greetHello }, { "hi there", greetHello }, { "hi", greetHello }, { "hiya", greetHello }, { "hey there", greetHello }, { "hey", greetHello }, { "howdy", greetHello }, { "yo", greetHello }, { "greetings", greetHello }, { "hail", greetHello }, { "ho", greetHello }, { "well met", greetHello },
  { "goodbye", greetBye }, { "bye", greetBye }, { "farewell", greetBye }, { "see you later", greetBye }, { "see you", greetBye }, { "until next time", greetBye }, { "cya", greetBye },
  { "good morning", greetMorning }, { "good day", greetMorning }, { "good evening", greetEvening }, { "good afternoon", greetEvening }, { "good night", greetNight },
  { "what news", greetWhatNews }, { "how fare you", greetWhatNews },
  { "hello there", "greetings" }, { "hello", "greetings" }, { "hi", "greetings" }, { "hey", "greetings" },
  { "how are you", { "how do you fare", "I trust you are well", "how fares your spirit", "are you keeping well", "how do you find this day" } },
  { "how are you today", { "how do you fare this day", "I trust you are well this day", "how fares your spirit today", "are you keeping well today", "how do you find this day" } },
  { "how are you doing", { "how do you fare", "I trust you are well", "how fares your spirit", "are you keeping well", "how do you find this day" } },
  { "how's it going", { "how do you fare", "I trust you are well", "how fares your spirit", "are you keeping well", "how do you find this day" } },
  { "what's up", { "what occupies you", "what troubles your thoughts", "what business is this", "what do you require", "what brings you here" } },
  { "what is up", { "what occupies you", "what troubles your thoughts", "what business is this", "what do you require", "what brings you here" } },
  { "nice to meet you", { "a pleasure to make your acquaintance", "well met, indeed", "I am glad of your company", "a fine introduction", "it is an honor to meet you" } },
  { "pleased to meet you", { "a pleasure to make your acquaintance", "well met, indeed", "I am glad of your company", "a fine introduction", "it is an honor to meet you" } },
  { "my name is", { "I am called", "I am known as", "you may call me", "my name is", "I go by" } },
  { "goodbye", "until we meet again" }, { "farewell", "until we meet again" }, { "bye", "until we meet again" },
  { "thank you", { "my thanks", "I am obliged" } }, { "thanks", { "my thanks", "I am obliged" } },
  { "sorry", "my apologies" }, { "please", "if you would", chance = 0.5 },
  { "yes", { "indeed", "certainly" } }, { "aye", { "indeed", "certainly" } }, { "no problem", "not at all" },
  { "no", "I think not", chance = 0.3 },
  { "very well", "quite so" }, { "ok", "quite so" }, { "okay", "quite so" }, { "alright", "quite so" },
  { "sure", "of course" },
  { "ha", "how amusing" }, { "ha ha", "how amusing" }, { "hah", "amusing" }, { "heh", "amusing" },
  { "great", "splendid" }, { "awesome", "magnificent" }, { "amazing", "remarkable" }, { "cool", "rather impressive" },
  { "wow", "remarkable" }, { "nice", "pleasant" }, { "pretty", "exquisite" }, { "beautiful", "exquisite" },
  { "bad", "dreadful" }, { "stupid", "foolish" }, { "dumb", "foolish" }, { "idiot", "buffoon" },
  { "boring", "tedious" }, { "annoying", "tiresome" }, { "ugly", "unsightly" }, { "weird", "peculiar" },
  { "rude", "ill-mannered" }, { "cheap", "paltry" }, { "gross", "distasteful" }, { "tired", "drained" },
  { "really", "truly" }, { "very", "most" }, { "please wait", "one moment, please" }, { "hold on", "one moment" },
  { "wait a sec", "one moment" }, { "wait up", "hold a moment" }, { "wait", "be patient" }, { "hurry", "make haste" },
  { "kill", "dispatch" }, { "guys", "friends" }, { "dude", "my good fellow" },
  { "i think", "I believe" }, { "maybe", "perhaps" }, { "a lot of", "a great deal of" },
  { "lots of", "a great many" }, { "friend", "friend" },
  -- feelings
  { "angry", "incensed" }, { "mad", "incensed" }, { "sad", "melancholy" }, { "happy", "delighted" },
  { "excited", "enthused" }, { "scared", "alarmed" }, { "afraid", "apprehensive" }, { "annoyed", "vexed" },
  { "jealous", "envious" }, { "hate", "loathe" }, { "love", "adore" }, { "thirsty", "parched" },
  { "lucky", "fortunate" }, { "unlucky", "ill-fated" }, { "smart", "astute" }, { "clever", "astute" },
  { "crazy", "unhinged" }, { "poor", "impoverished" }, { "rich", "affluent" }, { "expensive", "extravagant" },
  -- things and manners
  { "dirty", "unclean" }, { "clean", "pristine" }, { "smelly", "foul" }, { "loud", "clamorous" },
  { "noise", "din" }, { "fast", "swift" }, { "slow", "sluggish" }, { "big", "substantial" }, { "small", "diminutive" },
  { "mistake", "error" }, { "my bad", "my error" }, { "oops", "how careless of me" }, { "whatever", "as you wish" },
  { "anyway", "regardless" }, { "understand", "comprehend" }, { "got it", "understood" }, { "i see", "I comprehend" },
  { "talk", "converse" }, { "talking", "conversing" }, { "fix", "repair" }, { "stop", "cease" },
  { "come here", "approach" }, { "go away", "begone" }, { "shut up", "silence" }, { "leave", "depart" },
  { "mom", "mother" }, { "mum", "mother" }, { "dad", "father" }, { "kids", "children" }, { "kid", "child" },
  { "baby", "infant" }, { "food", "fare" }, { "eat", "dine" }, { "sleep", "slumber" }, { "chance", "opportunity" },
  -- wind and sky: Skyborne's own blessings, set apart from a Quel'dorei's usual sun and light
  { "free", "unbound" }, { "freedom", "the open sky" },
  { "yay", "delightful" }, { "uh oh", "dear me" }, { "gold", "coin" },
  { "stranger", "unfamiliar face" }, { "rumor", "unverified claim" }, { "secret", "confidence" },
  { "journey", "excursion" }, { "brave", "courageous" }, { "coward", "spineless" },
}))

local thick = E.Compile({
  { "i will", "I shall" }, { "we will", "we shall" }, { "i want to", "I wish to" }, { "want to", "wish to" },
  { "i want", "I desire" }, { "i need", "I require" }, { "need to", "must" }, { "need", "require" },
  { "have to", "must" }, { "can you", "might you" }, { "can i", "may I" },
  { "could you", "would you be so kind as to" }, { "try", "endeavor" }, { "help", "assist" },
  { "buy", "procure" }, { "idea", "notion" },
  { "goodbye", "Anar'alah belore" }, { "farewell", "Anar'alah belore" }, { "until we meet again", "Anar'alah belore" },
  { "humans", "the short-lived" }, { "human", "short-lived one" },
  { "home", { "Quel'Thalas", "Eldre'Thalas" } }, { "magic", "the arcane" }, { "mana", "arcane essence" }, { "dear", "darling" },
  { "friend", "dear friend" }, { "friends", "dear friends" },
  { "ugh", "tsk" }, { "problem", "inconvenience" }, { "job", "occupation" },
  { "mage", "magister" }, { "mages", "magisters" }, { "wizard", "magister" }, { "wizards", "magisters" },
  { "drink", "imbibe" }, { "house", "estate" }, { "also", "furthermore" }, { "but", "however", chance = 0.3 },
  { "because", "for", chance = 0.3 }, { "think", "contemplate", chance = 0.3 }, { "tired", "drained of arcane energy" },
  { "hungry", "starved" }, { "love", "adore" }, { "bored", "ennui-stricken" }, { "ask", "inquire" },
  { "tell me", "inform me" }, { "show me", "present to me" }, { "look at", "observe" },
  { "agree", "concur" }, { "disagree", "dissent" }, { "suggest", "propose" }, { "explain", "elucidate" },
  { "tell", "inform" }, { "sit", "be seated" }, { "stand", "rise" }, { "wine", "vintage" },
  { "party", "soiree" }, { "meeting", "audience" }, { "invite", "extend an invitation to" },
  { "excuse me", "pardon me" }, { "i don't care", "I am indifferent" }, { "i do not care", "I am indifferent" },
  { "i do not know", "I could not say" }, { "obviously", "evidently" }, { "seriously", "truly" },
  { "honestly", "candidly" }, { "fail", "falter" }, { "failed", "faltered" }, { "lose", "suffer defeat" },
  { "beat", "best" }, { "enemy", "adversary" }, { "enemies", "adversaries" }, { "noob", "novice" },
  { "late", "tardy" }, { "on time", "punctual" }, { "tonight", "this evening" }, { "right now", "at once" },
  { "immediately", "at once" }, { "almost", "very nearly" }, { "enough", "sufficient" }, { "wrong", "mistaken" },
  { "common", "vulgar" }, { "peasant", "commoner" }, { "opinion", "estimation" }, { "fire", "flame" },
  { "king", "sovereign" }, { "queen", "sovereign" }, { "castle", "palace" }, { "city", "city" },
  -- dramatic fronting: a clause moved for emphasis, in the elven way
  { "i can't believe", "scarcely can I credit" }, { "i cannot believe", "scarcely can I credit" },
  { "i hate it when", "how I detest it when" }, { "i love it when", "how I delight when" },
  { "that was amazing", "magnificent, that performance" }, { "that is annoying", "tiresome, that is" },
  { "i never said that", "that, I never said" }, { "i don't want that", "that, I do not desire" },
  { "patience", "forbearance" }, { "manners", "decorum" }, { "gossip", "idle chatter" },
  { "the sky", "the open sky" },
})

local openers = { "Ah.", "Hmm.", "Honestly." }

-- Refined and courtly: questions get a formal ask, exclamations a touch of restrained awe,
-- suggestions a polite proposal.
local sentenceStyles = {
  question = { lead = { "Pray tell,", "I ask you," }, chance = 0.25 },
  exclamation = { tail = { "How extraordinary.", "Remarkable, truly." }, chance = 0.2 },
  suggestive = { lead = { "I propose we", "It would be wise that we" }, chance = 0.25 },
  imperative = { tail = { "If you would be so kind." }, chance = 0.15 },
}

local genderSwaps = {
  female = { lord = "lady" },
  male = { lady = "lord" },
}

-- Same voice, two in-universe names: the Horde call their sky-touched quel'dorei defectors
-- "Windshaper Skyborne", while the Alliance call theirs "High Order Skyborne". No faction api
-- (e.g. outside a live client) falls back to the neutral "Skyborne Elf" label.
local function skyborneLabel()
  local faction = UnitFactionGroup and UnitFactionGroup("player")
  if faction == "Horde" then return "Windshaper Skyborne" end
  if faction == "Alliance" then return "High Order Skyborne" end
  return "Skyborne Elf"
end

ns.RegisterVoice({
  key = "skyborne", label = skyborneLabel, kind = "race", raceTokens = { "BloodElf", "Skyborne" }, levels = { "light", "heavy" },
  translate = function(text, level, ctx)
    local kind = E.SentenceType(text)
    local s = E.Apply(text, E.Uncontract)
    -- Nicknames run first so race-name words aren't shadowed by Skyborne's own single-word
    -- swaps below (e.g. "human" -> "short-lived one").
    s = E.Apply(s, E.Nicknames("skyborne"))
    s = E.Apply(s, normal)
    if level == "heavy" then s = E.Apply(s, thick) end
    if ctx.extras then s = E.ApplySentenceStyle(s, kind, sentenceStyles) end
    s = E.Tidy(s)
    if ctx.extras and level == "heavy" and math.random() < 0.15 then s = E.Pick(openers) .. " " .. s end
    if ctx.targetGender then s = E.AddressForTarget(s, ctx.targetGender, genderSwaps) end
    return s
  end,
})
