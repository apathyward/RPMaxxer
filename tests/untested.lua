-- Lists Lexicon entries that no phrase in tests/phrasepool.lua exercises yet.
--
--   lua5.1 tests/untested.lua [--limit=N] [--file=Slang]
--
-- A Lexicon trigger counts as tested when its text occurs (whole words, case-insensitive) in any
-- control, pool or batch line. A MAJOR update (docs/PROCESS.md) writes new pool lines for the
-- untested entries, then runs the whole pool (RPM_SAMPLE=all). Read-only. Exit code is always 0.

local limit, only = 15, nil
for _, a in ipairs(arg) do
  if a:match("^%-%-limit=%d+$") then limit = tonumber(a:match("%d+"))
  elseif a:match("^%-%-file=") then only = a:match("^%-%-file=(.+)$") end
end

local P = dofile("tests/phrasepool.lua")
local text = {}
for _, l in ipairs(P.control) do text[#text + 1] = l end
for _, l in ipairs(P.pool) do text[#text + 1] = l end
for _, b in ipairs(P.batches) do for _, l in ipairs(b.lines) do text[#text + 1] = l end end
local haystack = " " .. table.concat(text, " \n "):lower():gsub("[^%a'%d/]+", " ") .. " "

local total, untestedTotal = 0, 0
local files = {}
for f in io.popen("ls Lexicon/*.lua"):lines() do files[#files + 1] = f end
for _, f in ipairs(files) do
  local name = f:match("Lexicon/(.-)%.lua")
  if not only or name == only then
    local captured = {}
    local stub = { AddLexicon = function(list) for _, r in ipairs(list) do captured[#captured + 1] = r end end, AddFixes = function() end }
    local fn = loadfile(f)
    if fn then pcall(fn, "RPMaxxer", stub) end
    local n, un, sample = 0, 0, {}
    for _, r in ipairs(captured) do
      local key = type(r) == "table" and r[1]
      if type(key) == "string" and #key >= 3 then
        n = n + 1
        local pat = " " .. key:lower():gsub("[^%a'%d/]+", " "):gsub("^ ", ""):gsub(" $", "") .. " "
        if not haystack:find(pat, 1, true) then
          un = un + 1
          if #sample < limit then sample[#sample + 1] = key end
        end
      end
    end
    total, untestedTotal = total + n, untestedTotal + un
    print(("%-10s %4d entries, %4d untested%s"):format(name, n, un, #sample > 0 and ("  e.g. " .. table.concat(sample, " | ")) or ""))
  end
end
print(("\nTotal: %d entries, %d untested (%d%%)."):format(total, untestedTotal, total > 0 and math.floor(untestedTotal * 100 / total) or 0))
