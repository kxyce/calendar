local gameCore = exports["es_extended"]:getSharedObject()

local function getPlayerLicense(player)
  if not player then return end
  
  local xPlayer = gameCore.GetPlayerFromId(player)
  if not xPlayer then return end

  return xPlayer.identifier
end

local function getCalendarDay(calendar, today)
  local startDate = calendar.startDate
  if startDate == nil and type(calendar.annualStart) == 'string' then
    local year = today.year
    if ('%02d-%02d'):format(today.month, today.day) < calendar.annualStart then
      year = year - 1
    end
    startDate = ('%04d-%s'):format(year, calendar.annualStart)
  end

  if type(startDate) ~= 'string' then return end
  local year, month, day = startDate:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
  if not year then return end

  local start = os.time({
    year = tonumber(year), month = tonumber(month), day = tonumber(day), hour = 12,
  })
  if not start or os.date('%Y-%m-%d', start) ~= startDate then return end

  -- Comparer les midis locaux et arrondir pour absorber le changement d'heure.
  today.hour, today.min, today.sec, today.isdst = 12, 0, 0, nil
  local dayOffset = math.floor(os.difftime(os.time(today), start) / 86400 + 0.5)
  return dayOffset + 1, startDate
end

local function wasClaimed(calendarId, campaign, day, license, rewards)
  local key = ('calendar:claim:%s:%s:%d:%s'):format(calendarId, campaign, day, license)
  return GetResourceKvpInt(key) >= #rewards
end

RegisterNetEvent('calendar:getCalendar', function()
  local player = source
  local calendarId = Config.ActiveCalendar
  local calendar = Config.Calendars[calendarId]
  if not calendar then
    return TriggerClientEvent('calendar:calendarData', player, { unavailable = true })
  end

  local today = os.date('*t')
  local currentDay, campaign = getCalendarDay(calendar, today)
  if calendar.annualStart and currentDay and currentDay > calendar.days
    and tonumber(campaign:sub(1, 4)) < today.year then
    currentDay = nil
  end
  local license = currentDay and getPlayerLicense(player)
  local days = {}
  for day = 1, calendar.days do
    local rewards = calendar.rewards[day]
    local state = 'locked'
    if rewards and #rewards > 0 and license and wasClaimed(calendarId, campaign, day, license, rewards) then
      state = 'claimed'
    elseif currentDay and day < currentDay then
      state = 'expired'
    elseif not rewards or #rewards == 0 then
      state = 'empty'
    elseif day == currentDay then
      state = 'available'
    end
    days[day] = { day = day, state = state }
  end

  TriggerClientEvent('calendar:calendarData', player, {
    label = calendar.label,
    theme = calendar.theme or 'neutral',
    days = days,
  })
end)

RegisterNetEvent('calendar:claimReward', function(requestedDay)
  local player = source
  local function respond(status)
    TriggerClientEvent('calendar:claimResult', player, status)
  end

  local calendar = Config.Calendars[Config.ActiveCalendar]
  if not calendar then return respond('calendar_unavailable') end

  local day, campaign = getCalendarDay(calendar, os.date('*t'))
  if not day or day < 1 or day > calendar.days then return respond('calendar_closed') end
  if requestedDay ~= day then return respond('wrong_day') end

  local rewards = calendar.rewards[day]
  if not rewards or #rewards == 0 then return respond('no_reward') end

  local license = getPlayerLicense(player)
  if not license then return respond('missing_identifier') end

  if wasClaimed(Config.ActiveCalendar, campaign, day, license, rewards) then
    return respond('already_claimed')
  end

  respond('eligible')
end)
