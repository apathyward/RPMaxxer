-- Guided quality loop for accented / themed voices (Orc, Troll, Dwarf, Undead, Gangster, Tauren,
-- class voices, ...). It scores a voice against its THEME CHARTER, says what to change and where,
-- and keeps a pass history so a run of edits cannot quietly drag a voice off-theme.
--
-- How to use it (one pass = run -> read -> at most 2 edits -> run again):
--   1. Run:     lua5.1 tests/accentcheck.lua <key> [--show]
--   2. Read the verdict (GREAT / GOOD / NEEDS WORK), score and the ACTIONS list.
--   3. Fix broken outputs first (hard flags), then at most two soft notes, then re-run.
--   4. NEEDS WORK = a PAUSE. Stop editing. Re-read the charter printed in the report and
--      Voices/context.md ("Known engine pitfalls"), restate the goal, name the gap, pick the
--      smallest change, predict which metric moves, and only then edit.
--
-- Guard rails (the script must never push a voice away from its design)
--   * Targets come from the charter (PROFILE), not from the last output. Raising coverage is
--     only credited through the voice's own markers, and one marker can't carry the score
--     (diversity check), so "add 'da' everywhere" does not pay off.
--   * off-theme  : forbidden words (other voices' signatures, banned slang) are a hard failure.
--   * drift      : the first run records a baseline of the voice's own-marker share. A drop of
--                  more than 15 points from that baseline is flagged as DRIFT; the fix is to
--                  revert, not to compensate. Use --rebase only for a human-approved redesign.
--   * regression : a pass scoring more than 4 points below the previous pass, or with more hard
--                  flags, is a REGRESSION: revert the last change before trying anything else.
--   * stall      : after 3 passes without reaching GOOD the run demands a goal re-evaluation
--                  (and escalation to the user) instead of more tweaking.
--   * bounded    : every action names the file and rule to use; never edit more than two
--                  things per pass, and never change a voice's stated theme to please a metric.
--   * unrated    : voices without a charter are capped at GOOD; add a PROFILE entry first.
--
-- Checks
--   artefacts   doubled words, stacked articles, "for to", "too a", dangling prepositions,
--               spacing/punctuation, lowercase start, empty output
--   integrity   numbers and item links survive; size bloat
--   meaning     negations ("not", "don't", "never", ...) and questions survive; no padding
--               phrases; no sentence-count blow-up; swaps stay narrow (few content words lost)
--   theme       forbidden (off-theme) markers, own-marker coverage per level, marker diversity,
--               heavy is more intense than light, light leaves little untouched
--   variety     a single added word in over 30% of outputs reads as a tic
--
-- Usage:   lua5.1 tests/accentcheck.lua [voicekey ...] [--show] [--runs=N] [--strict]
--                                       [--rebase] [--no-state] [--reset]
-- No keys = the default accented set; --all = every voice that has a charter (tests/charters.lua). --show prints every output. --no-state skips history,
-- --reset deletes it. Exit code: 1 hard flag / off-theme / drift / regression (or any soft note
-- with --strict), 2 NEEDS WORK only, 0 otherwise.

local trendLabel
local keys, show, runs, strict, rebase, nostate, reset, all = {}, false, 3, false, false, false, false, false
for _, a in ipairs(arg) do
  if a == "--show" then show = true
  elseif a == "--strict" then strict = true
  elseif a == "--rebase" then rebase = true
  elseif a == "--no-state" then nostate = true
  elseif a:find("^%-%-trend=") then trendLabel = a:sub(9)
  elseif a == "--reset" then reset = true
  elseif a == "--all" then all = true
  elseif a:match("^%-%-runs=%d+$") then runs = tonumber(a:match("%d+"))
  else keys[#keys + 1] = a end
end

local STATE_FILE = "tests/.accentcheck-state"
if reset then os.remove(STATE_FILE) print("history cleared") os.exit(0) end

local ACCENTED = { "orc", "troll", "dwarf", "undead", "gangster", "cutesy", "gnome", "tauren" }

local function wd(s) return "%f[%a]" .. s .. "%f[%A]" end

-- THEME CHARTERS. theme = what the voice is; m = its own markers (any hit = accented);
-- target = minimum marker coverage % per level; forbid = words that must never appear because
-- they belong to another voice or to slang the user rejected.
local PROFILE = dofile("tests/charters.lua")
if all then
  keys = {}
  for k in pairs(PROFILE) do keys[#keys + 1] = k end
  table.sort(keys)
end
if #keys == 0 then keys = ACCENTED end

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
if not (E and E.Speak) then print("FAIL: engine did not load") os.exit(1) end

-- intentional reduplications (greetings, catchphrases, baby talk)
local REDUP = { had = true, that = true, no = true, aye = true, hi = true, yo = true, hai = true, bye = true, hello = true, zug = true, work = true, ha = true, yes = true, very = true, so = true, hey = true, sorry = true, welcome = true, bai = true }
local PREPS = { "to", "of", "for", "with", "at", "by", "in", "from", "the", "a", "an", "and", "but", "or" }
-- padding phrases the verb rule forbids (a voice verb is a synonym or short idiom, never padding)
local PADDING = { "partake of", "come to know", "make use of", "bring about" }
local NEG_OUT = { "not", "n't", "never", "nae", "nay", "naw", "nah", "nuttin", "nothin", "n'", "without", "none", "nobody", "nowhere", "cannot", "can't", "don't", "no " }
local STOP = { that = true, this = true, with = true, have = true, from = true, they = true, will = true, your = true, what = true, were = true, been = true, just = true, there = true, them = true, ["then"] = true, than = true, into = true, some = true, when = true, here = true, about = true, would = true, could = true, should = true }

local function has(str, list)
  local low = str:lower()
  for _, p in ipairs(list) do
    if low:find(p, 1, true) then return p end
  end
end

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
    if last == p and not out:find("[%?%!]%s*$") and not out:lower():find("i'?m in%W*$") and not inp:lower():find(p .. "[%p%s]*$") then return "ends on '" .. p .. "'" end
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

-- meaning must survive the accent
local function meaning(inp, out)
  local flat = inp:gsub("|H.-|h.-|h", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
  local negated = flat:lower():find("n't") or flat:lower():find(wd"not") or flat:lower():find(wd"never") or flat:lower():find(wd"cannot")
    or flat:lower():find(wd"nobody") or flat:lower():find(wd"nothing") or flat:lower():find(wd"without")
  if negated and not has(out, NEG_OUT) and not out:lower():find(wd"no") and not out:lower():find("nobear") and not out:lower():find("nevah") then return "negation lost" end
  if inp:find("%?%s*$") and not out:find("%?") then return "question lost its '?'" end
  local p = has(out, PADDING)
  if p then return "padding phrase '" .. p .. "'" end
  local _, so = out:gsub("[%.!%?]+", "")
  local _, si = inp:gsub("[%.!%?]+", "")
  if #inp >= 8 and so > si + 2 then return "sentence-count blow-up (" .. so .. " vs " .. si .. "): stacked flavour lines" end
  return nil
end

local function offTheme(out, prof)
  if not prof then return nil end
  local low = out:gsub("|H.-|h.-|h", ""):lower()
  for _, f in ipairs(prof.forbid or {}) do
    -- plain alphabetic words match whole words only ("aye" must not hit "played")
    local pat = f:match("^%a+$") and wd(f) or f
    if low:find(pat) then return "off-theme word '" .. (f:gsub("%%f%[%%a%]", ""):gsub("%%f%[%%A%]", "")) .. "'" end
  end
end

-- share of input content words that no longer appear: high means blanket swapping
local function swapShare(inp, out)
  local low = out:lower()
  local total, lost = 0, 0
  for w in inp:gsub("|H.-|h.-|h", ""):lower():gmatch("%a%a%a%a+") do
    if not STOP[w] then
      total = total + 1
      if not low:find(w, 1, true) then lost = lost + 1 end
    end
  end
  return total, lost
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

-- pass history: key|pass|score|hard|baseLight|baseHeavy
local state = {}
if not nostate then
  local f = io.open(STATE_FILE, "r")
  if f then
    for l in f:lines() do
      local k, p, sc, h, bl, bh = l:match("^(%S+)|(%d+)|(%-?%d+)|(%d+)|(%d+)|(%d+)$")
      if k then state[k] = { pass = tonumber(p), score = tonumber(sc), hard = tonumber(h), bl = tonumber(bl), bh = tonumber(bh) } end
    end
    f:close()
  end
end

local function titleCase(k) return (k:gsub("^%l", string.upper)) end

local hard_flags, soft_flags, guard_trips = 0, 0, 0
local summary = {}

for _, key in ipairs(keys) do
  local prof = PROFILE[key]
  print("=== " .. key)
  local per = {}
  local hard, off, added, totalOuts = 0, 0, {}, 0
  local hits, hitTotal, markerSum = {}, 0, { light = 0, heavy = 0 }
  local newWords = { light = 0, heavy = 0 }
  -- light and heavy always; any further level the voice declares (Undead: apothecary, scourge, lich) is scored too
  local levelList = { "light", "heavy" }
  do
    local decl = ns.voices and ns.voices[key] and ns.voices[key].levels
    for _, l in ipairs(decl or {}) do
      local id = type(l) == "table" and l.id or l
      if id ~= "light" and id ~= "heavy" then
        levelList[#levelList + 1] = id
        markerSum[id], newWords[id] = 0, 0
      end
    end
  end
  local swapT, swapL = 0, 0
  for _, level in ipairs(levelList) do
    local s = { outs = 0, accented = 0, changed = 0 }
    per[level] = s
    for _, sentence in ipairs(CORPUS) do
      for _ = 1, runs do
        local ok, out = pcall(E.Speak, key, level, sentence, 255, { ic = true })
        if ok and type(out) == "string" then
          s.outs, totalOuts = s.outs + 1, totalOuts + 1
          if out ~= sentence then s.changed = s.changed + 1 end
          local why = artefact(out, sentence) or integrity(sentence, out) or meaning(sentence, out)
          local theme = offTheme(out, prof)
          if theme then off = off + 1 end
          if prof then
            local low, any = out:lower(), false
            local ml = prof.m
            if prof.lm and prof.lm[level] then
              ml = {}
              for _, m in ipairs(prof.m) do ml[#ml + 1] = m end
              for _, m in ipairs(prof.lm[level]) do ml[#ml + 1] = m end
            end
            for _, m in ipairs(ml) do
              if low:find(m) then
                markerSum[level] = markerSum[level] + 1
                if level == "heavy" then hits[m] = (hits[m] or 0) + 1 hitTotal = hitTotal + 1 end
                any = true
              end
            end
            if any then s.accented = s.accented + 1 end
          end
          if level == "light" then
            local t, l = swapShare(sentence, out)
            swapT, swapL = swapT + t, swapL + l
          end
          addedWords(sentence, out, added)
          do
            local have = {}
            for w in sentence:lower():gmatch("[%a']+") do have[w] = true end
            for w in out:lower():gmatch("[%a']+") do if not have[w] then newWords[level] = newWords[level] + 1 end end
          end
          if why or theme then
            if why then hard = hard + 1 end
            print(string.format("FLAG [%s/%s] %s\n      in:  %s\n      out: %s", key, level, why or theme, sentence, out))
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

  local function pct(s) return s.outs > 0 and math.floor(s.accented * 100 / s.outs) or 0 end
  local covL, covH = pct(per.light), pct(per.heavy)

  -- soft findings: { text, penalty, action }
  local notes = {}
  local function note(text, penalty, action) notes[#notes + 1] = { text = text, pen = penalty, act = action } end
  local file = "Voices/" .. titleCase(key) .. "V3.lua"

  if prof then
    for _, level in ipairs(levelList) do
      local c = pct(per[level])
      if prof.target[level] and per[level].outs > 0 and c < prof.target[level] then
        note(string.format("%s accent coverage %d%% is below the %d%% target", level, c, prof.target[level]),
          math.min(20, (prof.target[level] - c) * 0.8),
          string.format("%s: add in-theme vocabulary/phonology rules (intent or phonology table) for %s; per-message rules move coverage, random flavour lines barely do", file, level))
      end
    end
    if hitTotal >= 12 then
      local topM, topN = nil, 0
      for m, n in pairs(hits) do if n > topN then topM, topN = m, n end end
      if topN / hitTotal > 0.55 then
        note(string.format("one marker ('%s') supplies %d%% of heavy accent hits", (topM:gsub("%%f%[%%a%]", ""):gsub("%%f%[%%A%]", "")), math.floor(topN * 100 / hitTotal)), 6,
          file .. ": broaden the accent with other in-theme markers instead of leaning on one word")
      end
    end
    local declared = ns.voices and ns.voices[key] and ns.voices[key].levels
    local hasHeavy = false
    for _, l in ipairs(declared or { "heavy" }) do if l == "heavy" or (type(l) == "table" and l.id == "heavy") then hasHeavy = true end end
    if hasHeavy and per.light.outs > 0 and per.heavy.outs > 0 then
      local nl, nh = newWords.light / per.light.outs, newWords.heavy / per.heavy.outs
      if nh < nl * 1.15 + 0.05 then
        note(string.format("heavy is barely more intense than light (%.1f vs %.1f new words per output)", nh, nl), 6,
          file .. ": move stronger rules to minLevel = heavy, keep light to a mild sample of the theme")
      end
    end
  end
  if per.light.outs > 0 and per.heavy.outs > 0 then
    if per.heavy.changed / per.heavy.outs + 0.02 < per.light.changed / per.light.outs then
      note("heavy changes fewer outputs than light: levels are not escalating", 8, file .. ": check minLevel/chance on heavy rules; heavy must be a superset of light")
    end
    if per.light.changed / per.light.outs < 0.5 then
      note(string.format("light leaves %d%% of outputs untouched", 100 - math.floor(per.light.changed * 100 / per.light.outs)), 6,
        file .. ": add narrow, safe vocabulary swaps (Voices/context.md: keep swaps narrow)")
    end
  end
  if swapT > 0 and not (prof and prof.allowBlanket) and swapL / swapT > 0.45 then
    note(string.format("light rewrites %d%% of content words: too much blanket swapping", math.floor(swapL * 100 / swapT)), 8,
      file .. ": trim broad noun/verb swaps; prefer flavouring greetings/openers (Voices/context.md)")
  end
  local tics = {}
  for w, n in pairs(added) do
    local allowed = false
    for _, a in ipairs(prof and prof.allowTic or {}) do if a == w then allowed = true end end
    if not allowed and totalOuts > 0 and n > totalOuts * 0.30 then tics[#tics + 1] = string.format("'%s' (%d%%)", w, math.floor(n * 100 / totalOuts)) end
  end
  table.sort(tics)
  if #tics > 0 then
    note("repetitive added words: " .. table.concat(tics, ", "), 6 * #tics,
      file .. ": lower the chance/cooldown of the repeated word or give it alternates")
  end
  if not prof then
    note("no theme charter: add a PROFILE entry (theme, markers, forbid) before this voice can be rated above GOOD", 10,
      "tests/accentcheck.lua: write the charter from the voice's own file and docs, not from its current output")
  end

  local penalty = 0
  for _, n in ipairs(notes) do penalty = penalty + n.pen end
  if hard > 0 then penalty = penalty + math.min(50, 10 + hard * 3) end
  if off > 0 then penalty = penalty + 15 end
  local score = math.max(0, math.floor(100 - penalty))

  -- guard rails against going off track
  local guards = {}
  local prev = state[key]
  local pass = prev and prev.pass + 1 or 1
  local baseL, baseH = covL, covH
  if prev and not rebase then baseL, baseH = prev.bl, prev.bh end
  if prof and prev and not rebase then
    if baseL - covL > 15 or baseH - covH > 15 then
      guards[#guards + 1] = string.format("DRIFT: own-marker coverage fell from baseline %d%%/%d%% to %d%%/%d%% (light/heavy). Revert the last change; do not compensate with new markers.", baseL, baseH, covL, covH)
    end
  end
  if prev and not rebase then
    if score < prev.score - 4 then
      guards[#guards + 1] = string.format("REGRESSION: score fell %d -> %d. Revert the last change before anything else.", prev.score, score)
    elseif hard > prev.hard then
      guards[#guards + 1] = string.format("REGRESSION: hard flags rose %d -> %d. Revert the last change before anything else.", prev.hard, hard)
    end
  end
  if off > 0 then guards[#guards + 1] = "OFF-THEME: " .. off .. " output(s) used forbidden words; the voice is bleeding into another identity." end

  local verdict
  if hard > 0 or off > 0 or score < 70 then verdict = "NEEDS WORK"
  elseif score < 90 or #notes > 0 then verdict = "GOOD"
  else verdict = "GREAT" end
  if (not prof or prof.draft) and verdict == "GREAT" then verdict = "GOOD" end
  if pass >= 3 and verdict == "NEEDS WORK" then
    guards[#guards + 1] = string.format("STALL: pass %d and still NEEDS WORK. Stop tweaking; re-read the charter, confirm the goal with the user, then try a different approach.", pass)
  end

  print(string.format("%s: %d outputs, %d flagged, score %d, verdict %s%s", key, totalOuts, hard, score, verdict,
    prof and string.format(", accent coverage light %d%% / heavy %d%%", covL, covH) or ""))
  hard_flags = hard_flags + hard + off
  soft_flags = soft_flags + #notes
  for _ in ipairs(guards) do guard_trips = guard_trips + 1 end
  summary[#summary + 1] = { key = key, verdict = verdict, score = score, hard = hard, off = off, notes = notes, guards = guards, prof = prof, pass = pass, prevScore = prev and prev.score }

  if trendLabel then
    -- one row per (label, voice): re-running an update replaces its rows instead of piling up
    local rows, prefix = {}, trendLabel .. "," .. key .. ","
    local rf = io.open("tests/trend.csv", "r")
    if rf then
      for line in rf:lines() do if line:sub(1, #prefix) ~= prefix then rows[#rows + 1] = line end end
      rf:close()
    end
    rows[#rows + 1] = string.format("%s,%s,%d,%s,%d,%d,%d,%d", trendLabel, key, score, verdict, hard, #notes, covL or 0, covH or 0)
    local f = io.open("tests/trend.csv", "w")
    if f then f:write(table.concat(rows, "\n"), "\n"); f:close() end
  end
  if not nostate then state[key] = { pass = pass, score = score, hard = hard, bl = baseL, bh = baseH } end
end

print("\n================ RECOMMENDATION ================")
local bad = 0
for _, r in ipairs(summary) do
  local trend = r.prevScore and string.format(" (pass %d, was %d)", r.pass, r.prevScore) or string.format(" (pass %d)", r.pass)
  print(string.format("%-9s %-10s score %3d%s", r.key, r.verdict, r.score, trend))
  for _, g in ipairs(r.guards) do print("          !! " .. g) end
  if r.hard > 0 then print("          - " .. r.hard .. " broken output(s) above: fix these first (rule in Voices/context.md 'Known engine pitfalls')") end
  for _, n in ipairs(r.notes) do print("          - " .. n.text) end
  if r.verdict == "NEEDS WORK" then
    bad = bad + 1
    print("          ** PAUSE ** Stop editing this voice and reassess before the next pass:")
    if r.prof then print("             goal: " .. r.prof.theme) end
    print("             1. Restate the goal in one line from the charter above (not from the outputs).")
    print("             2. Name the biggest gap (fix broken outputs, then off-theme, then the largest note).")
    print("             3. Choose at most 2 edits that close it without touching the voice's identity.")
    print("             4. Predict which numbers should move, edit, then re-run and compare.")
    print("             If the score drops or drifts, revert first.")
  end
  if #r.notes > 0 then
    print("          next actions (pick at most 2):")
    for i, n in ipairs(r.notes) do if i <= 4 then print("            > " .. n.act) end end
  end
end
if hard_flags == 0 and soft_flags == 0 and guard_trips == 0 then
  print("\nOverall: all voices look great. No changes recommended.")
elseif bad == 0 and guard_trips == 0 then
  print("\nOverall: quality is good; the notes above are optional polish. Re-run after any change.")
else
  print(string.format("\nOverall: %d voice(s) need work, %d guard-rail trip(s). Pause, reassess against each charter, make at most 2 changes per voice, then run again. Repeat until GOOD or better.", bad, guard_trips))
end

if not nostate then
  local f = io.open(STATE_FILE, "w")
  if f then
    local ks = {}
    for k in pairs(state) do ks[#ks + 1] = k end
    table.sort(ks)
    for _, k in ipairs(ks) do
      local s = state[k]
      f:write(string.format("%s|%d|%d|%d|%d|%d\n", k, s.pass, s.score, s.hard, s.bl, s.bh))
    end
    f:close()
  end
end

local code = 0
if hard_flags > 0 or guard_trips > 0 or (strict and soft_flags > 0) then code = 1
elseif bad > 0 then code = 2 end
os.exit(code)
