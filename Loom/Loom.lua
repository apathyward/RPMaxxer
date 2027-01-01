-- The Loom: weaves a typed line into a voice. Shared by every voice. Pure Lua 5.1, no WoW API, so it is testable offline.
local _, ns = ...
local E = {}
ns.Loom = E
ns.voices = ns.voices or {}
ns.voiceOrder = ns.voiceOrder or {}

-- Lexicon files hand their rule lists over here; they are compiled together on first use.
local lexiconRules, lexiconCompiled = {}, nil
function ns.AddLexicon(list)
  for _, r in ipairs(list) do lexiconRules[#lexiconRules + 1] = r end
  lexiconCompiled = nil
end

-- Fix rules repair typed shorthand and typos ("im" -> "I'm") before anything else sees the line.
local fixRules, fixCompiled = {}, nil
function ns.AddFixes(list)
  for _, r in ipairs(list) do fixRules[#fixRules + 1] = r end
  fixCompiled = nil
end

local function squash(w)
  if #w < 4 or w:find("^(%a)%1+$") then return nil end
  local out, i, n = {}, 1, #w
  while i <= n do
    local c = w:sub(i, i)
    local j = i
    while w:sub(j + 1, j + 1) == c do j = j + 1 end
    out[#out + 1] = (j - i >= 2 and c:find("%a")) and c or w:sub(i, j)
    i = j + 1
  end
  out = table.concat(out)
  if out ~= w then return out end
end

-- "lookin'", "nothin'", "c'mon"-style dropped letters typed with the apostrophe: restore the
-- full word so every voice starts from clean text (Troll and Dwarf drop the g again themselves).
local function undrop(w)
  local stem = w:match("^(%a%a+)in'$")
  if stem then return stem .. "ing" end
end

-- Shorthand with a digit inside ("lf2m", "g2g", "l2p") would be split at the digit by the word matcher.
local NUMBER_WORDS = { "one", "two", "three", "four", "five" }
local function expandDigitShorthand(text)
  text = text:gsub("%f[%w][Ll][Ff]([1-5])[Mm]%f[%W]", function(n) return "seeking " .. NUMBER_WORDS[tonumber(n)] .. " more" end)
  -- "10 min" / "30 secs": spell the unit out and pluralise it (the number is not a word to the matcher)
  local UNITS = { { "mins?", "minute" }, { "secs?", "second" }, { "hrs?", "hour" } }
  for _, u in ipairs(UNITS) do
    text = text:gsub("(%d+)(%s*)" .. u[1] .. "%f[%W]", function(n, sp)
      return n .. " " .. u[2] .. (n == "1" and "" or "s")
    end)
  end
  -- a clause that opens with "gonna"/"wanna"/"gotta" has dropped its subject
  for _, c in ipairs({ { "gonna", "I am going to" }, { "wanna", "I want to" }, { "gotta", "I have to" } }) do
    local pat = "[Gg][Oo][Nn][Nn][Aa]"
    if c[1] == "wanna" then pat = "[Ww][Aa][Nn][Nn][Aa]" elseif c[1] == "gotta" then pat = "[Gg][Oo][Tt][Tt][Aa]" end
    text = text:gsub("^(%s*)" .. pat .. "(%s+)(%a+)", function(sp, sp2, w)
      if c[1] == "gonna" and w:lower() == "go" then return nil end
      return sp .. c[2] .. sp2 .. w
    end)
    text = text:gsub("([,.;!?]%s+)" .. pat .. "(%s+)(%a+)", function(pre, sp2, w)
      if c[1] == "gonna" and w:lower() == "go" then return nil end
      return pre .. c[2] .. sp2 .. w
    end)
  end
  text = text:gsub("%f[%w][Gg]2[Gg]%f[%W]", "gtg")
  text = text:gsub("%f[%w][Ll]2[Pp]%f[%W]", "learn the craft")
  return text
end

function ns.Normalize(text)
  if not fixCompiled then fixCompiled = E.Compile(fixRules) end
  text = expandDigitShorthand(text)
  return E.Apply(E.MapWords(E.MapWords(text, squash), undrop), fixCompiled)
end

local concat, random = table.concat, math.random

---------------------------------------------------------------------------
-- Protected spans: links, colour codes, textures, {raid marks} and %t pass through untouched.
---------------------------------------------------------------------------
local MINOR_WORDS = { of = true, the = true, ["and"] = true }
local nameIndex
local function buildNameIndex()
  nameIndex = {}
  local src = ns.protectedNames or {}
  for _, kind in ipairs({ "any", "caps" }) do
    for _, name in ipairs(src[kind] or {}) do
      local first = name:lower():match("^[%a]+")
      local list = nameIndex[first]
      if not list then list = {}; nameIndex[first] = list end
      list[#list + 1] = { lower = name:lower(), len = #name, caps = kind == "caps" }
    end
  end
  for alias, full in pairs(src.aliases or {}) do
    local list = nameIndex[alias]
    if not list then list = {}; nameIndex[alias] = list end
    list[#list + 1] = { lower = alias, len = #alias, to = full }
  end
  for _, list in pairs(nameIndex) do
    table.sort(list, function(a, b) return a.len > b.len end)
  end
end

-- Stashes known WoW proper names (Lexicon/Names.lua), longest match first. A possessive "'s" may follow.
local function protectNames(text, stash)
  if not nameIndex then buildNameIndex() end
  local out, pos, len = {}, 1, #text
  while pos <= len do
    local s, e = text:find("^[%a]+", pos)
    local prev = pos > 1 and text:sub(pos - 1, pos - 1) or ""
    local matched
    if s and not prev:find("[%w']") then
      local list = nameIndex[text:sub(s, e):lower()]
      if list then
        for _, c in ipairs(list) do
          local cand = text:sub(pos, pos + c.len - 1)
          local nxt = text:sub(pos + c.len, pos + c.len)
          local okEnd = not nxt:find("[%w]") and (nxt ~= "'" or not text:sub(pos + c.len + 1, pos + c.len + 1):find("^[^s]"))
          if cand:lower() == c.lower and okEnd then
            local capsOk = true
            if c.caps then
              for w in cand:gmatch("%a+") do
                if not w:find("^%u") and not MINOR_WORDS[w] then capsOk = false; break end
              end
            end
            if capsOk then
              out[#out + 1] = stash(c.to or cand)
              pos = pos + c.len
              matched = true
              break
            end
          end
        end
      end
    end
    if not matched then
      local step = s and e or pos
      out[#out + 1] = text:sub(pos, step)
      pos = step + 1
    end
  end
  return concat(out)
end

function E.Protect(text)
  local saved, n = {}, 0
  local function stash(s) n = n + 1; saved[n] = s; return "\1" .. n .. "\2" end
  text = text:gsub("|c%x%x%x%x%x%x%x%x|H.-|h.-|h|r", stash)
  -- modern colour-name escapes ("|cnIQ4:|Hitem:...|h[Name]|h|r") as well as the hex form
  text = text:gsub("|cn[%w_]+:|H.-|h.-|h|r", stash)
  text = text:gsub("|cn[%w_]+:", stash)
  text = text:gsub("|K.-|k", stash)
  text = text:gsub("|n", stash)
  text = text:gsub("|H.-|h.-|h", stash)
  text = text:gsub("|T.-|t", stash)
  text = text:gsub("|A.-|a", stash)
  text = text:gsub("|c%x%x%x%x%x%x%x%x", stash)
  text = text:gsub("|r", stash)
  text = text:gsub("{%a+}", stash)
  text = text:gsub("%%t", stash)
  text = text:gsub("%f[%w]%d[%d:]*%s?[AaPp][Mm]%f[%W]", stash)
  -- numbers with a letter suffix ("5k", "1.5m", "2x", "3rd") are one token, not a number plus a word ("5k" -> "5very well")
  text = text:gsub("%f[%w]%d[%d%.,]*[kKmMbBxX]%f[%W]", stash)
  text = text:gsub("%f[%w]%d+[sS][tT]%f[%W]", stash)
  text = text:gsub("%f[%w]%d+[nN][dD]%f[%W]", stash)
  text = text:gsub("%f[%w]%d+[rR][dD]%f[%W]", stash)
  text = text:gsub("%f[%w]%d+[tT][hH]%f[%W]", stash)
  text = text:gsub("%b()", stash)
  text = text:gsub("<[^<>\n]+>", stash)
  text = text:gsub("^//.*$", stash)
  text = text:gsub("(%s)(//.*)$", function(sp, rest) return sp .. stash(rest) end)
  text = protectNames(text, stash)
  return text, saved
end

function E.UpperStash(saved)
  local up = {}
  for i, v in pairs(saved) do
    if v:find("[|{%%]") or v:find("^/") then up[i] = v else up[i] = v:upper() end
  end
  return up
end

function E.Restore(text, saved)
  return (text:gsub("\1(%d+)\2", function(i) return saved[tonumber(i)] end))
end

---------------------------------------------------------------------------
-- Tokens and case
---------------------------------------------------------------------------
local function tokenize(text)
  local toks, pos = {}, 1
  while pos <= #text do
    local s, e = text:find("^%a[%a']*", pos)
    if s then
      toks[#toks + 1] = { w = true, t = text:sub(s, e) }
    else
      s, e = text:find("^[^%a]+", pos)
      toks[#toks + 1] = { t = text:sub(s, e) }
    end
    pos = e + 1
  end
  return toks
end

-- Personal-pronoun objects recognized by the `{obj}` splice (see E.Apply below). Deliberately
-- a small fixed set, not "any following word": the object-attachment bug this fixes only shows
-- up with a pronoun directly after the verb ("heal you"), never with a full noun phrase
-- ("heal the wounded", "carry the flag" read fine either word order), so a narrower match is
-- safer than guessing at arbitrary following words.
local SEPARABLE_PARTICLES = { up = true, down = true, out = true, off = true, away = true, aside = true, apart = true, together = true, forth = true }
local OBJECT_PRONOUNS = { you = true, him = true, her = true, them = true, us = true, me = true, it = true, thee = true }

-- Bare single-word prepositions that cannot stand on their own without a following object
-- ("I will cry out a warning to." is ungrammatical). Recognized only when immediately before
-- a trailing "{obj}" placeholder at the very end of a `to` string (see E.Apply below) - if the
-- sentence truly has no object at all (not even a pronoun or noun phrase), the preposition is
-- dropped along with the placeholder so the phrase still reads as a complete sentence
-- ("cry out a warning to {obj}" -> "cry out a warning" rather than the dangling "...warning to.").
local TRAILING_PREPOSITIONS = {
  to = true, ["for"] = true, on = true, upon = true, unto = true, into = true,
  at = true, with = true, toward = true, towards = true, against = true, of = true,
}

local function matchCase(src, to)
  if to == "" then return "" end
  if src == "I" or src:find("^I'") or src:find("^I ") then return to end
  -- a typed acronym ("LFM") expands to a normal phrase, not a shouted one
  if #src > 1 and #src <= 4 and not src:find("%s") and src:find("%a") and src == src:upper() and to:find(" ") then
    return (to:gsub("^([^%a]*)(%a)", function(a, b) return a .. b:upper() end))
  end
  if #src > 1 and src:find("%a") and src == src:upper() then return to:upper() end
  if src:find("^%u") then
    return (to:gsub("^([^%a]*)(%a)", function(a, b) return a .. b:upper() end))
  end
  return to
end
E.MatchCase = matchCase

-- Post-process pass shared by every voice that has a gendered term of address (Dwarf's
-- "lad"/"lass" and similar): swaps a voice's own gendered words for the correct one when the
-- line is being said to a known-gender listener (ctx.targetGender), case-preserved via
-- E.MatchCase. `swaps` is `{ female = { word = replacement, ... }, male = { ... } }` - each side
-- only lists the words that need to change *for that target*, so a dwarf greeting someone whose
-- sex isn't known (ctx.targetGender == nil) is left exactly as it is today. Caveat: this is a
-- whole-string word swap, so it can also "correct" a word the player used about a third party
-- (e.g. "that lad over there") rather than the person being addressed - accepted the same way
-- Dwarf's original version was, since distinguishing the two would need real sentence parsing.
function E.AddressForTarget(s, targetGender, swaps)
  local map = swaps and swaps[targetGender]
  if not map then return s end
  return (s:gsub("%a+", function(w)
    local to = map[w:lower()]
    if to then return matchCase(w, to) end
  end))
end

---------------------------------------------------------------------------
-- Rule lists: { "phrase", "replacement" | { choices } | function(src), chance = 0..1 }
-- Phrases are whole words, case-insensitive; the longest phrase starting at a word wins.
---------------------------------------------------------------------------
function E.Compile(list)
  local c = { by = {} }
  for idx, r in ipairs(list) do
    local words = {}
    for w in r[1]:lower():gmatch("[%a']+") do words[#words + 1] = w end
    local rule = { words = words, n = #words, to = r[2], chance = r.chance or 1, idx = idx, whole = r.whole, obj = r.obj, verb = r.verb, keep = r.keep, keepInf = r.keepInf, keepTo = r.keepTo }
    local bucket = c.by[words[1]]
    if not bucket then bucket = {}; c.by[words[1]] = bucket end
    bucket[#bucket + 1] = rule
  end
  for _, bucket in pairs(c.by) do
    table.sort(bucket, function(a, b)
      if a.n ~= b.n then return a.n > b.n end
      return a.idx < b.idx
    end)
  end
  return c
end

-- Everyday speech: the short things players actually type (yes/no, thanks, wait, heal me, lol,
-- gg...). Each voice supplies one reply list per group below and E.Everyday expands it into
-- rules for every trigger in that group, including the neutral forms the lexicon normalizes
-- to (ty -> thanks, brb -> back shortly, gg -> well fought), so nothing generic leaks through
-- a voice. Appended after a voice's own rules, so hand-written rules for the same phrase
-- still win ties in E.Compile.
E.EverydayGroups = {
  { "yes", { "yes", "yeah", "yep", "yup", "aye", "indeed" } },
  { "no", { "no", "nope", "nah" } },
  { "ok", { "okay", "ok", "alright", "very well" } },
  { "nice", { "nice", "cool", "awesome", "great", "amazing", "sweet", "neat" } },
  { "laugh", { "lol", "haha", "ha", "hehe", "lmao", "ha ha", "hah", "heh" } },
  { "careful", { "careful", "watch out", "be careful", "look out" } },
  { "behind", { "behind you" } },
  { "heal", { "heal me", "need healing", "need heals", "need a heal" } },
  { "mana", { "need mana", "out of mana", "oom", "low on mana" } },
  { "back", { "i'm back", "i am back", "back now" } },
  { "brb", { "back shortly", "back in a moment", "be right back", "i will return shortly" } },
  { "afk", { "away for a moment", "stepping away a moment", "stepping away", "away from my post" } },
  { "wp", { "well fought", "well done", "good work", "fine work", "nice work", "good job", "well earned", "a fine fight", "good fight" } },
  { "yw", { "you are welcome", "you're welcome", "no trouble", "no problem", "no worries" } },
  { "idk", { "i do not know", "i don't know", "no idea", "not sure" } },
  { "agree", { "i agree", "agreed", "me too", "same", "same here" } },
  { "maybe", { "maybe", "perhaps" } },
  { "ofcourse", { "of course", "sure", "certainly" } },
  { "noway", { "no way" } },
  { "really", { "really", "seriously" } },
  { "wow", { "wow", "whoa", "by the ancestors", "by the spirits", "great spirits" } },
  { "damn", { "damn", "dammit", "ugh", "crap" } },
  { "ohno", { "oh no", "uh oh" } },
  { "stop", { "stop", "halt" } },
  { "go", { "let's go", "let us go", "come on", "hurry", "hurry up", "move out", "let's move" } },
  { "attack", { "attack", "kill it", "get them" } },
  { "run", { "run", "flee", "run away", "get out" } },
  { "whatever", { "whatever", "i don't care", "i do not care" } },
  { "friend", { "friend" } },
  { "friends", { "friends", "everyone", "all of you" } },
  { "please", { "please", "i beg you" } },
  { "wait", { "wait", "hold on", "one moment", "hang on", "wait for me" } },
  { "help", { "help", "help me" } },
  { "ready", { "ready", "i'm ready", "i am ready", "are we ready" } },
  { "where", { "where are you", "where is everyone", "where are you all" } },
  { "follow", { "follow me" } },
  { "omw", { "on my way", "on the way" } },
  { "inc", { "incoming" } },
  { "sorry", { "sorry", "my bad", "i'm sorry", "i am sorry", "apologies", "sorry about that", "sorry for that", "so sorry", "my apologies" } },
  { "wb", { "welcome back" } },
  { "welcome", { "welcome" } },
  { "thanks", { "thanks", "thank you", "many thanks", "thanks a lot", "thanks so much", "thank you so much", "thank you very much", "thanks again", "thx", "ty" } },
  { "congrats", { "congratulations", "congrats", "gz", "grats", "gratz", "well deserved" } },
  { "disagree", { "i disagree", "disagreed", "i don't think so", "i do not think so", "not really", "i don't agree" } },
  { "goodluck", { "good luck", "good fortune" } },
  { "gtg", { "i must be off", "i have to go", "gotta go", "i must go" } },
  { "fight", { "let's fight", "to battle", "fight" } },
  -- short questions: these leak through as plain text in every voice otherwise
  { "why", { "why", "why not", "but why" } },
  { "what", { "what", "what now", "what happened", "what is it" } },
  { "howlong", { "how long", "how much longer", "how long will this take" } },
  { "who", { "who", "who is that", "who was that", "who are you" } },
  { "anyone", { "anyone", "anybody", "anyone there", "anybody there" } },
}

-- replies._tails = { ", mon", ", ya hear" } multiplies every plain reply with the voice's own
-- tag-ons so short remarks don't repeat themselves; replies that are emotes (*...*), end in a
-- mark, or already end with the tag are left as they are.
local function withTails(list, tails)
  if not tails or #tails == 0 then return list end
  local out = {}
  for _, r in ipairs(list) do
    out[#out + 1] = r
    if not r:find("^%*") and not r:find("[%*%?!%.]$") then
      local lr = r:lower()
      for _, t in ipairs(tails) do
        local word = t:lower():match("(%a[%a' ]*)%s*$") or ""
        if word == "" or not lr:find(word .. "$") then out[#out + 1] = r .. t end
      end
    end
  end
  return out
end

function E.Everyday(replies, rules)
  rules = rules or {}
  local tails = replies._tails
  for _, g in ipairs(E.EverydayGroups) do
    local r = replies[g[1]]
    if r then
      if type(r) == "table" and g[1] ~= "friend" and g[1] ~= "friends" then r = withTails(r, tails) end
      for _, trigger in ipairs(g[2]) do rules[#rules + 1] = { trigger, r, whole = true } end
    end
  end
  return rules
end

-- Noun/verb disambiguation for verb rules (`verb = true`, set by Loom/Pipeline.lua's verbRules).
-- English verbs like "shot", "run", "heal", "kill" double as nouns; a verb swap on the noun reading
-- gives "a cheap loosed an arrow". The previous word decides: a determiner/possessive/number or a
-- common adjective directly before the word means it is the noun and the verb rule must not fire.
-- Deliberately excludes "this/that/her/all", which can just as well precede a verb.
local NOUN_BEFORE = {}
for w in ([[a an the my your his our their its some any no another every each one two three four five
  several many few more other same whole entire big small quick cheap good bad great nice long short final first
  last next new old hard easy solid clean nasty lucky fast slow full huge major minor free perfect clutch massive
  tiny sweet epic crazy insane decent proper real total complete clear lone single double triple big wasted
  nice solid sick wild random sudden critical heavy light mortal killing]]):gmatch("%a+") do NOUN_BEFORE[w] = true end

local function nounContext(toks, i)
  local sep, prev = toks[i - 1], toks[i - 2]
  return sep and not sep.w and sep.t == " " and prev and prev.w and NOUN_BEFORE[prev.t:lower()] or false
end
E.NounContext = nounContext

-- `saved` is optional: when given (the same stash array E.Protect/E.Restore use), each
-- matched replacement is stashed and swapped for a "\1N\2" placeholder instead of being
-- spliced in directly, so no later pass (lexicon, voice grammar, another E.Apply call) can
-- re-match words inside it. Used for custom player substitutions, which must win outright.
-- `budget` is optional: `{ cap = 0..1, total = wordCount, used = 0 }`. Once `used/total` would
-- reach `cap`, further (non-`whole`) matches are left untouched instead of applied, and every
-- applied match adds its word count to `used` - see Loom/Pipeline.lua's density-budget stages
-- (phrases, morphology/semantics, phonology), which are the "optional flavor" layers meant to
-- back off on long/already-busy sentences. Legacy voices never pass a budget, so they are
-- unaffected.
function E.Apply(text, compiled, saved, budget)
  local toks, out, i = tokenize(text), {}, 1
  local overBudget = budget and budget.total and budget.total > 0 and (budget.used / budget.total) >= budget.cap
  while i <= #toks do
    local tk, done = toks[i], false
    local bucket = (not overBudget) and tk.w and compiled.by[tk.t:lower()]
    if bucket then
      for _, r in ipairs(bucket) do
        local j, ok = i, true
        for k = 2, r.n do
          local sep, nxt = toks[j + 1], toks[j + 2]
          if not (sep and not sep.w and sep.t == " " and nxt and nxt.w and nxt.t:lower() == r.words[k]) then
            ok = false
            break
          end
          j = j + 2
        end
        -- `whole` rules stand in for a complete remark ("sure" -> "Obviously"), so they only
        -- fire when the phrase is a whole clause: nothing but punctuation on either side.
        if ok and r.verb and nounContext(toks, i) then ok = false end
        -- "go to work", "back to work", "at work": the place, not the verb, so it stays as typed.
        if ok and r.verb and E.KeepGoTo[toks[i].t:lower()] then
          local p, pp = toks[i - 2], toks[i - 4]
          if p and p.w and (E.PlaceLead[p.t:lower()] or (p.t:lower() == "to" and pp and pp.w and E.PlaceLead[pp.t:lower()])) then ok = false end
        end
        -- Some verbs only mean the same thing in their own company: "wait until", "help me kill".
        -- `keep` lists the words after which the plain verb stays; `keepInf` keeps it when an object
        -- pronoun and then a bare verb follow ("help me kill", not "stand with me slay").
        if ok and r.keep then
          local nx = toks[j + 2]
          if nx and nx.w and r.keep[nx.t:lower()] then ok = false end
        end
        if ok and r.keepTo then
          local t, d = toks[j + 2], toks[j + 4]
          if t and t.w and t.t:lower() == "to" and d and d.w and E.KeepGoTo[d.t:lower()] then ok = false end
        end
        if ok and r.keepInf then
          local o, v = toks[j + 2], toks[j + 4]
          if o and o.w and OBJECT_PRONOUNS[o.t:lower()] and v and v.w and E.BareVerbs[v.t:lower()] then ok = false end
        end
        if ok and r.whole then
          local before, after = toks[i - 1], toks[j + 1]
          if before and (before.w or not before.t:find("[,%.!%?;:%-]")) then ok = false end
          if after and (after.w or not after.t:find("[,%.!%?;:%-]")) then ok = false end
        end
        if ok then
          local parts = {}
          for k = i, j do parts[#parts + 1] = toks[k].t end
          local src = concat(parts)
          local consumedThrough = j
          if random() <= r.chance then
            local to = r.to
            if type(to) == "table" then to = to[random(#to)] end
            if type(to) == "function" then to = to(src) end
            local sep, nxt = toks[j + 1], toks[j + 2]
            local objFollows = sep and not sep.w and sep.t == " " and nxt and nxt.w
            -- `obj = true` verb targets carry a "{obj}" placeholder for a phrasal verb whose
            -- particle must come AFTER the object pronoun ("patch {obj} up" -> "patch you up",
            -- not the ungrammatical "patch up you" a plain trailing-append would produce). If a
            -- recognized object pronoun immediately follows, splice its own (already-voiced)
            -- form into the placeholder and consume it so the main loop doesn't see it twice;
            -- otherwise collapse the placeholder away so the phrase still reads fine on its own
            -- ("I will patch up." for a bare "I will heal.").
            -- A transitive verb whose target is a plain "verb particle" ("gather up") gets the same
            -- treatment without anyone writing the placeholder: "gather up" + "him" -> "gather him up".
            -- Phrases with an article or possessive ("turn the blow aside") are left alone.
            if r.obj and objFollows and type(to) == "string" and not to:find("{obj}", 1, true) then
              local prefix, particle = to:match("^(.-)%s+(%a+)$")
              if prefix and SEPARABLE_PARTICLES[particle:lower()] and not prefix:find("[%.,]") then
                local blocked = false
                for w in prefix:lower():gmatch("%a+") do
                  if NOUN_BEFORE[w] then blocked = true end
                end
                if not blocked then to = prefix .. " {obj} " .. particle end
              end
            end
            if r.obj and type(to) == "string" and to:find("{obj}", 1, true) then
              local objWord = nxt and nxt.w and nxt.t:lower()
              if sep and not sep.w and sep.t == " " and objWord and OBJECT_PRONOUNS[objWord] then
                local objOut, objBucket = nxt.t, compiled.by[objWord]
                if objBucket then
                  for _, orule in ipairs(objBucket) do
                    if orule.n == 1 then
                      local oto = orule.to
                      if type(oto) == "table" then oto = oto[random(#oto)] end
                      if type(oto) == "function" then oto = oto(nxt.t) end
                      if random() <= orule.chance then objOut = matchCase(nxt.t, oto) end
                      break
                    end
                  end
                end
                to = to:gsub("{obj}", (objOut:gsub("%%", "%%%%")))
                consumedThrough = j + 2
              else
                -- No pronoun follows. If a full noun-phrase object follows instead (a real word,
                -- just not a recognized pronoun - "heal the wounded soldier"), only the
                -- placeholder is stripped: the trailing preposition before it must stay, since
                -- the noun phrase needs it ("...warning to the wounded soldier"). The universal
                -- dangling-preposition strip below handles the fully-bare case.
                to = (to:gsub("%s*{obj}%s*", " "):gsub("^%s+", ""):gsub("%s+$", ""))
              end
            end
            -- Fix for `obj = true` entries only (verbs explicitly marked as taking an object) -
            -- NOT universal, since whole-phrase idioms can legitimately end in a word that looks
            -- like a preposition ("what cub up to" must stay intact). A `to` phrase that ends in
            -- a bare preposition ("cry out a warning to", "hold the line for") is ungrammatical
            -- with nothing following it at all - no pronoun, no noun phrase, just end-of-clause
            -- punctuation ("I will cry out a warning to."). Drop that single trailing preposition
            -- in that case only; if a pronoun or noun phrase follows, it needs the preposition.
            -- This also means an existing "ends in a bare preposition" verb entry only benefits
            -- once its author adds `obj = true` (the literal "{obj}" placeholder is not required).
            if r.obj and not objFollows and type(to) == "string" then
              local prefix, prep = to:match("^(.-)%s+(%a+)%s*$")
              if prefix and TRAILING_PREPOSITIONS[prep:lower()] then
                to = prefix
              end
            end
            local cased = matchCase(src, to)
            -- a whole-remark reply dropped mid-message ("ok, on my way" -> "dabu, i march")
            -- should not keep its sentence-initial capital, except for "I"
            if r.whole and toks[i - 1] and not src:find("^%u") and not cased:find("^I%f[%A]") then
              cased = cased:gsub("^%u", string.lower)
            end
            if saved then
              local n = #saved + 1
              saved[n] = cased
              out[#out + 1] = "\1" .. n .. "\2"
            else
              out[#out + 1] = cased
            end
            if budget then budget.used = budget.used + r.n end
          else
            out[#out + 1] = src
          end
          i, done = consumedThrough + 1, true
          break
        end
      end
    end
    if not done then out[#out + 1] = tk.t; i = i + 1 end
  end
  return concat(out)
end

-- fn(word) -> replacement or nil, for every word.
function E.MapWords(text, fn)
  return (text:gsub("%a[%a']*", function(w) return fn(w) end))
end

---------------------------------------------------------------------------
-- Tidy: spacing, doubled commas, capital letters (not after "..." so trailing off stays lower-case)
---------------------------------------------------------------------------
-- An opening phrase ("my apologies", "so be it") gets a comma when a new clause follows it.
local introPhrases = {
  "my apologies", "my fault", "forgive me", "forgive me, i was grooming", "i was grooming", "my flippers slipped",
  "i flapped too soon", "forrgive me, i was grrooming", "forgive me, i was grrooming", "forrgive me, i was grooming", "pardon me", "so be it", "quite so", "if i must", "very well", "dabu", "irie", "kek",
  "hoh", "hah", "orrk", "cluck", "bawk", "mrrp", "mrrow", "how amusing", "well fought", "well met", "well hunted",
  "my thanks", "i am obliged", "indeed", "certainly", "naturally", "aye", "zug zug", "aho", "tsk", "fowl-up",
  "i meant to do that", "watch ya back", "walk with care", "no worry", "no matter", "it is no burden",
  "not at all", "of course", "barry sorry", "back in a moment", "back shortly", "back soon", "thanks pod-mate",
  "good fight cub",
}
local startsClause = {
  barry = true, need = true, da = true, dat = true, dis = true, ["i'll"] = true, ["don't"] = true, please = true,
  i = true, ["i'm"] = true, ["i've"] = true, we = true, you = true, the = true, it = true, my = true, he = true,
  she = true, they = true, that = true, this = true, there = true, me = true, us = true,
}
local function ci(p) return (p:gsub("%a", function(c) return "[" .. c:upper() .. c:lower() .. "]" end):gsub("%-", "%%-")) end
local introPats = {}
for i, p in ipairs(introPhrases) do introPats[i] = "%f[%a](" .. ci(p) .. ")%f[%A](%s+)([%a']+)" end

-- helper verbs that must never appear side by side: "is be", "do does", "has have", "will would"
local auxFamily = {}
for fam, words in pairs({
  be = "be been am is are was were",
  ["do"] = "do does did",
  have = "have has had",
  will = "will would shall",
  can = "can could",
}) do
  for w in words:gmatch("%S+") do auxFamily[w] = fam end
end

local vocatives = {}
for w in ("friend friends cub cubs mon bruddah bruddahs brother brothers clanmate clanmates packmate packmates pod-mate pod-mates flockmate flockmates colleague colleagues"):gmatch("%S+") do vocatives[w] = true end

local GROUP_NOUNS = {}
for w in ("band party company crew circle coven warband group squad team outfit congregation tribe pack herd clan cabal fellowship"):gmatch("%a+") do GROUP_NOUNS[w] = true end

function E.Tidy(s)
  for _, pat in ipairs(introPats) do
    s = s:gsub(pat, function(phrase, sp, nxt)
      if startsClause[nxt:lower()] then return phrase .. "," .. sp .. nxt end
    end)
  end
  s = s:gsub("%s+", " ")
  -- a two-word-or-longer clause said twice in a row ("my mistake, my mistake") is two rules landing on one phrase
  s = s:gsub("(%a[%a']*%s+[%a%s']-)%s*,%s*(%a[%a']*%s+[%a%s']-)(%f[%A])", function(c1, c2, tail)
    if c1:lower() == c2:lower() and c1:find(" ") then return c1 .. tail end
  end)
  -- "I'm sorry" said by a voice that says "me" and turns "my fault" into "me fault"
  s = s:gsub("%f[%a]([Mm])e [Mm]e fault", "%1e sorry")
  s = s:gsub("%f[%a]([Ww]ar) [Ww]ar%f[%A]", "%1")
  -- an opener ("Bah, ") leaves the next clause lowercase
  s = s:gsub("^(%u%a+), (%u)(%l)", function(w, c, r)
    if w == "Bah" or w == "Blast" or w == "Hmph" or w == "Ugh" or w == "Argh" then return w .. ", " .. c:lower() .. r end
  end)
  -- "join my band for the war band": group and raid both got renamed to the same noun
  s = s:gsub("%f[%a]([%a%-]+) (for the) war ([%a%-]+)", function(w1, mid, w2)
    if GROUP_NOUNS[w1:lower()] and GROUP_NOUNS[w2:lower()] then return w1 .. " " .. mid .. " raid" end
  end)
  s = s:gsub("%f[%a]([%a%-]+) (for) war ([%a%-]+)", function(w1, mid, w2)
    if GROUP_NOUNS[w1:lower()] and GROUP_NOUNS[w2:lower()] then return w1 .. " " .. mid .. " raid" end
  end)
  -- "this gear" becomes the plural phrase "arms and armor", so its demonstrative has to follow
  s = s:gsub("%f[%a]([Tt])his (arms and)", function(t, rest) return (t == "T" and "These " or "these ") .. rest end)
  s = s:gsub("%f[%a]([Tt])hat (arms and)", function(t, rest) return (t == "T" and "Those " or "those ") .. rest end)
  -- after a vocative ("well fought friends that was mighty") the next clause needs a comma
  s = s:gsub("(%a[%a%-']*)(%s+)([TtDd]h?at)(%s+)(%a+)", function(prev, sp, that, sp2, nxt)
    local n = nxt:lower()
    if vocatives[prev:lower()] and (n == "was" or n == "is" or n == "be" or n == "were") then
      return prev .. "," .. sp .. that .. sp2 .. nxt
    end
  end)
  -- collapse accidental repeats ("pod-mate pod-mate", "lad lad", "mon mon"), but keep legitimate
  -- "had had" / "that that", and doubled helper verbs two rules produced together ("ya be is", "me do does")
  do
    local out, prev, pos = {}, nil, 1
    while true do
      local a, b = s:find("[%w'%-]+", pos)
      if not a then out[#out + 1] = s:sub(pos); break end
      local word = s:sub(a, b)
      local gap = s:sub(pos, a - 1)
      local lw = word:lower()
      local family = auxFamily[lw]
      if prev == lw and #lw >= 3 and lw ~= "that" and lw ~= "had" and gap:find("^%s+$") then
        -- drop the repeat and its gap
      elseif family and prev and prev ~= lw and auxFamily[prev] == family and gap:find("^%s+$") then
        -- "is be" / "be is" -> the dialect form if either is, else the first one
        if lw == "be" or lw == "been" then
          out[#out] = out[#out]:gsub("[%w'%-]+$", word)
          prev = lw
        end
      else
        out[#out + 1] = gap .. word
      end
      prev, pos = lw, b + 1
    end
    s = table.concat(out)
  end
  s = s:gsub("%s+([,%.!%?;:])", "%1")
  s = s:gsub("^[%s,;:]+", "")
  s = s:gsub(",%s*,", ",")
  s = s:gsub("[,;:]%s*([%.!%?])", "%1")
  -- a reply that carries its own "?" or "!" ("why?" -> "Why, lad?") must not double up with the
  -- mark the player typed: "Why, lad??" / "Why, lad?." -> "Why, lad?"
  s = s:gsub("%?%?+", "?"):gsub("([%?!])%.(%f[^%.])", "%1"):gsub("(%f[%.])%.%?", "?")
  s = s:gsub("([^%.%s])%.%.([^%.])", "%1.%2")
  s = s:gsub("%s+$", "")
  -- "a idle" -> "an idle" (words starting with a vowel sound; one/once/eu- stay "a")
  s = s:gsub("(%f[%a])([Aa])(%s+)([AaEeIiOo]%a*)", function(_, art, sp, word)
    local lw = word:lower()
    if lw == "one" or lw == "once" or lw:find("^eu") then return nil end
    return art .. "n" .. sp .. word
  end)
  -- "an mighty" -> "a mighty" (a swap can leave "an" before a consonant sound; silent-h words and
  -- acronyms such as "an NPC" keep "an")
  s = s:gsub("(%f[%a])([Aa])n(%s+)([b-df-hj-np-tv-zB-DF-HJ-NP-TV-Z][%w%-']*)", function(_, art, sp, word)
    local lw = word:lower()
    if word:find("^%u%u") or lw:find("^hour") or lw:find("^hono") or lw:find("^heir")
        or lw:find("^honest") or lw:find("^herb") then
      return nil
    end
    return art .. sp .. word
  end)
  s = s:gsub("^([^%a\1]*)(%l)", function(a, b) return a .. b:upper() end)
  s = s:gsub("()([%.!%?]+)(%s+)([\"']?)(%l)", function(_, p, sp, q, c)
    if p == "..." then return nil end
    return p .. sp .. q .. c:upper()
  end)
  return s
end

function E.EndsWithMark(s)
  return s:find("[%.!%?][\"']?$") ~= nil
end

---------------------------------------------------------------------------
-- Racial saying OOC gloss: when the player opts in (Data/Settings.lua's d.racialGloss),
-- an in-universe phrase like "Lok'tar ogar" gets a plain-English aside in parentheses right
-- after it - "Lok'tar ogar (victory or death)!" - and the rest of the line continues normally
-- past the closing ")". Off (the default) leaves sayings untranslated.
-- Longest phrase first: "Lok'tar ogar" is tried before the shorter "Lok'tar" it contains, so
-- the short entry can't match first and leave " ogar" stranded outside the gloss.
local racialSayings = {
  { "Lok'tar ogar", "victory or death" },
  { "Throm-ka", "well met" },
  { "Aka'Magosh", "peace be with you until we meet again" },
  { "zug zug", "understood" },
  { "Gol'kosh", "curse it" },
  { "Lok'tar", "victory" },
  { "dabu", "it is done" },
  { "Ishnu-alah", "may the stars watch over you" },
  { "Elune-adore", "blessings of Elune" },
  { "Ande'thoras-ethil", "the trees watch over you" },
  { "Anar'alah belore", "by the light of the sun" },
  { "Al diel shala", "rest well" },
  { "Shorel'aran", "until our paths cross again" },
  { "Anu belore dela'na", "the sun shines upon you" },
  { "Bal'a dash, malanore", "well met, dear one" },
  { "Selama ashal'anore", "peace be upon you" },
  { "Irie, mon", "all is well, friend" },
}

function E.GlossRacials(text)
  local saved, n = {}, 0
  for _, pair in ipairs(racialSayings) do
    local pat = "%f[%a]" .. ci(pair[1]) .. "%f[%A]"
    text = text:gsub(pat, function(m)
      n = n + 1
      saved[n] = m .. " (" .. pair[2] .. ")"
      return "\1g" .. n .. "\2"
    end)
  end
  for i = 1, n do text = text:gsub("\1g" .. i .. "\2", (saved[i]:gsub("%%", "%%%%"))) end
  return text
end

function E.Pick(list) return list[random(#list)] end

-- Lowercases a sentence's first letter, for tucking it after a mid-sentence preface ("By the
-- Light, " + s) - except when the sentence starts with the standalone pronoun "I" (plain,
-- or contracted as "I'm"/"I'll"/"I've"/"I'd"), which would otherwise turn into a stray
-- lowercase "i".
function E.LowerFirst(s)
  local word = s:match("^%a+")
  if word == "I" then return s end
  return s:sub(1, 1):lower() .. s:sub(2)
end

---------------------------------------------------------------------------
-- Sentence type: a light heuristic classifier, not full NLP. Lets a voice react
-- differently to a question, a command, a suggestion, or an exclamation instead
-- of only ever doing word-for-word swaps. Classified on the line as typed (before
-- translation swaps run), so punctuation and word order are still the player's own.
---------------------------------------------------------------------------
local whWords = { who = true, what = true, when = true, where = true, why = true, how = true, which = true }
local auxWords = {
  is = true, are = true, am = true, was = true, were = true, do_ = true, does = true, did = true,
  can = true, could = true, will = true, would = true, should = true, shall = true, has = true,
  have = true, had = true,
}
auxWords["do"] = true
local subjectWords = { i = true, you = true, we = true, he = true, she = true, they = true, it = true }
local imperativeVerbs = {}
for w in ("wait stop go come help follow kill attack run move heal interrupt pull watch look listen hold "
  .. "check use cast switch focus grab take bring tell give push hurry retreat spread stack avoid dodge "
  .. "block taunt trap kite nuke burn save pop res rez invite follow heal"):gmatch("%a+") do
  imperativeVerbs[w] = true
end

function E.SentenceType(text)
  local t = (text:gsub("^%s+", ""):gsub("%s+$", ""))
  if t == "" then return "statement" end
  local firstWord = t:match("^(%a+)")
  local fw = firstWord and firstWord:lower() or ""
  if fw == "lets" or t:find("^[Ll]et's") or t:find("^[Ll]et us%f[%A]") or t:find("[Ss]hall we")
    or t:find("[Hh]ow about") or t:find("[Ww]hy don'?t we") or t:find("[Ww]hy not")
    or t:find("[Mm]aybe we") or t:find("[Ww]hat if we") then
    return "suggestive"
  end
  if t:find("%?%s*$") then return "question" end
  if whWords[fw] then return "question" end
  local second = t:match("^%a+%s+(%a+)")
  if auxWords[fw] and second and subjectWords[second:lower()] then return "question" end
  if t:find("!%s*$") then return "exclamation" end
  if imperativeVerbs[fw] then return "imperative" end
  return "statement"
end

-- styles = { question = { lead = {...}, tail = {...}, chance = 0..1 }, imperative = {...}, ... }
-- Declarative per-voice table of lore-flavored lead-ins/tails for each sentence type. Purely
-- data: a voice supplies the phrase choices, this function does the (chance-gated) picking
-- and splicing so the random logic itself lives in one place, not copy-pasted per voice.
-- Suggestive openers a lead-in already implies ("I say we" already means "let's"), so they are
-- stripped from the front of the line before the new lead is spliced on, to avoid doubling up
-- ("The war band should let's go" -> "The war band should go"). The pronoun is matched loosely
-- (%a+) because an earlier translate pass may already have swapped "we" for "us" and similar.
local suggestiveStrip = {
  "^[Ll]et's%s+", "^[Ll]et %a+%s+", "^[Hh]ow about %a+%s+", "^[Ss]hall %a+%s+",
  "^[Ww]hy don'?t %a+%s+", "^[Mm]aybe %a+ should%s+", "^[Mm]aybe %a+%s+", "^[Ww]hat if %a+%s+",
}

function E.ApplySentenceStyle(s, kind, styles)
  local style = styles and styles[kind]
  if not style then return s end
  if random() >= (style.chance or 0.25) then return s end
  if style.lead then
    -- A colon/comma lead stacked onto a reply that is already a comma-joined compound (e.g. a
    -- combined greeting + "how are you" answer) piles up into an unreadable run-on sentence, so
    -- skip the lead in that case and let the already-flavorful reply stand on its own.
    local _, commaCount = s:gsub(",", "")
    if commaCount < 2 then
      if kind == "suggestive" then
        for _, pat in ipairs(suggestiveStrip) do
          local stripped = s:gsub(pat, "")
          if stripped ~= s then s = stripped; break end
        end
        s = s:gsub("%?%s*$", ".")
      end
      s = s:gsub("^(%u)", function(c) return c:lower() end)
      s = E.Pick(style.lead) .. " " .. s
    end
  end
  if style.tail then
    local bare, mark = s:match("^(.-)([%.!%?]*)$")
    s = bare .. mark .. " " .. E.Pick(style.tail)
  end
  return s
end

---------------------------------------------------------------------------
-- Shared: spoken-style contractions written out (races that speak in full sentences)
---------------------------------------------------------------------------
E.Uncontract = E.Compile({
  { "he's been", "he has been" }, { "she's been", "she has been" }, { "it's been", "it has been" },
  { "that's been", "that has been" }, { "there's been", "there has been" }, { "who's been", "who has been" },
  { "he's got", "he has got" }, { "she's got", "she has got" }, { "it's got", "it has got" },
  { "i'm", "I am" }, { "you're", "you are" }, { "we're", "we are" }, { "they're", "they are" },
  { "he's", "he is" }, { "she's", "she is" }, { "it's", "it is" }, { "that's", "that is" },
  { "there's", "there is" }, { "what's", "what is" }, { "who's", "who is" }, { "here's", "here is" },
  { "i've", "I have" }, { "you've", "you have" }, { "we've", "we have" }, { "they've", "they have" },
  { "i'll", "I will" }, { "you'll", "you will" }, { "he'll", "he will" }, { "she'll", "she will" },
  { "we'll", "we will" }, { "they'll", "they will" }, { "it'll", "it will" },
  { "i'd", "I would" }, { "you'd", "you would" }, { "we'd", "we would" }, { "they'd", "they would" },
  { "don't", "do not" }, { "doesn't", "does not" }, { "didn't", "did not" }, { "isn't", "is not" },
  { "aren't", "are not" }, { "wasn't", "was not" }, { "weren't", "were not" }, { "haven't", "have not" },
  { "hasn't", "has not" }, { "hadn't", "had not" }, { "won't", "will not" }, { "wouldn't", "would not" },
  { "couldn't", "could not" }, { "shouldn't", "should not" }, { "can't", "cannot" }, { "ain't", "is not" },
  { "let's", "let us" }, { "gonna", "going to" }, { "wanna", "want to" }, { "gotta", "have to" },
})

---------------------------------------------------------------------------
-- Races
-- ns.RegisterVoice{ key, label, raceTokens = {UnitRace tokens}, levels = {...}, translate = fn(text, level, ctx) }
-- ctx.extras is false when the line must be kept short (openers, closers and sounds are skipped).
---------------------------------------------------------------------------
function ns.RegisterVoice(def)
  ns.voices[def.key] = def
  ns.voiceOrder[#ns.voiceOrder + 1] = def.key
end

-- Race voices carry faction = "Horde" / "Alliance"; those of the other faction are hidden from
-- the pick lists (still usable if typed). Skyborne Elves have no faction and show for both.
function ns.VoiceListed(key)
  local v = ns.voices[key]
  if not v or not v.faction then return v ~= nil end
  local mine = UnitFactionGroup and UnitFactionGroup("player")
  return not mine or mine == v.faction
end

-- ns.voiceOrder filtered to the voices this character should see in menus.
function ns.ListedVoices()
  local out = {}
  for _, k in ipairs(ns.voiceOrder) do if ns.VoiceListed(k) then out[#out + 1] = k end end
  return out
end

-- "race", "class" or "form" (set on each voice's RegisterVoice call), or nil if unknown.
function ns.VoiceKind(key)
  local v = ns.voices[key]
  return v and v.kind
end

-- Everyday words the shared Lexicon turns into courtly wording ("thanks" -> "my thanks", "hi" ->
-- "greetings"). Only voices with meta.register = "formal" get that flavor; every other voice
-- keeps the plain word and says it in its own way.
local FORMAL_ONLY = {}
for w in ([[please don't|please dont|cya|bye|k|kk|dude|bro|bruh|okay|ok|cu|ily|bff|bestie|homie|bruv|mate|epic|awesome|sure|yup|yep|yes|nope|nah|hello|hi|hiya|howdy|goodbye|please|thanks|thank you|thx|ty|sorry|sry|my bad|welcome]]):gmatch("[^|]+") do
  FORMAL_ONLY[w] = true
end
local plainCompiled
function ns.Azerothize(text, voiceKey)
  local v = voiceKey and ns.voices[voiceKey]
  if not v or v.register == "formal" then
    if not lexiconCompiled then lexiconCompiled = E.Compile(lexiconRules) end
    return E.Apply(text, lexiconCompiled)
  end
  if not plainCompiled or plainCompiled.n ~= #lexiconRules then
    local list = {}
    for _, r in ipairs(lexiconRules) do
      local grand = type(r[2]) == "string" and (r[2]:find("plunder", 1, true) or r[2]:find("delve", 1, true) or (r[1] == "loot" and r[2] == "spoils"))
      if not grand and (type(r[1]) ~= "string" or not FORMAL_ONLY[r[1]:lower()]) then list[#list + 1] = r end
    end
    list[#list + 1] = { "please don't", "do not" }
    list[#list + 1] = { "please dont", "do not" }
    plainCompiled = E.Compile(list)
    plainCompiled.n = #lexiconRules
  end
  return E.Apply(text, plainCompiled)
end

-- Nicknames a voice uses for the other playable races, cute instead of cruel.
-- ns.nicknames[voiceKey] = { ["orc"] = "Toofman", ["blood elf"] = "Lost elf", ... }, set by Lexicon/Nicknames.lua.
local nicknameCache = {}
function E.Nicknames(voiceKey)
  if nicknameCache[voiceKey] then return nicknameCache[voiceKey] end
  local map = ns.nicknames and ns.nicknames[voiceKey]
  local list = {}
  if map then
    for word, to in pairs(map) do list[#list + 1] = { word, to } end
  end
  nicknameCache[voiceKey] = E.Compile(list)
  return nicknameCache[voiceKey]
end

function E.LevelValid(raceKey, level)
  local r = ns.voices[raceKey]
  if not r then return false end
  for _, l in ipairs(r.levels) do
    if l == level then return true end
  end
  return false
end

-- Speak(raceKey, level, text, max, opts) -> the line in character, never longer than max bytes
-- (falls back to dropping extras, then to the in-game terms only, then to the original line).
-- Runtime safety net: true when a translation still looks well-formed. Catches engine leaks
-- (template braces, pipeline NULs), stashed spans (links, names, numbers) lost or duplicated, an
-- emptied message, and a doubled function word ("the the", "to to"). A failing translation is
-- retried at a lighter level, then falls back to the plain text.
local DOUBLED_OK = { that = true, had = true }
local DOUBLED_BAD = { the = true, a = true, an = true, to = true, of = true, ["and"] = true, ["in"] = true,
  on = true, ["for"] = true, with = true, is = true, are = true, was = true, be = true, it = true, my = true,
  your = true, i = true, you = true, we = true, at = true, as = true, by = true, from = true }
function E.Sane(out, base)
  if out:find("[{}%z]") or out:find("^%s*$") then return false end
  local want = {}
  for n in base:gmatch("\1(%d+)\2") do want[n] = (want[n] or 0) + 1 end
  local got = {}
  for n in out:gmatch("\1(%d+)\2") do got[n] = (got[n] or 0) + 1 end
  for n, c in pairs(want) do if got[n] ~= c then return false end end
  local low, pos = out:lower(), 1
  while true do
    local _, e, w = low:find("([%a']+)", pos)
    if not w then break end
    local _, e2, w2 = low:find("^%s+([%a']+)", e + 1)
    if w2 == w and DOUBLED_BAD[w] and not DOUBLED_OK[w] then return false end
    pos = e + 1
  end
  return true
end

local function pipes(t) return select(2, t:gsub("|", "")) end

function E.Speak(raceKey, level, text, max, opts)
  opts = opts or {}
  local race = ns.voices[raceKey]
  if not race or text:find("^%s*$") then return text end
  if not E.LevelValid(raceKey, level) then level = "light" end
  local protected, saved = E.Protect(text)
  local base = ns.Normalize(protected)
  -- Custom player substitutions run first and are stashed (like links/colour codes) so that
  -- neither the global lexicon nor the voice's own word-swap tables can override them.
  if ns.ApplyCustomByKind then base = ns.ApplyCustomByKind(base, raceKey, saved) end
  if opts.ic ~= false then base = ns.Azerothize(base, raceKey) end

  local lighter
  for i, l in ipairs(race.levels) do
    if l == level and i > 1 then lighter = race.levels[i - 1] end
  end
  local attempts = { { level, true }, { level, false } }
  if lighter then attempts[#attempts + 1] = { lighter, false } end
  for _, attempt in ipairs(attempts) do
    local lvl, extras = attempt[1], attempt[2]
    -- `saved` is also handed to the voice itself (ctx.saved) so a pipeline-built voice
    -- (see Loom/Pipeline.lua) can stash its own spans (mid-sentence proper nouns) into the
    -- same stash array E.Protect/E.Restore use, restored together below in one pass.
    local out = E.Tidy(race.translate(base, lvl, { extras = extras, targetGender = opts.targetGender, saved = saved }))
    -- Druid forms don't capitalize: a bear or a chicken never learned its letters.
    if race.allLower then out = out:lower() end
    if E.Sane(out, base) then
      -- Hype shouts: uppercase everything, including stashed plain words (names, numbers), but never links,
      -- colour codes, raid marks or slash commands, which the client parses case-sensitively.
      local stash = saved
      if race.allUpper then
        out = out:upper()
        stash = E.UpperStash(saved)
      end
      out = E.Restore(out, stash)
      if opts.racialGloss then out = E.GlossRacials(out) end
      -- never hand the client a message whose |c/|H/|h/|r escapes were altered: it refuses to send it
      if pipes(out) ~= pipes(text) then
        if E.SanityLog then E.SanityLog(raceKey, lvl, text, out) end
      elseif not max or #out <= max then return out end
    elseif E.SanityLog then
      E.SanityLog(raceKey, lvl, text, out)
    end
  end
  local plain = E.Restore(E.Tidy(base), saved)
  if opts.racialGloss then plain = E.GlossRacials(plain) end
  if not max or #plain <= max then return plain end
  return text
end
