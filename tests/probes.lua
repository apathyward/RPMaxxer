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
  },
  edge = {
    "Ok.",
    "No.",
    "?",
    "WHAT ARE YOU DOING?!",
    "I... I don't know.",
    "Well, well, well... what do we have here?",
    "Go to the inn, then the market, then the harbor, and finally the old tower on the hill.",
    "I found [Thunderfury, Blessed Blade of the Windseeker] in the cave!",
    "I scored 1,234 points in 5.5 minutes, and my friend got 20% more.",
    "It's 3 o'clock and they're not here yet; we can't wait forever.",
    "He said 'run' and we ran.",
    "\"Stay back,\" she whispered, \"it isn't safe.\"",
    "I will give you a gold coin for it.",
    "An old man waited at an inn near an orchard.",
    "Meet me at the east gate at midnight, and bring everyone you trust, the whole company, every sword and every spell, because the fight ahead of us will decide whether this valley survives the winter.",
  },
}

local order = { "rp", "social", "slang", "verbshape", "traps", "combat", "group", "world", "edge" }

local preps = { ["for"]=1, ["at"]=1, ["with"]=1, ["of"]=1, ["on"]=1, ["in"]=1, ["into"]=1, ["from"]=1, ["by"]=1, ["upon"]=1, ["about"]=1 } -- "to" excluded: "I didn't mean to." is valid
local bad = { "steed my", "steed his", "the gather ", "a gather ", "astride his", "glade the", "glade my", "gathering the farm", "moonberry wine a ", "bore the burden the" }

local function flags(out)
  local f = {}
  local lower = out:lower()
  for a, b in lower:gmatch("(%a+)%s+(%a+)") do
    if a == b and #a > 1 then f[#f + 1] = "doubled word '" .. a .. "'" end
  end
  local last = lower:match("(%a+)[%.%!%?]*[\"']?%s*$")
  if last and preps[last] then f[#f + 1] = "dangling preposition '" .. last .. "'" end
  if lower:find(" a [aeiou]%a") and not lower:find(" a [aeiou]%a*%s*u") then
    local w = lower:match(" a ([aeiou]%a*)")
    if w and not w:match("^u[nl]i") and not w:match("^one") and not w:match("^use") then f[#f + 1] = "'a " .. w .. "' should be 'an'" end
  end
  if lower:find("[%.%,][%.%,]") and not lower:find("%.%.%.") then f[#f + 1] = "double punctuation" end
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
          local f = flags(out)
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
