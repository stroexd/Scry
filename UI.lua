local ADDON_NAME, ns = ...

local UI = {}
ns.UI = UI

local deDE = GetLocale() == "deDE"

local ROW_HEIGHT = 18
local MAX_ROWS = 20
local WIDTH = 320

local frame, scroll, rows, header

local STATUS_STYLE = {
  [ns.Roster.UNCHECKED] = { sym = "○", r = 0.6, g = 0.6, b = 0.6, info = deDE and "nicht geprüft" or "unchecked" },
  [ns.Roster.STALE] = { sym = "↻", r = 1.0, g = 0.82, b = 0.0, info = deDE and "veraltet" or "stale" },
  [ns.Roster.CLEAN] = { sym = "✓", r = 0.1, g = 0.9, b = 0.1, info = deDE and "in Ordnung" or "ok" },
  [ns.Roster.FLAGGED] = { sym = "⚠", r = 1.0, g = 0.3, b = 0.3, info = nil },
}

local function classColor(classFile)
  local c = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
  if c then
    return c.r, c.g, c.b
  end
  return 1, 1, 1
end

local function createRow(parent, index)
  local row = CreateFrame("Button", "ScryRow" .. index, parent, "SecureActionButtonTemplate")
  row:SetSize(WIDTH - 24, ROW_HEIGHT)
  row:SetPoint("TOPLEFT", 0, -(index - 1) * ROW_HEIGHT)
  row:RegisterForClicks("AnyUp")
  row:SetAttribute("type", "macro")

  row.sym = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  row.sym:SetPoint("LEFT", 2, 0)
  row.sym:SetWidth(16)

  row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  row.name:SetPoint("LEFT", row.sym, "RIGHT", 4, 0)
  row.name:SetJustifyH("LEFT")
  row.name:SetWidth(90)

  row.info = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.info:SetPoint("LEFT", row.name, "RIGHT", 4, 0)
  row.info:SetPoint("RIGHT", -2, 0)
  row.info:SetJustifyH("LEFT")

  local hl = row:CreateTexture(nil, "HIGHLIGHT")
  hl:SetAllPoints()
  hl:SetColorTexture(1, 1, 1, 0.08)

  row:SetScript("OnEnter", function(self)
    local e = self.entry
    if not e then
      return
    end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(e.name, classColor(e.class))
    if e.spec then
      GameTooltip:AddLine((deDE and "Talente: %s" or "Talents: %s"):format(e.spec), 0.8, 0.8, 0.8)
    end
    if e.problems and #e.problems > 0 then
      GameTooltip:AddLine(" ")
      for _, p in ipairs(e.problems) do
        GameTooltip:AddLine("|cffff5555-|r " .. p, 1, 0.5, 0.5)
      end
    elseif e.record then
      GameTooltip:AddLine(deDE and "Keine Mängel gefunden." or "No issues found.", 0.1, 0.9, 0.1)
    else
      GameTooltip:AddLine(deDE and "Noch nicht inspiziert." or "Not inspected yet.", 0.6, 0.6, 0.6)
    end
    if e.time then
      local mins = math.floor((time() - e.time) / 60)
      GameTooltip:AddLine((deDE and "geprüft vor %d min" or "checked %d min ago"):format(mins), 0.5, 0.5, 0.5)
    end
    GameTooltip:AddLine(deDE and "Klick: anvisieren, dann manuell inspizieren" or "Click: target, then inspect manually", 0.4, 0.6, 1.0)
    GameTooltip:Show()
  end)
  row:SetScript("OnLeave", function()
    GameTooltip:Hide()
  end)

  return row
end

local function Refresh()
  if not frame or not frame:IsShown() then
    return
  end

  local entries = ns.Roster:Build()
  local checked, total, flagged = ns.Roster:Summary(entries)
  header:SetText((deDE and "%d/%d geprüft  —  %d auffällig" or "%d/%d checked  —  %d flagged"):format(checked, total, flagged))

  local offset = FauxScrollFrame_GetOffset(scroll)
  FauxScrollFrame_Update(scroll, #entries, MAX_ROWS, ROW_HEIGHT)

  for i = 1, MAX_ROWS do
    local row = rows[i]
    local e = entries[i + offset]
    if e then
      local style = STATUS_STYLE[e.status]
      row.entry = e
      row.sym:SetText(style.sym)
      row.sym:SetTextColor(style.r, style.g, style.b)
      row.name:SetText(e.name)
      row.name:SetTextColor(classColor(e.class))
      if e.status == ns.Roster.FLAGGED and e.problems then
        row.info:SetText(table.concat(e.problems, ", "))
        row.info:SetTextColor(1, 0.5, 0.5)
      else
        -- For checked/clean rows, show the talent spec if we have it; else the status word.
        row.info:SetText(e.spec or style.info or "")
        row.info:SetTextColor(0.7, 0.7, 0.7)
      end
      -- Secure click-to-target so you can then inspect manually. Skipped in combat (locked).
      if not InCombatLockdown() then
        row:SetAttribute("macrotext", "/target " .. e.name)
      end
      row:Show()
    else
      row:Hide()
    end
  end
end
UI.Refresh = Refresh

local function CreateWindow()
  frame = CreateFrame("Frame", "ScryFrame", UIParent, "BackdropTemplate")
  frame:SetSize(WIDTH, ROW_HEIGHT * MAX_ROWS + 80)
  frame:SetPoint("CENTER")
  frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true,
    tileSize = 32,
    edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
  })
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    ns.db.profile.window.point = { point, relPoint, x, y }
  end)
  if ns.db.profile.window.point then
    local p = ns.db.profile.window.point
    frame:ClearAllPoints()
    frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
  end

  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOP", 0, -10)
  title:SetText("Scry")

  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -2, -2)

  header = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  header:SetPoint("TOP", title, "BOTTOM", 0, -4)

  -- Scrolling list
  scroll = CreateFrame("ScrollFrame", "ScryScroll", frame, "FauxScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 10, -48)
  scroll:SetPoint("BOTTOMRIGHT", -28, 36)
  scroll:SetScript("OnVerticalScroll", function(self, off)
    FauxScrollFrame_OnVerticalScroll(self, off, ROW_HEIGHT, Refresh)
  end)

  local content = CreateFrame("Frame", nil, scroll)
  content:SetSize(WIDTH - 24, ROW_HEIGHT * MAX_ROWS)
  scroll:SetScrollChild(content)

  rows = {}
  for i = 1, MAX_ROWS do
    rows[i] = createRow(content, i)
  end

  -- Footer: whisper flagged
  local whisper = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  whisper:SetSize(140, 22)
  whisper:SetPoint("BOTTOMLEFT", 10, 8)
  whisper:SetText(deDE and "Auffällige anflüstern" or "Whisper flagged")
  whisper:SetScript("OnClick", function()
    ns.Roster:WhisperFlagged()
  end)

  local reset = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  reset:SetSize(80, 22)
  reset:SetPoint("BOTTOMRIGHT", -10, 8)
  reset:SetText(deDE and "Reset" or "Reset")
  reset:SetScript("OnClick", function()
    wipe(ns.db.global.cache)
    Refresh()
  end)

  frame:SetScript("OnShow", Refresh)
end

function UI:Toggle()
  if not frame then
    CreateWindow()
  end
  if frame:IsShown() then
    frame:Hide()
  else
    frame:Show()
  end
end
