-- The Pipeline: a second, declarative way to register a voice (ns.RegisterVoiceV2), on top of
-- Loom.lua's shared primitives (E.Compile/E.Apply/E.Tidy/...). Pure Lua 5.1, no WoW API, same as
-- Loom.lua, so it is testable offline the same way.
--
-- A voice built this way hands over a *data* blueprint (see Voices/context.md and update.md for
-- the full schema) instead of hand-writing a translate() function: morphology/verb/phrase/guard
-- tables, syntax patterns, phonology rules, cadence config and pragmatics intents. This file
-- compiles that data once (lazily, per accent level) and runs it through a fixed, ordered,
-- *pluggable* stage pipeline. Nothing here hardcodes a race name, a fixed accent-level enum,
-- or a closed list of intents/guards/patterns - every stage reads its rules from the voice's own
-- tables, and a brand new stage can be added with E.RegisterStage without touching any of the
-- existing ones or any voice file.
local _, ns = ...
local E = ns.Loom

---------------------------------------------------------------------------
-- Stage registry: an ordered, open-ended list of { priority, name, run(job) }.
-- Priorities are spaced by 10 (see the table in update.md) so a future stage can be slotted in
-- between two existing ones (e.g. priority 45) without renumbering anything.
---------------------------------------------------------------------------
E.Stages = E.Stages or {}

function E.RegisterStage(priority, name, run)
  for i, s in ipairs(E.Stages) do
    if s.name == name then table.remove(E.Stages, i); break end
  end
  E.Stages[#E.Stages + 1] = { priority = priority, name = name, run = run }
  table.sort(E.Stages, function(a, b) return a.priority < b.priority end)
end

---------------------------------------------------------------------------
-- Small shared helpers
---------------------------------------------------------------------------
local function isArray(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n == #t
end

-- A value can be a plain string/array/function (passed straight through to E.Compile's `to`),
-- or a table keyed by accent-level id for a level-specific choice ({ light = "...", heavy =
-- "..." }), resolved here against the voice's own level list (so a voice can freely add new
-- level ids - "apothecary", whatever - with zero engine changes).
local function resolveLevel(value, level, levelIds)
  if type(value) == "table" and not isArray(value) then
    for _, id in ipairs(levelIds) do
      if value[id] ~= nil then return value[level] or value[levelIds[1]] end
    end
  end
  return value
end

-- `{ to = X, chance = N }` wrapper form, used wherever a single dict entry (morphology,
-- modifiers, guards) needs a per-entry fire chance alongside a level-specific value.
local function unwrapEntry(value)
  if type(value) == "table" and value.to ~= nil and not isArray(value) then
    return value.to, value.chance
  end
  return value, nil
end

local function levelIdsOf(meta)
  if meta.levelOrder then return meta.levelOrder end
  local ids = {}
  for id in pairs(meta.levels or { light = true }) do ids[#ids + 1] = id end
  table.sort(ids)
  return ids
end

---------------------------------------------------------------------------
-- Regular verb auto-conjugation (floor heuristics - good enough for everyday regular verbs;
-- irregular verbs are expected to supply explicit `sourceForms`/`forms` overrides, per
-- update.md: "Irregular verbs need manual entries. You can write these.").
---------------------------------------------------------------------------
local vowels = "aeiou"

local function endsCVC(w)
  local c1, v, c2 = w:sub(-3, -3), w:sub(-2, -2), w:sub(-1, -1)
  if c1 == "" or v == "" or c2 == "" then return false end
  if not (c2:find("%a") and v:find("%a") and c1:find("%a")) then return false end
  if vowels:find(c1, 1, true) then return false end
  if not vowels:find(v, 1, true) then return false end
  if vowels:find(c2, 1, true) or c2 == "w" or c2 == "x" or c2 == "y" then return false end
  return true
end

local function formS(root)
  if root:find("[sxz]$") or root:find("sh$") or root:find("ch$") then return root .. "es" end
  if root:find("[^aeiou]y$") then return root:sub(1, -2) .. "ies" end
  return root .. "s"
end

local function formING(root)
  if root:find("ie$") then return root:sub(1, -3) .. "ying" end
  if root:find("ee$") then return root .. "ing" end
  if root:find("[^aeiou]e$") then return root:sub(1, -2) .. "ing" end
  if #root <= 6 and endsCVC(root) then return root .. root:sub(-1) .. "ing" end
  return root .. "ing"
end

local function formED(root)
  if root:find("e$") then return root .. "d" end
  if root:find("[^aeiou]y$") then return root:sub(1, -2) .. "ied" end
  if #root <= 6 and endsCVC(root) then return root .. root:sub(-1) .. "ed" end
  return root .. "ed"
end
E.RegularVerbForms = function(root) return { s = formS(root), ing = formING(root), ed = formED(root) } end

-- Verb argument data shared by every voice: roots that always take a direct object. A voice's own
-- `obj` flag on a verb entry still wins (`obj = false` opts out); without one, a root listed here
-- is treated as `obj = true`, so a bare "I will heal." loses a dangling "...for" preposition and
-- "gather" + "him" splices as "gather him up" instead of "gather up him" (see E.Apply).
E.TransitiveVerbs = {}
for w in ([[absolve accuse admire advise aid allow analyze annoy anoint arrest assault assign assist astonish
  attach avoid awaken ban befriend betray bewilder bind bite block bless bribe bury buy capture carry carve
  catch cheat chop clean cleanse collect comfort command compel conquer console convince cook corral counsel
  crush cure curse cut daze dazzle defeat defend deny despise destroy detach dismantle dispel distill divide
  drag draw drink drop earn embrace enchant enjoy enslave escort examine extinguish extract fasten feed find
  finish fix flank forbid forge forgive gather grab greet guard guide hate heal help hit hoard hold honor hug hurt
  ignite ignore injure inspect inspire insult interrupt invite irritate kick kidnap kill kiss lead lift like
  love lure measure meet mend mock nourish nurse obey observe obtain overpower parry pierce poison polish
  praise protect provoke pull punch punish purify pursue push rescue respect restore resurrect revive reward
  rob save scare scold scratch sell shield shoot silence slash slaughter slay smash smite snatch soothe stab
  stalk steal strengthen strike stun support surprise surround taunt teach tease tempt thank threaten touch
  track trap trick trust vanquish visit warn wash watch weaken welcome wound wrap]]):gmatch("%a+") do
  E.TransitiveVerbs[w] = true
end

-- Words after which a verb must stay as typed, because the voice's replacement no longer fits
-- ("wait until" must not become "hold until"). See `keep` in E.Apply.
E.VerbKeep = {
  make = { "it" },
  run = { "low", "out", "dry", "short" },
  show = { "up" },
  wait = { "until", "till", "for", "here", "there", "on", "at", "in", "with", "while", "and", "then", "so", "but", "my", "your",
    "the", "a", "an", "me", "us", "him", "her", "them", "you", "it", "up", "out", "outside", "inside", "now", "by", "around", "behind", "nearby" },
}
-- "go to work" is an errand, not a march: the verb stays before these destinations.
E.KeepGoTo = {}
for w in ("work school bed sleep class church town lunch dinner breakfast"):gmatch("%a+") do E.KeepGoTo[w] = true end
-- Words that put "work"/"school"/... in the place sense ("go to work", "back to work", "at work").
E.PlaceLead = {}
for w in ("go goes went going gone back get gets got getting head heads heading off late come comes came coming at from after before"):gmatch("%a+") do E.PlaceLead[w] = true end
-- Bare verbs that follow an object pronoun after "help" ("help me kill the boss").
E.BareVerbs = {}
for w in ([[kill slay find get carry clear do fight move build make beat defeat take reach run farm gather collect win
  survive escape push pull open fix see look learn understand stop save rescue fend hold defend carry clean craft cook
  search solve finish complete prepare pack load haul lift repair heal reach climb cross follow track hunt]]):gmatch("%a+") do
  E.BareVerbs[w] = true
end

-- One verb entry -> up to 4 compiled-rule tuples (base/-s/-ing/-ed), source and target forms
-- each computed with the same heuristics unless the entry overrides them (irregular verbs).
local function verbRules(entry, level, levelIds)
  local root = entry.root
  local obj = entry.obj
  if obj == nil then obj = E.TransitiveVerbs[root] or nil end
  local to = resolveLevel(entry.to, level, levelIds)
  local src = entry.sourceForms or { s = formS(root), ing = formING(root), ed = formED(root) }
  local dst = entry.forms or {}
  -- A voice that keeps the word itself ("say" -> "say") must keep its irregular forms too, or
  -- "said" comes out "sayed".
  if not entry.forms and type(to) == "string" and to == root then dst = src end
  local keep
  if E.VerbKeep[root] then
    keep = {}
    for _, w in ipairs(E.VerbKeep[root]) do keep[w] = true end
  end
  local keepInf = root == "help" or nil
  local keepTo = (root == "go" or root == "head") or nil
  local function target(kind, fallbackFn)
    if dst[kind] then return resolveLevel(dst[kind], level, levelIds) end
    if type(to) == "string" then return fallbackFn(to) end
    return to
  end
  local past = target("ed", formED) or target("past", formED)
  local rules = {
    { root, to, chance = entry.chance, obj = obj, verb = true, keep = keep, keepInf = keepInf, keepTo = keepTo },
    { src.s, target("s", formS), chance = entry.chance, obj = obj, verb = true, keep = keep, keepInf = keepInf, keepTo = keepTo },
    { src.ing, target("ing", formING), chance = entry.chance, obj = obj, verb = true, keep = keep, keepInf = keepInf, keepTo = keepTo },
    { src.ed, past, chance = entry.chance, obj = obj, verb = true, keep = keep, keepInf = keepInf, keepTo = keepTo },
  }
  -- Verbs whose past equals the present ("hit", "cast", "put"): the bare word always matches the
  -- present rule, so when the voice gives an explicit `forms.ed`, a clear past context gets its own rule ("he hit me" -> past, not "he strike me").
  if src.ed == root and dst.ed ~= nil and type(past) == "string" and past ~= to then
    for _, ctx in ipairs({ "he", "she", "it", "who", "had", "was", "were", "got", "been", "just", "yesterday", "then" }) do
      rules[#rules + 1] = { ctx .. " " .. root, ctx .. " " .. past, chance = entry.chance, obj = obj, verb = true }
    end
  end
  return rules
end

---------------------------------------------------------------------------
-- Compiling a blueprint into per-level lookup tables. Memoized on the blueprint table itself,
-- so repeated E.Speak calls recompile nothing after the first use of each level.
---------------------------------------------------------------------------
local compileCache = setmetatable({}, { __mode = "k" })

local function compileLevel(bp, level)
  local cache = compileCache[bp]
  if not cache then cache = {}; compileCache[bp] = cache end
  if cache[level] then return cache[level] end

  local levelIds = levelIdsOf(bp.meta)
  local morph = bp.morphology or {}
  local sem = bp.semantics or {}
  local out = {}

  -- Morphology + modifiers: flat dict categories merged into one compiled lookup.
  local lexRules = {}
  for _, cat in ipairs({ "pronouns", "auxiliaries", "modals", "negatives", "articles", "prepositions", "determiners" }) do
    for word, value in pairs(morph[cat] or {}) do
      local to, chance = unwrapEntry(resolveLevel(value, level, levelIds))
      lexRules[#lexRules + 1] = { word, to, chance = chance }
    end
  end
  for word, value in pairs(sem.modifiers or {}) do
    local to, chance = unwrapEntry(resolveLevel(value, level, levelIds))
    lexRules[#lexRules + 1] = { word, to, chance = chance }
  end
  -- Regular/auto-conjugated verbs.
  for _, entry in ipairs(sem.verbs or {}) do
    for _, r in ipairs(verbRules(entry, level, levelIds)) do lexRules[#lexRules + 1] = r end
  end
  out.lexicon = E.Compile(lexRules)

  -- Multi-word phrases: plain { from, to, chance, whole } tuples, longest-first via E.Compile.
  local phraseRules = {}
  for _, p in ipairs(sem.phrases or {}) do
    phraseRules[#phraseRules + 1] = { p[1], resolveLevel(p[2], level, levelIds), chance = p.chance, whole = p.whole }
  end
  out.phrases = E.Compile(phraseRules)

  -- Neighbor-word guards: kept out of `lexicon` entirely so an ambiguous word is *only* ever
  -- swapped through the guard-aware path below (E.ApplyGuards).
  out.guards = {}
  for _, g in ipairs(sem.guards or {}) do
    local to = resolveLevel(g.to, level, levelIds)
    out.guards[#out.guards + 1] = {
      word = g.word, to = to, chance = g.chance,
      after = g.after, before = g.before, notAfter = g.notAfter, notBefore = g.notBefore,
      atStart = g.atStart, atEnd = g.atEnd,
    }
  end

  -- Syntax (clause/sentence reshaping) and phonology (sound-shift) rule lists, pre-resolved
  -- per level but otherwise left as ordered pattern lists for the stage functions to walk.
  out.syntax = {}
  for _, r in ipairs(bp.syntax or {}) do
    out.syntax[#out.syntax + 1] = {
      pattern = r.pattern, replace = resolveLevel(r.replace, level, levelIds),
      minLevel = r.minLevel, sentenceType = r.sentenceType, chance = r.chance, unless = r.unless,
    }
  end
  out.phonology = {}
  local phon = bp.phonology or {}
  for _, r in ipairs(phon.rules or {}) do
    out.phonology[#out.phonology + 1] = {
      match = r.match, replace = resolveLevel(r.replace, level, levelIds),
      minLevel = r.minLevel, minWordLen = r.minWordLen, chance = r.chance,
    }
  end
  out.phonExclude = {}
  for _, w in ipairs(phon.exclude or {}) do out.phonExclude[w:lower()] = true end

  -- Cadence: softener strings to blank out, compiled the same way as any phrase swap.
  local cadence = bp.cadence or {}
  local softenerRules = {}
  for _, w in ipairs(cadence.stripSofteners or {}) do softenerRules[#softenerRules + 1] = { w, "" } end
  out.softeners = E.Compile(softenerRules)
  out.cadence = cadence

  cache[level] = out
  return out
end

---------------------------------------------------------------------------
-- Level ranking, for syntax/phonology `minLevel` filters: a pattern with `minLevel = "light"`
-- fires at every level; `minLevel = "heavy"` only at "heavy" and any level ranked at or above it
-- in the voice's own (author-declared) level order.
---------------------------------------------------------------------------
local function levelRank(levelIds, id)
  for i, v in ipairs(levelIds) do if v == id then return i end end
  return 1
end

---------------------------------------------------------------------------
-- Guard-aware word swap: unlike E.Compile/E.Apply's bucketed phrase matching, a guard only
-- fires when its neighbor conditions hold, so an ambiguous word ("right", "back", "run"...)
-- doesn't misfire mid-sentence. `after`/`before` are allow-lists (match required); `notAfter`/
-- `notBefore` are block-lists (match forbidden); `atStart`/`atEnd` require the word to open or
-- close the sentence. All are optional and additive (every supplied condition must hold).
---------------------------------------------------------------------------
local function wordSet(list)
  if not list then return nil end
  local set = {}
  for _, w in ipairs(list) do set[w:lower()] = true end
  return set
end

function E.ApplyGuards(text, guards, budget)
  if not guards or #guards == 0 then return text end
  local byWord = {}
  for _, g in ipairs(guards) do
    byWord[g.word:lower()] = byWord[g.word:lower()] or {}
    local gg = byWord[g.word:lower()]
    gg[#gg + 1] = {
      to = g.to, chance = g.chance or 1, atStart = g.atStart, atEnd = g.atEnd,
      after = wordSet(g.after), before = wordSet(g.before),
      notAfter = wordSet(g.notAfter), notBefore = wordSet(g.notBefore),
    }
  end
  local words, pos, out = {}, 1, {}
  -- Split into word/non-word tokens, same shape the rest of Loom.lua's tokenizer uses.
  while pos <= #text do
    local s, e = text:find("^%a[%a']*", pos)
    if s then words[#words + 1] = { w = true, t = text:sub(s, e) } else
      s, e = text:find("^[^%a]+", pos)
      words[#words + 1] = { t = text:sub(s, e) }
    end
    pos = e + 1
  end
  for i, tk in ipairs(words) do
    local applied = false
    if tk.w then
      local list = byWord[tk.t:lower()]
      if list then
        local prevWord = nil
        for k = i - 1, 1, -1 do if words[k].w then prevWord = words[k].t:lower() break elseif k < i - 1 then break end end
        local nextWord = nil
        for k = i + 1, #words do if words[k].w then nextWord = words[k].t:lower() break elseif k > i + 1 then break end end
        local atStart = prevWord == nil
        local atEnd = nextWord == nil
        for _, g in ipairs(list) do
          local ok = true
          if g.after and not (prevWord and g.after[prevWord]) then ok = false end
          if g.before and not (nextWord and g.before[nextWord]) then ok = false end
          if g.notAfter and prevWord and g.notAfter[prevWord] then ok = false end
          if g.notBefore and nextWord and g.notBefore[nextWord] then ok = false end
          if g.atStart and not atStart then ok = false end
          if g.atEnd and not atEnd then ok = false end
          local overBudget = budget and budget.total and budget.total > 0 and (budget.used / budget.total) >= budget.cap
          if ok and not overBudget and math.random() <= g.chance then
            out[#out + 1] = E.MatchCase(tk.t, g.to)
            if budget then budget.used = budget.used + 1 end
            applied = true
            break
          end
        end
      end
    end
    if not applied then out[#out + 1] = tk.t end
  end
  return table.concat(out)
end

---------------------------------------------------------------------------
-- Pragmatics: intent buckets. A voice's `pragmatics.intents` table maps a bucket name to
-- { triggers = {...}, mode = "replace"|"prefix"|"suffix", phrases = {...}, sentenceTypes = {...},
-- requiresCombatVerb = bool }. "replace" buckets are checked whole-remark (stage 30, short-
-- circuits); "prefix"/"suffix" buckets are cooldown-gated flavor (stage 80), standing in for the
-- old random openers/closers.
---------------------------------------------------------------------------
local flavorState = {}

-- Test/debug hook: force a voice's cooldown-gated flavor (pragmatics prefix/suffix intents) to
-- be immediately eligible again, bypassing cooldownMessages/cooldownSeconds. Useful in tests
-- that need to deterministically exercise flavor in a tight loop right after other voices (or
-- an earlier smoke-loop over the same voice) have already primed/exhausted its cooldown state.
function E.ResetFlavorCooldown(key)
  flavorState[key] = { messagesSince = math.huge, lastTime = 0 }
end

local function nowTime()
  if type(time) == "function" then return time() end
  if os and os.time then return os.time() end
  return 0
end

local function wholeRemarkMatch(text, intents)
  local bare = text:gsub("^%s+", ""):gsub("%s+$", ""):gsub("[%.!?]+$", ""):lower()
  for name, intent in pairs(intents or {}) do
    if intent.mode == "replace" or intent.mode == nil then
      for _, trig in ipairs(intent.triggers or {}) do
        if bare == trig:lower() then return name, intent end
      end
    end
  end
end

local function pickPhrase(intent, level, levelIds)
  local phrases = intent.phrases
  if type(phrases) == "function" then return phrases() end
  local resolved = resolveLevel(phrases, level, levelIds)
  if type(resolved) == "table" then return E.Pick(resolved) end
  return resolved
end

---------------------------------------------------------------------------
-- Stage 10 - Shield: mid-sentence capitalized proper nouns and slash commands get stashed into
-- `ctx.saved` (the same stash E.Protect/E.Restore already use around the whole message - see
-- Loom.lua's E.Speak) so nothing downstream (morphology, phonology, phrases) can mangle them.
---------------------------------------------------------------------------
local function stageShield(job)
  if not job.ctx.saved then return end
  local saved = job.ctx.saved
  local firstWordSeen = false
  local text = job.text
  job.text = text:gsub("()(%f[%w/][%w/']+)", function(pos, w)
    if w:find("^/%a") then
      local n = #saved + 1; saved[n] = w; return "\1" .. n .. "\2"
    end
    -- a capital after a sentence end is just the next sentence starting, not a proper noun
    local sentenceStart = text:sub(1, pos - 1):find("[%.!%?]%s+$")
    if w:find("^%u%l") and w ~= "I" and firstWordSeen and not sentenceStart then
      local n = #saved + 1; saved[n] = w; return "\1" .. n .. "\2"
    end
    if w:find("%a") then firstWordSeen = true end
    return nil
  end)
end
E.RegisterStage(10, "shield", stageShield)

---------------------------------------------------------------------------
-- Stage 15 - Uncontract: spoken contractions ("I'm", "don't") get written out in full, same as
-- several legacy voices did explicitly (Orc, Paladin, Shaman...), so every later stage - syntax
-- patterns, morphology lookups, guards - only ever has to recognize the uncontracted form.
-- Opt out per-voice with `meta.keepContractions = true` for a voice that wants to match/keep
-- contractions itself (e.g. one whose own morphology table re-contracts everything anyway).
---------------------------------------------------------------------------
local function stageUncontract(job)
  if job.blueprint.meta.keepContractions then return end
  job.text = E.Apply(job.text, E.Uncontract)
end
E.RegisterStage(15, "uncontract", stageUncontract)

---------------------------------------------------------------------------
-- Stage 45 - Nicknames: a voice's own pet names for the other playable races (set by
-- Lexicon/Nicknames.lua, keyed by voice key), applied before the phrase/morphology stages so a
-- race-name word isn't shadowed by one of the voice's own single-word swaps.
---------------------------------------------------------------------------
local function stageNicknames(job)
  if job.shortCircuit then return end
  job.text = E.Apply(job.text, E.Nicknames(job.voiceKey), nil, job.budget)
  -- Shield the chosen nickname so the voice's own word swaps and accent can't rewrite it
  -- ("Quiet tusk" -> "Hushed tusk"); allLower voices get it lowercased since the stash is restored last.
  local map = ns.nicknames and ns.nicknames[job.voiceKey]
  local saved = job.ctx.saved
  if not (map and saved) then return end
  local voice = ns.voices and ns.voices[job.voiceKey]
  local lower = voice and voice.allLower
  local names = {}
  for _, to in pairs(map) do
    if type(to) == "table" then
      for _, t in ipairs(to) do names[#names + 1] = t end
    else
      names[#names + 1] = to
    end
  end
  table.sort(names, function(a, b) return #a > #b end)
  for _, name in ipairs(names) do
    local pat = "%f[%w]" .. name:gsub("%p", "%%%0") .. "%f[%W]"
    -- the article is fixed here because a stashed name hides its first letter from the later a/an pass
    local article = name:find("^[AEIOUaeiou]") and "n" or ""
    job.text = job.text:gsub("%f[%a]([Aa])n?(%s+)" .. pat, function(a, sp)
      local n = #saved + 1
      saved[n] = lower and name:lower() or name
      return a .. article .. sp .. "\1" .. n .. "\2"
    end)
    job.text = job.text:gsub(pat, function()
      local n = #saved + 1
      saved[n] = lower and name:lower() or name
      return "\1" .. n .. "\2"
    end)
  end
end
E.RegisterStage(45, "nicknames", stageNicknames)

-- Social remarks that may open or close a longer message ("Thanks, that was great", "see you
-- later, thanks a lot"): the edge clause is swapped for one of the voice's own phrases and stashed
-- so later stages leave it alone, while the rest of the message is translated normally.
local EDGE_INTENTS = {
  greeting = true, morning = true, evening = true, nighttime = true, goodnight = true, parting = true,
  thanks = true, thanksformal = true, thankscasual = true, apology = true, welcome = true, yw = true,
  congrats = true, goodluck = true, wp = true, wb = true, victory = true, welcomeback = true,
  yourewelcome = true, yourwelcome = true, greetingmorning = true, greetingevening = true, greetingnight = true,
  sorry = true, night = true, nightgreeting = true, morninggreeting = true, eveninggreeting = true, nicemeet = true,
}
local EDGE_OPENERS = { gg = true, wp = true, ty = true, thx = true, gz = true, grats = true, gratz = true, gl = true, gn = true, gm = true, np = true, hello = true, hi = true, hey = true, howdy = true, sorry = true, thanks = true, congrats = true }
local EDGE_LINKERS = { on = true, ["for"] = true, to = true, with = true, about = true, at = true, ["in"] = true, of = true, from = true, ["and"] = true, but = true, ["or"] = true, ["not"] = true, no = true, ["if"] = true }
local EDGE_FILLER = { " a lot", " so much", " very much", " again", " everyone", " everybody", " guys", " all", " mate", " friend", " friends", " buddy", " pal", " bro", " dude", " fam", " team", " folks", " boss", " chief" }

local function edgeMatch(clause, intents, thanksOnly)
  -- a lone apostrophe word ("Lok'tar") is a racial saying the player typed, not plain English
  if not clause:find("%s") and clause:find("'") then return nil end
  local bare = clause:gsub("^%s+", ""):gsub("%s+$", ""):lower()
  for _ = 1, 2 do
    for name, intent in pairs(intents) do
      if EDGE_INTENTS[name:lower():gsub("^everyday_", "")] and (not thanksOnly or name:lower():gsub("^everyday_", ""):find("^thanks")) and (intent.mode == "replace" or intent.mode == nil) then
        for _, trig in ipairs(intent.triggers or {}) do
          if bare == trig:lower() then return intent, (name:gsub("^everyday_", "")) end
        end
      end
    end
    local stripped
    for _, f in ipairs(EDGE_FILLER) do
      if bare:sub(-#f) == f then stripped = bare:sub(1, -#f - 1) break end
    end
    if not stripped then return nil end
    bare = stripped
  end
end

local function stageEdgeRemarks(job, intents)
  local saved = job.ctx and job.ctx.saved
  if not saved then return end
  local lower = ns.voices and ns.voices[job.voiceKey] and ns.voices[job.voiceKey].allLower
  local function stash(intent, midSentence)
    local phrase = pickPhrase(intent, job.level, job.levelIds)
    if type(phrase) ~= "string" or phrase == "" then return nil end
    phrase = phrase:gsub("[%.!?]+$", "")
    if midSentence then
      if not phrase:find("^I[%s']") then phrase = E.LowerFirst(phrase) end
    elseif not lower then
      phrase = phrase:gsub("^%l", string.upper)
    end
    if not lower then phrase = phrase:gsub("([%.!?]%s+)(%l)", function(p, c) return p .. c:upper() end) end
    saved[#saved + 1] = lower and phrase:lower() or phrase
    return "\1" .. #saved .. "\2"
  end
  -- "Thanks for the help": only a plain "thank..." phrase can take the "for ..." tail naturally
  local pre, post = job.text:match("^(%a[%a ]-) for (.+)$")
  if pre and select(2, pre:gsub("%s+", "")) <= 3 then
    local intent = edgeMatch(pre, intents, true)
    local pool = intent and resolveLevel(intent.phrases, job.level, job.levelIds)
    if type(pool) == "table" then
      local plain = {}
      for _, ph in ipairs(pool) do
        local bare = type(ph) == "string" and ph:gsub("[%.!?]+$", "") or ""
        local lb = bare:lower()
        if (lb:find("^thanks?[ %a]*$") or lb:find("^i thank you[ %a]*$")) and #lb <= 24 and not lb:find("%f[%a]for%f[%A]") and not lb:find("%f[%a]that%f[%A]") then plain[#plain + 1] = ph end
      end
      if #plain > 0 then
        local pick = { phrases = plain, triggers = {} }
        local tok = stash(pick, false)
        if tok then job.text = tok .. " for " .. post; return end
      end
    end
  end
  -- "Good luck with the boss": keep a plain luck/fortune phrase so the "with ..." tail still reads
  local gl, glPost = job.text:match("^(%a+ %a+) with (.+)$")
  if gl and (gl:lower() == "good luck" or gl:lower() == "good fortune") then
    local intent = edgeMatch(gl, intents)
    local pool = intent and resolveLevel(intent.phrases, job.level, job.levelIds)
    if type(pool) == "table" then
      local plain = {}
      for _, ph in ipairs(pool) do
        local lb = type(ph) == "string" and ph:gsub("[%.!?]+$", ""):lower() or ""
        if (lb:find("luck") or lb:find("fortune")) and #lb <= 24 and not lb:find("[,;%.]") and not lb:find("%f[%a]with%f[%A]") then plain[#plain + 1] = ph end
      end
      if #plain > 0 then
        local tok = stash({ phrases = plain, triggers = {} }, false)
        if tok then job.text = tok .. " with " .. glPost; return end
      end
    end
  end
  local head, sep, rest = job.text:match("^([^,%.!?;]+)([,%.!?;]+)%s+(.+)$")
  if head and not edgeMatch(head, intents) then head = nil end
  if not head then
    -- a bare opener word with no punctuation ("gg that was close", "hello how are you")
    local word, after = job.text:match("^(%a+)%s+([^,%.!?;].*)$")
    if word and EDGE_OPENERS[word:lower()] and not EDGE_LINKERS[after:lower():match("^%a+")] then head, sep, rest = word, ",", after end
    if not head then
      -- "well fought that was close", "thank you that was great": a social phrase of up to three words also opens a remark
      for n = 3, 2, -1 do
        local pre, tail = job.text:match("^(" .. string.rep("%a+%s+", n - 1) .. "%a+)%s+([^,%.!?;].*)$")
        if pre then
          local intent, name = edgeMatch(pre, intents)
          local n = name and name:lower()
          if intent and n ~= "goodluck" and n ~= "parting" and not EDGE_LINKERS[tail:lower():match("^%a+")] then head, sep, rest = pre, ",", tail break end
        end
      end
    end
  end
  if head then
    local intent = edgeMatch(head, intents)
    if intent then
      local tok = stash(intent, false)
      if tok then job.text = tok .. sep .. " " .. rest end
    end
  end
  local front, sep2, tail, stop = job.text:match("^(.+[,;%.!?])(%s+)([^,%.!?;\1\2]+)([%.!?]*)$")
  if front then
    local intent = edgeMatch(tail, intents)
    if intent then
      local tok = stash(intent, front:sub(-1) == "," or front:sub(-1) == ";")
      if tok then job.text = front .. sep2 .. tok .. stop end
    end
  end
end

---------------------------------------------------------------------------
-- Stage 30 - Pragmatics (whole remark): short-circuits the rest of the pipeline when the
-- entire message is one of the voice's intent triggers (standalone "brb", "ty", "hi"...).
---------------------------------------------------------------------------
local function stagePragmaticsWhole(job)
  local intents = (job.blueprint.pragmatics or {}).intents
  if not intents then return end
  local name, intent = wholeRemarkMatch(job.text, intents)
  if intent then
    local phrase = pickPhrase(intent, job.level, job.levelIds)
    if phrase and job.text:find("%?%s*$") and not phrase:find("[%.!?%*]%s*$") then phrase = phrase .. "?" end
    job.text = phrase or job.text
    job.shortCircuit = true
    return
  end
  stageEdgeRemarks(job, intents)
end
E.RegisterStage(30, "pragmatics-whole", stagePragmaticsWhole)

---------------------------------------------------------------------------
-- Stage 40 - Syntax: ordered clause/sentence-pattern reshaping, each entry a Lua pattern +
-- capture-template replacement, optionally gated by `minLevel`/`sentenceType`/`chance`.
---------------------------------------------------------------------------
local function runSyntaxRules(job, text, anchoredOnly)
  for _, r in ipairs(job.compiled.syntax) do
    local levelOk = not r.minLevel or levelRank(job.levelIds, job.level) >= levelRank(job.levelIds, r.minLevel)
    local typeOk = not r.sentenceType or r.sentenceType == job.sentenceType
    local chanceOk = not r.chance or math.random() <= r.chance
    local anchorOk = not anchoredOnly or r.pattern:sub(1, 1) == "^"
    local unlessOk = not r.unless or not text:find(r.unless)
    if anchorOk and levelOk and typeOk and chanceOk and unlessOk then
      local new = text:gsub(r.pattern, r.replace)
      if new ~= text then text = new end
    end
  end
  return text
end

-- Voices that set `meta.syntaxClauses` also get every `^`-anchored pattern run on each later clause
-- ("I will heal you and I will kill it" reshapes both halves, not just the first). Clauses start after
-- ", ", "; ", sentence-ending punctuation, or a joining word (and/but/then/so/because/while).
local CLAUSE_JOINERS = { "and", "but", "then", "so", "because", "while" }
local function splitClauses(text)
  local marked = text:gsub("([,;:]%s+)", "%1\0"):gsub("([%.!%?]+%s+)", "%1\0")
  for _, w in ipairs(CLAUSE_JOINERS) do
    marked = marked:gsub("(%s)(" .. w .. ")(%s+)", "%1%2%3\0")
  end
  local parts = {}
  for piece in (marked .. "\0"):gmatch("(.-)%z") do parts[#parts + 1] = piece end
  return parts
end

local function stageSyntax(job)
  if job.shortCircuit then return end
  job.text = runSyntaxRules(job, job.text)
  if job.blueprint.meta.syntaxClauses then
    local parts = splitClauses(job.text)
    if #parts > 1 then
      for k = 2, #parts do
        local new = runSyntaxRules(job, parts[k], true)
        -- mid-sentence clauses must not pick up a sentence-initial capital from a rewrite
        if new ~= parts[k] and not parts[k - 1]:find("[%.!%?]+%s+$") then new = E.LowerFirst(new) end
        parts[k] = new
      end
      job.text = table.concat(parts)
    end
  end
end
E.RegisterStage(40, "syntax", stageSyntax)

---------------------------------------------------------------------------
-- Stage 50 - Multi-word phrases (longest-first, budget-gated optional flavor).
---------------------------------------------------------------------------
local function stagePhrases(job)
  if job.shortCircuit then return end
  job.text = E.Apply(job.text, job.compiled.phrases, nil, job.budget)
end
E.RegisterStage(50, "phrases", stagePhrases)

---------------------------------------------------------------------------
-- Stage 60 - Morphology & semantics: O(1) function-word/verb/modifier lookup, then the
-- guard-aware pass for ambiguous words that must check their neighbors first.
---------------------------------------------------------------------------
local function stageMorphSem(job)
  if job.shortCircuit then return end
  job.text = E.Apply(job.text, job.compiled.lexicon, nil, job.budget)
  job.text = E.ApplyGuards(job.text, job.compiled.guards, job.budget)
end
E.RegisterStage(60, "morphology-semantics", stageMorphSem)

---------------------------------------------------------------------------
-- Stage 70 - Phonology: per-word sound/spelling shifts, run last among the lexical passes so
-- they also accent words introduced by the stages above.
---------------------------------------------------------------------------
local function stagePhonology(job)
  if job.shortCircuit then return end
  local compiled = job.compiled
  if #compiled.phonology == 0 then return end
  job.text = E.MapWords(job.text, function(w)
    if compiled.phonExclude[w:lower()] then return nil end
    local overBudget = job.budget and job.budget.total and job.budget.total > 0
      and (job.budget.used / job.budget.total) >= job.budget.cap
    if overBudget then return nil end
    for _, r in ipairs(compiled.phonology) do
      local levelOk = not r.minLevel or levelRank(job.levelIds, job.level) >= levelRank(job.levelIds, r.minLevel)
      local lenOk = not r.minWordLen or #w >= r.minWordLen
      local chanceOk = not r.chance or math.random() <= r.chance
      if levelOk and lenOk and chanceOk then
        local new = w:gsub(r.match, r.replace)
        if new ~= w then
          if job.budget then job.budget.used = job.budget.used + 1 end
          return E.MatchCase(w, new)
        end
      end
    end
  end)
end
E.RegisterStage(70, "phonology", stagePhonology)

---------------------------------------------------------------------------
-- Stage 80 - Cadence & pragmatics (flavor): punctuation/rhythm shaping, softener stripping, and
-- cooldown-gated intent flavor (prefix/suffix), standing in for the old random openers/closers.
---------------------------------------------------------------------------
local function applyPunctuation(s, cfg)
  if not cfg then return s end
  if cfg.collapseTo then s = s:gsub("[!?]+", cfg.collapseTo) end
  if cfg.fewerCommas then s = s:gsub("%s*,%s*", function(...) return " " end):gsub("(%d) (%d%d%d)%f[%D]", "%1,%2") end
  if cfg.stripTrailingFiller then
    for _, pat in ipairs(cfg.stripTrailingFiller) do s = s:gsub(pat .. "%s*$", "") end
  end
  if cfg.exclamationChance and s:find("[^.]%.%s*$") and math.random() <= cfg.exclamationChance then
    s = s:gsub("%.%s*$", "!")
  end
  return s
end

local function stageCadence(job)
  if job.shortCircuit then return end
  local cadence = job.compiled.cadence
  job.text = E.Apply(job.text, job.compiled.softeners, nil, job.budget)
  job.text = applyPunctuation(job.text, cadence.punctuation)

  local prag = job.blueprint.pragmatics
  if not prag or not prag.intents or not job.ctx.extras then return end
  local key = job.voiceKey
  local st = flavorState[key]
  if not st then st = { messagesSince = math.huge, lastTime = 0 }; flavorState[key] = st end
  st.messagesSince = st.messagesSince + 1
  local cfg = (job.blueprint.meta.levels or {})[job.level] or {}
  local chance = cfg.randomFlavorChance or 0
  local coolMsgs = prag.cooldownMessages or 6
  local coolSecs = prag.cooldownSeconds or 60
  if chance <= 0 or st.messagesSince < coolMsgs or (nowTime() - st.lastTime) < coolSecs then return end
  local candidates = {}
  for name, intent in pairs(prag.intents) do
    if intent.mode == "prefix" or intent.mode == "suffix" then
      local typeOk = not intent.sentenceTypes or intent.sentenceTypes[job.sentenceType]
      local combatOk = not intent.requiresCombatVerb or job.text:lower():find(intent.combatPattern or "fight")
      if typeOk and combatOk then candidates[#candidates + 1] = intent end
    end
  end
  if #candidates == 0 or math.random() > chance then return end
  local intent = candidates[math.random(#candidates)]
  local phrase = pickPhrase(intent, job.level, job.levelIds)
  if phrase then
    if intent.mode == "prefix" then job.text = phrase .. " " .. E.LowerFirst(job.text)
    else
      local bare, mark = job.text:match("^(.-)([%.!%?]*)$")
      job.text = bare .. (mark ~= "" and mark or ".") .. " " .. phrase
    end
    st.messagesSince, st.lastTime = 0, nowTime()
  end
end
E.RegisterStage(80, "cadence-pragmatics", stageCadence)

---------------------------------------------------------------------------
-- ns.RegisterVoiceV2(blueprint): compiles the schema's translate() and registers it exactly
-- like a hand-written voice (ns.RegisterVoice), so Loom.lua's E.Speak needs no changes at all to
-- run a pipeline-built voice alongside legacy ones.
---------------------------------------------------------------------------
function ns.RegisterVoiceV2(bp)
  local meta = bp.meta
  local levelIds = levelIdsOf(meta)
  local translate = function(text, level, ctx)
    if not E.LevelValid(meta.id, level) then level = levelIds[1] end
    local compiled = compileLevel(bp, level)
    local total = 0
    for _ in text:gmatch("%a+") do total = total + 1 end
    local cfg = (meta.levels or {})[level] or {}
    local job = {
      text = text, level = level, ctx = ctx, blueprint = bp, compiled = compiled,
      voiceKey = meta.id, levelIds = levelIds, sentenceType = E.SentenceType(text),
      budget = { cap = cfg.densityCap or 1, total = total, used = 0 },
    }
    for _, stage in ipairs(E.Stages) do stage.run(job) end
    if bp.hooks and bp.hooks.postTranslate then job.text = bp.hooks.postTranslate(job.text, level, ctx) end
    if ctx.targetGender and bp.hooks and bp.hooks.addressForTarget then
      job.text = E.AddressForTarget(job.text, ctx.targetGender, bp.hooks.addressForTarget)
    end
    return job.text
  end
  ns.RegisterVoice({
    key = meta.id, label = meta.label or meta.id, kind = meta.kind or "race",
    raceTokens = meta.raceTokens, classTokens = meta.classTokens, faction = meta.faction,
    levels = levelIds, levelNotes = meta.levelNotes, register = meta.register, allLower = meta.allLower, allUpper = meta.allUpper, disclaimer = meta.disclaimer,
    translate = translate,
  })
end
