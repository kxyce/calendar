local gameCore = exports["es_extended"]:getSharedObject()

local function toggleNuiFrame(shouldShow)
  SetNuiFocus(shouldShow, shouldShow)
  SendReactMessage('setVisible', shouldShow)
end

local function openCalendar()
  toggleNuiFrame(true)
end

RegisterCommand('calendar', openCalendar, false)

RegisterNUICallback('hideFrame', function(_, cb)
  toggleNuiFrame(false)
  debugPrint('Hide NUI frame')
  cb({})
end)

RegisterNUICallback('getCalendar', function(_, cb)
  TriggerServerEvent('calendar:getCalendar')
  cb({})
end)

RegisterNUICallback('claimReward', function(data, cb)
  TriggerServerEvent('calendar:claimReward', data.day)
  cb({})
end)

RegisterNetEvent('calendar:calendarData', function(calendar)
  if source ~= 65535 then return end
  SendReactMessage('calendarData', calendar)
end)

RegisterNetEvent('calendar:claimResult', function(status)
  if source ~= 65535 then return end
  SendReactMessage('claimResult', status)
end)
