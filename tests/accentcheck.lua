-- Accent/quality check for accented voices (Orc, Troll, Dwarf, Undead, Gangster, Tauren, ...).
-- Runs a corpus of typical in-game chat through each voice at light and heavy, several times
-- (output is partly random), then scores each voice and ends with a recommendation.
--
-- Checks
--   artefacts   doubled words, stacked articles, "for to", "too a", dangling prepositions,
--               stray spacing/punctuation, lowercase start (mixed-case voices), empty output
--   integrity   numbers and item links |H...|h..|h must survive unchanged
--   bloat       output more than 2.2x the input length (+20 chars) is flagged
--   coverage    share of outputs carrying an accent marker, per level
--   variety     a single added word appearing in over 30% of outputs reads as a tic
--   contrast    heavy should change outputs at least as often as light
-- Verdict per voice: GREAT / GOOD / NEEDS WORK with the concrete reasons, plus an overall
-- recommendation at the end.
--
-- Usage:   lua5.1 tests/accentcheck.lua [voicekey ...] [--show] [--runs=N] [--strict]
-- Example: lua5.1 tests/accentcheck.lua dwarf troll --show
-- No keys = the default accented set. --show prints every output. Exit code is 1 when any
-- artefact/integrity flag is raised; --strict also fails on soft (quality) notes.

local keys, show, runs, strict = {}, false, 3, false
for _, a in ipairs(arg) do
  if a == "--show" then show = true
  elseif a == "--strict" then strict = true
  elseif a:match("^%-%-runs=%d+$") then runs = tonumber(a:match("%d+"))
  else keys[#keys + 1] = a end
end

local ACCENTED = { "orc", "troll", "dwarf", "undead", "gangster", "cutesy", "gnome", "tauren" }
if #keys == 0 then keys = ACCENTED end

local function wd(s) return "%f[%a]" .. s .. "%f[%A]" end
-- Accent markers per voice; any one in an output counts as "accented". Coverage targets are
-- the minimum share (percent) per level before the verdict asks for more flavour.
local PROFILE = {
  orc = { target = { light = 40, heavy = 65 }, m = { wd"da", wd"dat", wd"dis", wd"dey", wd"dem", wd"ya", wd"me", "lok'tar", "zug", "throm" } },
  troll = { target = { light = 50, heavy = 75 }, m = { wd"da", wd"dat", wd"dis", wd"dey", wd"ya", wd"mon", wd"be", wd"fa", "bwonsamdi", "juju" } },
  dwarf = { target = { light = 30, heavy = 60 }, m = { wd"ye", wd"yer", wd"aye", wd"ah", wd"nae", wd"wee", "dinnae", "cannae", "aboot", "guid", "braw", wd"lad", wd"lass", wd"ken" } },
  gangster = { target = { light = 25, heavy = 50 }, m = { wd"yo", wd"fam", wd"homie", wd"ya", "in'", "ain't", "wanna", "gotta", "no cap", "real talk", wd"facts", wd"da", "'em" } },
  undead = { target = { light = 15, heavy = 50 }, m = { "tk", "grave", "bone", wd"living", "breather", "still standing", "m%-m", "w%-w", "dead", "rot", "%*" } },
  cutesy = { target = { light = 25, heavy = 50 }, m = { "uwu", "~", "wittle", "teehee", "fink", "wun" } },
  gnome = { target = { light = 10, heavy = 25 }, m = { "heads up", "calibrat", "sprocket", "spring", "gear", "technically", "precise", wd"uh", wd"um", "apparatus", "offload", "specimen", "hostile", "neutraliz", "assist", wd"unit", "prime", "engineer", "workshop", "tinker", "mender", "repair" } },
  tauren = { target = { light = 10, heavy = 25 }, m = { "earth mother", wd"kin", "spirits", "hooves", "beneath", "elders", "herd", "earth", wd"sun", wd"moon", "ancestors", "mender", "foes", "chieftain", "hearth", "lodge", "folk", "hunt", "steady", "strength", "strike true", "watch over", "wind" } },
}

local CORPUS = {
  -- combat / groups
  "Can anyone help me kill the boss in the cave?",
  "Watch out, there are three enemies behind you!",
  "Did you see that? He is running away with our gold!",
  "Please don't pull the next pack until I drink.",
  "Focus the healer first, then the mage.",
  "We wiped because nobody was watching the adds.",
  "I will tank, you heal, and the rest of you just keep the damage up.",
  "I need a healer for the dungeon tonight, we leave in ten minutes.",
  "Who wants to join my group for the raid tonight?",
  "Let's run a dungeon, I want to loot the chest.",
  "Roll on the sword, I already have a better one.",
  "Summon me please, I am at the inn.",
  -- social
  "Hello friend, how are you today?",
  "Good morning everyone, ready for another day?",
  "gg that was a good fight, see you later",
  "Thanks for the help, I really appreciate it.",
  "Sorry, I can't make it, I have to go to work.",
  "Good luck with the boss, you are going to do great.",
  "Wait for me at the gate, I will be right back.",
  "Congrats on the new mount, you earned it!",
  "Welcome back, we missed you.",
  "No problem, happy to help anytime.",
  -- trade / world
  "Where is the auction house? I want to sell this sword.",
  "Do you want to trade? I have a lot of herbs and gold.",
  "I am running low on mana, can we rest for a minute?",
  "That quest was too hard but the reward was great.",
  "How do I get to the city from here?",
  "I found a rare drop but the vendor only paid me five silver.",
  "The road to the next town is dangerous at night.",
  "Meet me at the inn at 5pm, bring 100 gold.",
  -- reasoning / opinions
  "I don't know what to do, can you show me the way?",
  "I think we should look for another group, this one is not working.",
  "We should go now, they are coming and I am not ready!",
  "Honestly I do not like this plan, it is too risky.",
  "What are you doing with that thing?",
  "You are the best healer I have ever played with.",
  "I have been waiting for an hour and nobody showed up.",
  "Can you repeat that? I did not understand.",
  -- edge / short
  "lol",
  "brb",
  "ty",
  "Yes.",
  "No way!",
  "Is anyone here?",
  -- integrity (numbers / links)
  "The price is 1500 gold for 20 herbs, deal?",
  "Check out |cff0070dd|Hitem:19019::::::::60:::::::|h[Thunderfury, Blessed Blade of the Windseeker]|h|r before you sell it.",
}

local ns = {}
local frame = { RegisterEvent = function() end, SetScript = function() end }
CreateFrame = function() return frame end
UnitRace = function() return "Undead", "Scourge" end
UnitClass = function() return "Druid", "DRUID" end
UnitSex = function() return 2 end
geterrorhandler = function() return error end
SlashCmdList = {}
for line in io.lines("RPMaxxer.toc") do
  if line:match("%.lua%s*$") and not line:find("Interface\\", 1, true) then
    local f = (line:gsub("\\", "/"):gsub("%s+$", ""))
    local fn = loadfile(f)
    if fn then fn("RPMaxxer", ns) end
  end
end
local E = ns.Loom
if not (E and E.Speak) then print("FAIL: engine did not load") os.exit(1) end

-- intentional reduplications (greetings, catchphrases, baby talk)
local REDUP = { had = true, that = true, no = true, aye = true, hi = true, hai = true, bye = true, hello = true, zug = true, work = true, ha = true, yes = true, very = true, so = true, hey = true, sorry = true, welcome = true, bai = true }
local PREPS = { "to", "of", "for", "with", "at", "by", "in", "from", "the", "a", "an", "and", "but", "or" }

local function artefact(out, inp)
  if out:match("^%s*$") then return "empty output" end
  -- punctuation becomes a "|" token so "Hello, hello" (intentional) is not a doubled word
  local low = out:lower():gsub("[%p]", function(c) return (c == "'" or c == "-") and c or " | " end)
  local words = {}
  for w in low:gmatch("%S+") do words[#words + 1] = w end
  for i = 1, #words - 1 do
    local a, b = words[i], words[i + 1]
    if a == b and #a > 1 and not REDUP[a] then return "doubled word '" .. a .. "'" end
    if (a == "a" or a == "an" or a == "the") and (b == "a" or b == "an" or b == "the") then return "stacked articles '" .. a .. " " .. b .. "'" end
    if a == "for" and b == "to" then return "'for to'" end
    if a == "too" and (b == "a" or b == "an" or b == "the") then return "'too " .. b .. "'" end
  end
  local last = words[#words]
  if last == "|" then last = words[#words - 1] end
  for _, p in ipairs(PREPS) do
    if last == p and not out:find("[%?%!]%s*$") and not inp:lower():find(p .. "[%p%s]*$") then return "ends on '" .. p .. "'" end
  end
  if out:find(",%s*,") or out:find("%s%s") or out:find("%s[%.,!%?]") then return "punctuation/spacing" end
  local bare = out:gsub("|H.-|h.-|h", "")
  if out:find("^%l") and bare:find("%u") then return "sentence starts lowercase" end
  return nil
end

local function integrity(inp, out)
  for num in inp:gmatch("%d+") do
    if not out:find(num, 1, true) then return "lost number " .. num end
  end
  for link in inp:gmatch("|H.-|h.-|h") do
    if not out:find(link, 1, true) then return "item link altered" end
  end
  if #inp >= 8 and #out > #inp * 2.2 + 20 then return "bloated (" .. #out .. " vs " .. #inp .. " chars)" end
  return nil
end

-- words added by the voice (not in the input) that recur across many outputs
local function addedWords(inp, out, counts)
  local have, seen = {}, {}
  for w in inp:lower():gmatch("[%a']+") do have[w] = true end
  for w in out:lower():gmatch("[%a']+") do
    if #w > 3 and not have[w] and not seen[w] then
      seen[w] = true
      counts[w] = (counts[w] or 0) + 1
    end
  end
end

local hard_flags, soft_flags = 0, 0
local summary = {}

for _, key in ipairs(keys) do
  local prof = PROFILE[key]
  print("=== " .. key)
  local per = {}
  local hard, added, totalOuts = 0, {}, 0
  for _, level in ipairs({ "light", "heavy" }) do
    local s = { outs = 0, accented = 0, changed = 0 }
    per[level] = s
    for _, sentence in ipairs(CORPUS) do
      for _ = 1, runs do
        local ok, out = pcall(E.Speak, key, level, sentence, 255, { ic = true })
        if ok and type(out) == "string" then
          s.outs, totalOuts = s.outs + 1, totalOuts + 1
          if out ~= sentence then s.changed = s.changed + 1 end
          local why = artefact(out, sentence) or integrity(sentence, out)
          if prof then
            local low = out:lower()
            for _, m in ipairs(prof.m) do
              if low:find(m) then s.accented = s.accented + 1 break end
            end
          end
          addedWords(sentence, out, added)
          if why then
            hard = hard + 1
            print(string.format("FLAG [%s/%s] %s\n      in:  %s\n      out: %s", key, level, why, sentence, out))
          elseif show then
            print(string.format("  [%s] %s", level, out))
          end
        elseif not ok then
          hard = hard + 1
          print("ERROR [" .. key .. "/" .. level .. "] " .. tostring(out))
        end
      end
    end
  end

  -- soft findings (quality, not correctness)
  local notes = {}
  for _, level in ipairs({ "light", "heavy" }) do
    local s = per[level]
    if s.outs > 0 and prof then
      local cov = math.floor(s.accented * 100 / s.outs)
      if cov < prof.target[level] then
        notes[#notes + 1] = string.format("%s accent coverage %d%% is below the %d%% target: add markers/phonology or raise flavour chance", level, cov, prof.target[level])
      end
    end
  end
  if per.light.outs > 0 and per.heavy.outs > 0 then
    if per.heavy.changed / per.heavy.outs + 0.02 < per.light.changed / per.light.outs then
      notes[#notes + 1] = "heavy changes fewer outputs than light: levels are not escalating"
    end
    if per.light.changed / per.light.outs < 0.5 then
      notes[#notes + 1] = string.format("light leaves %d%% of outputs untouched: add vocabulary swaps", 100 - math.floor(per.light.changed * 100 / per.light.outs))
    end
  end
  local tics = {}
  for w, n in pairs(added) do
    if totalOuts > 0 and n > totalOuts * 0.30 then tics[#tics + 1] = string.format("'%s' (%d%%)", w, math.floor(n * 100 / totalOuts)) end
  end
  table.sort(tics)
  if #tics > 0 then notes[#notes + 1] = "repetitive added words: " .. table.concat(tics, ", ") end

  local verdict
  if hard > 0 or #notes >= 2 then verdict = "NEEDS WORK"
  elseif #notes == 1 then verdict = "GOOD"
  else verdict = "GREAT" end
  local function pct(s) return s.outs > 0 and math.floor(s.accented * 100 / s.outs) or 0 end
  print(string.format("%s: %d outputs, %d flagged%s", key, totalOuts, hard,
    prof and string.format(", accent coverage light %d%% / heavy %d%%", pct(per.light), pct(per.heavy)) or ""))
  hard_flags = hard_flags + hard
  soft_flags = soft_flags + #notes
  summary[#summary + 1] = { key = key, verdict = verdict, hard = hard, notes = notes }
end

print("\n================ RECOMMENDATION ================")
local bad = 0
for _, r in ipairs(summary) do
  print(string.format("%-9s %s", r.key, r.verdict))
  if r.hard > 0 then print("          - " .. r.hard .. " broken output(s) above: fix these first") end
  for _, n in ipairs(r.notes) do print("          - " .. n) end
  if r.verdict == "NEEDS WORK" then bad = bad + 1 end
end
if hard_flags == 0 and soft_flags == 0 then
  print("\nOverall: all voices look great. No changes recommended.")
elseif bad == 0 then
  print("\nOverall: quality is good; the notes above are optional polish.")
else
  print(string.format("\nOverall: %d voice(s) need work. Fix broken outputs first, then coverage and repetition notes.", bad))
end
os.exit((hard_flags > 0 or (strict and soft_flags > 0)) and 1 or 0)
