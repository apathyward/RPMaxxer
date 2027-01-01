-- Standard categorized probe set: lua5.1 tests/probes.lua <voicekey> [category] [--flag-only]
-- Runs realistic roleplay/MMO chat lines, grouped by what they stress, through every level the
-- voice declares, printing each transcript and auto-flagging defects. Categories:
--   rp        in-character speech a player would actually type (greetings, orders, banter, lore)
--   social    everyday replies, thanks/sorry/laughter, questions, exclamations, commands
--   slang     internet/gaming slang, abbreviations and modern words the voice must absorb
--   verbshape one verb in bare / pronoun / full-noun-phrase / passive / past / -ing forms
--   traps     word-sense collisions and shared-Lexicon pre-rename traps found in past audits
--   combat    in-game fighting talk: weapons (sword/mace/bow/dagger), melee vs ranged, spells, interrupts, CC, threat, cooldowns
--   group     dungeon/raid chat: LFM, pull, wipe, afk, loot rolls, regrouping
--   world     quests, professions, trade, gear, travel, PvP, guild
--   edge      punctuation, links, numbers, ALL CAPS, very short and very long lines
local GREET_DOUBLE = { hey = true, hi = true, hello = true, yo = true, aye = true, night = true, wakey = true, hai = true, welcome = true, well = true }
-- Auto-flags: doubled words, dangling trailing preposition, "a <vowel>", double punctuation,
-- known-bad fragments (steed my, the gather, astride his, glade the, ...), and runtime errors.
-- Unchanged output is NOT a defect (light levels are intentionally sparse); it is counted so a
-- voice that never changes anything stands out.

local key = arg[1]
if not key then
  print("usage: lua5.1 tests/probes.lua <voicekey> [category] [--flag-only]")
  os.exit(1)
end
local only, flagOnly
for i = 2, #arg do
  if arg[i] == "--flag-only" then flagOnly = true else only = arg[i] end
end

local ns = {}
local frame = { RegisterEvent = function() end, SetScript = function() end }
CreateFrame = function() return frame end
UnitRace = function() return "Undead", "Scourge" end
UnitName = function() return "Barry" end
UnitClass = function() return "Druid", "DRUID" end
UnitSex = function() return 2 end
geterrorhandler = function() return error end
SlashCmdList = {}
for line in io.lines("RPMaxxer.toc") do
  if line:match("%.lua%s*$") and not line:find("Interface\\", 1, true) then
    local fn = loadfile((line:gsub("\\", "/"):gsub("%s+$", "")))
    if fn then fn("RPMaxxer", ns) end
  end
end
local control = loadfile("tests/ControlVoice.lua")
if control then control("RPMaxxer", ns) end

local E = ns.Loom
local voice = ns.voices and ns.voices[key]
if not E or not E.Speak or not voice then
  print("FAIL: voice '" .. key .. "' or engine not loaded")
  os.exit(1)
end
local levels = voice.levels or { "light", "heavy" }

local probes = {
  rp = {
    "Greetings, traveler. What brings you to our camp this evening?",
    "Halt! State your name and your business here.",
    "I have walked these roads for twenty years and never seen the like.",
    "Stand behind me, I will not let them hurt you.",
    "The village burned and nobody came to help us.",
    "My brother died at the gates, and I swore I would avenge him.",
    "Please, I am only a humble merchant, take what you want but spare my life.",
    "We should rest here tonight and move out at dawn.",
    "Do you trust him? I do not, but we need his sword.",
    "Draw your weapons, they are coming over the ridge!",
    "I'm so tired. Can we please stop at the next inn?",
    "That is a fine blade. Where did you find it?",
    "You fought well today, friend. The others would be proud.",
    "I don't know what the Light wants from me anymore.",
    "Let's not fight each other, there are worse things in the dark.",
    "The ritual must be finished before the moon sets.",
    "Who goes there? Show yourself or I will loose an arrow!",
    "I remember when this valley was green.",
    -- negation / meaning-flip risks
    "I never asked for this war, and I will not die for it.",
    "Don't tell me it's hopeless, I refuse to believe that.",
    "Nobody here has seen him since the storm.",
    -- questions that must stay questions
    "Have you ever seen a sky that red before?",
    "Would you really leave them behind?",
    "Why would the king send us here alone?",
    -- object after verb, pronoun vs NP
    "Give me the letter and I will carry it to the captain.",
    "Show them what happens when you cross us.",
    "Bring me the elder's staff before the bells ring.",
    -- contractions, possessives, elision
    "It's not the gold I want, it's the truth behind his lies.",
    "They've taken everything, and we're all that's left.",
    -- lore proper nouns / titles must survive
    "Lord Arthas would never have fallen if the Light had answered him.",
    "The Horde and the Alliance both bled at Hyjal.",
    -- long compound sentence with subordinate clauses
    "If the bridge falls before we cross it, we will be trapped between the river and the army.",
    -- quoted speech and vocatives
    "\"Brother,\" he said, \"I forgive you.\"",
    "Listen, friend, the road north is closed.",
    -- tender / grief register
    "She smiled once more before the light left her eyes.",
    "I miss the sound of her laughter in the morning.",
    "He sat alone by the fire, whispering the names of the fallen.",
  },
  social = {
    "hello everyone",
    "hi, how are you doing today?",
    "good night, see you tomorrow",
    "thank you so much, I really appreciate it",
    "sorry, my mistake, I didn't mean to",
    "no way, you're kidding me!",
    "yes, of course, I'll do it",
    "maybe later, I'm busy right now",
    "what are you doing? why is everyone running?",
    "wait for me, I'm coming!",
    "come here, I need your help with something",
    "lol that was hilarious",
    "welcome back, we missed you",
    "congratulations on the promotion!",
    "can you please be quiet for a moment?",
    "where are you going?",
    "I love this place, it feels like home.",
    "stop that right now!",
    "nice to meet you, my name is Barry",
    "what's going on over there?",
    "good morning, did you sleep well?",
    "thanks a lot, you really saved me back there",
    "I'm sorry for your loss, truly.",
    "no problem, happy to help anytime",
    "what do you mean you don't remember?",
    "sure, why not, let's do it",
    "see you later, take care of yourself",
    "happy birthday! hope it's a great one",
    "how was your day? mine was awful",
    "you're kidding, right?",
    "please don't leave without me",
    "good luck out there, you'll do great!",
    "hey, are you still there?",
    "I don't think that's a good idea.",
    "can I ask you something personal?",
    "no, I haven't eaten yet, have you?",
    "congrats, you deserve it!",
    "sorry to bother you, but is this seat taken?",
    "oh no, I forgot my keys again",
    "ha, you got me there",
  },
  slang = {
    "gg wp everyone, ty for the run",
    "brb, afk for 5 mins, need a drink",
    "omw, be there in a sec",
    "idk tbh, i think we should just pull",
    "lfm for dungeon, need tank and healer",
    "this boss is op, nerf it already",
    "ngl that was a lucky crit",
    "ez clap, free loot",
    "who has the portal? i need a summon",
    "anyone wanna farm gold with me?",
    "imo the healer is the problem, not the tank",
    "rip, we wiped again, my bad",
    "dude, that was so cool, I can't even",
    "lmao the mage polymorphed the wrong guy",
    "plz don't ninja the loot",
    "grats on the epic drop, you deserve it",
    "my phone is at 5% and my wifi keeps lagging",
    "dm me if you want to join the guild",
    "can u invite me? thx",
    "that's cap, you did not solo that",
    "bruh that boss one-shot me",
    "lol no way, that's actually insane",
    "tbh the new patch is kinda mid",
    "pls res me, I'm dead on the floor",
    "g2g, my mom is calling",
    "can someone tank? I'm dps only",
    "ur dps is trash, no offense",
    "sry for the wipe guys, lag spike",
    "afk 2 min, bio break",
    "inv pls, I'm lvl 70 healer",
    "gl hf everyone!",
    "that's sus, why is he stealing the kill",
    "pog, finally got the mount drop",
    "lowkey the best run we've had all week",
    "whoever ninja'd that chest is getting reported",
    "w8 for me at the entrance",
    "np, thx for waiting",
    "rofl he really fell off the bridge",
    "oof, that hurt",
    "yolo pull, what could go wrong",
  },
  verbshape = {
    "I will heal.",
    "I will heal you.",
    "I will heal the wounded soldier.",
    "He healed the wounded soldier yesterday.",
    "She is healing the wounded soldier right now.",
    "The wounded soldier was healed by the priest.",
    "Heal me!",
    "Please heal him quickly.",
    "I will follow.",
    "I will follow you.",
    "I will follow the old road north.",
    "They followed us through the forest.",
    "I will leave.",
    "I will leave you here.",
    "I will leave the camp at dawn.",
    "We left the city last night.",
    "I will help.",
    "I will help you with that.",
    "I will help the villagers rebuild the wall.",
    "Don't help him, he doesn't deserve it.",
    "I need to find a healer near the camp.",
    "I want to protect the children.",
    "You should rest.",
    "We must not fail.",
    "I can't believe you did that.",
    "Let me carry that for you.",
    "He carried the wounded man to safety.",
    "I will teach you how to fight.",
    -- a second batch of common RP verbs across bare / pronoun / NP / past / -ing
    "I will protect.",
    "I will protect you.",
    "I will protect the caravan from bandits.",
    "He protected the caravan all night.",
    "They are protecting the old bridge.",
    "I will find.",
    "I will find him.",
    "I will find the missing child before dark.",
    "She found the lost relic in the ruins.",
    "We are finding it hard to trust anyone.",
    "I will ask.",
    "I will ask him about the map.",
    "She asked the guards to open the gate.",
    "I will bring it.",
    "I will bring the supplies to the camp.",
    "They brought the prisoner to the keep.",
    "I will watch.",
    "I will watch the road tonight.",
    "He was watching us the whole time.",
    "I will not forget.",
    "We will not forget you.",
    "I want to see the sea again.",
    "You must be careful with that.",
    "Tell her I am sorry.",
    "Let him go.",
  },
  traps = {
    "I will mount my horse.",
    "He mounted his horse and rode away.",
    "I need to mount up.",
    "We have a farm outside the city.",
    "I will farm it later.",
    "Let's go farming for gold.",
    "I will loot the corpse.",
    "That loot was mine!",
    "I will park the wagon by the river.",
    "We rested in a quiet park.",
    "He carried the burden alone.",
    "I will summon a demon.",
    "I will curse him.",
    "That is a terrible curse.",
    "I will drain you.",
    "The mana drain hurts.",
    "I will burn it all down.",
    "The burn marks were deep.",
    "I will root the plant.",
    "The roots run deep.",
    "I will branch out.",
    "The branch snapped.",
    "She is in full bloom.",
    "I will bloom.",
    "I will close the door.",
    "She is close to the gate.",
    "I will calm the horses.",
    "Stay calm.",
    "This is hard work.",
    "I will work for you.",
    "We drink at the bar.",
    "I will drink a beer.",
    "The pull was clean.",
    "I will pull the lever.",
    "I will tank it.",
    "The tank will pull.",
    "I will focus on the target.",
    "I will pass the torch to you.",
    "I will kick the door down.",
    "I will check on the guards.",
    "He is a spot of bother.",
    "That is a nice glade.",
    -- word-sense collisions: noun vs verb, plain word vs renamed jargon
    "The guard will watch the gate.",
    "I wear a watch on my wrist.",
    "He is going to stand guard.",
    "I will cast the stone.",
    "She will cast a spell.",
    "The cast on his arm itched.",
    "I will fire the arrow.",
    "Light the fire before dark.",
    "He was fired from the guild.",
    "I will ride the wind.",
    "I will ride with you.",
    "Stay in the light.",
    "I will light the lantern.",
    "The light armor was too thin.",
    "Heal me quickly, I am dying.",
    "I need a heal.",
    "She is a priest of the Light.",
    "He can't tank this, he's too squishy.",
    "Give the tank a heal.",
    "A second pull would kill us.",
    "He kicked me out of the group.",
    "I will spot you the gold.",
    "Spot the enemy before they spot us.",
    "I will drop the quest.",
    "The boss will drop a sword.",
    "Don't drop the torch.",
    "We will rest at the inn.",
    "The rest of us will stay.",
    "A fair price for a fair sword.",
    "I will mine the ore.",
    "That ore is mine!",
    "Pick the lock.",
    "Take the pick and dig.",
    "I'll bear it.",
    "The bear charged the camp.",
    "I will address the council.",
    "What is your address?",
    "The mage will summon a storm.",
    "She was summoned to the throne room.",
  },
  combat = {
    "I will hit him with my sword.",
    "He swung his mace and crushed the skull.",
    "She drew her bow and fired an arrow at the target.",
    "My axe broke, I need a new weapon.",
    "Watch out, he has a dagger behind you!",
    "I'm a melee class, so I need to be close to the boss.",
    "The ranged guys should stay back and shoot from a distance.",
    "Hunters, send your pet in first.",
    "He is wielding a two-handed hammer.",
    "I parried the blow and countered with my shield.",
    "My arrows are almost gone, who has spare ammo?",
    "That staff hits harder than my old wand.",
    "The warrior charged in and got stunned.",
    "Stab him in the back while he's distracted.",
    "I'm out of mana, wait while I drink.",
    "Fireball his face and then run.",
    "Heal me, I'm at 10% health!",
    "I cast frost nova and kited the wolves.",
    "Interrupt that spell right now!",
    "He's casting a big heal, kick it!",
    "Polymorph the mage and sap the rogue.",
    "Don't pull the extra mobs, we can't handle two packs.",
    "You pulled aggro, back off and let the tank taunt.",
    "Use your cooldowns, this fight is a DPS race.",
    "Cleanse the poison and dispel the curse.",
    "Stack up for the AoE and spread for the debuff.",
    "Run out of the fire, you're standing in the bad!",
    "He crit me for 5000 damage.",
    "The boss enrages at 20% so burn him down.",
    "My buffs ran out in the middle of the fight.",
    "Bubble and hearth, I'm about to die.",
    "The shaman dropped a totem and the priest shielded the tank.",
    "Banish the demon and fear the adds.",
    "Sneak past the guards, then ambush the leader.",
    "Mind your threat or the boss will eat the healer.",
    "Taunt the boss and hold him against the wall.",
    "Don't stand in the fire, you'll die!",
    "Pop your trinket and go all in.",
    "Kill the healer first, then the mage.",
    "My shield is cracked, I can't block anymore.",
    "He disarmed me and I lost my sword.",
    "Backstab from behind, then vanish.",
    "The priest is mind controlling our tank!",
    "Dispel the shield, then burst him down.",
    "CC the add, I'll focus the boss.",
    "I'm getting kited, someone peel for me.",
    "Don't break the sheep, he's polymorphed.",
    "Save your big cooldowns for the final phase.",
    "The totem is healing them, destroy it.",
    "Eat the poison, do not wipe us.",
    "He ran out of range so I used my bow.",
    "I got stunlocked and couldn't move.",
    "Charge in, then retreat behind the tank.",
    "Use a potion if you're below half health.",
    "He parried every strike I threw.",
    "Do not attack until I give the signal.",
    "Rez the healer, quick, before the boss resets!",
    "The warlock's pet is tanking the adds.",
    "Stop casting, you're pulling more mobs.",
    "Seal of Light is still on cooldown.",
  },
  group = {
    "LFM for the dungeon, need a tank and a healer.",
    "Anyone up for a quick run?",
    "We wiped because the tank died.",
    "Everyone ready? Pull in 5.",
    "Wait, I need to afk for a minute.",
    "Sorry, I was afk, what did I miss?",
    "Can you invite me to the group?",
    "Who has aggro?",
    "Let's regroup at the entrance.",
    "Don't pull yet, the healer is drinking.",
    "Good game everyone, that was fun!",
    "Great run, thanks for the heal.",
    "Which way is the boss?",
    "Follow me and stay together.",
    "Healer needs mana, take a break.",
    "Loot the boss and need or greed on the sword.",
    "Can I roll on that? I need it for my main spec.",
    "I'm the leader, so listen to me.",
    "Tank goes first, then the melee, then the casters.",
    "We'll try again, everyone stay calm.",
    "I need to leave, my mom is calling me for dinner.",
    "Let's try that again with a different strategy.",
    "Does anyone have a summon?",
    "Wait for me, I'm still running here.",
    "Nice pull, you made that look easy.",
    "Does anyone have a free spot for a healer?",
    "We need one more DPS and we can start.",
    "Sorry, my internet dropped, I'm back.",
    "Don't release, I'll resurrect you.",
    "Who wants to be the main tank this time?",
    "Pass the loot, I don't need that one.",
    "I'll need on the ring if no one else does.",
    "Stay behind the tank until I say go.",
    "Kill the shaman first, he keeps healing.",
    "Let's take five and drink before the next pack.",
    "We aren't ready yet, please wait.",
    "Group up at the flight master.",
    "You are standing in the bad, move!",
    "Can you not pull until everyone is here?",
    "Gather everyone near the stairs.",
    "Mark the skull first, then the cross.",
    "The healer is out of mana again.",
    "Thank you all, that was a great run.",
    "Vote to kick him, he's afk.",
    "We have two wipes left before the raid ends.",
    "Please invite me, I've been waiting ten minutes.",
    "Tell me if you see anything at all.",
    "Run back and rez at the entrance.",
    "Who's the leader? I need to ask a question.",
    "Time to go, last boss is down!",
  },
  world = {
    "I have a quest to kill ten wolves.",
    "Where do I turn in this quest?",
    "I'm farming herbs and ore for my profession.",
    "Selling a rare sword, whisper me for the price.",
    "Looking for someone to craft a helmet.",
    "Anyone want to trade a bag for some potions?",
    "My gear is terrible, I need an upgrade.",
    "The auction house price is too high.",
    "I'm going to the bank to store my loot.",
    "Take the flight path to the next town.",
    "Be careful, the enemy faction is camping the road.",
    "I just reached level 60 and got a new mount!",
    "Gank incoming, they are stealthed near the graveyard.",
    "Capture the flag, then defend the base!",
    "I'm repairing my armor at the vendor.",
    "Don't trust that guy, he scammed me out of 100 gold.",
    "I killed the dragon and got nothing but junk.",
    "Can someone port me to the capital city?",
    "Hearthstone is on cooldown, so I'll walk.",
    "My guild is recruiting, join us tonight!",
    "Do you know where the blacksmith is?",
    "I'll trade you two bolts of cloth for that sword.",
    "The inn is full, so we will sleep in the stable.",
    "Take the road east until you reach the river.",
    "I need ten bear pelts for the tanner.",
    "The merchant overcharged me again.",
    "They say the old tower is haunted.",
    "My bags are full, I should sell this junk.",
    "Learn a trade, it will pay for your travels.",
    "The ferry only runs at dawn and dusk.",
    "Fly to the next town, it's faster than walking.",
    "He's selling a staff for fifty gold, is that fair?",
    "I'm stuck in the wall, can someone help?",
    "The guards will arrest you if you steal here.",
    "I forgot to train my new skills.",
    "My mount is slower than yours.",
    "Whisper me if you want to join the raid.",
    "The battleground starts in two minutes.",
    "I'm saving up for a better weapon.",
    "We should escort the caravan through the pass.",
  },
  edge = {
    "Ok.",
    "No.",
    "I never said I would not come.",
    "Don't go in there, it isn't safe!",
    "Can you not do that?",
    "Is anyone there? Hello?",
    "Meet me at 5pm with 100 gold, not a copper less.",
    "?",
    "WHAT ARE YOU DOING?!",
    "I... I don't know.",
    "Well, well, well... what do we have here?",
    "Go to the inn, then the market, then the harbor, and finally the old tower on the hill.",
    "I found |cffff8000|Hitem:19019::::::::60:::::|h[Thunderfury, Blessed Blade of the Windseeker]|h|r in the cave!",
    "I scored 1,234 points in 5.5 minutes, and my friend got 20% more.",
    "It's 3 o'clock and they're not here yet; we can't wait forever.",
    "He said 'run' and we ran.",
    "\"Stay back,\" she whispered, \"it isn't safe.\"",
    "I will give you a gold coin for it.",
    "An old man waited at an inn near an orchard.",
    "Meet me at the east gate at midnight, and bring everyone you trust, the whole company, every sword and every spell, because the fight ahead of us will decide whether this valley survives the winter.",
    -- negation and question preservation under every punctuation style
    "I never said I would not come.",
    "Don't go in there, it isn't safe!",
    "Can you not do that?",
    "Is anyone there? Hello?",
    -- numbers, percents, links and names that must survive untouched
    "Meet me at 5pm with 100 gold, not a copper less.",
    "I need |cffffffff|Hitem:2589::::::::60:::::|h[Linen Cloth]|h|r x20 and |cffffffff|Hitem:2770::::::::60:::::|h[Copper Ore]|h|r x5.",
    "He hit for 12,345 damage and crit again for 20%!",
    "Barry, is that you? It's Barry!",
    -- punctuation stress
    "Wait... what?!",
    "Yes, no, maybe; I really can't decide.",
    "(Whispers) I think he knows.",
    "STOP. RIGHT. NOW.",
    "Hmm... well... maybe...",
    "ok but why tho",
    -- lengths
    "Go.",
    "Ready?",
    "I see you.",
    "No, wait, listen: if we go left, we lose the bridge; if we go right, we lose the wagon, and either way someone has to stay behind to hold the line while the rest of us get across, so who is it going to be?",
    -- whitespace and case quirks
    "   hello   there   ",
    "heLLo ThErE",
    "I'M NOT KIDDING, DON'T TOUCH THAT.",
  },
  sloppy = {
    -- bad grammar, typos and missing punctuation: the engine must stay stable and not make it worse
    "me and him goes to the inn",
    "i dont no where he is at",
    "we was gonna go but they wasnt there",
    "she dont got no gold",
    "u shud of told me sooner",
    "their going to attack when your not looking",
    "its a good deal if you can get it",
    "who's sword is this, its not mine",
    "i seen him run off with the loot",
    "him and her has been fighting all day",
    "dont go there it aint safe",
    "cant wait to see u tmrw lol",
    "gotta go brb",
    "i dunno what ur talkin about",
    "wat r u doin",
    "i havent eaten nothing since yesterday",
    "me no like this place",
    "how come you didnt tell me",
    "everybody are here now",
    "less people came then I expected",
    "he go to the market yesterday",
    "I has the key, you has the map",
    "pls heal me i am dying",
    "omg that was soooo good",
    "nooooo dont do it",
    "helllooo is anyone thereee",
    "thx for the help m8",
    "idk wat to do now",
    "lets go there tomorow, ok",
    "i think we should of gone left",
    "WHY WONT HE LISTEN TO ME",
    "ya i know, i no, i no",
    "were is the bank at",
    "this is the best day ever!!!!",
    "what??? really???",
    "ok ok ok ok ok",
    "the the quick quick fox",
    "i i i dont know",
    "he said she said they said",
    "u comin or not",
    "kk see ya",
    "dont u dare touch that",
    "whos there",
    "cmon man, hurry up",
    "dis is not gud",
  },
}

local order = { "rp", "social", "slang", "verbshape", "traps", "combat", "group", "world", "edge", "sloppy" }

local preps = { ["for"]=1, ["at"]=1, ["with"]=1, ["of"]=1, ["on"]=1, ["in"]=1, ["into"]=1, ["from"]=1, ["by"]=1, ["upon"]=1, ["about"]=1 } -- "to" excluded: "I didn't mean to." is valid
local bad = { "steed my", "steed his", "the gather ", "a gather ", "astride his", "glade the", "glade my", "gathering the farm", "moonberry wine a ", "bore the burden the",
  "will shield-bearer", "shall shield-bearer", "to shield-bearer", "channel healing", "the do battle", "you place my", "ye place my", "an wrathful", "a wrathful" } -- mangled jargon/Lexicon renames seen in past audits

-- Negation surface forms a voice may legitimately render a "not/never/no" as.
local negWords = { "not", "never", "no", "nay", "nae", "nah", "nope", "nothing", "none", "nobody", "neither", "nor", "cannot", "ain", "without", "naught", "nowt", "nothin", "nuthin", "nuh", "noo", "nooo", "nay" }
-- Dialect negatives are learned per voice: words this voice produces for "not/never/nothing/..."
-- (e.g. Troll "nevah"/"nuttin'", Undead "notk") that start with the same letter as the plain word
-- and don't appear in positive control sentences. Filled in below once the voice is loaded.
local voiceNeg = {}
local function hasNegation(s)
  local l = " " .. s:lower():gsub("[^%a']", " ") .. " "
  for w in pairs(voiceNeg) do
    if l:find(" " .. w .. " ", 1, true) then return true end
  end
  if l:find("n't", 1, true) then return true end
  -- dialect negatives: dinnae/willnae/cannae, nae, ne'er, ain't-style, "nay", "-na" contractions
  if l:find("%a+nae ") or l:find("ne'er", 1, true) or l:find("%a+n'[ts] ") then return true end
  for _, w in ipairs(negWords) do
    if l:find(" " .. w .. " ", 1, true) then return true end
  end
  -- vowel-shifted dialect spellings ("cennot", "cannut", "nubudy"): same consonant skeleton as a negation word
  for w in l:gmatch("%a+") do
    local sk = w:gsub("[aeiouy]", "")
    if #sk >= 3 and (sk == "cnnt" or sk == "nbdy" or sk == "nthng" or sk == "nvr" or sk == "nvh" or sk == "nthn") then return true end
  end
  return false
end
local function learnNegations()
  local neg = { "not", "never", "nothing", "nobody", "cannot", "no" }
  local control = {}
  for _, line in ipairs({ "I will go with you", "I have the sword", "somebody came here", "I can go home", "yes I will", "I saw something there" }) do
    for _, level in ipairs(levels) do
      local ok, out = pcall(E.Speak, key, level, line, 255, { ic = true })
      if ok and out then for w in out:lower():gmatch("[%a']+") do control[w] = true end end
    end
  end
  for _, n in ipairs(neg) do
    for _, level in ipairs(levels) do
      local line = n == "no" and "no, I will go there" or ("I said " .. n .. " to him and I will go there")
      local ok, out = pcall(E.Speak, key, level, line, 255, { ic = true })
      if ok and out then
        for w in out:lower():gmatch("[%a']+") do
          if w:sub(1, 1) == n:sub(1, 1) and not control[w] then voiceNeg[w] = true end
        end
      end
    end
  end
end
learnNegations()

-- Input negation: only unambiguous markers, so "no" as an answer/interjection is not demanded back.
local function inputNegates(s)
  local l = " " .. s:lower():gsub("[^%a']", " ") .. " "
  return l:find("n't ", 1, true) or l:find(" not ", 1, true) or l:find(" never ", 1, true)
      or l:find(" cannot ", 1, true) or l:find(" nothing ", 1, true) or l:find(" nobody ", 1, true)
end

-- Tokens that must survive verbatim: [item links], numbers/percentages, and the player's own name.
local function mustSurvive(line)
  local t = {}
  for link in line:gmatch("|H.-|h.-|h") do t[#t + 1] = link end
  -- digits inside shorthand ("g2g", "l2p", "lf2m") are expanded, not data
  local bare = line:gsub("|H.-|h.-|h", ""):gsub("%f[%w][GgLl]2[GgPp]%f[%W]", ""):gsub("%f[%w][Ll][Ff]%d[Mm]%f[%W]", "")
  for num in bare:gmatch("%d[%d,%.]*%%?") do
    num = num:gsub("[%.,]+$", "")
    if #num > 0 then t[#t + 1] = num end
  end
  if line:find("Barry", 1, true) then t[#t + 1] = "Barry" end
  return t
end

local function flags(out, line)
  local f = {}
  local lower = out:lower()
  if line then
    for _, tok in ipairs(mustSurvive(line)) do
      if not out:find(tok, 1, true) and not out:lower():find(tok:lower(), 1, true) then
        f[#f + 1] = "dropped/changed protected token '" .. tok .. "'"
      end
    end
    if inputNegates(line) and not hasNegation(out) then f[#f + 1] = "negation lost (meaning may have flipped)" end
    local ql, qo = line:match("%?%s*[\"']?%s*$"), out:match("[%?]%s*[\"']?%s*$") or out:match("%.%.%.%s*[\"']?%s*$")
    if ql and not qo then f[#f + 1] = "question mark lost" end
    if out:match("^%s*$") then f[#f + 1] = "empty output" end
    local lw, ow = select(2, line:gsub("%a+", "")), select(2, out:gsub("%a+", ""))
    if lw >= 4 and ow * 3 < lw and not line:lower():match("^%s*(%a+)[%s%p]+%1[%s%p]+%1") then f[#f + 1] = "output far shorter than input (" .. ow .. " vs " .. lw .. " words) - content dropped?" end
  end
  for a, b in lower:gmatch("(%a+)%s+(%a+)") do
    -- "hey hey", "night night~", "wakey wakey" are deliberate doubled greetings in voice phrases
    if a == b and #a > 1 and not GREET_DOUBLE[a] and not (line and line:lower():find("(%a+)%s+%1")) then f[#f + 1] = "doubled word '" .. a .. "'" end
  end
  local last = lower:match("(%a+)[%.%!%?]*[\"']?%s*$")
  local inLast = line and line:lower():match("(%a+)[%.%!%?]*[\"']?%s*$")
  if last and preps[last] and last ~= inLast then f[#f + 1] = "dangling preposition '" .. last .. "'" end
  if lower:find(" a [aeiou]%a") and not lower:find(" a [aeiou]%a*%s*u") then
    local w = lower:match(" a ([aeiou]%a*)")
    if w and not w:match("^u[nl]i") and not w:match("^one") and not w:match("^use") then f[#f + 1] = "'a " .. w .. "' should be 'an'" end
  end
  if out:find("[%z\1\2]") or lower:find("%f[%w]nil%f[%W]") or out:find("%%%d") then f[#f + 1] = "leaked placeholder/internal token" end
  if out:find("%s[,%.!%?;:]") and not (line or ""):find("%s[,%.!%?;:]") then f[#f + 1] = "space before punctuation" end
  if out:find("(%a)%1%1%1%1") and not (line or ""):find("(%a)%1%1%1%1") then f[#f + 1] = "runaway repeated letters" end
  if lower:find("[%.%,][%.%,]") and not lower:find("%.%.%.") then f[#f + 1] = "double punctuation" end
  if lower:find("%.[%!%?]") or lower:find("[%!%?]%.") or lower:find("%,[%!%?%.]") then f[#f + 1] = "mixed terminal punctuation" end
  for _, s in ipairs(bad) do
    if lower:find(s, 1, true) then f[#f + 1] = "known-bad fragment '" .. s .. "'" end
  end
  return f
end

local total, flagged, unchanged = 0, 0, 0
for _, cat in ipairs(order) do
  if not only or only == cat then
    if not flagOnly then print("\n== " .. cat .. " ==") end
    for _, line in ipairs(probes[cat]) do
      for _, level in ipairs(levels) do
        total = total + 1
        local ok, out = pcall(E.Speak, key, level, line, 255, { ic = true })
        if not ok then
          flagged = flagged + 1
          print(string.format("ERROR [%s/%s] %s -> %s", cat, level, line, tostring(out)))
        else
          if out == line then unchanged = unchanged + 1 end
          local f = flags(out, line)
          if #f > 0 then
            flagged = flagged + 1
            print(string.format("FLAG [%s/%s] %s\n      -> %s\n      (%s)", cat, level, line, out, table.concat(f, "; ")))
          elseif not flagOnly then
            print(string.format("[%s] %s\n      -> %s", level, line, out))
          end
        end
      end
    end
  end
end
print(string.format("\n%s: %d probe runs, %d flagged, %d unchanged by the voice", key, total, flagged, unchanged))
os.exit(flagged > 0 and 1 or 0)
