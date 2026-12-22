-- Standard per-voice full-vocabulary shape checker. Use this instead of writing a one-off
-- throwaway script during a thematic/fluency audit or a migration - it is the one tool for the
-- job, kept here so every agent runs the same checks the same way.
--
-- Usage:   lua5.1 tests/shapecheck.lua <voicekey> [--flag-only] [--level light|heavy]
-- Example: lua5.1 tests/shapecheck.lua troll
--          lua5.1 tests/shapecheck.lua troll --flag-only   (just the suspected bugs, no transcript)
--
-- What it does: for a V2 (ns.RegisterVoiceV2) voice, introspects its own blueprint for the real,
-- currently-registered list of verb roots (no hand-maintained sample list to go stale) and runs
-- every root through three shapes, at every level the voice declares:
--   bare      "I will <root>."                       (no object at all)
--   pronoun   "I will <root> you."                   (pronoun object)
--   full noun "I will <root> the wounded soldier."   (full noun-phrase object)
-- Printing every line lets a human or agent *eyeball* flavor/fluency quality voice-by-voice, the
-- same pass that found the Orc/Paladin/Priest/etc. thematic issues; the auto-flags below catch
-- the specific grammar bug classes already found in this codebase so they don't need rediscovering
-- by hand every time:
--   1. Dangling trailing preposition on the bare shape ("I will hold the line for.") - the exact
--      bug the `obj=true` + TRAILING_PREPOSITIONS engine fix addresses (see Loom/context.md).
--   2. Object landing directly after a bare noun phrase with no connecting preposition on the
--      pronoun shape ("I will bear the burden you." instead of "...for you.").
--   3. A doubled word anywhere in the output ("the the", "to to", "will will", ...).
-- A legacy (non-V2) voice has no blueprint to introspect; the script falls back to a small
-- generic transitive-verb sample list so it still runs, but flags that it did so.
--
-- Loads whatever .toc-listed files currently exist on disk, silently skipping any that are
-- missing (useful mid-migration, when a sibling agent's file may not exist yet in a shared
-- worktree).

local key, flagOnly, onlyLevel
for i = 1, #arg do
  if arg[i] == "--flag-only" then flagOnly = true
  elseif arg[i] == "--level" then onlyLevel = arg[i + 1]
  elseif arg[i - 1] ~= "--level" and not key then key = arg[i] end
end
if not key then
  print("usage: lua5.1 tests/shapecheck.lua <voicekey> [--flag-only] [--level light|heavy]")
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

-- Capture every V2 blueprint as it registers, keyed by voice id, so we can read its real
-- semantics.verbs list after loading - without changing any production registration code.
local blueprints = {}
for _, f in ipairs(files) do
  local fn = loadfile(f)
  if fn then
    if f == "Loom/Pipeline.lua" then
      fn("RPMaxxer", ns)
      local realRegister = ns.RegisterVoiceV2
      ns.RegisterVoiceV2 = function(bp)
        blueprints[bp.meta.id] = bp
        return realRegister(bp)
      end
    else
      fn("RPMaxxer", ns)
    end
  end
end

local E = ns.Loom
if not E or not E.Speak then
  print("FAIL: Loom.Speak not found - engine failed to load")
  os.exit(1)
end

local bp = blueprints[key]
local roots, rootSource = {}, "blueprint (semantics.verbs)"
if bp then
  local seen = {}
  for _, entry in ipairs((bp.semantics or {}).verbs or {}) do
    if entry.root and not seen[entry.root] then
      seen[entry.root] = true
      roots[#roots + 1] = entry.root
    end
  end
else
  rootSource = "generic fallback list (no V2 blueprint found for this key - legacy voice?)"
  roots = {
    "heal", "bandage", "protect", "defend", "guard", "rescue", "save", "attack", "shoot", "hit",
    "strike", "follow", "track", "find", "help", "teach", "forgive", "trust", "join", "warn",
    "thank", "greet", "meet", "carry", "lead", "call", "watch", "chase", "catch", "free",
  }
end

local levels = {}
if onlyLevel then
  levels = { onlyLevel }
elseif bp then
  for _, id in ipairs(bp.meta.levelOrder or {}) do levels[#levels + 1] = id end
  if #levels == 0 then for id in pairs(bp.meta.levels or {}) do levels[#levels + 1] = id end end
  table.sort(levels)
else
  levels = { "light", "heavy" }
end
if #levels == 0 then levels = { "light" } end

local TRAILING_PREPOSITIONS = {
  to = true, ["for"] = true, on = true, upon = true, unto = true, into = true,
  at = true, with = true, toward = true, towards = true, against = true, of = true,
}

local problems = 0

local function flag(level, shape, root, out, reason)
  problems = problems + 1
  print(string.format("SUSPECT [%s] %-6s %-14s: %s  <- %s", level, shape, root, out, reason))
end

local function checkDoubled(out)
  local prev
  for w in out:lower():gmatch("%a+") do
    if w == prev then return w end
    prev = w
  end
  return nil
end

-- Intransitive (or idiom-only) verbs: "I will fly you." is not real input, so a voice's idiom
-- ("take to the air") followed by a pronoun is not a bug and the pronoun shape is not flagged.
local INTRANSITIVE = {}
for w in ([[fly pray guess complain die laugh decide win swim continue wave wander wait try surrender
  sing roam return retreat meditate lie kneel hurry hide explode escape dismount disagree cook atone
  arrive apologize agree go tan spread mark parry]]):gmatch("%a+") do INTRANSITIVE[w] = true end
-- Phrasal verbs whose particle is not a dangling preposition ("press on").
local PARTICLE_OK = { ["press on"] = true, ["carry on"] = true, ["go on"] = true, ["move on"] = true, ["hold on"] = true }

print(string.format("%s: %d verb root(s) from %s, level(s): %s\n", key, #roots, rootSource, table.concat(levels, ", ")))

for _, root in ipairs(roots) do
  for _, level in ipairs(levels) do
    local shapes = {
      { name = "bare", text = "I will " .. root .. "." },
      { name = "pron", text = "I will " .. root .. " you." },
      { name = "full", text = "I will " .. root .. " the wounded soldier." },
    }
    for _, shape in ipairs(shapes) do
      local ok, out = pcall(E.Speak, key, level, shape.text, 255, { ic = true })
      if not ok then
        flag(level, shape.name, root, shape.text, "ERROR: " .. tostring(out))
      else
        if not flagOnly then
          print(string.format("[%s] %-6s %-14s: %s", level, shape.name, root, out))
        end
        local lower = out:lower()
        local dup = checkDoubled(out)
        if shape.name == "bare" then
          local last = lower:match("(%a+)%s*[%.%!%?]*%s*$")
          local lastTwo = lower:match("(%a+%s+%a+)%s*[%.%!%?]*%s*$")
          if last and TRAILING_PREPOSITIONS[last] and not PARTICLE_OK[lastTwo or ""] then
            flag(level, shape.name, root, out, "dangling trailing preposition")
          end
        elseif shape.name == "pron" and not INTRANSITIVE[root] then
          if lower:match("the [%a]+ you[%.%!%?]?%s*$") or lower:match(" a [%a]+ you[%.%!%?]?%s*$") then
            flag(level, shape.name, root, out, "object after bare noun, no connecting preposition")
          end
        end
        if dup then
          flag(level, shape.name, root, out, "doubled word: " .. dup)
        end
      end
    end
  end
end

print(string.format("\n%s: %d problem(s) found", key, problems))
os.exit(problems > 0 and 1 or 0)
