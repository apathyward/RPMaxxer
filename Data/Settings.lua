-- Saved settings and the currently selected voice.
--
-- Settings are split across two saved tables:
--   RPMaxxerCharDB (SavedVariablesPerCharacter) - voice, accent, channel and gender picks,
--                                                    so each character keeps its own setup
--   RPMaxxerDB     (SavedVariables, account-wide) - minimap button, feedback data, custom words
local _, ns = ...
local E = ns.Loom

local charDefaults = {
  enabled = true, ic = true, forms = true, voiceType = "race", race = "auto", class = "auto", personality = "none",
  level = "light", gender = "auto",
  -- OOC-gloss WoW racial sayings ("Lok'tar ogar") with a plain-English aside right after them.
  racialGloss = false,
  channels = { SAY = true, YELL = true, PARTY = true, RAID = true, GUILD = false, OFFICER = false,
    WHISPER = true, INSTANCE_CHAT = true, EMOTE = false,
    -- numbered channels (/1 to /10): General, Trade and so on are on, the rest (such as an OOC channel) are off
    CHANNEL1 = true, CHANNEL2 = true, CHANNEL3 = true, CHANNEL4 = false, CHANNEL5 = false,
    CHANNEL6 = false, CHANNEL7 = false, CHANNEL8 = false, CHANNEL9 = false, CHANNEL10 = false },
  channelVoice = {},
}

local accountDefaults = {
  minimap = { hide = false, angle = 215 },
  feedback = { enabled = false, words = {}, flags = {}, count = 0 },
  custom = { list = {}, nextId = 1 },
}

local function fill(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      fill(dst[k], v)
    elseif dst[k] == nil then dst[k] = v end
  end
end

-- One-time rename of a voice key in saved settings (e.g. when a voice is replaced/renamed).
-- Only touches the three places a voice key is ever stored: the global race/personality pick
-- and each channel's per-channel override.
local function renameVoiceKey(db, from, to)
  if db.race == from then db.race = to end
  if db.personality == from then db.personality = to end
  for ch, v in pairs(db.channelVoice) do
    if v == from then db.channelVoice[ch] = to end
  end
end

-- Per-character settings (voice, accent, channels, gender).
function ns.GetDB()
  if not ns.db then
    -- RPMaxxer was named HordeICOnly before 1.15.0: adopt that saved table on first load.
    RPMaxxerCharDB = RPMaxxerCharDB or HordeICOnlyCharDB or {}
    HordeICOnlyCharDB = nil
    -- Accent levels were renamed "normal"/"thick" -> "light"/"heavy": carry over anyone's
    -- existing pick (apothecary, Undead's third level, is unaffected).
    if RPMaxxerCharDB.level == "normal" then RPMaxxerCharDB.level = "light"
    elseif RPMaxxerCharDB.level == "thick" then RPMaxxerCharDB.level = "heavy" end
    local firstTypedLoad = RPMaxxerCharDB.voiceType == nil
    fill(RPMaxxerCharDB, charDefaults)
    -- Sarcastic was replaced by Chaotic (1.12.0): carry over anyone's existing pick.
    renameVoiceKey(RPMaxxerCharDB, "sarcastic", "chaotic")
    -- Voice type (race / class / personality) is new: a saved voice pick that is a class or
    -- personality voice moves under its own type. The old layered personality overlay is
    -- dropped; only one voice is ever active.
    if firstTypedLoad then
      local pick = RPMaxxerCharDB.race
      local kind = ns.voices[pick] and ns.voices[pick].kind
      if kind == "class" then
        RPMaxxerCharDB.voiceType, RPMaxxerCharDB.class, RPMaxxerCharDB.race = "class", pick, "auto"
      elseif kind == "personality" then
        RPMaxxerCharDB.voiceType, RPMaxxerCharDB.personality, RPMaxxerCharDB.race = "personality", pick, "auto"
      end
    end
    ns.db = RPMaxxerCharDB
  end
  return ns.db
end

-- Account-wide settings (minimap button, feedback data, custom words).
function ns.GetAccountDB()
  if not ns.accountDb then
    RPMaxxerDB = RPMaxxerDB or HordeICOnlyDB or {}
    HordeICOnlyDB = nil
    fill(RPMaxxerDB, accountDefaults)
    -- Before 1.14.0 every setting lived here account-wide. Those keys are now per character
    -- (RPMaxxerCharDB), so drop the stale copies rather than carry dead data forever.
    for k in pairs(charDefaults) do RPMaxxerDB[k] = nil end
    ns.accountDb = RPMaxxerDB
  end
  return ns.accountDb
end

function ns.Say(msg) print("|cffc41f3bRPMaxxer|r: " .. msg) end

-- Skyborne elves turn into a chicken in travel form; everyone else becomes a cat.
local function isSkyborne()
  local _, token = UnitRace("player")
  return token == "BloodElf" or token == "Skyborne" or ns.GetDB().race == "skyborne"
end

local function travelVoice() return isSkyborne() and "chicken" or "cat" end

-- Player's class, as the unlocalized token ("DRUID", "SHAMAN", ...), or nil if unavailable.
function ns.PlayerClass()
  if not UnitClass then return nil end
  local _, token = UnitClass("player")
  return token
end

-- "male", "female" or "neutral", for self-referential words a voice swaps in for the player's
-- own character (e.g. "friend" -> "shield-brother"/"shield-sister"/"shield-sibling"), never to
-- guess the gender of someone else the player is talking about. Settings' "Gender" dropdown
-- overrides the detected value for anyone who'd rather not rely on UnitSex (e.g. it comes back
-- wrong for some customized character models, they're playing they/them, or they just prefer a
-- different word); "auto" falls back to UnitSex, which only ever reports male or female.
function ns.PlayerGender()
  local mode = ns.GetDB().gender
  if mode == "male" or mode == "female" or mode == "neutral" then return mode end
  if not UnitSex then return "male" end
  return UnitSex("player") == 3 and "female" or "male"
end

-- True if the player's character is female. Kept for voices that only distinguish two words;
-- "neutral" reads as not-female here, same as "male" does.
function ns.PlayerIsFemale()
  return ns.PlayerGender() == "female"
end

-- Sex of whoever the player is actually talking to, so a voice can use the right gendered
-- word of address (e.g. a Dwarf calling someone "lad" or "lass") instead of always guessing
-- the same one. Only ever returns "male"/"female" when it is clearly known, and nil
-- otherwise (group chat, no whisper target, an NPC, or an unresolved name) - callers should
-- leave their usual (ungendered-by-default) wording alone when this comes back nil, the same
-- way they did before this existed.
--
-- `whisperTarget` is the exact name being whispered to (the clearest "talking to them" signal
-- there is); when not whispering, the player's current /target is used only if it is another
-- player, never an NPC, since an NPC's sex has nothing to do with who's being addressed.
function ns.TargetGender(whisperTarget)
  if not UnitSex or not UnitExists then return nil end
  local function sexOf(unit)
    if not UnitExists(unit) then return nil end
    local sex = UnitSex(unit)
    if sex == 2 then return "male" end
    if sex == 3 then return "female" end
    return nil
  end
  if whisperTarget then
    local g = sexOf(whisperTarget)
    if g then return g end
  end
  if UnitIsPlayer and UnitExists("target") and UnitIsPlayer("target") then
    return sexOf("target")
  end
  return nil
end

-- Which form voices a class can ever take. Only druids shapeshift into bear/cat/aquatic/travel
-- form, and only shamans take Ghost Wolf form, so there is no point offering either one to a
-- class that can never use it.
local classForms = {
  DRUID = { "bear", "cat", "walrus", "chicken" },
  SHAMAN = { "ghostwolf" },
}

-- Whether the current class has any form voice at all (used to hide the settings UI toggle).
function ns.HasFormVoices()
  return classForms[ns.PlayerClass()] ~= nil
end

-- Form voice keys available to the current class (e.g. {"bear","cat","walrus","chicken"} for a
-- druid), or nil for a class with no form voices.
function ns.FormVoiceKeys()
  return classForms[ns.PlayerClass()]
end

-- Voice for the current druid form (bear, cat, walrus or chicken) or Ghost Wolf, otherwise nil.
function ns.FormVoice()
  local class = ns.PlayerClass()
  if class == "DRUID" then
    if GetShapeshiftFormID then
      local id = GetShapeshiftFormID()
      if id == 1 then return "cat" elseif id == 5 or id == 8 then return "bear"
      elseif id == 4 then return "walrus" elseif id == 3 then return travelVoice() end
    end
    if GetShapeshiftForm and GetShapeshiftFormInfo then
      local i = GetShapeshiftForm()
      if i and i > 0 then
        local icon = tostring((GetShapeshiftFormInfo(i)) or "")
        if icon:find("BearForm", 1, true) then return "bear" end
        if icon:find("CatForm", 1, true) then return "cat" end
        if icon:find("AquaticForm", 1, true) then return "walrus" end
        if icon:find("TravelForm", 1, true) then return travelVoice() end
      end
    end
  elseif class == "SHAMAN" then
    -- Ghost Wolf's numeric shapeshift ID has varied across game versions, so the icon (stable
    -- since Vanilla) is checked first and is the only reliable signal either way.
    if GetShapeshiftForm and GetShapeshiftFormInfo then
      local i = GetShapeshiftForm()
      if i and i > 0 then
        local icon = tostring((GetShapeshiftFormInfo(i)) or "")
        if icon:find("SpiritWolf", 1, true) then return "ghostwolf" end
      end
    end
    if GetShapeshiftFormID and GetShapeshiftFormID() == 16 then return "ghostwolf" end
  end
end

-- Voice key for what the player is right now: a druid form, else the selected race ("auto" follows the character).
-- The voice of the selected race ("auto" follows the character), ignoring druid forms.
function ns.RaceVoice()
  local d = ns.GetDB()
  if d.race ~= "auto" then return d.race end
  local _, token = UnitRace("player")
  for key, v in pairs(ns.voices) do
    for _, t in ipairs(v.raceTokens) do if t == token then return key end end
  end
  return nil
end

-- The class voice for the selected class ("auto" follows the character), or nil if the class
-- has no voice. Voice keys are the lowercased class token, except Druid ("druidclass").
function ns.ClassVoice()
  local d = ns.GetDB()
  if d.class ~= "auto" then return ns.voices[d.class] and d.class or nil end
  local token = ns.PlayerClass()
  if not token then return nil end
  local key = token == "DRUID" and "druidclass" or token:lower()
  return ns.voices[key] and key or nil
end

-- The chosen voice type decides which single voice speaks: race, class or personality.
-- Falls back to the race voice if the class or personality pick has nothing usable.
function ns.BaseVoice()
  local d = ns.GetDB()
  if d.voiceType == "class" then
    local v = ns.ClassVoice()
    if v then return v end
  elseif d.voiceType == "personality" then
    if d.personality ~= "none" and ns.voices[d.personality] then return d.personality end
  end
  return ns.RaceVoice()
end

-- Voice for what the player is right now. With a chat type, that channel's override applies:
-- "race" always speaks as the race, a voice key (e.g. "bear") always speaks as that voice.
-- Shapeshift forms (druid forms, Ghost Wolf) take over when enabled, but never on top of a
-- personality, since personality is its own voice type.
function ns.ActiveVoice(chatType)
  local d = ns.GetDB()
  local pick = chatType and d.channelVoice[chatType == "OFFICER" and "GUILD" or chatType]
  if pick == "race" then return ns.RaceVoice() end
  if pick and ns.voices[pick] then return pick end
  if d.forms and d.voiceType ~= "personality" then
    local form = ns.FormVoice()
    if form then return form end
  end
  return ns.BaseVoice()
end

function ns.ActiveLevel(voice)
  local lvl = ns.GetDB().level
  if voice and E.LevelValid(voice, lvl) then return lvl end
  return "light"
end

-- Personalities are never layered over another voice any more (one voice at a time), so there
-- is no overlay to apply. Kept as a stub so the Speak call sites and its options stay valid.
function ns.ActivePersonality()
  return nil
end
