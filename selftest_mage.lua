local ns = {}
local frame = { RegisterEvent = function() end, SetScript = function() end }
CreateFrame = function() return frame end
UnitRace = function() return "Undead", "Scourge" end
UnitClass = function() return "Mage", "MAGE" end
UnitSex = function() return 2 end
geterrorhandler = function() return error end
SlashCmdList = {}

local files = {}
for line in io.lines("RPMaxxer.toc") do
  if line:match("%.lua%s*$") and not line:find("Interface\\", 1, true) then
    files[#files + 1] = (line:gsub("\\", "/"):gsub("%s+$", ""))
  end
end
for _, f in ipairs(files) do assert(loadfile(f))("RPMaxxer", ns) end

local E = ns.Loom

local sentences = {
  "I will heal you.",
  "I will protect you.",
  "I will teleport you.",
  "I will shoot you.",
  "I will carry you.",
  "I will help you.",
  "I will rescue you.",
  "I will defend you.",
  "I will lead you.",
  "I will revive you.",
  "Stay near the camp.",
  "Stay close to the camp.",
  "Come close by.",
}

math.randomseed(1)
for _, lvl in ipairs({ "light", "heavy" }) do
  print("== level " .. lvl .. " ==")
  for _, s in ipairs(sentences) do
    for i = 1, 5 do
      local out = E.Speak("mage", lvl, s, 255, { ic = true })
      print(string.format("%-40s -> %s", s, out))
    end
  end
end
