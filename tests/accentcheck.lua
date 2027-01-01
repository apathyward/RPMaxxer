-- Accent/quality check for accented voices (Orc, Troll, Dwarf, Undead, Gangster, Cutesy, ...).
-- Runs a corpus of typical in-game sentences through each voice at light and heavy, several
-- times (output is partly random), then:
--   * flags grammar artefacts ("wish for to", "too a tough", doubled words, "to -ing" etc.)
--   * reports accent coverage: what share of outputs contain at least one accent marker
-- Use it after changing a voice's phonology, verbs or phrases.
--
-- Usage:   lua5.1 tests/accentcheck.lua [voicekey ...] [--show] [--runs=N]
-- Example: lua5.1 tests/accentcheck.lua dwarf troll --show
-- No keys = the default accented set below. --show prints every output, not just flags.
-- Exit code is 1 when any artefact is flagged.

local keys, show, runs = {}, false, 3
for _, a in ipairs(arg) do
  if a == "--show" then show = true
  elseif a:match("^%-%-runs=%d+$") then runs = tonumber(a:match("%d+"))
  else keys[#keys + 1] = a end
end

local ACCENTED = { "orc", "troll", "dwarf", "undead", "gangster", "cutesy", "gnome", "tauren" }
if #keys == 0 then keys = ACCENTED end

-- Accent markers per voice: any of these in an output counts as "accented". Voices without an
-- entry are only checked for artefacts.
local MARKERS = {
  orc = { "%f[%a]da%f[%A]", "%f[%a]dat%f[%A]", "%f[%a]dis%f[%A]", "%f[%a]dey%f[%A]", "%f[%a]dem%f[%A]", "%f[%a]ya%f[%A]", "%f[%a]me%f[%A]", "Lok'tar", "Zug" },
  troll = { "%f[%a]da%f[%A]", "%f[%a]dat%f[%A]", "%f[%a]dis%f[%A]", "%f[%a]dey%f[%A]", "%f[%a]ya%f[%A]", "%f[%a]mon%f[%A]", "%f[%a]be%f[%A]", "%f[%a]fa%f[%A]" },
  dwarf = { "%f[%a]ye%f[%A]", "%f[%a]yer%f[%A]", "%f[%a]aye%f[%A]", "%f[%a]ah%f[%A]", "%f[%a]nae%f[%A]", "%f[%a]wee%f[%A]", "dinnae", "cannae", "aboot", "guid", "braw", "lad", "lass" },
  gangster = { "%f[%a]yo%f[%A]", "%f[%a]fam%f[%A]", "%f[%a]homie%f[%A]", "%f[%a]ya%f[%A]", "in'", "ain't", "wanna", "gotta" },
  undead = { "tk", "%f[%a]k%f[%A]", "grave", "bone", "rot" },
  cutesy = { "uwu", "~", "%f[%a]wittle%f[%A]", "teehee" },
}

local CORPUS = {
  "Can anyone help me kill the boss in the cave?",
  "I need a healer for the dungeon tonight, we leave in ten minutes.",
  "Where is the auction house? I want to sell this sword.",
  "Watch out, there are three enemies behind you!",
  "I am running low on mana, can we rest for a minute?",
  "That quest was too hard but the reward was great.",
  "Thank you so much for waiting, I really appreciate it.",
  "Do you want to trade? I have a lot of herbs and gold.",
  "Hello friend, how are you today?",
  "gg that was a good fight, see you later",
  "We should go now, they are coming and I am not ready!",
  "Who wants to join my group for the raid tonight?",
  "Sorry, I can't make it, I have to go to work.",
  "I don't know what to do, can you show me the way?",
  "Let's run a dungeon, I want to loot the chest.",
  "Good luck with the boss, you are going to do great.",
  "Wait for me at the gate, I will be right back.",
  "Did you see that? He is running away with our gold!",
  "Please don't pull the next pack until I drink.",
  "I think we should look for another group, this one is not working.",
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

-- Each check returns a reason string when the output looks broken.
local PREPS = { "to", "of", "for", "with", "at", "by", "in", "on", "from", "the", "a", "an", "and", "but", "or" }
-- intentional reduplications (greetings, catchphrases, baby talk)
local REDUP = { had = true, that = true, no = true, aye = true, hi = true, hai = true, bye = true, hello = true, zug = true, work = true, ha = true, yes = true, very = true, so = true, hey = true }
local function artefact(out)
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
    if last == p and not out:find("[%?%!]%s*$") then return "ends on '" .. p .. "'" end
  end
  if out:find(",%s*,") or out:find("%s%s") or out:find("%s[%.,!%?]") then return "punctuation/spacing" end
  if out:find("^%l") and out:find("%u") then return "sentence starts lowercase" end
  return nil
end

local total_flags = 0
for _, key in ipairs(keys) do
  local markers = MARKERS[key]
  local outs, flagged, accented = 0, 0, 0
  print("=== " .. key)
  for _, level in ipairs({ "light", "heavy" }) do
    for _, sentence in ipairs(CORPUS) do
      for _ = 1, runs do
        local ok, out = pcall(E.Speak, key, level, sentence, 255, { ic = true })
        if ok and type(out) == "string" then
          outs = outs + 1
          local why = artefact(out)
          if markers then
            for _, m in ipairs(markers) do
              if out:lower():find(m) then accented = accented + 1 break end
            end
          end
          if why then
            flagged = flagged + 1
            print(string.format("FLAG [%s/%s] %s\n      in:  %s\n      out: %s", key, level, why, sentence, out))
          elseif show then
            print(string.format("  [%s] %s", level, out))
          end
        elseif not ok then
          flagged = flagged + 1
          print("ERROR [" .. key .. "/" .. level .. "] " .. tostring(out))
        end
      end
    end
  end
  total_flags = total_flags + flagged
  local cov = markers and string.format(", %d%% carry an accent marker", math.floor(accented * 100 / math.max(outs, 1))) or ""
  print(string.format("%s: %d outputs, %d flagged%s", key, outs, flagged, cov))
end
os.exit(total_flags > 0 and 1 or 0)
