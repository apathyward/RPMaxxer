-- Run from the addon folder: lua5.1 tests/run.lua
local ns = {}
local frame = { RegisterEvent = function() end, SetScript = function() end }
CreateFrame = function() return frame end
UnitRace = function() return "Undead", "Scourge" end
UnitClass = function() return "Druid", "DRUID" end
UnitSex = function() return 2 end -- male by default; flipped to 3 (female) in specific tests
geterrorhandler = function() return error end
SlashCmdList = {}

-- Load in the order the .toc lists them (non-UI files only).
local files = {}
for line in io.lines("RPMaxxer.toc") do
  if line:match("%.lua%s*$") and not line:find("Interface\\", 1, true) then
    files[#files + 1] = (line:gsub("\\", "/"):gsub("%s+$", ""))
  end
end
for _, f in ipairs(files) do assert(loadfile(f))("RPMaxxer", ns) end

local fails = 0
local function check(name, cond, info)
  if not cond then fails = fails + 1; print("FAIL: " .. name .. (info and (" -> " .. tostring(info)) or "")) end
end

local E = ns.Loom
local samples = {
  "Hello there, I think that this is a good idea.",
  "Thank you so much! I'm going to the game tonight.",
  "Check |cff1eff00|Hitem:19019|h[Thunderfury]|h|r and {star} %t please",
  "", "ok",
}

for _, key in ipairs(ns.voiceOrder) do
  for _, lvl in ipairs(ns.voices[key].levels) do
    for _, s in ipairs(samples) do
      for _ = 1, 30 do
        local out = E.Speak(key, lvl, s, 255, { ic = true })
        local tag = key .. "/" .. lvl
        check(tag .. " string", type(out) == "string", s)
        check(tag .. " length", out and #out <= 255)
        if s:find("|Hitem") then
          check(tag .. " keeps link", out:find("|Hitem:19019|h[Thunderfury]|h", 1, true), out)
          check(tag .. " keeps marks", out:find("{star}", 1, true) and out:find("%t", 1, true), out)
        end
      end
    end
    local long = string.rep("thank you my friend ", 20):sub(1, 240)
    check(key .. "/" .. lvl .. " long input fits", #E.Speak(key, lvl, long, 255, { ic = true }) <= 255)
  end
end

-- Azeroth terms
local function az(s) return ns.Azerothize(s) end
local function has(s, pat) return az(s):lower():find(pat) ~= nil end
check("in game", az("in game") == "in Azeroth")
check("good game is a fight", has("that was a good game", "good fight") and not has("good game", "world"))
check("game is never world", not has("the game is fun", "world"))
check("log off", not has("logging off now", "log"))
check("gg", not has("gg", "^gg"))
check("glhf", has("glhf everyone", "good fortune"))
check("thank you for group", has("thank you for group", "company"))
check("tyfg", has("tyfg", "company"))
check("irl", has("irl", "veil"))
check("server", has("server is down", "realm"))
check("car pizza", has("my car and pizza", "wagon") and has("pizza", "boar"))
check("dollars", has("ten dollars", "gold"))
check("no partial words", az("gaming") == "gaming" and az("mobile") == "mobile")

-- Voice spot checks
local function many(key, lvl, s, pat)
  for _ = 1, 60 do
    if E.Speak(key, lvl, s, 255, { ic = false }):find(pat) then return true end
  end
  return false
end
check("troll da", many("troll", "light", "the thing", "[Dd]a"))
check("troll dropped g", many("troll", "light", "walking", "[Ww]alkin'"))
check("tauren winters", many("tauren", "light", "ten years", "winters"))
check("skyborne no contractions", many("skyborne", "light", "I can't go", "cannot"))
check("undead click", many("undead", "heavy", "The boss is near the old crypt now", "[Tt]k%-") or many("undead", "heavy", "The boss is near the old crypt now", "%-clk"))
check("undead apothecary", many("undead", "apothecary", "yes, I'm sick", "[Yy]esss"))
check("undead thick readable", many("undead", "heavy", "the dead walk tonight", "[Dd]ead"))
check("undead thick drops articles", not E.Speak("undead", "heavy", "the dead", 255, { ic = false }):lower():find("^the"))
check("undead scourge hello is collective, not generic", many("undead", "scourge", "hello", "[Ww]e") or many("undead", "scourge", "hello", "[Tt]he will"))
check("undead scourge keeps supplied name", many("undead", "scourge", "my name is Bob", "Bob"))
check("undead scourge no error", (function()
  for _ = 1, 40 do
    assert(type(E.Speak("undead", "scourge", "how are you today?", 255, { ic = true })) == "string")
  end
  return true
end)())
check("undead lich hello is haughty and singular, not collective", many("undead", "lich", "hello", "[Ii]%f[%A]") or many("undead", "lich", "hello", "mortal"))
check("undead lich hello has no stray collective pronoun", (function()
  for _ = 1, 40 do
    if E.Speak("undead", "lich", "hello", 255, { ic = false }):lower():find("%f[%a]we%f[%A]") then return false end
  end
  return true
end)())
check("undead lich who are you is not reversed", many("undead", "lich", "who are you?", "[Ww]ho stands before me") or many("undead", "lich", "who are you?", "give me your name"))
check("undead lich keeps supplied name", many("undead", "lich", "my name is Bob", "Bob"))
check("undead lich no error", (function()
  for _ = 1, 40 do
    assert(type(E.Speak("undead", "lich", "how are you today?", 255, { ic = true, extras = true })) == "string")
  end
  return true
end)())

-- Bear: third person, no articles/be-verbs/plurals/adverbs, cubs, everybear
UnitName = function() return "Barry" end
local function bear(s) return E.Speak("bear", "light", s, 255, { ic = true }) end
local function bearHas(s, pat)
  for _ = 1, 40 do if bear(s):find(pat) then return true end end
  return false
end
check("bear uses first name", bearHas("I want the honey", "barry want honey"), bear("I want the honey"))
check("bear need heal", bearHas("I need heal", "barry need heal"))
check("bear magic friend and blue juice", bearHas("I wait for the healer to get mana", "barry wait for magic friend to get blue juice"),
  bear("I wait for the healer to get mana"))
UnitName = function() return "Charles" end
check("bear keeps names ending in s", bearHas("I run", "charles run"))
UnitName = function() return "Barry" end
check("bear is/are dropped", bearHas("you are a wolf", "^cub wolf"), bear("you are a wolf"))
check("bear friend not cub cub", bearHas("you are a friend", "barry like cub") and not bear("you are a friend"):find("cub cub"), bear("you are a friend"))
check("bear everybear", bearHas("hello everyone", "everybear"))
check("bear nobear", bearHas("nothing and no one", "[Nn]obear and nobear"))
check("bear singular nouns", bearHas("the wolves and berries", "[Ww]olve.* berry") or bearHas("the cats", "[Cc]at"))
check("bear no adverbs", not bear("he runs quickly"):lower():find("quickly"))
check("bear keeps cubs", bearHas("they", "[Cc]ubs"))
check("bear keeps this/yes", bearHas("this is good", "[Tt]his good"))
check("my boss is a taskmaster", az("my boss is late"):find("taskmaster") ~= nil)
check("good job", az("good job team"):find("[Ww]ell done") ~= nil)
check("please don't", az("please don't stand there"):find("I beg you") ~= nil)
check("lets + verb", az("lets go"):find("[Ll]et's go") == nil and ns.Normalize("lets go"):find("let's go") ~= nil)

-- shorthand repair: each voice renders the fixed text in its own style
local function sp(k, l, s) return E.Speak(k, l, s, 255, { ic = true }) end
-- "im ready" is deliberately not used here: it's an exact match for the "ready" everyday
-- group's whole-clause trigger ("i am ready"), so it always resolves to one of Orc's canned
-- "ready" replies (which don't include "I am") instead of exercising the plain im -> I am fix.
check("im -> Me here (orc)", sp("orc", "light", "im here"):find("Me here") ~= nil, sp("orc", "light", "im here"))
check("dont fixed", not sp("orc", "light", "i dont know"):find("dont"))
check("lone i capital", not sp("tauren", "light", "i walk"):find("%f[%a]i%f[%A]"))
check("elongation", not sp("orc", "light", "hellooooo friend"):find("ooo"))
check("cuz -> because", sp("orc", "light", "run cuz fire"):lower():find("because") ~= nil)
check("life dictionary", sp("orc", "light", "my phone and my car"):find("speaking stone") ~= nil)
check("texting dictionary", not sp("orc", "light", "omg tbh"):lower():find("omg"))
check("gaming dictionary", sp("orc", "light", "we wiped on the boss"):find("wiped") ~= nil)

-- Cat
for _, lvl in ipairs({ "light", "heavy" }) do
  for _ = 1, 20 do
    local out = E.Speak("cat", lvl, "Hello friend, the enemy is near!", 255, { ic = true })
    check("cat " .. lvl, #out > 0 and #out <= 255, out)
  end
end

-- Druid forms pick the voice
GetShapeshiftFormID = function() return 5 end
check("form bear", ns.ActiveVoice() == "bear")
GetShapeshiftFormID = function() return 1 end
check("form cat", ns.ActiveVoice() == "cat")
GetShapeshiftFormID = function() return nil end
check("no form", ns.ActiveVoice() == "undead")
GetShapeshiftFormID = function() return 4 end
check("form aquatic", ns.ActiveVoice() == "walrus")
GetShapeshiftFormID = function() return 3 end
check("travel is cat", ns.ActiveVoice() == "cat")
UnitRace = function() return "Blood Elf", "BloodElf" end
check("skyborne travel is chicken", ns.ActiveVoice() == "chicken")
UnitRace = function() return "Undead", "Scourge" end
GetShapeshiftFormID = function() return nil end
ns.GetDB().forms = false
GetShapeshiftFormID = function() return 5 end
check("forms off", ns.ActiveVoice() == "undead")
ns.GetDB().forms = true

-- Ghost Wolf form (shaman only): only detected for a shaman, and only offered as a form voice
-- to a shaman, never to a druid or any other class.
check("druid has form voices", ns.HasFormVoices() == true)
local fvk = ns.FormVoiceKeys()
check("druid form voices", fvk and fvk[1] == "bear" and fvk[4] == "chicken", fvk)
UnitClass = function() return "Shaman", "SHAMAN" end
check("shaman has form voices", ns.HasFormVoices() == true)
check("shaman form voices", ns.FormVoiceKeys()[1] == "ghostwolf")
GetShapeshiftFormID = function() return nil end
GetShapeshiftForm = function() return 1 end
GetShapeshiftFormInfo = function() return "Interface\\Icons\\Spell_Nature_SpiritWolf" end
check("ghost wolf form detected", ns.FormVoice() == "ghostwolf")
GetShapeshiftForm = nil
GetShapeshiftFormInfo = nil
GetShapeshiftFormID = function() return 5 end -- bear's numeric ID should never apply to a shaman
check("shaman never sees bear form", ns.FormVoice() ~= "bear")
UnitClass = function() return "Warrior", "WARRIOR" end
check("warrior has no form voices", ns.HasFormVoices() == false)
check("warrior form voice keys nil", ns.FormVoiceKeys() == nil)
check("warrior never detects a form", ns.FormVoice() == nil)
UnitClass = function() return "Druid", "DRUID" end
GetShapeshiftFormID = function() return nil end

-- Per-channel voice overrides
local dbx = ns.GetDB()
GetShapeshiftFormID = function() return 5 end
dbx.channelVoice.GUILD = "race"
check("guild keeps race in form", ns.ActiveVoice("GUILD") == "undead")
check("officer follows guild", ns.ActiveVoice("OFFICER") == "undead")
check("say still uses form", ns.ActiveVoice("SAY") == "bear")
dbx.channelVoice.GUILD = nil
GetShapeshiftFormID = function() return nil end
dbx.channelVoice.WHISPER = "bear"
check("whisper always bear", ns.ActiveVoice("WHISPER") == "bear")
local po = ns.ProcessInput("/w Bob I need heal", "SAY"); check("process uses override", po:find("^/w Bob .*barry need heal"), po)
dbx.channelVoice.WHISPER = nil
GetShapeshiftFormID = nil

-- ProcessInput
local p = ns.ProcessInput
check("guild off by default", p("hello friend", "GUILD") == "hello friend")
ns.GetDB().channels.GUILD = true
check("guild on", p("the dead walk", "GUILD") ~= "the dead walk")
ns.GetDB().channels.GUILD = false
check("plain say", p("hello", "SAY") ~= nil)
check("ooc paren", p("(hello there)", "SAY") == "(hello there)")
check("ooc slashes", p("// hello", "SAY") == "// hello")
check("unknown command", p("/dance now", "SAY") == "/dance now")
check("slash keeps prefix", p("/s the dead walk", "SAY"):find("^/s "))
local w = p("/w Bob the dead walk", "SAY")
check("whisper keeps target", w:find("^/w Bob "), w)
check("emote channel off", p("hello friend", "EMOTE") == "hello friend")
check("channel 1 on", p("the dead walk", "CHANNEL", 1) ~= "the dead walk")
check("channel 6 ooc off", p("the dead walk", "CHANNEL", 6) == "the dead walk")
check("slash /3 on", p("/3 the dead walk", "SAY"):find("^/3 ") and p("/3 the dead walk", "SAY") ~= "/3 the dead walk")
check("slash /6 off", p("/6 the dead walk", "SAY") == "/6 the dead walk")
ns.GetDB().channels.CHANNEL2 = false
check("channel 2 toggled off", p("the dead walk", "CHANNEL", 2) == "the dead walk")
ns.GetDB().channels.CHANNEL2 = true
ns.GetDB().channels.CHANNEL6 = true
check("channel 6 toggled on", p("/6 the dead walk", "SAY") ~= "/6 the dead walk")
ns.GetDB().channels.CHANNEL6 = false
-- feedback: off by default, counts words only, flags the last line
ns.CollectWords("fuzzywuzz is here")
check("feedback off by default", next(ns.GetAccountDB().feedback.words) == nil)
ns.GetAccountDB().feedback.enabled = true
ns.CollectWords("Fuzzywuzz fuzzywuzz |cff1eff00|Hitem:1|h[Sword]|h|r hi")
check("feedback counts once per line", ns.GetAccountDB().feedback.words.fuzzywuzz == 1)
check("feedback skips links and short words", not ns.GetAccountDB().feedback.words.sword and not ns.GetAccountDB().feedback.words.hi)
p("fuzzywuzz the dead walk", "SAY")
check("flag last line", ns.FlagLast("odd"))
local ex = ns.BuildExport()
check("export format", ex:find("^RPM1\n") and ex:find("w fuzzywuzz 2") and ex:find("\nf undead"), ex)
ns.ClearFeedback()
check("clear", next(ns.GetAccountDB().feedback.words) == nil and #ns.GetAccountDB().feedback.flags == 0)
ns.GetAccountDB().feedback.enabled = false

ns.GetDB().enabled = false
check("disabled", p("hello friend", "SAY") == "hello friend")

-- race vocabulary swaps (replace words, no tacked-on closers)
check("orc dabu swap", E.Speak("orc", "light", "I understand", 255, { ic = false }):find("^Dabu"))
check("orc no closer", not E.Speak("orc", "light", "we will fight", 255, { ic = true }):find("Lok'tar"))
check("troll luck is juju", E.Speak("troll", "light", "good luck", 255, { ic = false }):lower():find("juju"))
check("tauren time", E.Speak("tauren", "light", "see you tomorrow", 255, { ic = false }):find("sun rises"))
check("skyborne feelings", E.Speak("skyborne", "light", "that is annoying", 255, { ic = false }):find("tiresome"))
local sp = E.Speak("skyborne", "light", "no problem", 255, { ic = false }); check("skyborne no problem", sp:lower() ~= "no problem" and #sp > 0, sp)
check("a to an", E.Tidy("a idle oathbreaker and a one") == "An idle oathbreaker and a one")
check("walrus orca", E.Speak("walrus", "light", "the enemy is here", 255, { ic = false }):find("orca"))
local cg = E.Speak("cat", "light", "good luck", 255, { ic = false }); check("cat good hunting", cg:lower():find("hunting"), cg)
local ch = E.Speak("chicken", "heavy", "that is excellent", 255, { ic = false }); check("chicken no stutter in egg-cellent", not ch:find("e%-egg"), ch)
local bt = E.Speak("bear", "light", "thank you", 255, { ic = false }); check("bear thank", bt:find("thank cub"), bt)
-- nicknames: a voice names the other playable races, never its own
check("bear nickname orc", E.Speak("bear", "light", "the orc is here", 255, { ic = false }):lower():find("toofman"))
check("bear nickname undead", E.Speak("bear", "light", "the undead walk", 255, { ic = false }):lower():find("boneman"))
check("bear nickname blood elf", E.Speak("bear", "light", "the blood elf ran", 255, { ic = false }):lower():find("lost elf"))
check("orc nickname troll", E.Speak("orc", "light", "the troll laughed", 255, { ic = false }):lower():find("juju%-boy"))
check("walrus nickname tauren", E.Speak("walrus", "light", "that tauren waved", 255, { ic = false }):lower():find("landwhale"))
check("tauren keeps own race word", not E.Speak("tauren", "light", "the tauren spoke", 255, { ic = false }):lower():find("bone%-walker"))
-- druid forms never capitalize
local lb = E.Speak("bear", "light", "Hello Friend", 255, { ic = true }); check("bear all lowercase", lb == lb:lower(), lb)
local lc = E.Speak("cat", "heavy", "Hello Friend", 255, { ic = true }); check("cat all lowercase", lc == lc:lower(), lc)
local lw = E.Speak("walrus", "heavy", "Hello Friend", 255, { ic = true }); check("walrus all lowercase", lw == lw:lower(), lw)
local lh = E.Speak("chicken", "heavy", "Hello Friend", 255, { ic = true }); check("chicken all lowercase", lh == lh:lower(), lh)
check("race voice keeps capitals", E.Speak("orc", "light", "Hello friend", 255, { ic = true }):find("^[A-Z]"))
-- "how are you today" style greetings get a voice-flavored answer, not a literal translation
check("bear how are you today", many("bear", "light", "how are you today", "cub"))
check("undead how are you", many("undead", "light", "how are you", "standing") or many("undead", "light", "how are you", "upright"))
local dd = E.Tidy("thanks pod-mate pod-mate, orrk orrk"); check("dedupe repeats", dd == "Thanks pod-mate, orrk", dd)
check("clause comma", E.Tidy("my apologies I am late"):find("apologies,"))
local vc = E.Tidy("well fought friends that was mighty"); check("vocative comma", vc:find("friends, that was"), vc)
local nv = E.Tidy("i know that is true"); check("no false comma", not nv:find(","), nv)
local sv = E.Speak("skyborne", "heavy", "if I were you I would wait", 255, { ic = false })
check("skyborne wait as verb", not sv:find("would one moment"), sv)
local tc = E.Speak("troll", "heavy", "I can't believe you did that", 255, { ic = false })
check("troll believe phrase intact", tc:find("b'lieve"), tc)

-- greeting/intro phrase variety: each of these keys should offer exactly 5 choices per voice
do
  local greetingKeys = {
    "how are you", "how are you today", "how are you doing", "how's it going",
    "what's up", "nice to meet you", "pleased to meet you",
  }
  -- Collect distinct outputs over many trials: a voice that translates the phrase at all
  -- must offer at least 5 variants, not fewer.
  local function distinctOutputs(key, lvl, phrase)
    local seen = {}
    for _ = 1, 200 do
      local out = E.Speak(key, lvl, phrase, 255, { ic = false })
      if out then seen[out:lower()] = true end
    end
    local n = 0
    for _ in pairs(seen) do n = n + 1 end
    return n
  end
  for _, key in ipairs(ns.voiceOrder) do
    for _, lvl in ipairs(ns.voices[key].levels) do
      for _, phrase in ipairs(greetingKeys) do
        local n = distinctOutputs(key, lvl, phrase)
        -- a voice may not define every key (falls back to a literal/untranslated phrase, n == 1);
        -- when it does translate it (n > 2), it must offer 5 variants, not fewer. n == 2 is one lone cooldown flavor prefix on a fixed translation.
        check(key .. "/" .. lvl .. " 5 variants for '" .. phrase .. "'", n <= 2 or n >= 5, n)
      end
    end
  end
end

-- direct yes/no-style answers must stay unambiguous: never degrade into hedging language
do
  local hedges = { "maybe", "perhaps", "i guess", "i suppose", "not sure", "i think so", "possibly" }
  local affirmations = { "yes", "yes.", "ok", "okay", "sure", "alright", "aye" }
  for _, key in ipairs(ns.voiceOrder) do
    for _, lvl in ipairs(ns.voices[key].levels) do
      for _, s in ipairs(affirmations) do
        for _ = 1, 15 do
          local out = E.Speak(key, lvl, s, 255, { ic = false })
          if out then
            local lo = out:lower()
            for _, h in ipairs(hedges) do
              check(key .. "/" .. lvl .. " '" .. s .. "' stays definite", not lo:find(h, 1, true), out)
            end
          end
        end
      end
    end
  end
end

-- SavedVariables must survive an addon version upgrade: existing values are kept, new defaults are added
do
  RPMaxxerCharDB = { enabled = false, level = "heavy", channels = { SAY = false } }
  ns.db = nil -- force GetDB() to re-run fill() against this "stale" saved table
  local d = ns.GetDB()
  check("upgrade keeps existing enabled", d.enabled == false)
  check("upgrade keeps existing level", d.level == "heavy")
  check("upgrade keeps existing channel override", d.channels.SAY == false)
  check("upgrade backfills new channel default", d.channels.GUILD == false and d.channels.WHISPER == true)
  check("upgrade backfills channelVoice table", type(d.channelVoice) == "table")

  RPMaxxerDB = { minimap = { hide = true }, custom = { list = { { from = "x", to = "y" } } } }
  ns.accountDb = nil
  local a = ns.GetAccountDB()
  check("account upgrade keeps minimap hide", a.minimap.hide == true)
  check("account upgrade backfills minimap angle", a.minimap.angle == 215)
  check("account upgrade keeps custom list", a.custom.list[1] and a.custom.list[1].from == "x")
  check("account upgrade backfills custom nextId", a.custom.nextId == 1)
  check("account upgrade backfills feedback table", a.feedback ~= nil and a.feedback.enabled == false)
end

-- Per-character vs account-wide split: voice/channel picks live only in RPMaxxerCharDB, while
-- minimap, feedback and custom words live only in RPMaxxerDB. Pre-1.14 per-character keys left
-- in the account table are pruned, and never seed the character table (each character starts fresh).
do
  RPMaxxerDB = { enabled = false, race = "troll", level = "heavy", channels = { SAY = false },
    channelVoice = { SAY = "bear" }, minimap = { angle = 90 } }
  RPMaxxerCharDB = nil
  ns.db, ns.accountDb = nil, nil
  local d, a = ns.GetDB(), ns.GetAccountDB()
  check("char db is its own table", d ~= a and d == RPMaxxerCharDB and a == RPMaxxerDB)
  check("char db starts from defaults, not old account values", d.enabled == true and d.race == "auto" and d.level == "light" and d.channels.SAY == true)
  check("char db has no account-wide keys", d.minimap == nil and d.feedback == nil and d.custom == nil)
  check("account db keeps account-wide values", a.minimap.angle == 90)
  check("account db prunes stale per-character keys",
    a.enabled == nil and a.race == nil and a.level == nil and a.channels == nil and a.channelVoice == nil)
  check("account db has all account-wide tables", a.minimap and a.feedback and a.custom)
  ns.db, ns.accountDb = nil, nil
  RPMaxxerDB, RPMaxxerCharDB = nil, nil
end
-- Old HordeICOnly saved tables (pre-1.15) are adopted under the RPMaxxer names
do
  HordeICOnlyCharDB = { level = "heavy", race = "troll" }
  HordeICOnlyDB = { minimap = { angle = 12 } }
  RPMaxxerDB, RPMaxxerCharDB = nil, nil
  ns.db, ns.accountDb = nil, nil
  local d, a = ns.GetDB(), ns.GetAccountDB()
  check("migrates old char db", d.level == "heavy" and d.race == "troll" and d == RPMaxxerCharDB)
  check("migrates old account db", a.minimap.angle == 12 and a == RPMaxxerDB)
  check("old tables cleared", HordeICOnlyDB == nil and HordeICOnlyCharDB == nil)
  RPMaxxerCharDB = { level = "light" }
  HordeICOnlyCharDB = { level = "heavy" }
  ns.db = nil
  check("new db wins over old", ns.GetDB().level == "light")
  ns.db, ns.accountDb = nil, nil
  RPMaxxerDB, RPMaxxerCharDB, HordeICOnlyDB, HordeICOnlyCharDB = nil, nil, nil, nil
end
local to = E.Speak("orc", "heavy", "I don't know anything", 255, { ic = false }); check("orc runs", to ~= nil)
local bd = E.Speak("bear", "light", "i need to eat", 255, { ic = false }); check("bear drops to", bd:find("need eat"), bd)
-- "what are you doing" gets a bear-flavoured phrase instead of the literal "what cub doing".
for _ = 1, 20 do
  local out = E.Speak("bear", "light", "what are you doing", 255, { ic = true })
  check("bear what are you doing", not out:find("cub doing") and (out:find("cub do") or out:find("cub up to") or out:find("cub busy")), out)
end
-- Bear turns "you" and group words into "cub", so group forms of "you" must not double up.
for _, line in ipairs({ "what are you all doing", "what are you guys doing", "all of you ready", "y'all ready" }) do
  for _ = 1, 10 do
    local out = E.Speak("bear", "light", line, 255, { ic = true })
    check("bear no cub cub: " .. line, not out:find("cub cub") and out:find("cubs"), out)
  end
end
local ns2 = E.Speak("undead", "light", "i'm not sure", 255, { ic = false }); check("not sure stays sensible", not ns2:find("not indeed"), ns2)
local ct = E.Speak("cat", "heavy", "i will go", 255, { ic = false }); check("cat i will reads", ct:find("deign to go"), ct)

-- custom word/phrase substitutions: validation, functional category gating, export
do
  check("orc is a race voice", ns.VoiceKind("orc") == "race")
  check("warrior is a class voice", ns.VoiceKind("warrior") == "class")
  check("bear is a form voice", ns.VoiceKind("bear") == "form")

  local ok, id = ns.AddCustomWord("", "something", "other")
  check("rejects empty from", ok == false, id)
  ok, id = ns.AddCustomWord("something", "", "other")
  check("rejects empty to", ok == false, id)
  ok, id = ns.AddCustomWord("gizmo", "trinket", "nosuchcategory")
  check("rejects unknown category", ok == false, id)

  ok = ns.AddCustomWord("gizmo", "sprocket-bit", "race")
  check("accepts race entry", ok == true)
  ok = ns.AddCustomWord("gizmo", "sprocket-bit", "race")
  check("rejects duplicate in same category", ok == false)
  ok = ns.AddCustomWord("gizmo", "trinket", "class")
  check("same word, different category is fine", ok == true)
  ok = ns.AddCustomWord("stormtalon", "windrider", "nickname")
  check("accepts nickname entry", ok == true)
  ok = ns.AddCustomWord("thingamajig", "contraption", "other")
  check("accepts other entry", ok == true)
  local oocId
  ok, oocId = ns.AddCustomWord("floob", "glorp", "ooc")
  check("accepts ooc entry", ok == true)

  check("list has 5 entries", #ns.ListCustomWords() == 5)

  -- custom words must beat both the global lexicon and the voice's own word-swap tables, even
  -- when the custom replacement text happens to collide with another trigger word downstream
  local collideOk, collideId = ns.AddCustomWord("friend", "pal", "race")
  check("accepts collision entry", collideOk == true)
  local collide = E.Speak("orc", "light", "friend", 255, { ic = true })
  check("custom word survives orc's own friend->brother swap", collide:lower():find("pal") ~= nil, collide)
  check("voice swap did not re-fire on custom output", not collide:lower():find("brother"), collide)
  ns.RemoveCustomWord(collideId)

  -- race-category word only fires while speaking as a race voice
  check("race word fires for orc", E.Speak("orc", "light", "gizmo", 255, { ic = false }):lower():find("sprocket"))
  check("race word silent for warrior", not E.Speak("warrior", "light", "gizmo", 255, { ic = false }):lower():find("sprocket"))
  -- class-category word only fires while speaking as a class voice
  check("class word fires for warrior", E.Speak("warrior", "light", "gizmo", 255, { ic = false }):lower():find("trinket"))
  check("class word silent for orc", not E.Speak("orc", "light", "gizmo", 255, { ic = false }):lower():find("trinket"))
  -- nickname-category word only fires while speaking as a form voice
  check("nickname word fires for bear", E.Speak("bear", "light", "stormtalon", 255, { ic = false }):lower():find("windrider"))
  check("nickname word silent for orc", not E.Speak("orc", "light", "stormtalon", 255, { ic = false }):lower():find("windrider"))
  -- other-category word fires regardless of voice
  check("other word fires for orc", E.Speak("orc", "light", "thingamajig", 255, { ic = false }):lower():find("contraption"))
  check("other word fires for bear", E.Speak("bear", "light", "thingamajig", 255, { ic = false }):lower():find("contraption"))

  -- ooc-category word only fires on a parenthetical line, which otherwise bypasses translation
  ns.GetDB().enabled = true
  ns.GetDB().channels.SAY = true
  local poo = ns.ProcessInput("(floob is here)", "SAY")
  check("ooc word fires in parens", poo:lower():find("glorp"), poo)
  local poo2 = ns.ProcessInput("(gizmo is here)", "SAY")
  check("race word silent in parens", poo2 == "(gizmo is here)", poo2)
  local poo3 = ns.ProcessInput("floob the dead walk", "SAY")
  check("ooc word silent outside parens", not poo3:lower():find("glorp"), poo3)

  -- removal
  check("remove existing id", ns.RemoveCustomWord(oocId) == true)
  check("remove unknown id is a no-op", ns.RemoveCustomWord(999999) == false)
  check("list shrank by one", #ns.ListCustomWords() == 4)
  check("removed word no longer fires", not E.Speak("orc", "light", "floob", 255, { ic = false }):lower():find("glorp"))

  local exp = ns.BuildExport()
  check("export includes custom words", exp:find("\nc race | gizmo | sprocket%-bit"), exp)

  -- clean up so later test runs (and other test files, if any) start fresh
  local remaining = ns.ListCustomWords()
  while #remaining > 0 do
    ns.RemoveCustomWord(remaining[1].id)
  end
  check("list cleared", #ns.ListCustomWords() == 0)
end

-- Sentence-type classifier: question/exclamation/imperative/suggestive/statement
do
  check("type: question mark", E.SentenceType("Are you ready?") == "question")
  check("type: wh-word no mark", E.SentenceType("how are you today") == "question")
  check("type: aux inversion", E.SentenceType("Can you help me") == "question")
  check("type: exclamation", E.SentenceType("We won the fight!") == "exclamation")
  check("type: let's suggestive", E.SentenceType("Let's go to Orgrimmar.") == "suggestive")
  check("type: how about suggestive", E.SentenceType("How about we take the long road?") == "suggestive")
  check("type: imperative", E.SentenceType("Wait here for me.") == "imperative")
  check("type: statement fallback", E.SentenceType("The weather is cold today.") == "statement")
  check("type: empty is statement", E.SentenceType("") == "statement")
end

-- ApplySentenceStyle: lead-ins lower-case the joined clause and strip redundant suggestive openers
do
  math.randomseed(1)
  local styles = { suggestive = { lead = { "I say we" }, chance = 1 } }
  local out = E.ApplySentenceStyle("How about we take the long road?", "suggestive", styles)
  check("style strips redundant opener", out == "I say we take the long road.", out)
  local out2 = E.ApplySentenceStyle("Statement here.", "statement", styles)
  check("style no-op for unmapped kind", out2 == "Statement here.", out2)
  local zero = { question = { lead = { "Speak:" }, chance = 0 } }
  local out3 = E.ApplySentenceStyle("Are you ready?", "question", zero)
  check("style respects zero chance", out3 == "Are you ready?", out3)
end

-- Gender-aware self-reference: "friend" swaps to match the player's own character gender,
-- never a guess about who else is in the sentence.
do
  UnitSex = function() return 2 end -- male
  local male = E.Speak("orc", "light", "You are a good friend.", 255, { ic = false })
  check("orc male friend -> brother", male:find("brother"), male)
  local maleWarrior = E.Speak("warrior", "light", "You are a good friend.", 255, { ic = false })
  check("warrior male friend -> shield-brother", maleWarrior:find("shield%-brother"), maleWarrior)

  UnitSex = function() return 3 end -- female
  local female = E.Speak("orc", "light", "You are a good friend.", 255, { ic = false })
  check("orc female friend -> sister", female:find("sister"), female)
  local femaleWarrior = E.Speak("warrior", "light", "You are a good friend.", 255, { ic = false })
  check("warrior female friend -> shield-sister", femaleWarrior:find("shield%-sister"), femaleWarrior)

  -- Orc thick level neutralizes to "clanmate" regardless of gender; both must still work.
  UnitSex = function() return 2 end
  local maleThick = E.Speak("orc", "heavy", "You are a good friend.", 255, { ic = false })
  check("orc male thick friend -> clanmate", maleThick:lower():find("clanmate"), maleThick)
  UnitSex = function() return 3 end
  local femaleThick = E.Speak("orc", "heavy", "You are a good friend.", 255, { ic = false })
  check("orc female thick friend -> clanmate", femaleThick:lower():find("clanmate"), femaleThick)

  -- Settings' Gender dropdown overrides the detected UnitSex value either way.
  UnitSex = function() return 2 end -- character is male...
  ns.GetDB().gender = "female" -- ...but the player picked female in settings
  local overridden = E.Speak("orc", "light", "You are a good friend.", 255, { ic = false })
  check("gender override beats UnitSex", overridden:find("sister"), overridden)
  ns.GetDB().gender = "male"
  local overridden2 = E.Speak("orc", "light", "You are a good friend.", 255, { ic = false })
  check("gender override works the other way too", overridden2:find("brother"), overridden2)
  ns.GetDB().gender = "auto" -- restore default for any later test

  -- Neutral (they/them) is a settings-only pick; UnitSex never reports it on its own.
  ns.GetDB().gender = "neutral"
  local neutral = E.Speak("orc", "light", "You are a good friend.", 255, { ic = false })
  check("orc neutral friend -> sibling", neutral:find("sibling"), neutral)
  local neutralWarrior = E.Speak("warrior", "light", "You are a good friend.", 255, { ic = false })
  check("warrior neutral friend -> shield-sibling", neutralWarrior:find("shield%-sibling"), neutralWarrior)
  local neutralThick = E.Speak("orc", "heavy", "You are a good friend.", 255, { ic = false })
  check("orc neutral thick friend -> clanmate", neutralThick:lower():find("clanmate"), neutralThick)
  ns.GetDB().gender = "auto" -- restore default for any later test

  UnitSex = function() return 2 end -- restore default for any later test
end


-- Everyday replies (E.Everyday): short chat phrases come out in the voice's idiom, including the
-- lexicon's neutral forms (ty -> thanks, brb -> back shortly, gg -> well fought)
do
  local function says(voice, text, ic) return E.Speak(voice, "light", text, 255, { ic = ic ~= false }) end
  for _ = 1, 10 do
    local t = says("troll", "sure"); check("troll sure: " .. t, t:lower():find("mon", 1, true) ~= nil)
    t = says("troll", "brb"); check("troll brb: " .. t, t:lower():find("mon", 1, true) ~= nil)
    t = says("orc", "gg"); check("orc gg: " .. t, t:find("honor") or t:find("Lok'tar") or t:find("worthy"))
    t = says("orc", "ok, on my way"); check("orc two clauses: " .. t, (t:find("march") or t:find("warrior")) and not t:lower():find("^ok"))
    t = says("cat", "heal me"); check("cat heal: " .. t, t:find("mew") or t:find("mrr") or t:find("lick"))
    t = says("warrior", "lol"); check("warrior lol: " .. t, t:lower():find("hah") or t:lower():find("good one") or t:lower():find("barks"))
  end
  -- `whole` rules leave the word alone mid-sentence
  local m = says("mage", "I am sure that works", false)
  check("mage mid-sentence sure untouched: " .. m, not m:find("Obviously") and not m:find("Naturally"))
  m = says("rogue", "the same thing again", false)
  check("rogue mid-sentence same untouched: " .. m, not m:find("Agreed"))
  -- a voice's own hand-written rule still wins over the everyday one
  for _ = 1, 10 do
    local t = says("troll", "thanks", false); check("troll thanks keeps tanks: " .. t, t:lower():find("tank", 1, true) ~= nil)
  end
  -- Alliance races have their own idiom too
  for _ = 1, 10 do
    local t = says("dwarf", "yes"); check("dwarf yes is aye: " .. t, t:lower():find("aye", 1, true) ~= nil)
    t = says("dwarf", "brb"); check("dwarf brb: " .. t, t:lower():find("wait") or t:lower():find("haud") or t:lower():find("bother"))
    t = says("human", "omg"); check("human omg is Light: " .. t, t:find("Light") or t:find("Heavens") or t:find("Remarkable"))
    t = says("nightelf", "bye"); check("nightelf bye: " .. t, t:find("Elune") or t:find("Ande'thoras") or t:find("moonrise") or t:find("Farewell") or t:find("meet again") or t:find("forest") or t:find("gently"))
    t = says("gnome", "heal me"); check("gnome heal: " .. t, t:lower():find("integrity") or t:lower():find("repairs") or t:lower():find("ow,"))
    t = says("dwarf", "I can't do that", false); check("dwarf cannae: " .. t, t:find("cannae"))
    t = says("nightelf", "I can't do that", false); check("nightelf uncontracts: " .. t, t:find("cannot"))
  end
  check("human nickname orc", says("human", "the orc is here", false):lower():find("greenskin"))
  check("nightelf keeps own race word", not says("nightelf", "the night elf spoke", false):lower():find("moon%-cousin"))
  -- short questions get an answer in the voice too
  for _ = 1, 10 do
    local t = says("dwarf", "why?"); check("dwarf why: " .. t, t:lower():find("lad") or t:lower():find("reason") or t:lower():find("why"))
    t = says("gnome", "how long?"); check("gnome how long: " .. t, t:lower():find("long") or t:lower():find("estimated"))
  end
end

-- Warm softens, Cold strips: both as a full voice and layered on a race voice
do
  local function say(voice, level, text)
    return E.Speak(voice, level, text, 255, { ic = false })
  end
  local out = say("cold", "light", "that was really amazing! I love it so much!")
  check("cold drops exclamation", not out:find("!"), out)
  check("cold strips filler and warmth", not out:lower():find("really") and not out:lower():find("amazing") and not out:lower():find("love"), out)
  local long = say("cold", "heavy", "we should head over to the dungeon entrance before the others arrive there and start without us")
  local n = 0
  for _ in long:gmatch("%S+") do n = n + 1 end
  check("cold thick truncates with ellipsis", n <= 11 and long:find("%.%.%.$"), long)
  local w = say("warm", "light", "shut up and give me the loot, idiot.")
  check("warm softens orders and insults", w:lower():find("hush") and w:lower():find("could i have") and w:lower():find("silly goose"), w)
  local wt = say("warm", "heavy", "I need a heal, friend.")
  check("warm thick dear heart", wt:lower():find("dear heart") and wt:lower():find("grateful"), wt)
  for _, k in ipairs({ "warm", "cold" }) do
    check(k .. " registered as personality", ns.voices[k].kind == "personality")
  end
end

-- race voices of the other faction stay out of the menus; Skyborne shows for both
do
  local function listed(faction)
    UnitFactionGroup = function() return faction end
    local set = {}
    for _, k in ipairs(ns.ListedVoices()) do set[k] = true end
    return set
  end
  local h = listed("Horde")
  check("horde sees orc", h.orc and h.troll and h.tauren and h.undead)
  check("horde hides alliance", not h.human and not h.dwarf and not h.gnome and not h.nightelf)
  check("horde sees skyborne and classes", h.skyborne and h.warrior and h.bear and h.gloomy)
  local a = listed("Alliance")
  check("alliance sees own races", a.human and a.dwarf and a.gnome and a.nightelf)
  check("alliance hides horde", not a.orc and not a.troll and not a.tauren and not a.undead)
  check("alliance sees skyborne", a.skyborne and a.chicken)
  check("hidden voice still usable", ns.VoiceListed("orc") == false and ns.voices.orc ~= nil)
  UnitFactionGroup = nil
  check("no faction api lists all", #ns.ListedVoices() == #ns.voiceOrder)
end

-- doubled helper verbs collapse to one, preferring the dialect "be"
check("tidy is be", E.Tidy("ya be is strong") == "Ya be strong")
check("tidy be is", E.Tidy("dat is be good") == "Dat be good")
check("tidy do does", E.Tidy("me do does it") == "Me do it")
check("tidy has have", E.Tidy("he has have gone") == "He has gone")
check("tidy keeps had had", E.Tidy("he had had enough") == "He had had enough")
check("tidy keeps is being", E.Tidy("it is being done") == "It is being done")
check("tidy keeps do have", E.Tidy("I do have it") == "I do have it")

-- replies that carry their own mark never double up with the typed one
check("tidy ??", E.Tidy("why, lad??") == "Why, lad?")
check("tidy ?.", E.Tidy("why, lad?.") == "Why, lad?")
check("tidy !.", E.Tidy("for the horde!.") == "For the horde!")
check("tidy .?", E.Tidy("bear wait how long.?") == "Bear wait how long?")
check("tidy keeps ellipsis", E.Tidy("well... maybe") == "Well... maybe")
check("tidy keeps ?!", E.Tidy("what?!") == "What?!")
check("number suffixes stay intact (5k, 1.5m, 2nd)", E.Speak("orc", "heavy", "crit for 5k, 1.5m dmg, 2nd boss", 255, { ic = true }):find("5k", 1, true) and E.Speak("human", "light", "10k gold and 1.5m dmg", 255, { ic = true }):find("1.5m", 1, true) ~= nil)

-- E.Compile/E.Apply `whole` flag
do
  local c = E.Compile({ { "sure", "yep", whole = true }, { "same", "ditto" } })
  check("whole alone", E.Apply("sure", c) == "yep")
  check("whole with punctuation", E.Apply("sure!", c) == "yep!")
  check("whole after comma", E.Apply("ok, sure", c) == "ok, yep")
  local c2 = E.Compile({ { "sure", "Zug zug", whole = true }, { "omw", "I march", whole = true } })
  check("whole mid-message lowercases", E.Apply("ok, sure", c2) == "ok, zug zug")
  check("whole at start keeps capital", E.Apply("sure, ok", c2) == "Zug zug, ok")
  check("whole keeps I", E.Apply("ok, omw", c2) == "ok, I march")
  check("whole blocked mid-sentence", E.Apply("I am sure of it", c) == "I am sure of it")
  check("non-whole still fires", E.Apply("the same thing", c) == "the ditto thing")
end

-- Greetings come out in each voice's own idiom instead of the lexicon's generic "greetings"/"ho"/"farewell"
do
  local function says(voice, text) return E.Speak(voice, "light", text, 255, { ic = true }) end
  for _ = 1, 10 do
    local t = says("troll", "hello"); check("troll hello is troll-ish: " .. t, t:lower():find("mon", 1, true) ~= nil)
    t = says("troll", "hey"); check("troll hey not bare ho: " .. t, t:lower():find("mon", 1, true) ~= nil)
    t = says("troll", "bye"); check("troll bye not farewell: " .. t, not t:lower():find("farewell", 1, true))
    t = says("orc", "hi"); check("orc hi is orcish: " .. t, t:find("Throm%-ka") or t:find("Lok'tar") or t:find("Strength") or t:find("Horde"))
    t = says("tauren", "hey"); check("tauren hey not ho: " .. t, t:lower() ~= "ho." and t:lower() ~= "ho")
    t = says("cat", "yo"); check("cat yo not hail: " .. t, not t:lower():find("^hail"))
  end
  for _, v in ipairs(ns.voiceOrder or {}) do
    if v ~= "bear" then
      local t = says(v, "hello"):lower():gsub("[%.!,]", "")
      check(v .. " hello not bare generic: " .. t, t ~= "greetings" and t ~= "ho" and t ~= "hail")
    end
  end
  local b = E.Speak("bear", "light", "hello", 255, { ic = true, name = "Grom" })
  check("bear hello is bearish: " .. b, b:find("hello") or b:find("rawr"))
  b = E.Speak("bear", "light", "bye", 255, { ic = true, name = "Grom" })
  check("bear bye not farewell: " .. b, not b:find("farewell"))
end

-- Regression coverage for a handful of voice bugs fixed together: dropping "am" entirely
-- ("I about to quit"), "the horde" doubling its article ("the the Horde"), and a preface
-- lowercasing the standalone pronoun "I" into a stray "i".
do
  math.randomseed(7)
  local warriorAm = E.Speak("warrior", "heavy", "I am about to quit.", 255, { ic = false })
  check("warrior keeps am: " .. warriorAm, warriorAm:find("I'm") ~= nil, warriorAm)
  local aggroAm = E.Speak("aggressive", "heavy", "I am about to quit.", 255, { ic = false })
  check("aggressive keeps am: " .. aggroAm, aggroAm:find("I'm") ~= nil, aggroAm)

  local humanHorde = E.Speak("human", "heavy", "I hate the horde.", 255, { ic = false })
  check("human no doubled article: " .. humanHorde, not humanHorde:lower():find("the the horde"), humanHorde)
  check("human horde still capitalized: " .. humanHorde, humanHorde:find("the Horde") ~= nil, humanHorde)
  local nightelfHorde = E.Speak("nightelf", "heavy", "I hate the horde.", 255, { ic = false })
  check("nightelf no doubled article: " .. nightelfHorde, not nightelfHorde:lower():find("the the horde"), nightelfHorde)

  -- Earlier smoke-loops already called E.Speak on every voice 30x per sample, which can
  -- prime/exhaust a V2 voice's wall-clock cooldown-gated flavor state before this dedicated
  -- block runs; reset it so this test reliably exercises the preface regardless of run order.
  -- The migrated voice now rolls among several devout prefaces (not just the old unconditional
  -- "By the Light,"), so this checks that SOME statement-type flavor preface fires and that it
  -- never mangles the capital "I" in "I shall mend you.", rather than hardcoding one phrase.
  if E.ResetFlavorCooldown then E.ResetFlavorCooldown("paladin") end
  local sawPreface = false
  for _ = 1, 200 do
    local out = E.Speak("paladin", "heavy", "I will heal you.", 255, { ic = false, extras = true })
    if not out:find("^I ") and not out:find("^Aye") then
      sawPreface = true
      check("paladin preface keeps capital I: " .. out, out:find(" I ") ~= nil or out:find(" I$") ~= nil, out)
    end
  end
  check("paladin preface exercised at least once", sawPreface)
end

-- Target gender: a Dwarf's default "lad"/"lass" address term follows the known sex of
-- whoever the line is actually for (a whisper target or current player /target), and is left
-- alone (today's "lad"-by-default wording) when that isn't known.
do
  local unknown = E.Speak("dwarf", "heavy", "Hello there, friend.", 255, { ic = false })
  check("dwarf defaults to lad with no known target: " .. unknown, unknown:lower():find("lad") ~= nil, unknown)
  local female = E.Speak("dwarf", "heavy", "Hello there, friend.", 255, { ic = false, targetGender = "female" })
  check("dwarf says lass for a known female target: " .. female, female:lower():find("lass") ~= nil, female)
  check("dwarf drops lad for a known female target: " .. female, not female:lower():find("%f[%a]lad%f[%A]"), female)
  local male = E.Speak("dwarf", "heavy", "Hello there, friend.", 255, { ic = false, targetGender = "male" })
  check("dwarf still says lad for a known male target: " .. male, male:lower():find("lad") ~= nil, male)

  check("ns.TargetGender nil with nothing to go on", ns.TargetGender() == nil)
  UnitExists = function(u) return u == "Rhonda" end
  UnitIsPlayer = function() return true end
  UnitSex = function(u) return u == "Rhonda" and 3 or 2 end
  check("ns.TargetGender resolves a whisper target by name", ns.TargetGender("Rhonda") == "female")
  check("ns.TargetGender ignores an unresolved whisper name", ns.TargetGender("NobodyHere") == nil)
  UnitExists = function(u) return u == "target" end
  check("ns.TargetGender falls back to a player /target", ns.TargetGender() == "male")
  UnitIsPlayer = function() return false end
  check("ns.TargetGender ignores a non-player /target", ns.TargetGender() == nil)
  UnitExists, UnitIsPlayer, UnitSex = nil, nil, function() return 2 end -- restore defaults for any later test

  -- Gendered address is now resolved for every channel (not just whispers), so a SAY/EMOTE/party
  -- line with no real player targeted - the overwhelming common case - must still translate
  -- cleanly instead of erroring, exactly like it always did before this was widened.
  local say = ns.ProcessInput("hello friend", "SAY")
  check("SAY with no target doesn't error and still translates: " .. tostring(say), type(say) == "string" and say ~= "", say)
  local emote = ns.ProcessInput("hello friend", "EMOTE")
  check("EMOTE with no target doesn't error: " .. tostring(emote), type(emote) == "string", emote)
end

-- Every race/class/form voice (not just Dwarf) now carries its own gendered term of address,
-- applied via the shared E.AddressForTarget helper. Spot-check a representative spread
-- (patois, lore-term, and real animal-gender vocabulary) rather than all ~19 individually.
do
  check("E.AddressForTarget swaps a single word for a known target",
    E.AddressForTarget("brother", "female", { female = { brother = "sister" } }) == "sister")
  check("E.AddressForTarget preserves capitalisation",
    E.AddressForTarget("Brother", "female", { female = { brother = "sister" } }) == "Sister")
  check("E.AddressForTarget leaves text alone with no matching gender table",
    E.AddressForTarget("brother", "female", { male = { brother = "guy" } }) == "brother")
  check("E.AddressForTarget leaves text alone with an unknown target gender",
    E.AddressForTarget("brother", nil, { female = { brother = "sister" } }) == "brother")

  local taurenF = E.Speak("tauren", "light", "brother", 255, { ic = false, targetGender = "female" })
  check("tauren swaps brother -> sister for a known female target: " .. taurenF, taurenF:lower():find("sister") ~= nil, taurenF)
  local mageM = E.Speak("mage", "light", "madam", 255, { ic = false, targetGender = "male" })
  check("mage swaps madam -> sir for a known male target: " .. mageM, mageM:lower():find("%f[%a]sir%f[%A]") ~= nil, mageM)
  local trollF = E.Speak("troll", "light", "bruddah", 255, { ic = false, targetGender = "female" })
  check("troll swaps bruddah -> sistah for a known female target: " .. trollF, trollF:lower():find("sistah") ~= nil, trollF)
end

-- "Lag" is translated the same consistent, RP-friendly way everywhere ("realm delay", no in-game jargon),
-- regardless of which lexicon bucket a line's other words happen to come from.
do
  local out = E.Speak("human", "light", "the lag is killing me", 255, { ic = true })
  check("lag becomes realm delay: " .. out, out:lower():find("realm delay") ~= nil, out)
  check("lag wording never leaks through: " .. out, not out:lower():find("%f[%a]lag%f[%A]"), out)
end

-- OOC gloss of in-universe racial sayings: off by default (sayings untranslated), and when
-- opted in via opts.racialGloss, a plain-English aside is appended right after the saying while
-- the rest of the line keeps going normally past the closing paren.
do
  local off = E.Speak("orc", "light", "Lok'tar ogar, friend!", 255, { ic = false })
  check("racial gloss off leaves saying untouched: " .. off, not off:find("%(victory or death%)"), off)

  local on = E.Speak("orc", "light", "Lok'tar ogar, friend!", 255, { ic = false, racialGloss = true })
  check("racial gloss on adds OOC aside: " .. on, on:find("Lok'tar ogar %(victory or death%),") ~= nil, on)

  -- The longer "Lok'tar ogar" must win over the shorter "Lok'tar" it contains, so the short
  -- entry's gloss can't also sneak in and leave a double/garbled parenthetical.
  check("no double-gloss on an overlapping shorter phrase: " .. on, select(2, on:gsub("%(", "")) == 1, on)

  local shortOn = E.Speak("orc", "light", "Lok'tar, for the Horde!", 255, { ic = false, racialGloss = true })
  check("shorter saying still glosses on its own: " .. shortOn, shortOn:find("Lok'tar %(victory%)") ~= nil, shortOn)

  local dabuOn = E.GlossRacials("Dabu, it is done.")
  check("dabu glosses case-insensitively: " .. dabuOn, dabuOn:find("Dabu %(it is done%)") ~= nil, dabuOn)
end

-- protected WoW names: dungeons, zones and bosses pass through every voice untouched, in any case
for _, v in ipairs({ "bear", "orc", "troll", "mage", "human" }) do
  for _, name in ipairs({ "Blackrock Depths", "Old Hillsbrad Foothills", "Court of Stars", "Ragnaros", "Hearthstone", "Kael'thas" }) do
    for _, typed in ipairs({ name, name:lower() }) do
      if not (name == "Hearthstone" and typed ~= name) then
        local out = E.Speak(v, "heavy", "go to " .. typed .. " now", 255, { ic = false }):lower()
        check("protected name " .. v .. ": " .. typed, out:find(name:lower(), 1, true), out)
      end
    end
  end
end
check("protected possessive", E.Speak("orc", "heavy", "Ragnaros's hammer", 255, { ic = false }):find("Ragnaros"))

-- MMO shorthand
check("lf2m", E.Speak("human", "heavy", "LF2M for key", 255, { ic = false }):find("Seeking two more"))
check("grats", E.Speak("human", "light", "grats on the mount", 255, { ic = true }):lower():find("congratulations"))
check("ty gg", E.Speak("human", "light", "ty gg", 255, { ic = true }):lower() ~= "ty gg")
check("dungeon alias", E.Speak("bear", "heavy", "lfg for brd", 255, { ic = true }):find("Blackrock Depths"))

check("brb 10 min", E.Speak("human", "light", "brb 10 min", 255, { ic = true }):find("10 minutes"))
check("bare crit has no dangling upon", not E.Speak("human", "light", "I crit", 255, { ic = true }):find("upon"))

-- Hype is always uppercase, but links and slash commands stay intact
local hypeOut = E.Speak("hype", "heavy", "look |cff0070dd|Hitem:19019::::::::|h[Thunderfury]|h|r in Stormwind /dance", 255, { ic = false })
check("hype uppercase", hypeOut:find("LOOK") and hypeOut:find("STORMWIND"), hypeOut)
check("hype keeps link intact", hypeOut:find("|cff0070dd|Hitem:19019::::::::|h[Thunderfury]|h|r", 1, true), hypeOut)
check("hype keeps slash command", hypeOut:find("/dance", 1, true), hypeOut)

-- Noun readings of verb-like words are left alone ("a cheap shot" must not become "a cheap loosed an arrow")
do
  for _, v in ipairs({ "orc", "human", "troll" }) do
    local noun = E.Speak(v, "heavy", "that was a cheap shot", 255, { ic = false })
    check(v .. " noun shot untouched: " .. noun, noun:lower():find("cheap shot") ~= nil)
  end
  local verb = E.Speak("orc", "heavy", "he shot me", 255, { ic = false })
  check("orc verb shot stays plain: " .. verb, verb:lower():find("shot") ~= nil)
  check("class voices keep the real race word", E.Speak("rogue", "light", "I saw the orc", 255, { ic = true }):lower():find("orc", 1, true) ~= nil)
end

-- Shared verb argument data: a transitive verb with a "verb particle" target moves the pronoun inside it
do
  local out = E.Speak("orc", "light", "I will gather him", 255, { ic = false })
  check("orc particle verb takes object inside: " .. out, out:lower():find("rally him up"))
end

-- Syntax patterns also reshape later clauses for voices with meta.syntaxClauses (Orc is one)
do
  local ok = false
  for _ = 1, 20 do
    local out = E.Speak("orc", "heavy", "we go now and I will rest", 255, { ic = false })
    if out:find("and me rest") then ok = true end
  end
  check("orc reshapes the second clause", ok)
end

do
  local base = "go \1" .. "1\2 now"
  check("sane accepts a good line", E.Sane("Go \1" .. "1\2 now.", base))
  check("sane rejects a lost stash", not E.Sane("Go now.", base))
  check("sane rejects a doubled function word", not E.Sane("Rush in in, then fall back.", "x"))
  check("sane allows a stutter", E.Sane("I... I do not know.", "x"))
  check("sane rejects a template leak", not E.Sane("Go {obj} now.", "x"))
  -- a voice whose output is broken falls back to plain text instead of shipping it
  ns.RegisterVoice({ key = "brokentest", label = "b", kind = "race", levels = { "light" },
    translate = function() return "the the {obj}" end })
  check("broken voice falls back to plain text", E.Speak("brokentest", "light", "hello there", 255, { ic = false }):lower() == "hello there")
end

do
  local out = E.Speak("human", "light", "Nice. Thanks for the help.", 255, { ic = false })
  check("later sentence starts are translated, not shielded as names", not out:find("Thanks for the help"), out)
  for _, v in ipairs({ "human", "gnome", "warm", "gangster", "mage" }) do
    local g = E.Speak(v, "heavy", "gg that was a good fight, see you later", 255, { ic = true })
    check(v .. ": comma-less opener gets a comma", g:find("^[^,]+, that") or g:find("^[^,]+,[^,]+, that"), g)
    local w = E.Speak(v, "heavy", "I have to go to work.", 255, { ic = false }):lower()
    check(v .. ": go to work stays an errand", w:find("go to ") ~= nil, w)
    check(v .. ": make it stays plain", E.Speak(v, "heavy", "I cannot make it", 255, { ic = false }):lower():find("make it") ~= nil)
    check(v .. ": loot stays a verb", not E.Speak(v, "heavy", "I want to loot the chest", 255, { ic = false }):lower():find("to spoils"))
  end
  local ug = E.Speak("undead", "heavy", "gg that was a good fight, see you later", 255, { ic = true })
  check("undead edge remark swaps the opener", not ug:find("Well foughtk"), ug)
  check("mage does not double 'I am not'", not E.Speak("mage", "heavy", "I am not ready", 255, { ic = false }):find("demonstrate.*demonstrate"))
  check("a spelled-out name mid-message stays", E.Speak("human", "light", "Nice. Thrall is here.", 255, { ic = false }):find("Thrall"))
  check("mb, my bad is not said twice", not E.Speak("human", "light", "mb, my bad", 255, { ic = false }):lower():find("mistake.*mistake"))
  check("this gear agrees in number", E.Speak("human", "light", "I love this gear.", 255, { ic = true }):find("these arms"))
  local p = E.Speak("orc", "light", "I will parry the blow.", 255, { ic = false })
  check("orc parry does not repeat its object", not p:find("blow.*blow"), p)
  local w = E.Speak("orc", "heavy", "Please write it down.", 255, { ic = false })
  check("orc write keeps its particle sane", not w:find("notice") and not w:find("down.*down"), w)
end

do
  local L = "|cnIQ4:|Hitem:19019::::::::60:::::|h[Thunderfury]|h|r"
  for _, key in ipairs({ "human", "orc", "hype" }) do
    local at_start = E.Speak(key, "heavy", L .. " can you give me this", 255, { ic = true })
    check(key .. " keeps a colour-name link intact at the start of a message", at_start:sub(1, #L) == L, at_start)
    local mid = E.Speak(key, "heavy", "look " .. L .. " please", 255, { ic = true })
    check(key .. " keeps a colour-name link intact mid-message", mid:find(L, 1, true) ~= nil, mid)
  end
end

-- Item links survive at the start, middle and end of a message in every voice and level.
do
  local links = { "|cnIQ4:|Hitem:19019::::::::60:::::|h[Thunderfury]|h|r", "|cffa335ee|Hitem:19019::::::::60|h[Thunderfury, Blessed Blade]|h|r", "|cff0070dd|Hquest:123:60|h[The Hunt]|h|r" }
  local bad = {}
  for _, key in ipairs(ns.voiceOrder) do
    for _, lvl in ipairs({ "light", "heavy" }) do
      for _, L in ipairs(links) do
        for _, text in ipairs({ L .. " can you give me this", "look at " .. L .. " please", "thanks, I want " .. L, "hello, " .. L .. " is mine. thanks!" }) do
          local out = E.Speak(key, lvl, text, 255, { ic = true })
          if not out:find(L, 1, true) then bad[#bad + 1] = key .. "/" .. lvl .. ": " .. text .. " -> " .. out end
        end
      end
    end
  end
  check("item links intact in every voice (start/mid/end)", #bad == 0, bad[1] and (#bad .. " bad, first: " .. bad[1]))
end

-- Compound sentences: a verb only changes when its replacement keeps the meaning.
do
  for _, v in ipairs({ "orc", "dwarf", "hunter", "troll" }) do
    local out = E.Speak(v, "heavy", "We waited until the healer came back.", 255, {})
    check(v .. " keeps 'wait until': " .. out, out:lower():find("wait%a* until") ~= nil, out)
  end
  for _, v in ipairs({ "orc", "human", "dwarf" }) do
    local out = E.Speak(v, "light", "If you help me kill the boss, I will pay you.", 255, {})
    check(v .. " keeps 'help me kill': " .. out, out:lower():find("help me %a+") ~= nil, out)
  end
  local out = E.Speak("dwarf", "light", "She said she would come.", 255, {})
  check("irregular past survives a same-word verb rule: " .. out, not out:find("sayed"), out)
end

-- social remarks at the edge of a longer message are swapped, the rest is still translated
local ed = E.Speak("orc", "light", "Thanks, the boss is dead", 255, { ic = false })
check("edge thanks swapped, rest translated", ed:find("slain") ~= nil, ed)
local ed2 = E.Speak("human", "light", "We won the fight, thanks a lot", 255, { ic = false })
check("trailing thanks swapped", not ed2:lower():find("thanks a lot"), ed2)
local ed3 = E.Speak("human", "light", "I will do it later, thanks for waiting", 255, { ic = false })
check("edge only on whole clause", ed3:lower():find("later") ~= nil, ed3)

if fails == 0 then print("All tests passed") else os.exit(1) end

