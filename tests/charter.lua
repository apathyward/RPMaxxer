-- Create and validate THEME CHARTERS (tests/charters.lua) for tests/accentcheck.lua.
--
--   lua5.1 tests/charter.lua list                 every voice: kind, levels, charter status
--   lua5.1 tests/charter.lua draft <key> [--write] propose a charter for one voice
--   lua5.1 tests/charter.lua check [key ...]      validate charters (all of them by default)
--
-- Why this exists: a charter decides what "on-theme" means, so it must come from the THEME
-- (docs/VOICE_THEMES.md), not from whatever the voice currently outputs. If markers were copied
-- from the output, every voice would pass its own test and the score would mean nothing.
-- Guard rails built in:
--   * draft    only proposes markers that appear BOTH in the voice's output AND in its theme
--              section of docs/VOICE_THEMES.md ("backed"). Output-only words are listed for a
--              human to review, never added automatically.
--   * targets  come from kind defaults (race / class / personality), never from measured coverage.
--              If measured coverage is below the target the report says the VOICE needs work.
--   * forbid   starts from a standard banned list (other voices' signatures, rejected slang),
--              minus anything the theme text itself uses.
--   * draft = true  entries can never rate above GOOD in accentcheck until a human removes the flag
--              after reading the theme and the marker list.
--   * check    catches charters that would mislead: too few markers, markers that never fire,
--              markers shared with several other voices, forbid words the theme uses or the
--              voice's own markers contain, targets that are out of order or unreachable.
--
-- Workflow for a new charter (one pass each; don't skip the human step):
--   1. list    -> pick a voice with status MISSING.
--   2. draft <key>   -> read the theme excerpt and the proposed markers/forbid list.
--   3. Edit by hand: drop markers that are generic words, add theme words the voice SHOULD use
--      but doesn't yet (those become the to-do list), fix the forbid list. Then
--      draft <key> --write  (or paste into tests/charters.lua) and keep draft = true.
--   4. check <key>   -> fix every ERROR; read every WARN.
--   5. accentcheck <key>  -> improve the VOICE (not the charter) until GREAT.
--   6. Remove draft = true only after a human has read the theme, markers and forbid list.
-- Levels: charters always carry target.light and target.heavy. A voice that declares more levels
-- (Undead: apothecary, scourge, lich) gets its own target.<level> and optional level markers
-- lm = { <level> = { patterns } }; accentcheck scores every declared level, draft emits the extra targets.
-- Exit code: 1 if `check` finds an ERROR, otherwise 0.

local cmd, rest = arg[1], {}
local write = false
for i = 2, #arg do
  if arg[i] == "--write" then write = true else rest[#rest + 1] = arg[i] end
end
if not cmd or not ({ list = 1, draft = 1, check = 1 })[cmd] then
  print("usage: lua5.1 tests/charter.lua list | draft <key> [--write] | check [key ...]")
  os.exit(1)
end

local PROFILE = dofile("tests/charters.lua")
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
for w in ([[the and for you your are was were with that this have has had not but can will would could should
  from they them their there then than what when where who how why all any one out off over into onto just
  like more most some such very too also been being does did doing done its it's i'm i'll i've don't can't
  won't didn't isn't aren't let's our ours his her him she we us me my mine yes no]]):gmatch("%S+") do STOP[w] = true end

local DEFAULT_TARGET = {
  race = { light = 20, heavy = 45 },
  class = { light = 15, heavy = 40 },
  personality = { light = 15, heavy = 35 },
}

-- signatures of other voices and slang that users rejected; dropped when the theme itself uses them
local BASE_FORBID = {
  race = { "uwu", "fam", "waaagh", "zug zug", "lok'tar", "mon", "yo" },
  class = { "uwu", "fam", "waaagh", "lok'tar", "mon", "yo" },
  personality = { "waaagh", "lok'tar", "zug zug", "uwu" },
}

local function wd(s) return "%f[%a]" .. s .. "%f[%A]" end
local function tokens(text)
  local t = {}
  for w in text:lower():gmatch("[%a']+") do t[#t + 1] = w end
  return t
end

-- ---- theme text --------------------------------------------------------------------------
local function readFile(p)
  local f = io.open(p, "r")
  if not f then return "" end
  local s = f:read("*a")
  f:close()
  return s
end

local function norm(s)
  if type(s) == "function" then local ok, r = pcall(s) s = ok and r or "" end
  if type(s) ~= "string" then return "" end
  return (s:lower():gsub("%b()", ""):gsub("[^%a]", "")) end

-- section of docs/VOICE_THEMES.md whose heading matches the voice label / key
local function themeSection(key)
  local v = ns.voices[key]
  local want = { norm(key), v and norm(v.label or "") or "" }
  local text, lines, cur, found = readFile("docs/VOICE_THEMES.md"), {}, nil, nil
  for line in text:gmatch("[^\n]*") do
    local h = line:match("^##%s+(.-)%s*$")
    if h then
      local nh = norm(h)
      cur = nil
      for _, w in ipairs(want) do
        if w ~= "" and (nh == w or nh:find("^" .. w)) then cur = true found = h end
      end
      if cur then lines = {} end
    elseif line:match("^#%s") then
      if cur then break end
    elseif cur then lines[#lines + 1] = line end
  end
  if found then return found, table.concat(lines, "\n") end
  return nil, ""
end

-- ---- output mining -----------------------------------------------------------------------
local function speak(key, level, s)
  local ok, out = pcall(E.Speak, key, level, s, 255, { ic = true })
  return ok and type(out) == "string" and out or s
end

-- words a voice adds (not in the input) across the corpus: word -> number of outputs
local function addedWords(key, level, runs)
  local counts, outs = {}, 0
  for _, s in ipairs(CORPUS) do
    local have = {}
    for w in s:lower():gmatch("[%a']+") do have[w] = true end
    for _ = 1, runs do
      outs = outs + 1
      local seen = {}
      for w in speak(key, level, s):lower():gmatch("[%a']+") do
        if #w > 2 and not have[w] and not STOP[w] and not seen[w] then
          seen[w] = true
          counts[w] = (counts[w] or 0) + 1
        end
      end
    end
  end
  return counts, outs
end

-- shared markers plus this level's own (prof.lm[level]), for voices with extra levels
local function markersFor(prof, level)
  local out = {}
  for _, m in ipairs(prof.m or {}) do out[#out + 1] = m end
  for _, m in ipairs(prof.lm and prof.lm[level] or {}) do out[#out + 1] = m end
  return out
end

local function coverage(key, level, prof, runs)
  local hit, outs = 0, 0
  for _, s in ipairs(CORPUS) do
    for _ = 1, runs do
      outs = outs + 1
      local low = speak(key, level, s):lower()
      for _, m in ipairs(markersFor(prof, level)) do
        local ok, f = pcall(string.find, low, m)
        if ok and f then hit = hit + 1 break end
      end
    end
  end
  return outs > 0 and math.floor(hit * 100 / outs) or 0
end

local function backed(word, themeTokens)
  if themeTokens[word] then return true end
  if #word >= 5 then
    local stem = word:sub(1, 5)
    for t in pairs(themeTokens) do if #t >= 5 and t:sub(1, 5) == stem then return true end end
  end
  return false
end

local function levelsOf(key)
  local v = ns.voices[key]
  local out = {}
  for _, l in ipairs(v and v.levels or {}) do out[#out + 1] = type(l) == "table" and l.id or l end
  return out
end

local function hasLevel(key, id)
  for _, l in ipairs(levelsOf(key)) do if l == id then return true end end
  return false
end

local function kindOf(key)
  local p = PROFILE[key]
  if p and p.kind then return p.kind end
  local v = ns.voices[key]
  return v and v.kind or "race"
end

-- ---- list --------------------------------------------------------------------------------
if cmd == "list" then
  local missing = 0
  print(string.format("%-16s %-12s %-26s %s", "voice", "kind", "levels", "charter"))
  for _, key in ipairs(ns.voiceOrder) do
    local v = ns.voices[key]
    local p = PROFILE[key]
    local status = p and (p.draft and "DRAFT (capped at GOOD)" or (p.reviewed and ("reviewed " .. p.reviewed) or "UNREVIEWED")) or "MISSING"
    if not p then missing = missing + 1 end
    local sec = themeSection(key)
    print(string.format("%-16s %-12s %-26s %s%s", key, v.kind or "race", table.concat(levelsOf(key), ","), status,
      sec and "" or "   [no section in VOICE_THEMES.md]"))
  end
  print(string.format("\n%d voice(s) without a charter.", missing))
  os.exit(0)
end

-- ---- draft -------------------------------------------------------------------------------
if cmd == "draft" then
  local key = rest[1]
  if not key or not ns.voices[key] then print("unknown voice key: " .. tostring(key)) os.exit(1) end
  local kind = kindOf(key)
  local target = DEFAULT_TARGET[kind]
  if not target then
    print("kind '" .. kind .. "' (forms) has no levels to score; charters are for race/class/personality voices")
    os.exit(1)
  end
  local heading, theme = themeSection(key)
  if not heading then print("no section for '" .. key .. "' in docs/VOICE_THEMES.md: write the theme there first") os.exit(1) end
  local themeTokens = {}
  for _, w in ipairs(tokens(theme)) do themeTokens[w] = true end
  local speech = theme:match("%*%*Speech:%*%*%s*(.-)\n%s*\n") or theme:match("%*%*Speech:%*%*%s*(.-)%*%*") or theme
  speech = (speech:gsub("%s+", " "):gsub("^ ", ""):sub(1, 220))

  -- distinctiveness: how many other voices also add each word
  local usedBy = {}
  for _, other in ipairs(ns.voiceOrder) do
    if other ~= key then
      local c = addedWords(other, hasLevel(other, "heavy") and "heavy" or levelsOf(other)[#levelsOf(other)] or "light", 1)
      for w in pairs(c) do usedBy[w] = (usedBy[w] or 0) + 1 end
    end
  end
  local others = #ns.voiceOrder - 1

  local bestLevel = hasLevel(key, "heavy") and "heavy" or levelsOf(key)[#levelsOf(key)]
  local counts, outs = addedWords(key, bestLevel, 2)
  local cand = {}
  for w, n in pairs(counts) do
    local share = (usedBy[w] or 0) / others
    if n >= 2 and share <= 0.25 then cand[#cand + 1] = { w = w, n = n, score = n * (1 - share), ok = backed(w, themeTokens) } end
  end
  table.sort(cand, function(a, b) return a.score > b.score or (a.score == b.score and a.w < b.w) end)
  local markers, review = {}, {}
  for _, c in ipairs(cand) do
    if c.ok and #markers < 14 then markers[#markers + 1] = c.w
    elseif not c.ok and #review < 12 then review[#review + 1] = c.w .. "(" .. c.n .. ")" end
  end

  local forbid = {}
  for _, f in ipairs(BASE_FORBID[kind]) do
    local bare = f:gsub("[^%a']", "")
    if not themeTokens[bare] and not themeTokens[f] then forbid[#forbid + 1] = f end
  end

  print(("== draft charter for '%s' (%s, section '%s')"):format(key, kind, heading))
  print("theme says: " .. speech)
  print(("measured on the %s level over %d outputs; backed candidates need the word to occur in the theme text\n"):format(bestLevel, outs))
  local function q(list, wrap)
    local t = {}
    for _, m in ipairs(list) do t[#t + 1] = (wrap and m:match("^%a+$")) and ('wd"' .. m .. '"') or ('"' .. m .. '"') end
    return table.concat(t, ", ")
  end
  local extra = ""
  for _, l in ipairs(levelsOf(key)) do
    if l ~= "light" and l ~= "heavy" then extra = extra .. string.format(", %s = %d", l, target.heavy) end
  end
  local snippet = string.format('  %s = { theme = %q, kind = %q, draft = true,\n    target = { light = %d, heavy = %d%s },\n    m = { %s },\n    forbid = { %s } },',
    key, speech, kind, target.light, target.heavy, extra, q(markers, false), q(forbid, true))
  print(snippet)
  print()
  if #markers < 6 then
    print("WARN only " .. #markers .. " backed marker(s): the voice barely uses its own theme words. Add theme vocabulary to the VOICE first (or list")
    print("     the theme words by hand below), then re-run. Do not relax the charter to match the output.")
  end
  if #review > 0 then print("REVIEW output words NOT in the theme text (add to the theme doc first if they are right): " .. table.concat(review, " ")) end
  print("HUMAN STEP: read the theme, prune generic markers, add theme words the voice should use, then keep draft = true until approved.")

  if write then
    local src = readFile("tests/charters.lua")
    if PROFILE[key] then print("charter for '" .. key .. "' already exists; edit tests/charters.lua by hand") os.exit(1) end
    local a, b = src:find("\n}\n\nreturn PROFILE", 1, true)
    if not a then print("cannot find the end of the PROFILE table in tests/charters.lua") os.exit(1) end
    local f = io.open("tests/charters.lua", "w")
    f:write(src:sub(1, a - 1), "\n", snippet, src:sub(a))
    f:close()
    print("written to tests/charters.lua (draft = true)")
  end
  os.exit(0)
end

-- ---- check -------------------------------------------------------------------------------
local keys = rest
if #keys == 0 then
  for k in pairs(PROFILE) do keys[#keys + 1] = k end
  table.sort(keys)
end

local errors, warns = 0, 0
local function err(key, msg) errors = errors + 1 print(("ERROR %-11s %s"):format(key, msg)) end
local function warn(key, msg) warns = warns + 1 print(("WARN  %-11s %s"):format(key, msg)) end

-- Markers that were already shared before the duplicate check existed (3.1.1). Do not add to this list
-- for a new marker: give the voice its own word instead.
local function plain(m) return (m:gsub("%%f%[%%a%]", ""):gsub("%%f%[%%A%]", ""):gsub("%%", "")) end
local SHARED_OK = {}
for w in ([[ancestors ancient arduous beast behold blessed cache circle claw coin crypt da dat data dey dis duty earth
  fall%sin folk friend glad glory grace grand grotto grove hideout honey honor hunt indeed kin light lovely lumber mender
  moon no%scap pack perilous precise prepared prime primed quiet shadow shall sky spirit spooked stash steel
  this%sevening tide um war wild wind ya]]):gmatch("%S+") do SHARED_OK[(w:gsub("%%s", " "))] = true end

-- markers shared by several charters
local markerOwners = {}
for k, p in pairs(PROFILE) do
  for _, m in ipairs(p.m or {}) do local pm = plain(m) markerOwners[pm] = markerOwners[pm] or {} table.insert(markerOwners[pm], k) end
end

for _, key in ipairs(keys) do
  local p = PROFILE[key]
  if not p then err(key, "no charter in tests/charters.lua")
  elseif not ns.voices[key] then err(key, "charter for a voice that is not registered")
  else
    local kind = kindOf(key)
    local _, theme = themeSection(key)
    local themeTokens = {}
    for _, w in ipairs(tokens(theme)) do themeTokens[w] = true end
    if not p.theme or #p.theme < 25 then err(key, "theme sentence missing or too short") end
    if theme == "" then warn(key, "no section in docs/VOICE_THEMES.md: the charter has nothing to be checked against") end
    if not p.target or not p.target.light or (hasLevel(key, "heavy") and not p.target.heavy) then err(key, "target.light/heavy missing")
    else
      if p.target.heavy and p.target.heavy < p.target.light then err(key, "heavy target is below the light target") end
      if (p.target.heavy or 0) > 90 or p.target.light < 5 then warn(key, "target outside 5..90 looks unrealistic") end
      -- every other level the voice declares (e.g. Undead apothecary/scourge/lich) needs its own target; a target for a level the voice lacks is an error
      local declared = {}
      for _, l in ipairs(levelsOf(key)) do declared[l] = true end
      for lvl, v in pairs(p.target) do
        if not declared[lvl] then err(key, "target for level '" .. lvl .. "' but the voice declares no such level")
        elseif type(v) ~= "number" or v < 5 or v > 90 then err(key, "target." .. lvl .. " must be a number in 5..90") end
      end
      for l in pairs(declared) do
        if l ~= "light" and l ~= "heavy" and not p.target[l] then warn(key, "level '" .. l .. "' has no target: it is not scored for coverage (add target." .. l .. ")") end
      end
    end
    if not p.m or #p.m < 6 then err(key, "needs at least 6 markers (has " .. (p.m and #p.m or 0) .. ")") end
    if not p.forbid or #p.forbid < 1 then err(key, "needs at least one forbid entry") end
    if not p.reviewed then warn(key, "UNREVIEWED: a human must add reviewed = \"name YYYY-MM-DD\" after reading the theme, markers and forbid list and running tests/readthrough.lua") end
    if p.draft then warn(key, "DRAFT: capped at GOOD in accentcheck until a human removes draft = true") end

    -- patterns compile, shared markers, theme backing
    local backedN = 0
    for _, m in ipairs(p.m or {}) do
      if not pcall(string.find, "x", m) then err(key, "marker is not a valid Lua pattern: " .. m) end
      local owners = markerOwners[plain(m)]
      if owners then
        local others = {}
        for _, o in ipairs(owners) do if o ~= key then others[#others + 1] = o end end
        if #others > 0 and not SHARED_OK[plain(m)] then
          err(key, ("marker '%s' is also in %s: every voice needs its own in-theme words (pick a different word, or list it in SHARED_OK only if it is genuinely shared dialect)"):format(m, table.concat(others, ", ")))
        end
      end
      local bare = m:gsub("%%f%[%%a%]", ""):gsub("%%f%[%%A%]", ""):gsub("%%", ""):lower()
      local all = true
      for w in bare:gmatch("[%a']+") do if not backed(w, themeTokens) then all = false end end
      if all then backedN = backedN + 1 end
    end
    if theme ~= "" and p.m and #p.m > 0 and backedN / #p.m < 0.25 then
      warn(key, ("only %d of %d markers are backed by the theme text: check the charter matches docs/VOICE_THEMES.md"):format(backedN, #p.m))
    end
    -- level-specific markers
    for lvl, list in pairs(p.lm or {}) do
      if not hasLevel(key, lvl) then err(key, "lm (level markers) for undeclared level '" .. lvl .. "'")
      else
        for _, m in ipairs(list) do
          if not pcall(string.find, "x", m) then err(key, "level marker is not a valid Lua pattern: " .. m) end
        end
      end
    end
    -- forbid sanity
    for _, f in ipairs(p.forbid or {}) do
      local bare = f:gsub("%%f%[%%a%]", ""):gsub("%%f%[%%A%]", ""):lower()
      if themeTokens[bare] then warn(key, "forbidden word '" .. bare .. "' appears in the voice's own theme text") end
      for _, m in ipairs(p.m or {}) do
        local ok, hit = pcall(string.find, bare, m)
        if ok and hit then err(key, ("forbid '%s' is matched by own marker '%s'"):format(bare, m)) end
      end
    end
    -- reachability: do the markers fire at all, and do they meet the target?
    if ns.voices[key] and p.m and #p.m > 0 and p.target then
      local dead, fired = {}, {}
      for _, level in ipairs(levelsOf(key)) do
        if p.target[level] then
          local cov = coverage(key, level, p, 2)
          if cov < p.target[level] then warn(key, ("%s coverage is %d%%, target %d%%: the VOICE needs more themed vocabulary (do not lower the target)"):format(level, cov, p.target[level])) end
        end
      end
      for _, m in ipairs(p.m) do
        local hit = false
        for _, level in ipairs(levelsOf(key)) do
          for _, s in ipairs(CORPUS) do
            local ok, f = pcall(string.find, speak(key, level, s):lower(), m)
            if ok and f then hit = true break end
          end
          if hit then break end
        end
        if not hit then dead[#dead + 1] = m end
      end
      if #dead > 0 then warn(key, #dead .. " marker(s) never fire on the corpus: " .. table.concat(dead, " | ")) end
    end
  end
end

print(string.format("\n%d charter(s) checked: %d error(s), %d warning(s).", #keys, errors, warns))
if errors > 0 then print("Fix every ERROR: a broken charter makes accentcheck scores meaningless.") end
os.exit(errors > 0 and 1 or 0)
