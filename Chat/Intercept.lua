-- Rewrites the chat box text just before the Enter key sends it.
local _, ns = ...
local E = ns.Loom

-- Slash command -> chat type, and whether a target name follows.
local prefixes = {
  s = "SAY", say = "SAY", y = "YELL", yell = "YELL", p = "PARTY", party = "PARTY",
  ra = "RAID", raid = "RAID", g = "GUILD", guild = "GUILD", o = "OFFICER", officer = "OFFICER",
  i = "INSTANCE_CHAT", instance = "INSTANCE_CHAT",
  w = "WHISPER", whisper = "WHISPER", t = "WHISPER", tell = "WHISPER", r = "WHISPER", reply = "WHISPER",
  e = "EMOTE", em = "EMOTE", emote = "EMOTE", me = "EMOTE",
}
local needsTarget = { w = true, whisper = true, t = true, tell = true }

-- Returns the text to actually send (unchanged when nothing applies).
function ns.ProcessInput(raw, chatType, channelNum, whisperTarget)
  local d = ns.GetDB()
  if not d.enabled or type(raw) ~= "string" or raw == "" then return raw end

  local prefix, body, ctype = "", raw, chatType
  if ctype == "CHANNEL" then ctype = channelNum and ("CHANNEL" .. tonumber(channelNum)) or nil end
  if raw:sub(1, 1) == "/" then
    local cmd, rest = raw:match("^/(%S+)%s*(.*)$")
    local key = cmd and cmd:lower()
    local num = key and key:match("^(%d+)$")
    if num then
      ctype = "CHANNEL" .. tonumber(num)
      prefix, body = "/" .. cmd .. " ", rest
    elseif not key or not prefixes[key] then return raw
    else
      ctype = prefixes[key]
      if needsTarget[key] then
        local target, msg = rest:match("^(%S+)%s+(.*)$")
        if not target then return raw end
        whisperTarget = target
        prefix, body = "/" .. cmd .. " " .. target .. " ", msg
      else
        prefix, body = "/" .. cmd .. " ", rest
      end
    end
  end
  if not ctype or not d.channels[ctype] then return raw end
  if body == "" or body:sub(1, 2) == "//" then return raw end
  if body:sub(1, 1) == "(" then
    local out = ns.ApplyCustomOoc and ns.ApplyCustomOoc(body) or body
    if out == body then return raw end
    return prefix .. out
  end
  local voice = ns.ActiveVoice(ctype)
  if not voice then return raw end

  -- Resolve for every channel, not just whispers: ns.TargetGender already only trusts an
  -- explicit whisper name or a real player /target (never an NPC), so widening this doesn't
  -- introduce any new guessing - it just lets SAY/YELL/party/etc. benefit the same way whispers
  -- already did when the player happens to have a player-type unit targeted.
  local targetGender = ns.TargetGender and ns.TargetGender(whisperTarget) or nil
  local out = E.Speak(voice, ns.ActiveLevel(voice), body, 255 - #prefix,
    { ic = d.ic, targetGender = targetGender, racialGloss = d.racialGloss })
  if ctype ~= "WHISPER" then ns.CollectWords(body) end
  ns.RememberLine(body, out or body, voice)
  return prefix .. (out or body)
end

local function rewrite(box)
  if not box or box.hoicBusy then return end
  local ok, err = pcall(function()
    local text = box:GetText()
    local chatType = box:GetAttribute("chatType")
    -- Whisper tabs carry the target name in "tellTarget", not "channelTarget" (that one's for
    -- numbered channels), so /w-free whispers typed straight into a whisper tab still know
    -- who they're for.
    local whisperTarget = chatType == "WHISPER" and box:GetAttribute("tellTarget") or nil
    local out = ns.ProcessInput(text, chatType, box:GetAttribute("channelTarget"), whisperTarget)
    if out and out ~= text then box:SetText(out) end
  end)
  if not ok then geterrorhandler()(err) end
end

local function hook(box)
  if not box or box.hoicHooked then return end
  box.hoicHooked = true
  local orig = box:GetScript("OnEnterPressed")
  box:SetScript("OnEnterPressed", function(self, ...)
    rewrite(self)
    self.hoicBusy = true
    local ok, err = pcall(function(...) if orig then orig(self, ...) end end, ...)
    self.hoicBusy = nil
    if not ok then geterrorhandler()(err) end
  end)
end

function ns.HookChatBoxes()
  for i = 1, (NUM_CHAT_WINDOWS or 10) do hook(_G["ChatFrame" .. i .. "EditBox"]) end
end
