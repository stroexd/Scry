std = "lua51"
max_line_length = 120
codes = true

ignore = {
  "212/self", -- unused argument self (Ace3 methods)
  "212/_",    -- unused vararg names
  "431",      -- shadowing upvalue (common in Ace3)
}

globals = {
  "LibStub",
  "ScryDB",
}

read_globals = {
  -- Blizzard API used by the addon
  "UnitName", "UnitClass", "UnitExists", "UnitIsPlayer", "UnitGUID", "UnitIsUnit",
  "IsInRaid", "IsInGroup", "GetNumGroupMembers",
  "GetInventoryItemLink",
  "C_SpecializationInfo", "GetNumTalentTabs", "GetTalentTabInfo",
  "GetTime", "time", "GetLocale", "SendChatMessage", "InCombatLockdown",
  "wipe", "unpack", "tinsert", "RAID_CLASS_COLORS",

  -- UI
  "CreateFrame", "UIParent", "GameTooltip", "UISpecialFrames",
  "GameFontNormalLarge", "GameFontNormalSmall", "GameFontHighlightSmall", "GameFontDisableSmall",
  "FauxScrollFrame_Update", "FauxScrollFrame_GetOffset", "FauxScrollFrame_OnVerticalScroll",
}
