-- Shared test corpus: the sentences every themed voice is scored against (accentcheck.lua, charter.lua,
-- gapreport.lua). Built per run from tests/phrasepool.lua:
--   3 control lines (always) + the regression lines (always) + the NEWEST 25-line batch (always) + a random sample of the rest of the pool.
-- Environment:
--   RPM_SEED=<n>|random   sample seed; default 1 (stable, used by selftest and the regression gate);
--                         "random" picks a fresh one and prints it so a review can be repeated
--   RPM_SAMPLE=<n>|all    size of the random sample (default 40); "all" runs the whole pool (major updates)
local P = dofile("tests/phrasepool.lua")

local seed = os.getenv("RPM_SEED") or "1"
if seed == "random" then
  seed = tostring(os.time() % 100000)
  io.stderr:write("corpus seed " .. seed .. " (repeat with RPM_SEED=" .. seed .. ")\n")
end
local sample = os.getenv("RPM_SAMPLE") == "all" and math.huge or tonumber(os.getenv("RPM_SAMPLE") or "") or 40

local CORPUS, rest = {}, {}
for _, l in ipairs(P.control) do CORPUS[#CORPUS + 1] = l end
for _, l in ipairs(P.regressions or {}) do CORPUS[#CORPUS + 1] = l end
local newest = P.batches[#P.batches]
for _, l in ipairs(newest and newest.lines or {}) do CORPUS[#CORPUS + 1] = l end
for _, l in ipairs(P.pool) do rest[#rest + 1] = l end
for i = 1, #P.batches - 1 do for _, l in ipairs(P.batches[i].lines) do rest[#rest + 1] = l end end

-- private generator so the sample never disturbs the voices' own math.random stream
local state = (tonumber(seed) or 1) * 2654435761 % 4294967296
local function rnd(n)
  state = (state * 1103515245 + 12345) % 2147483648
  return state % n + 1
end
for i = #rest, 2, -1 do
  local j = rnd(i)
  rest[i], rest[j] = rest[j], rest[i]
end
for i = 1, math.min(sample, #rest) do CORPUS[#CORPUS + 1] = rest[i] end

return CORPUS
