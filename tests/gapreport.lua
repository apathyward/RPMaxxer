-- Measures the SHARED layer (Lexicon + engine): which corpus words almost no voice ever changes.
--
--   lua5.1 tests/gapreport.lua [--top=N] [--threshold=PCT]
--   lua5.1 tests/gapreport.lua --voice=<key> [--top=N]   (words THIS voice leaves unchanged at its strongest level)
--
-- Every voice is run over tests/corpus.lua at its strongest level. A content word that survives in
-- at least PCT% of voices (default 90) is a Lexicon/engine gap candidate: adding a shared entry
-- (Lexicon/*.lua or Loom rules) lets every voice inherit it, so this is where to expand FIRST
-- (docs/PROCESS.md, step 1). Words kept by only a few voices are voice-level work, not reported.
-- Read-only; needs no charter. Exit code is always 0.

local top, threshold, onlyVoice = 40, 90, nil
for _, a in ipairs(arg) do
  if a:match("^%-%-top=%d+$") then top = tonumber(a:match("%d+"))
  elseif a:match("^%-%-threshold=%d+$") then threshold = tonumber(a:match("%d+"))
  elseif a:match("^%-%-voice=") then onlyVoice = a:sub(9) end
end

local CORPUS = dofile("tests/corpus.lua")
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

local STOP = {}
for w in ([[the a an and or but of to in on at for with from by as is are was were be been am it its this that these
  those i you he she we they me my your our his her their them us not no yes do does did have has had will would can could
  should so if then than too very just also up out off over into]]):gmatch("%S+") do STOP[w] = true end

local function strongest(key)
  local v = ns.voices[key]
  local last = "light"
  for _, l in ipairs(v and v.levels or {}) do last = type(l) == "table" and l.id or l end
  return (last == "light" or last == "heavy") and last or "heavy"
end

math.randomseed(7)
local kept, seen, voices = {}, {}, 0
for _, key in ipairs(ns.voiceOrder) do
  if not onlyVoice or key == onlyVoice then
  voices = voices + 1
  local level = strongest(key)
  local keptHere = {}
  for _, s in ipairs(CORPUS) do
    local changedAny, present = {}, {}
    for w in (s:gsub("|c.-|r", " ")):lower():gmatch("[%a']+") do if #w > 2 and not STOP[w] then present[w] = true end end
    for _ = 1, 2 do
      local ok, out = pcall(E.Speak, key, level, s, 255, { ic = true })
      local low = " " .. ((ok and type(out) == "string" and out or s):lower():gsub("[^%a']+", " ")) .. " "
      for w in pairs(present) do
        if not low:find(" " .. w .. " ", 1, true) then changedAny[w] = true end
      end
    end
    for w in pairs(present) do
      if not changedAny[w] then keptHere[w] = true end
    end
  end
  for w in pairs(keptHere) do kept[w] = (kept[w] or 0) + 1 end
  end
end

local list = {}
for w, n in pairs(kept) do
  local pct = math.floor(n * 100 / voices)
  if pct >= threshold then list[#list + 1] = { w = w, pct = pct } end
end
table.sort(list, function(a, b) return a.pct > b.pct or (a.pct == b.pct and a.w < b.w) end)

print(("Shared-layer gap report: %d voices, words kept unchanged by >= %d%% of them"):format(voices, threshold))
for i = 1, math.min(top, #list) do print(("  %3d%%  %s"):format(list[i].pct, list[i].w)) end
print(("\n%d gap candidate(s). Add shared Lexicon/engine entries for the meaningful ones, then re-run accentcheck --all."):format(#list))
