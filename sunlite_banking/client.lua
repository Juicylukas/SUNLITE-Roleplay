local ESX = exports['es_extended']:getSharedObject()
local isOpen = false

local function openBank()
    if isOpen then
        return
    end

    ESX.TriggerServerCallback('sunlite_banking:getAccounts', function(data)
        if not data then
            return
        end

        isOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'open',
            payload = data
        })
    end)
end

local function closeBank()
    if not isOpen then
        return
    end

    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'close'
    })
end

RegisterCommand(Config.Command, function()
    openBank()
end)

RegisterKeyMapping(Config.Command, 'Bank öffnen', 'keyboard', Config.OpenKey)

RegisterNUICallback('close', function(_, cb)
    closeBank()
    cb('ok')
end)

RegisterNUICallback('deposit', function(data, cb)
    local amount = tonumber(data.amount)
    if amount then
        TriggerServerEvent('sunlite_banking:deposit', amount)
    end
    cb('ok')
end)

RegisterNUICallback('withdraw', function(data, cb)
    local amount = tonumber(data.amount)
    if amount then
        TriggerServerEvent('sunlite_banking:withdraw', amount)
    end
    cb('ok')
end)

RegisterNetEvent('sunlite_banking:update')
AddEventHandler('sunlite_banking:update', function(payload)
    SendNUIMessage({
        action = 'update',
        payload = payload
    })
end)

RegisterNUICallback('requestUpdate', function(_, cb)
    ESX.TriggerServerCallback('sunlite_banking:getAccounts', function(data)
        cb(data)
    end)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    closeBank()
end)
