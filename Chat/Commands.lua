-- /rpmaxxer
local _, ns = ...
local E = ns.Loom

local function status()
  local d = ns.GetDB()
  local voice = ns.ActiveVoice()
  ns.Say(("%s | voice: %s | type: %s | level: %s | Azeroth terms: %s | druid forms: %s | guild: %s"):format(
    d.enabled and "ON" or "OFF", voice or "none", d.voiceType, ns.ActiveLevel(voice), d.ic and "on" or "off",
    d.forms and "on" or "off", d.channels.GUILD and "on" or "off"))
  if ns.RefreshPanel then ns.RefreshPanel() end
end

local function toggle(arg, cur)
  if arg == "on" then return true elseif arg == "off" then return false end
  return not cur
end

local channelNames = { say = "SAY", yell = "YELL", party = "PARTY", raid = "RAID", guild = "GUILD",
  officer = "OFFICER", whisper = "WHISPER", instance = "INSTANCE_CHAT", emote = "EMOTE" }
for i = 1, 10 do channelNames["channel" .. i], channelNames[tostring(i)] = "CHANNEL" .. i, "CHANNEL" .. i end

local function handle(msg)
  local d = ns.GetDB()
  local cmd, arg = (msg or ""):match("^(%S*)%s*(.-)%s*$")
  cmd = cmd:lower()
  if cmd == "" or cmd == "config" or cmd == "options" then
    if ns.TogglePanel then ns.TogglePanel() else status() end
  elseif cmd == "status" then
    status()
  elseif cmd == "help" then
    ns.Say("/rpmaxxer (settings window) | on|off | race <auto|" .. table.concat(ns.ListedVoices(), "|") .. "> | level <light|heavy|apothecary> | forms [on|off] | guild [on|off] | voice <channel> <auto|race|voice> | channel <name> [on|off] | ic [on|off] | feedback [on|off] | flag [note] | export | clear | minimap | test <text>")
  elseif cmd == "on" or cmd == "off" then
    d.enabled = cmd == "on"; status()
  elseif cmd == "forms" then
    d.forms = toggle(arg:lower(), d.forms); status()
  elseif cmd == "guild" then
    local on = toggle(arg:lower(), d.channels.GUILD)
    d.channels.GUILD, d.channels.OFFICER = on, on
    ns.Say("Guild chat accent: " .. (on and "on" or "off"))
    if ns.RefreshPanel then ns.RefreshPanel() end
  elseif cmd == "ic" then
    d.ic = toggle(arg:lower(), d.ic); status()
  elseif cmd == "race" then
    arg = arg:lower()
    local kind = ns.voices[arg] and ns.voices[arg].kind
    if arg == "auto" then d.voiceType, d.race = "race", "auto"; status()
    elseif kind == "race" or kind == "class" or kind == "personality" then
      d.voiceType, d[kind] = kind, arg; status()
    else ns.Say("Voices: auto, " .. table.concat(ns.ListedVoices(), ", ")) end
    if ns.RefreshPanel then ns.RefreshPanel() end
  elseif cmd == "level" then
    arg = arg:lower()
    local voice = ns.ActiveVoice()
    if voice and E.LevelValid(voice, arg) then d.level = arg; status()
    else ns.Say("Levels for " .. tostring(voice) .. ": " .. (voice and table.concat(ns.voices[voice].levels, ", ") or "n/a")) end
  elseif cmd == "channel" then
    local name, state = arg:match("^(%S+)%s*(%S*)$")
    local key = name and channelNames[name:lower()]
    if key then
      d.channels[key] = toggle(state:lower(), d.channels[key])
      ns.Say(key .. ": " .. (d.channels[key] and "on" or "off"))
      if ns.RefreshPanel then ns.RefreshPanel() end
    else ns.Say("Channels: say yell party raid guild officer whisper instance emote 1-10") end
  elseif cmd == "voice" then
    local name, mode = arg:match("^(%S+)%s+(%S+)$")
    local key = name and channelNames[name:lower()]
    mode = mode and mode:lower()
    if key and (mode == "auto" or mode == "race" or ns.voices[mode]) then
      local value = mode ~= "auto" and mode or nil
      d.channelVoice[key] = value
      if key == "GUILD" then d.channelVoice.OFFICER = value end
      ns.Say(key .. " voice: " .. mode)
      if ns.RefreshPanel then ns.RefreshPanel() end
    else
      ns.Say("/rpmaxxer voice <say|yell|party|raid|guild|officer|whisper|instance|emote|1-10> <auto|race|" .. table.concat(ns.ListedVoices(), "|") .. ">")
    end
  elseif cmd == "feedback" then
    local fb = ns.GetAccountDB().feedback
    fb.enabled = toggle(arg:lower(), fb.enabled)
    ns.Say("Feedback (word counts, saved locally only): " .. (fb.enabled and "on" or "off"))
    if ns.RefreshPanel then ns.RefreshPanel() end
  elseif cmd == "flag" then
    if ns.FlagLast(arg) then ns.Say("Flagged your last line. /rpmaxxer export to share.")
    else ns.Say("Nothing to flag yet.") end
  elseif cmd == "export" then
    ns.ShowExport()
  elseif cmd == "clear" then
    ns.ClearFeedback(); ns.Say("Saved feedback cleared.")
  elseif cmd == "minimap" then
    local a = ns.GetAccountDB(); a.minimap.hide = not a.minimap.hide
    if ns.RefreshMinimap then ns.RefreshMinimap() end
  elseif cmd == "test" then
    local voice = ns.ActiveVoice()
    if not voice then ns.Say("No race selected.") return end
    ns.Say(E.Speak(voice, ns.ActiveLevel(voice), arg, 255, { ic = d.ic, personality = ns.ActivePersonality(), racialGloss = d.racialGloss }) or arg)
  else
    ns.Say("Unknown command. Type /rpmaxxer help")
  end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(_, event)
  -- Wrapped in pcall: one failing step (e.g. a seed call the client's sandbox
  -- rejects) must never silently skip the rest of login setup (minimap button,
  -- slash commands, chat hooks), as happened before this was added.
  local ok, err = pcall(function()
    ns.GetDB(); ns.GetAccountDB()
    if event == "PLAYER_LOGIN" then
      -- Lua's VM starts with the same unseeded sequence every login, so every voice's
      -- "random" flourishes (openers, stutters, fillers) would otherwise repeat identically
      -- across sessions. Seed once here; tests stub this event and stay deterministic.
      -- Isolated in its own pcall: a failure here must not block the
      -- slash-command/minimap/chat-hook setup that follows it.
      pcall(function() math.randomseed(time()) end)
      SLASH_RPMAXXER1 = "/rpmaxxer"
      SLASH_RPMAXXER2 = "/rpm"
      SlashCmdList["RPMAXXER"] = handle
      if ns.BuildMinimap then ns.BuildMinimap() end
      ns.Say("Type /rpmaxxer help for commands.")
    end
    ns.HookChatBoxes()
  end)
  if not ok then geterrorhandler()(err) end
end)
