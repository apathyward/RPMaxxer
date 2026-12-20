-- Settings window: /rpmaxxer or the minimap bear.
-- Laid out as a left-hand navigation list with one page per section (General, Personality,
-- Channels, Preview, Custom Words, Feedback) rather than two tall columns, so the window is
-- narrower, shorter, and each section has room to breathe.
local _, ns = ...
local E = ns.Loom

local panel
local checks, raceDD, genderDD, levelDD, personalityDD, previewOut, numChecks
local customFrom, customTo, customCategoryDD, customStatus, customRows, customCategory = nil, nil, nil, nil, {}, "other"
local pages, navButtons = {}, {}

-- Each row is one chat channel: an on/off box and the voice used there.
-- Guild also covers officer chat.
local channelList = {
  { "SAY", "Say" }, { "YELL", "Yell" }, { "PARTY", "Party" }, { "RAID", "Raid" },
  { "GUILD", "Guild" }, { "WHISPER", "Whisper" }, { "INSTANCE_CHAT", "Instance" }, { "EMOTE", "Emote" },
}
local rows = {}

local FRAME_W, FRAME_H = 660, 480
local NAV_W = 132
local CONTENT_X = NAV_W + 36 -- left edge of page content, inside the frame

local navList = {
  { key = "general", label = "General" },
  { key = "personality", label = "Personality" },
  { key = "channels", label = "Channels" },
  { key = "preview", label = "Preview" },
  { key = "custom", label = "Custom Words" },
  { key = "feedback", label = "Feedback" },
}

local function raceChoices()
  local list = { "auto" }
  for _, k in ipairs(ns.ListedVoices()) do list[#list + 1] = k end
  return list
end

local function voiceChoices()
  local list = { "auto", "race" }
  for _, k in ipairs(ns.ListedVoices()) do list[#list + 1] = k end
  return list
end

local function voiceLabel(key)
  local v = ns.voices[key]
  local label = type(v.label) == "function" and v.label() or v.label
  return label .. (v.disclaimer and " (dramatic rewrite)" or "")
end

local function personalityChoices()
  local list = { "none" }
  for _, k in ipairs(ns.voiceOrder) do
    if ns.voices[k].kind == "personality" then list[#list + 1] = k end
  end
  return list
end

local function personalityLabel(key)
  if key == "none" then return "None" end
  return voiceLabel(key)
end

local function voiceText(mode)
  if mode == "auto" then return "Auto (druid form, else race)" end
  if mode == "race" then return "Always my race" end
  return "Always " .. voiceLabel(mode)
end

local function genderLabelFor(mode)
  if mode == "auto" then return "Auto (detect from character)" end
  if mode == "male" then return "Male" end
  if mode == "neutral" then return "Neutral (they/them)" end
  return "Female"
end

local function setChannel(key, on)
  local d = ns.GetDB()
  d.channels[key] = on
  if key == "GUILD" then d.channels.OFFICER = on end
end

local function setChannelVoice(key, mode)
  local d = ns.GetDB()
  local value = mode ~= "auto" and mode or nil
  d.channelVoice[key] = value
  if key == "GUILD" then d.channelVoice.OFFICER = value end
end

local function updatePreview(text)
  if not previewOut then return end
  local d = ns.GetDB()
  local voice = ns.ActiveVoice()
  if not voice or not text or text == "" then previewOut:SetText(""); return end
  previewOut:SetText(E.Speak(voice, ns.ActiveLevel(voice), text, nil, { ic = d.ic, personality = ns.ActivePersonality(), racialGloss = d.racialGloss }) or "")
end

local function refreshCustomList()
  if not panel or not panel.customContent then return end
  local list = ns.ListCustomWords()
  local content = panel.customContent
  content:SetHeight(math.max(100, #list * 20 + 4))
  for i, e in ipairs(list) do
    local row = customRows[i]
    if not row then
      row = CreateFrame("Frame", nil, content)
      row:SetSize(288, 20)
      row.text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
      row.text:SetPoint("LEFT", 0, 0)
      row.text:SetWidth(250)
      row.text:SetJustifyH("LEFT")
      row.remove = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
      row.remove:SetSize(20, 18)
      row.remove:SetPoint("RIGHT", 0, 0)
      row.remove:SetText("x")
      customRows[i] = row
    end
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", 0, -(i - 1) * 20)
    row.text:SetText(("%s -> %s  (%s)"):format(e.from, e.to, ns.CustomCategoryLabels[e.category] or e.category))
    row.remove:SetScript("OnClick", function()
      ns.RemoveCustomWord(e.id)
      refreshCustomList()
    end)
    row:Show()
  end
  for i = #list + 1, #customRows do customRows[i]:Hide() end
end

function ns.RefreshPanel()
  if not panel then return end
  local d = ns.GetDB()
  local voice = ns.ActiveVoice()
  checks.enabled:SetChecked(d.enabled)
  checks.ic:SetChecked(d.ic)
  checks.racialGloss:SetChecked(d.racialGloss)
  if checks.forms then checks.forms:SetChecked(d.forms) end
  checks.feedback:SetChecked(ns.GetAccountDB().feedback.enabled)
  for _, row in ipairs(rows) do
    row.check:SetChecked(d.channels[row.key])
    UIDropDownMenu_SetText(row.dd, voiceText(d.channelVoice[row.key] or "auto"))
  end
  for n = 1, 10 do numChecks[n]:SetChecked(d.channels["CHANNEL" .. n]) end
  local label = d.race == "auto" and ("Auto (" .. (ns.RaceVoice() and voiceLabel(ns.RaceVoice()) or "none") .. ")")
    or voiceLabel(d.race)
  UIDropDownMenu_SetText(raceDD, label)
  UIDropDownMenu_SetText(genderDD, genderLabelFor(d.gender or "auto"))
  local lvl = ns.ActiveLevel(voice)
  local note = voice and ns.voices[voice].levelNotes and ns.voices[voice].levelNotes[lvl]
  -- A shapeshifted druid form takes priority over the race choice (see ActiveVoice), and some
  -- forms (Bear) only have one level, so clicking would otherwise look like it does nothing.
  local suffix = not voice and " (no voice detected)" or (#ns.voices[voice].levels <= 1 and " (only option)" or "")
  -- A voice with a disclaimer (Flirty, Aggressive) dramatically rewrites tone, so the warning
  -- is surfaced right here too, not just as a marker in the dropdown list itself.
  if voice and ns.voices[voice].disclaimer then suffix = suffix .. " - check the preview, this voice rewrites heavily" end
  UIDropDownMenu_SetText(levelDD, lvl .. (note and (" - " .. note) or "") .. suffix)
  if voice and #ns.voices[voice].levels > 1 then
    UIDropDownMenu_EnableDropDown(levelDD)
  else
    UIDropDownMenu_DisableDropDown(levelDD)
  end
  if personalityDD then
    UIDropDownMenu_SetText(personalityDD, personalityLabel(d.personality))
  end
  updatePreview(panel.input:GetText())
  refreshCustomList()
end

local function checkbox(parent, label, x, y, onClick)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetPoint("TOPLEFT", x, y)
  cb:SetSize(24, 24)
  local fs = cb.text or cb.Text or cb:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  if not (cb.text or cb.Text) then fs:SetPoint("LEFT", cb, "RIGHT", 2, 0) end
  fs:SetText(label)
  cb:SetScript("OnClick", function(self) onClick(self:GetChecked() and true or false) end)
  return cb
end

-- A native Blizzard dropdown menu. `items()` returns the current list of value keys (called
-- fresh each time the menu opens, so it can reflect state that changes, like active voice levels).
-- `labelFn(value)` renders a value's display text; `onSelect(value)` fires on click.
local function dropdown(parent, x, y, width, items, labelFn, onSelect)
  local dd = CreateFrame("Frame", nil, parent, "UIDropDownMenuTemplate")
  -- UIDropDownMenuTemplate bakes in ~16px of left padding for its arrow art.
  dd:SetPoint("TOPLEFT", x - 16, y)
  UIDropDownMenu_SetWidth(dd, width)
  UIDropDownMenu_Initialize(dd, function(self, level)
    for _, v in ipairs(items()) do
      local info = UIDropDownMenu_CreateInfo()
      info.text = labelFn(v)
      info.value = v
      info.func = function()
        UIDropDownMenu_SetSelectedValue(dd, v)
        onSelect(v)
      end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  return dd
end

-- Grows a FontString's point size by `delta` without changing its font face or flags; used to
-- make the Personality page's text a couple of points larger than the rest of the window.
local function growFont(fs, delta)
  local path, size, flags = fs:GetFont()
  if path and size then fs:SetFont(path, size + delta, flags) end
end

-- One blank page frame, sized to the content area to the right of the nav list.
local function newPage(parent)
  local page = CreateFrame("Frame", nil, parent)
  page:SetPoint("TOPLEFT", CONTENT_X, -44)
  page:SetPoint("BOTTOMRIGHT", -20, 20)
  page:Hide()
  return page
end

local function showPage(key)
  for _, page in pairs(pages) do page:Hide() end
  pages[key]:Show()
  for _, btn in ipairs(navButtons) do
    local active = btn.key == key
    btn.selected:SetShown(active)
    btn.text:SetTextColor(active and 1 or 0.82, active and 0.82 or 0.82, active and 0 or 0.82)
  end
end

local function buildNav(f)
  local navHeader = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  navHeader:SetPoint("TOPLEFT", 20, -46)
  navHeader:SetText("Sections")
  for i, entry in ipairs(navList) do
    local btn = CreateFrame("Button", nil, f)
    btn:SetSize(NAV_W, 26)
    btn:SetPoint("TOPLEFT", 18, -66 - (i - 1) * 30)
    btn.selected = btn:CreateTexture(nil, "BACKGROUND")
    btn.selected:SetAllPoints()
    if btn.selected.SetColorTexture then btn.selected:SetColorTexture(1, 0.82, 0, 0.12)
    else btn.selected:SetTexture(1, 0.82, 0, 0.12) end
    btn.selected:Hide()
    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    if hl.SetColorTexture then hl:SetColorTexture(1, 1, 1, 0.08)
    else hl:SetTexture(1, 1, 1, 0.08) end
    btn.text = btn:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    btn.text:SetPoint("LEFT", 6, 0)
    btn.text:SetText(entry.label)
    btn.key = entry.key
    btn:SetScript("OnClick", function() showPage(entry.key) end)
    navButtons[#navButtons + 1] = btn
  end
  -- Thin divider between the nav list and the page content.
  local divider = f:CreateTexture(nil, "ARTWORK")
  divider:SetPoint("TOP", f, "TOPLEFT", NAV_W + 24, -44)
  divider:SetPoint("BOTTOM", f, "BOTTOMLEFT", NAV_W + 24, 20)
  divider:SetWidth(1)
  if divider.SetColorTexture then divider:SetColorTexture(1, 0.82, 0, 0.25)
  else divider:SetTexture(1, 0.82, 0, 0.25) end
end

local function build()
  local hasForms = ns.HasFormVoices()
  local class = ns.PlayerClass()
  local formsLabelByClass = {
    DRUID = "Speak as bear, cat, walrus or chicken in druid forms",
    SHAMAN = "Speak as a spirit-touched wolf in Ghost Wolf form",
  }

  local f = CreateFrame("Frame", "RPMaxxerPanel", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  f:SetSize(FRAME_W, FRAME_H)
  f:SetPoint("CENTER")
  f:SetFrameStrata("DIALOG")
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 },
  })
  f:Hide()
  tinsert(UISpecialFrames, "RPMaxxerPanel")

  local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOP", 0, -18)
  title:SetText("RPMaxxer")
  -- Explicit textures: some clients ship UIPanelCloseButton without its art, leaving an
  -- invisible (but clickable) button in the corner.
  local close = CreateFrame("Button", "RPMaxxerPanelClose", f, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -6, -6)
  close:SetSize(32, 32)
  close:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
  close:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
  close:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight", "ADD")
  close:SetFrameLevel(f:GetFrameLevel() + 5)
  close:SetScript("OnClick", function() f:Hide() end)

  buildNav(f)

  pages.general = newPage(f)
  pages.personality = newPage(f)
  pages.channels = newPage(f)
  pages.preview = newPage(f)
  pages.custom = newPage(f)
  pages.feedback = newPage(f)

  checks = {}
  local d = ns.GetDB()

  ---------------------------------------------------------------------------
  -- General page: on/off toggles, race/accent, gender, accent level.
  ---------------------------------------------------------------------------
  local gp = pages.general
  checks.enabled = checkbox(gp, "Speak in character", 4, -8, function(v) d.enabled = v end)
  checks.ic = checkbox(gp, "Turn modern words into Azeroth terms", 4, -38, function(v)
    d.ic = v; ns.RefreshPanel()
  end)
  checks.racialGloss = checkbox(gp, "Add an OOC translation after racial sayings (e.g. \"Lok'tar ogar (victory or death)\")", 4, -68, function(v)
    d.racialGloss = v; ns.RefreshPanel()
  end)
  local formsY = -98
  if hasForms then
    checks.forms = checkbox(gp, formsLabelByClass[class], 4, formsY, function(v)
      d.forms = v; ns.RefreshPanel()
    end)
  end
  local afterToggles = hasForms and -136 or -106

  local raceLabel = gp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  raceLabel:SetPoint("TOPLEFT", 6, afterToggles)
  raceLabel:SetText("Race / accent")
  raceDD = dropdown(gp, 4, afterToggles - 18, 330, raceChoices, function(k)
    return k == "auto" and "Auto (druid form, else race)" or voiceLabel(k)
  end, function(k) d.race = k; ns.RefreshPanel() end)

  local genderLabel = gp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  genderLabel:SetPoint("TOPLEFT", 6, afterToggles - 60)
  genderLabel:SetText("Gender (for words like \"brother\"/\"sister\"/\"sibling\")")
  genderDD = dropdown(gp, 4, afterToggles - 78, 330, function() return { "auto", "male", "female", "neutral" } end, genderLabelFor,
    function(k) d.gender = k; ns.RefreshPanel() end)

  local levelLabel = gp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  levelLabel:SetPoint("TOPLEFT", 6, afterToggles - 120)
  levelLabel:SetText("Accent level")
  levelDD = dropdown(gp, 4, afterToggles - 138, 330, function()
    local voice = ns.ActiveVoice()
    return voice and ns.voices[voice].levels or {}
  end, function(lvl) return lvl end, function(lvl) d.level = lvl; ns.RefreshPanel() end)

  ---------------------------------------------------------------------------
  -- Personality page: its own page now, with larger text (label, explainer and dropdown are
  -- all +2pt over the rest of the window) since it has the whole page to itself.
  ---------------------------------------------------------------------------
  local pp = pages.personality
  local personalityLabel2 = pp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  personalityLabel2:SetPoint("TOPLEFT", 4, -8)
  personalityLabel2:SetText("Personality overlay")
  growFont(personalityLabel2, 2)
  local personalitySub = pp:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  personalitySub:SetPoint("TOPLEFT", 4, -32)
  personalitySub:SetText("Layers on top of the race/accent on the General page (openers, tone) without changing its words. Pick one directly there instead for a full personality voice.")
  personalitySub:SetWidth(460)
  personalitySub:SetJustifyH("LEFT")
  growFont(personalitySub, 2)
  personalityDD = dropdown(pp, 4, -92, 330, personalityChoices, personalityLabel,
    function(k) d.personality = k; ns.RefreshPanel() end)

  ---------------------------------------------------------------------------
  -- Channels page: per-channel toggle + voice, and the numbered channels.
  ---------------------------------------------------------------------------
  local cp = pages.channels
  local chLabel = cp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  chLabel:SetPoint("TOPLEFT", 6, -8)
  chLabel:SetText("Tick to use an accent, pick the voice for that channel")
  for i, c in ipairs(channelList) do
    local y = -28 - (i - 1) * 32
    local key = c[1]
    local row = { key = key }
    row.check = checkbox(cp, c[2], 4, y, function(v) setChannel(key, v) end)
    row.dd = dropdown(cp, 114, y - 2, 200, voiceChoices, voiceText, function(mode)
      setChannelVoice(key, mode)
      ns.RefreshPanel()
    end)
    rows[#rows + 1] = row
  end

  local numLabel = cp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  numLabel:SetPoint("TOPLEFT", 6, -28 - #channelList * 32 - 14)
  numLabel:SetText("Numbered channels (/1 to /10): tick to use an accent")
  numChecks = {}
  for n = 1, 10 do
    local key = "CHANNEL" .. n
    numChecks[n] = checkbox(cp, tostring(n), 4 + (n - 1) * 34, -28 - #channelList * 32 - 34, function(v) setChannel(key, v) end)
  end

  ---------------------------------------------------------------------------
  -- Preview page: type a line, see it translated with the current settings.
  ---------------------------------------------------------------------------
  local pvp = pages.preview
  local pv = pvp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  pv:SetPoint("TOPLEFT", 4, -8)
  pv:SetText("Type a line to preview it in your current voice")
  local input = CreateFrame("EditBox", nil, pvp, "InputBoxTemplate")
  input:SetSize(420, 22)
  input:SetPoint("TOPLEFT", 8, -28)
  input:SetAutoFocus(false)
  input:SetMaxLetters(200)
  input:SetScript("OnTextChanged", function(self) updatePreview(self:GetText()) end)
  input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  input:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  f.input = input

  previewOut = pvp:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  previewOut:SetPoint("TOPLEFT", 6, -62)
  previewOut:SetWidth(430)
  previewOut:SetJustifyH("LEFT")
  previewOut:SetJustifyV("TOP")
  previewOut:SetHeight(120)

  ---------------------------------------------------------------------------
  -- Custom Words page: player-defined substitutions, gated by category.
  ---------------------------------------------------------------------------
  local cwp = pages.custom
  local cwSub = cwp:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  cwSub:SetPoint("TOPLEFT", 4, -8)
  cwSub:SetText("Add your own swap below. These run before any voice's own rules, so they always win and a voice can never swap them back.")
  cwSub:SetWidth(440)
  cwSub:SetJustifyH("LEFT")

  local fromLabel = cwp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  fromLabel:SetPoint("TOPLEFT", 4, -40)
  fromLabel:SetText("Replace:")
  customFrom = CreateFrame("EditBox", nil, cwp, "InputBoxTemplate")
  customFrom:SetSize(330, 22)
  customFrom:SetPoint("TOPLEFT", 8, -56)
  customFrom:SetAutoFocus(false)
  customFrom:SetMaxLetters(60)
  customFrom:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

  local toLabel = cwp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  toLabel:SetPoint("TOPLEFT", 4, -86)
  toLabel:SetText("With:")
  customTo = CreateFrame("EditBox", nil, cwp, "InputBoxTemplate")
  customTo:SetSize(330, 22)
  customTo:SetPoint("TOPLEFT", 8, -102)
  customTo:SetAutoFocus(false)
  customTo:SetMaxLetters(60)
  customTo:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

  local catLabel = cwp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  catLabel:SetPoint("TOPLEFT", 4, -132)
  catLabel:SetText("Applies to:")
  customCategory = "other"
  customCategoryDD = dropdown(cwp, 2, -150, 200, function() return ns.CustomCategories end,
    function(c) return ns.CustomCategoryLabels[c] end,
    function(c) customCategory = c; UIDropDownMenu_SetText(customCategoryDD, ns.CustomCategoryLabels[c]) end)
  UIDropDownMenu_SetText(customCategoryDD, ns.CustomCategoryLabels.other)

  local addBtn = CreateFrame("Button", nil, cwp, "UIPanelButtonTemplate")
  addBtn:SetSize(100, 22)
  addBtn:SetPoint("TOPLEFT", 228, -150)
  addBtn:SetText("Add")
  addBtn:SetScript("OnClick", function()
    local ok, info = ns.AddCustomWord(customFrom:GetText(), customTo:GetText(), customCategory)
    if ok then
      customFrom:SetText(""); customTo:SetText("")
      customStatus:SetText("")
      ns.RefreshPanel()
    else
      customStatus:SetText(info or "Couldn't add that entry.")
    end
  end)

  customStatus = cwp:CreateFontString(nil, "ARTWORK", "GameFontRedSmall")
  customStatus:SetPoint("TOPLEFT", 4, -182)
  customStatus:SetWidth(440)
  customStatus:SetJustifyH("LEFT")

  local listLabel = cwp:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  listLabel:SetPoint("TOPLEFT", 4, -200)
  listLabel:SetText("Your custom words")
  local cwScroll = CreateFrame("ScrollFrame", "RPMaxxerCustomScroll", cwp, "UIPanelScrollFrameTemplate")
  cwScroll:SetPoint("TOPLEFT", 4, -218)
  cwScroll:SetSize(400, 150)
  local cwContent = CreateFrame("Frame", nil, cwScroll)
  cwContent:SetSize(384, 150)
  cwScroll:SetScrollChild(cwContent)
  f.customContent = cwContent

  ---------------------------------------------------------------------------
  -- Feedback page: optional local word-count collection, export/clear.
  ---------------------------------------------------------------------------
  local fbp = pages.feedback
  checks.feedback = checkbox(fbp, "Help improve the addon (saves word counts locally)", 4, -8, function(v)
    ns.GetAccountDB().feedback.enabled = v
  end)
  local exp = CreateFrame("Button", nil, fbp, "UIPanelButtonTemplate")
  exp:SetSize(110, 22)
  exp:SetPoint("TOPLEFT", 6, -40)
  exp:SetText("Export")
  exp:SetScript("OnClick", function() ns.ShowExport() end)
  local clr = CreateFrame("Button", nil, fbp, "UIPanelButtonTemplate")
  clr:SetSize(110, 22)
  clr:SetPoint("LEFT", exp, "RIGHT", 8, 0)
  clr:SetText("Clear")
  clr:SetScript("OnClick", function() ns.ClearFeedback() end)

  showPage("general")
  f:SetScript("OnShow", function() ns.RefreshPanel() end)
  return f
end

function ns.TogglePanel()
  if not panel then panel = build() end
  if panel:IsShown() then panel:Hide() else panel:Show() end
end
