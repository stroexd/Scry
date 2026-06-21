local ADDON_NAME, ns = ...

local Roster = {}
ns.Roster = Roster

local deDE = GetLocale() == "deDE"

-- Status constants.
Roster.UNCHECKED = "unchecked"
Roster.STALE = "stale"
Roster.CLEAN = "clean"
Roster.FLAGGED = "flagged"

local function isStale(record)
  local ttl = ns.db.profile.cacheTTL or 0
  if ttl <= 0 then
    return false
  end
  return (time() - (record.time or 0)) > ttl
end

-- Walk the current group and return an ordered entry list plus a summary.
-- Each entry: { name, class, guid, unit, status, problems, time }
function Roster:Build()
  local entries = {}
  local cache = ns.db.global.cache

  local function add(unit)
    if not UnitExists(unit) or not UnitIsPlayer(unit) then
      return
    end
    local name = UnitName(unit)
    local _, classFile = UnitClass(unit)
    local guid = UnitGUID(unit)
    local record = guid and cache[guid]
    local status, problems, when
    if not record then
      status = Roster.UNCHECKED
    elseif isStale(record) then
      status = Roster.STALE
      problems, when = record.problems, record.time
    elseif record.problems and #record.problems > 0 then
      status = Roster.FLAGGED
      problems, when = record.problems, record.time
    else
      status = Roster.CLEAN
      when = record.time
    end
    entries[#entries + 1] = {
      name = name,
      class = classFile,
      guid = guid,
      unit = unit,
      status = status,
      problems = problems,
      time = when,
      spec = record and record.talents and record.talents.spec,
      record = record,
    }
  end

  if IsInRaid() then
    for i = 1, GetNumGroupMembers() do
      add("raid" .. i)
    end
  elseif IsInGroup() then
    add("player")
    for i = 1, GetNumGroupMembers() - 1 do
      add("party" .. i)
    end
  else
    add("player")
  end

  -- Sort: unchecked/stale first, then flagged, then clean; alpha within.
  local rank = { [Roster.UNCHECKED] = 1, [Roster.STALE] = 2, [Roster.FLAGGED] = 3, [Roster.CLEAN] = 4 }
  table.sort(entries, function(a, b)
    if rank[a.status] ~= rank[b.status] then
      return rank[a.status] < rank[b.status]
    end
    return (a.name or "") < (b.name or "")
  end)

  return entries
end

function Roster:Summary(entries)
  entries = entries or self:Build()
  local checked, flagged = 0, 0
  for _, e in ipairs(entries) do
    if e.status == Roster.CLEAN or e.status == Roster.FLAGGED then
      checked = checked + 1
    end
    if e.status == Roster.FLAGGED then
      flagged = flagged + 1
    end
  end
  return checked, #entries, flagged
end

-- Whisper each currently-grouped, flagged player the list of their issues.
function Roster:WhisperFlagged()
  if not ns.db.profile.whisperOnFlag then
    return
  end
  local entries = self:Build()
  local sent = 0
  for _, e in ipairs(entries) do
    if e.status == Roster.FLAGGED and e.problems and #e.problems > 0 then
      local prefix = deDE and "Scry: dir fehlt - " or "Scry: you're missing - "
      SendChatMessage(prefix .. table.concat(e.problems, ", "), "WHISPER", nil, e.name)
      sent = sent + 1
    end
  end
  ns.Addon:Print((deDE and "%d Spieler angeflüstert." or "Whispered %d player(s)."):format(sent))
end
