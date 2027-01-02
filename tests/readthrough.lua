-- Fixed read-through sample per voice: the human/AI quality signal the scripted checks cannot give.
--
--   lua5.1 tests/readthrough.lua <key> [key ...] [--n=8]
--
-- Prints the same evenly spaced corpus sentences (deterministic seed) at every level, so a reviewer
-- can judge whether lines READ well, keep their meaning, and sound like the theme. Record the result
-- in the charter's `reviewed` field (docs/PROCESS.md, step 5). Read-only.

local keys, n = {}, 8
for _, a in ipairs(arg) do
  if a:match("^%-%-n=%d+$") then n = tonumber(a:match("%d+")) else keys[#keys + 1] = a end
end
if #keys == 0 then print("usage: lua5.1 tests/readthrough.lua <key> [key ...] [--n=8]") os.exit(1) end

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

local step = math.max(1, math.floor(#CORPUS / n))
for _, key in ipairs(keys) do
  local v = ns.voices[key]
  if not v then print("unknown voice: " .. key) else
    local levels = {}
    for _, l in ipairs(v.levels or {}) do levels[#levels + 1] = type(l) == "table" and l.id or l end
    if #levels == 0 then levels = { "light" } end
    print("== " .. key)
    for _, level in ipairs(levels) do
      math.randomseed(11)
      print("  [" .. level .. "]")
      for i = 1, #CORPUS, step do
        local s = CORPUS[i]
        local ok, out = pcall(E.Speak, key, level, s, 255, { ic = true })
        print("    in:  " .. s)
        print("    out: " .. (ok and tostring(out) or "ERROR"))
      end
    end
  end
end
