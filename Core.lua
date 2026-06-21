local ADDON_NAME, ns = ...

local Scry = LibStub("AceAddon-3.0"):NewAddon(ADDON_NAME, "AceConsole-3.0", "AceEvent-3.0")
ns.Addon = Scry

local deDE = GetLocale() == "deDE"

------------------------------------------------------------
-- Saved variables
------------------------------------------------------------

local defaults = {
  profile = {
    minimap = { hide = false }, -- LibDBIcon state
    cacheTTL = 3600, -- seconds a capture stays "fresh" before a re-check is suggested (0 = never expire)
    checkSockets = true, -- flag empty gem sockets
    checkTalents = true, -- capture talent spread; flag players with 0 points spent
    checkRingEnchants = false, -- ring enchants are enchanter-only; off by default
    whisperOnFlag = true, -- allow the "whisper flagged" button
    window = { point = nil }, -- { point, relPoint, x, y }
  },
  global = {
    -- Persistent per-GUID capture cache, survives reloads. Keyed by player GUID.
    -- [guid] = { name, class, realm, time, slots = {...}, problems = {...} }
    cache = {},
  },
}

------------------------------------------------------------
-- Lifecycle
------------------------------------------------------------

function Scry:OnInitialize()
  self.db = LibStub("AceDB-3.0"):New("ScryDB", defaults, true)
  ns.db = self.db

  -- Minimap / broker icon (spyglass fits "Scry").
  local LDB = LibStub("LibDataBroker-1.1", true)
  local LDBIcon = LibStub("LibDBIcon-1.0", true)
  if LDB and LDBIcon then
    local broker = LDB:NewDataObject(ADDON_NAME, {
      type = "launcher",
      icon = "Interface\\AddOns\\Scry\\Media\\icon.tga",
      label = ADDON_NAME,
      OnClick = function(_, button)
        if button == "RightButton" then
          self.db.profile.minimap.hide = not self.db.profile.minimap.hide
          LDBIcon:Refresh(ADDON_NAME, self.db.profile.minimap)
        else
          ns.UI:Toggle()
        end
      end,
      OnTooltipShow = function(tt)
        tt:AddLine(ADDON_NAME)
        tt:AddLine(deDE and "Linksklick: Fenster | Rechtsklick: Minimap-Icon" or "Left-click: window | Right-click: toggle icon", 0.8, 0.8, 0.8)
      end,
    })
    LDBIcon:Register(ADDON_NAME, broker, self.db.profile.minimap)
  end

  self:RegisterChatCommand("scry", "SlashHandler")
end

function Scry:OnEnable()
  -- IMPORTANT: We ONLY listen. We never call NotifyInspect/CanInspect/CheckInteractDistance
  -- from addon code, because on Classic Anniversary that taints and breaks the manual
  -- inspect. INSPECT_READY fires whenever the *user* manually inspects someone (the secure
  -- FrameXML path), and reading the data afterwards is always taint-free.
  self:RegisterEvent("INSPECT_READY", "OnInspectReady")
  self:RegisterEvent("GROUP_ROSTER_UPDATE", "OnRosterUpdate")
end

function Scry:OnInspectReady(_, guid)
  ns.Capture:OnInspectReady(guid)
  ns.UI:Refresh()
end

function Scry:OnRosterUpdate()
  ns.UI:Refresh()
end

------------------------------------------------------------
-- Slash command
------------------------------------------------------------

function Scry:SlashHandler(input)
  input = (input or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if input == "reset" then
    wipe(self.db.global.cache)
    self:Print(deDE and "Cache geleert." or "Cache cleared.")
    ns.UI:Refresh()
  elseif input == "whisper" then
    ns.Roster:WhisperFlagged()
  else
    ns.UI:Toggle()
  end
end

ns.deDE = deDE
