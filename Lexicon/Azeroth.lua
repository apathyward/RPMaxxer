-- The world and its mechanics, as a person standing in Azeroth would put it.
local _, ns = ...

-- Verb + object pairings that only make sense together in Azeroth: you "delve into" a dungeon,
-- you "lead" a raid, and "loot" is a verb ("plunder") after a determiner/aux but a noun ("spoils") elsewhere.
do
  local rules = {}
  local dets = { "", "a ", "an ", "the ", "my ", "our ", "your ", "this ", "that ", "another ", "some ",
    "every ", "each ", "any ", "these ", "those ", "one ", "two ", "three ", "all the " }
  local function add(verbForms, targets, outs)
    for i, vf in ipairs(verbForms) do
      for _, t in ipairs(targets) do
        for _, d in ipairs(dets) do
          rules[#rules + 1] = { vf .. " " .. d .. t, outs[i] .. " " .. d .. t }
        end
      end
    end
  end
  local runForms = { "run", "runs", "ran", "running", "do", "does", "did", "doing" }
  add(runForms, { "dungeon", "dungeons", "heroic", "heroics", "mythic", "mythics" },
    { "delve into", "delves into", "delved into", "delving into", "delve into", "delves into", "delved into", "delving into" })
  add(runForms, { "raid", "raids" },
    { "lead", "leads", "led", "leading", "lead", "leads", "led", "leading" })
  add({ "farm", "farms", "farmed", "farming" }, { "dungeon", "dungeons", "raid", "raids" },
    { "plunder", "plunders", "plundered", "plundering" })
  -- "loot" as a verb: after a determiner-taking object or a pronoun/aux that needs a verb
  local objs = { "the", "a", "that", "this", "these", "those", "all", "my", "your", "his", "her", "their", "it", "them",
    "him", "everything", "anything", "any", "some", "each", "every", "both", "chests", "corpses", "bodies" }
  local pre = { "to", "will", "can", "could", "should", "would", "must", "may", "might", "shall", "let", "lets",
    "let's", "don't", "didn't", "not", "i", "we", "you", "they", "gonna", "wanna", "please", "then", "never", "just" }
  for _, o in ipairs(objs) do
    rules[#rules + 1] = { "loot " .. o, "plunder " .. o }
    rules[#rules + 1] = { "looting " .. o, "plundering " .. o }
    for _, p in ipairs(pre) do rules[#rules + 1] = { p .. " loot " .. o, p .. " plunder " .. o } end
  end
  for _, p in ipairs(pre) do rules[#rules + 1] = { p .. " loot", p .. " plunder" } end
  -- "raid" as a verb after a subject/auxiliary ("we raid tonight") is a march, not a noun
  for _, p in ipairs(pre) do
    if p ~= "not" and p ~= "then" and p ~= "never" and p ~= "just" and p ~= "please" then
      rules[#rules + 1] = { p .. " raid", p .. " march to war" }
    end
  end
  rules[#rules + 1] = { "looting", "plundering" }
  -- "carry" is only the boost-slang ("bear the burden for") before a person; before a thing it is literal
  for _, f in ipairs({ "carry", "carries", "carrying" }) do
    for _, d in ipairs({ "the", "a", "an", "my", "your", "his", "her", "our", "their", "this", "that", "these",
      "those", "some", "on", "out", "over", "it", "them", "all" }) do
      rules[#rules + 1] = { f .. " " .. d, f .. " " .. d }
    end
  end
  -- "crit" as a verb ("he crit me for 5k") after a subject or auxiliary; as a noun it stays "grievous blow".
  -- "upon" is only added when an object follows, so a bare "I crit" does not end on a dangling preposition.
  local critObjs = { "me", "you", "him", "her", "it", "them", "us", "the", "a", "that", "this", "my", "his", "their", "your", "our" }
  local function critRules(lead, past, third)
    local verb = third and "lands" or (past and "landed" or "land")
    local word = third and "crits" or "crit"
    rules[#rules + 1] = { lead .. " " .. word .. " for", lead .. " " .. verb .. " a grievous blow for" }
    rules[#rules + 1] = { lead .. " " .. word, lead .. " " .. verb .. " a grievous blow" }
    for _, o in ipairs(critObjs) do
      rules[#rules + 1] = { lead .. " " .. word .. " " .. o, lead .. " " .. verb .. " a grievous blow upon " .. o }
    end
  end
  for _, subj in ipairs({ "i", "we", "you", "they", "he", "she", "it", "who" }) do critRules(subj, true, false) end
  for _, subj in ipairs({ "he", "she", "it", "who" }) do critRules(subj, false, true) end
  for _, aux in ipairs({ "will", "can", "could", "shall", "would", "might", "must", "to", "gonna", "going to", "didn't", "don't", "did", "do" }) do
    rules[#rules + 1] = { aux .. " crit for", aux .. " land a grievous blow for" }
    rules[#rules + 1] = { aux .. " crit", aux .. " land a grievous blow" }
    for _, o in ipairs(critObjs) do
      rules[#rules + 1] = { aux .. " crit " .. o, aux .. " land a grievous blow upon " .. o }
    end
  end
  -- "one shot" is being killed in a single blow, not a shooting verb
  for _, f in ipairs({ "one shot", "one-shot", "oneshot", "one shotted", "one-shotted", "oneshotted" }) do
    rules[#rules + 1] = { "got " .. f, "got slain in one blow" }
    rules[#rules + 1] = { "get " .. f, "get slain in one blow" }
    rules[#rules + 1] = { "was " .. f, "was slain in one blow" }
    rules[#rules + 1] = { f, "slain in one blow" }
  end
  rules[#rules + 1] = { "afk for", "away for" }
  -- "pretty" before an adjective is the intensifier "quite", not "beautiful"
  for _, adj in ipairs({ "good", "great", "cool", "nice", "awesome", "bad", "hard", "easy", "tough", "strong", "fast",
    "slow", "long", "big", "small", "sure", "much", "well", "close", "late", "early", "funny", "scary", "cold", "hot" }) do
    rules[#rules + 1] = { "pretty " .. adj, "quite " .. adj }
  end
  -- "run a key" (a keystone dungeon) and "farm a mob"
  add(runForms, { "key", "keys" }, { "tackle", "tackles", "tackled", "tackling", "tackle", "tackles", "tackled", "tackling" })
  add({ "farm", "farms", "farmed", "farming" }, { "mob", "mobs", "boss", "bosses", "elite", "elites" },
    { "hunt", "hunts", "hunted", "hunting" })
  -- "make sure" / "afk for a sec" would otherwise be re-swapped word by word ("make indeed", "for a moment for a moment")
  rules[#rules + 1] = { "make sure", "make certain" }
  rules[#rules + 1] = { "less people", "fewer people" }
  for _, p in ipairs({ "ty", "thx", "thanks", "tyvm" }) do
    rules[#rules + 1] = { p .. " gg", "thanks, well fought" }
  end
  for _, who in ipairs({ "me", "us", "him", "her", "them" }) do
    rules[#rules + 1] = { "invite " .. who, "take " .. who .. " into the company" }
    rules[#rules + 1] = { "inv " .. who, "take " .. who .. " into the company" }
  end
  rules[#rules + 1] = { "pst", "send word" }
  rules[#rules + 1] = { "ks'd", "poached the prey of" }
  rules[#rules + 1] = { "ksed", "poached the prey of" }
  for _, o in ipairs({ "the", "us", "them", "him", "her", "everyone", "everybody", "our", "my", "your", "his", "their" }) do
    rules[#rules + 1] = { "wiped " .. o, "doomed " .. o }
  end
  rules[#rules + 1] = { "buff up", "bolster yourselves" }
  rules[#rules + 1] = { "bubble hearth", "bubble and return home" }
  rules[#rules + 1] = { "bubble-hearth", "bubble and return home" }
  rules[#rules + 1] = { "no problem", "no trouble" }
  rules[#rules + 1] = { "makes sure", "makes certain" }
  rules[#rules + 1] = { "making sure", "making certain" }
  rules[#rules + 1] = { "made sure", "made certain" }
  for _, u in ipairs({ "sec", "second", "minute", "min", "moment", "bit", "while" }) do
    rules[#rules + 1] = { "afk for a " .. u, "away for a moment" }
    rules[#rules + 1] = { "brb in a " .. u, "back in a moment" }
  end
  for _, m in ipairs({ "should", "could", "would", "must", "might" }) do
    rules[#rules + 1] = { m .. " of", m .. " have" }
  end
  ns.AddLexicon(rules)
end

ns.AddLexicon({
  -- context fixes that must beat the single-word rules below
  { "my boss", "my taskmaster" }, { "your boss", "your taskmaster" }, { "our boss", "our taskmaster" },
  { "his boss", "his taskmaster" }, { "her boss", "her taskmaster" }, { "their boss", "their taskmaster" },
  { "good job", "well done" }, { "nice job", "well done" }, { "great job", "well done" },
  { "nice work", "well done" }, { "good work", "well done" }, { "well done", "well done" },
  { "please don't", "I beg you, do not" }, { "please do not", "I beg you, do not" },
  { "please dont", "I beg you, do not" }, { "can you please", "would you kindly" },
  { "could you please", "would you kindly" }, { "would you please", "would you kindly" },
  { "dps is", "damage dealing is" }, { "dps are", "damage-dealers are" },
  { "congrats", "congratulations" }, { "my internet", "my connection to the ether" },
  { "the internet", "the ether" }, { "internet", "the ether" },
  { "texting", "sending word to", obj = true },
  -- the world itself ("game" is never "world": a game is a contest, a good game is a good fight)
  { "world of warcraft", "Azeroth" }, { "wow", { "by the spirits", "by the ancestors" } },
  { "in game", "in Azeroth" }, { "in-game", "in Azeroth" }, { "ingame", "in Azeroth" },
  { "good game", "good fight" }, { "great game", "great fight" }, { "nice game", "fine fight" },
  { "fun game", "fine contest" }, { "this game", "this land" }, { "the game", "Azeroth" },
  { "game", "contest" }, { "games", "contests" },
  { "in real life", "beyond the Veil" }, { "irl", "beyond the Veil" }, { "real life", "the world beyond" },
  { "server", "realm" }, { "servers", "realms" }, { "online", "abroad" }, { "offline", "away" },
  { "expansion", "age" }, { "update", "turning of the age" }, { "patch notes", "heralds' proclamations" },
  { "patch", "change" }, { "hotfix", "hasty remedy" }, { "maintenance", "mending" },
  { "game master", "warden" }, { "gm", "warden" }, { "developers", "the Titans" }, { "devs", "the Titans" },
  { "blizzard", "the Titans" }, { "blizz", "the Titans" },

  -- players and roles
  { "players", "adventurers" }, { "player", "adventurer" }, { "toon", "hero" }, { "toons", "heroes" },
  { "character", "hero" }, { "characters", "heroes" },
  { "alts", "other heroes" }, { "alt", "other hero" }, { "noob", "greenhorn" }, { "noobs", "greenhorns" },
  { "newbie", "greenhorn" }, { "newbies", "greenhorns" }, { "scrub", "greenhorn" },
  { "tank", "shield-bearer" }, { "tanks", "shield-bearers" }, { "tanking", "shield-bearing" },
  -- "tank" as a verb ("I will tank it", "can tank") stays as is; only the role noun is renamed.
  { "will tank", "will tank" }, { "shall tank", "shall tank" }, { "can tank", "can tank" }, { "could tank", "could tank" },
  { "would tank", "would tank" }, { "to tank", "to tank" }, { "i tank", "I tank" }, { "we tank", "we tank" },
  { "you tank", "you tank" }, { "let me tank", "let me tank" }, { "ill tank", "I will tank" }, { "i'll tank", "I will tank" },
  { "healer", "mender" }, { "healers", "menders" }, { "healing", "mending" },
  { "dps", "damage dealers" }, { "dd", "damage dealer" }, { "caster", "spell-slinger" },
  { "pet", "companion" }, { "pets", "companions" },
  { "guild", "warband" }, { "guildies", "warband" }, { "guildmates", "warband-mates" },
  { "raid", "war party" }, { "raiding", "marching to war" },
  { "group", "band" }, { "lfg", "seeking a band" },
  { "lfm", "seeking more hands" }, { "pug", "stranger band" }, { "pugs", "stranger bands" },
  { "pvp", "honor combat" }, { "pve", "hunting beasts" }, { "bg", "battleground" }, { "bgs", "battlegrounds" },
  { "arena", "pit" }, { "faction", "banner" },

  -- mechanics
  { "level up", "grow stronger" }, { "leveling", "growing stronger" }, { "leveled", "grown stronger" },
  { "level", "rank" }, { "levels", "ranks" }, { "lvl", "rank" }, { "xp", "experience" }, { "exp", "experience" },
  { "grinding", "toiling" }, { "grind", "toil" }, { "farming", "gathering" }, { "farm", "gather" },
  { "mobs", "creatures" }, { "mob", "creature" }, { "npc", "local" }, { "npcs", "locals" },
  { "boss", "champion" }, { "bosses", "champions" },
  { "respawn", "rise again" }, { "spawn", "appear" }, { "spawns", "appears" }, { "spawned", "appeared" },
  { "debuff", "curse" }, { "debuffs", "curses" }, { "buff", "blessing" }, { "buffs", "blessings" },
  { "buffed", "blessed" }, { "nerf", "weaken" }, { "nerfed", "weakened" }, { "op", "unfairly strong" },
  { "overpowered", "unfairly strong" },
  -- "Lag" and its forms all become one consistent, RP-friendly stand-in for connection trouble
  -- (ley-line turbulence reads fine in any sentence shape: "the lag" -> "the turbulence").
  { "lag", "turbulence" }, { "laggy", "turbulent" }, { "lagging", "turbulent" }, { "laggin", "turbulent" },
  { "ping", "delay" },
  { "fps", "clarity" }, { "cooldown", "recovery" }, { "cooldowns", "recoveries" }, { "cd", "recovery" },
  { "cds", "recoveries" }, { "hp", "health" }, { "oom", "out of mana" },
  { "aoe", "area" }, { "dot", "lingering wound" }, { "dots", "lingering wounds" }, { "cc", "binding" },
  { "crowd control", "binding" }, { "aggro", "attention" },
  { "wipe", "fall as one" }, { "wiped", "fell as one" }, { "wiping", "falling as one" },
  { "rez", "resurrection" }, { "ress", "resurrection" },
  { "loot", "spoils" }, { "looted", "plundered" },
  { "gear", "arms and armor" }, { "gearing", "arming" }, { "epic", "legendary" }, { "epics", "legendaries" },
  { "bis", "finest" }, { "rng", "fortune" }, { "ninja", "thief" }, { "ninjaed", "stole" }, { "ninja'd", "stole" },
  { "auction house", "auction hall" },
  { "mount", "steed" }, { "mounts", "steeds" }, { "flight path", "wyvern route" },
  { "quest", "task" }, { "quests", "tasks" }, { "questing", "adventuring" },
  { "quest log", "list of tasks" }, { "achievement", "feat" }, { "achievements", "feats" },
  { "dc", { "lost the thread", "phased out", "drifted away" } },
  { "dc'd", { "lost the thread", "phased out", "drifted away" } },
  { "dced", { "lost the thread", "phased out", "drifted away" } },
  { "disconnected", { "lost the thread", "phased out", "drifted away" } },
  { "disconnect", { "lose the thread", "phase out", "drift away" } },
  { "disconnecting", { "losing the thread", "phasing out", "drifting away" } },
  { "disconnects", { "loses the thread", "phases out", "drifts away" } },
  { "lost connection", { "lost the thread", "drifted from this place", "the astral winds pulled me away" } },
  { "lost my connection", { "lost the thread", "drifted from this place", "the astral winds pulled me away" } },
  { "lost connection to the server", { "lost the thread", "drifted from this place", "was pulled to the astral realm" } },
  { "reconnect", { "find my way back", "return to this place", "re-thread the connection" } },
  { "reconnecting", { "finding my way back", "returning to this place", "re-threading the connection" } },
  { "reconnected", { "found my way back", "returned to this place", "re-threaded the connection" } },
  { "inv", "invitation" }, { "invite", "call" },
  { "kite", "lead away" }, { "kiting", "leading away" }, { "stun", "daze" }, { "stunned", "dazed" },

  -- leaving and arriving: nobody in Azeroth "logs off"
  { "logging off", { "retiring to the inn", "making camp for the night", "off to rest my weary bones" } },
  { "logging out", { "retiring to the inn", "making camp for the night", "returning to my tent" } },
  { "log off", { "retire to the inn", "make camp for the night", "rest my weary bones" } },
  { "log out", { "retire to the inn", "return to my tent", "make camp" } },
  { "logged off", { "retired to the inn", "made camp", "gone to rest" } },
  { "logged out", { "retired to the inn", "made camp", "gone to rest" } },
  { "signing off", { "retiring for the night", "making camp" } }, { "sign off", "retire for the night" },
  { "going offline", "retiring from the road" }, { "going to bed", "going to my bedroll" },
  { "logging in", { "returning from my rest", "rising from my bedroll" } },
  { "log in", { "return from my rest", "rise from my bedroll" } },
  { "logged in", { "returned from rest", "risen from my bedroll" } },
  { "log on", "return from my rest" }, { "logging on", "returning from my rest" },
  { "login", "return" }, { "logout", "retirement" },
  { "rage quit", "storm off" }, { "ragequit", "storm off" },
})
