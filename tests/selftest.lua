-- Standard per-voice migration self-test. Use this instead of writing a
-- one-off throwaway script for every voice migration.
--
-- Usage:   lua5.1 tests/selftest.lua <voicekey> [extra sentence] [extra sentence] ...
-- Example: lua5.1 tests/selftest.lua mage "I will teleport you across the river."
--
-- What it checks (catches the bug classes found during the V2 migration audit):
--   1. Object-attachment bug: runs every common transitive verb as
--      "I will <verb> you." and flags any output where the pronoun lands
--      directly after a bare noun phrase with no connecting preposition
--      (e.g. "I will bear the burden you." instead of "...for you.").
--   2. Word-sense ambiguity: runs a sentence containing "near the camp" to
--      catch lexicon/verb entries that blindly swap an ambiguous noun
--      (see Lexicon/Gaming.lua's camp/level/focus/kick precedent).
--   3. Any extra sentences passed as CLI args, at both light and heavy.
-- Loads whatever .toc files currently exist on disk, silently skipping any
-- that are missing (useful mid-migration, when sibling agents' files may
-- not exist yet in a shared worktree).

local key = arg[1]
if not key then
  print("usage: lua5.1 tests/selftest.lua <voicekey> [extra sentence] ...")
  os.exit(1)
end

local ns = {}
local frame = { RegisterEvent = function() end, SetScript = function() end }
CreateFrame = function() return frame end
UnitRace = function() return "Undead", "Scourge" end
UnitClass = function() return "Druid", "DRUID" end
UnitSex = function() return 2 end
geterrorhandler = function() return error end
SlashCmdList = {}

local files = {}
for line in io.lines("RPMaxxer.toc") do
  if line:match("%.lua%s*$") and not line:find("Interface\\", 1, true) then
    files[#files + 1] = (line:gsub("\\", "/"):gsub("%s+$", ""))
  end
end
for _, f in ipairs(files) do
  local fn = loadfile(f)
  if fn then fn("RPMaxxer", ns) end
end

local control = loadfile("tests/ControlVoice.lua")
if control then control("RPMaxxer", ns) end

local E = ns.Loom
if not E or not E.Speak then
  print("FAIL: Loom.Speak not found - engine failed to load")
  os.exit(1)
end

local verbs = {
  "heal", "bandage", "protect", "defend", "guard", "rescue", "save", "attack", "shoot", "hit",
  "strike", "follow", "track", "find", "help", "teach", "forgive", "trust", "join", "warn",
  "thank", "greet", "meet", "carry", "lead", "call", "watch", "chase", "catch", "free",
  "cure", "bless", "curse", "love", "hate",
}

local problems = 0

for _, v in ipairs(verbs) do
  for _, level in ipairs({ "light", "heavy" }) do
    local ok, out = pcall(E.Speak, key, level, "I will " .. v .. " you.", 255, { ic = true })
    if not ok then
      print(string.format("ERROR  [%s] %-10s: %s", level, v, tostring(out)))
      problems = problems + 1
    else
      local lower = out:lower()
      if lower:match("the [%a]+ you[%.%!%?]?$") or lower:match(" a [%a]+ you[%.%!%?]?$") then
        print(string.format("SUSPECT [%s] %-10s: I will %s you. -> %s", level, v, v, out))
        problems = problems + 1
      end
    end
  end
end

for _, level in ipairs({ "light", "heavy" }) do
  local ok, out = pcall(E.Speak, key, level, "I need to find a healer near the camp.", 255, { ic = true })
  if ok then
    print(string.format("[%s] camp check: %s", level, out))
  else
    print(string.format("ERROR  [%s] camp check: %s", level, tostring(out)))
    problems = problems + 1
  end
end

-- extra sentences run at every level the voice declares (Undead has five), not just light/heavy
local extraLevels = (ns.voices and ns.voices[key] and ns.voices[key].levels) or { "light", "heavy" }
for i = 2, #arg do
  for _, level in ipairs(extraLevels) do
    local ok, out = pcall(E.Speak, key, level, arg[i], 255, { ic = true })
    if ok then
      print(string.format("[%s] extra: %s", level, out))
    else
      print(string.format("ERROR  [%s] extra: %s", level, tostring(out)))
      problems = problems + 1
    end
  end
end

print(string.format("\n%s: %d problem(s) found", key, problems))
os.exit(problems > 0 and 1 or 0)
