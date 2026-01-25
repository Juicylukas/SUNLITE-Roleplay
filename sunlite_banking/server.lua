local ESX = exports['es_extended']:getSharedObject()

local function getAmounts(xPlayer)
    return {
        name = xPlayer.getName(),
        cash = xPlayer.getMoney(),
        bank = xPlayer.getAccount('bank').money
    }
end

ESX.RegisterServerCallback('sunlite_banking:getAccounts', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(nil)
        return
    end

    cb(getAmounts(xPlayer))
end)

RegisterNetEvent('sunlite_banking:deposit')
AddEventHandler('sunlite_banking:deposit', function(amount)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return
    end

    local normalized = math.floor(amount)
    if normalized < Config.MinAmount or normalized > Config.MaxAmount then
        return
    end

    if xPlayer.getMoney() < normalized then
        return
    end

    xPlayer.removeMoney(normalized)
    xPlayer.addAccountMoney('bank', normalized)

    TriggerClientEvent('sunlite_banking:update', source, getAmounts(xPlayer))
end)

RegisterNetEvent('sunlite_banking:withdraw')
AddEventHandler('sunlite_banking:withdraw', function(amount)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return
    end

    local normalized = math.floor(amount)
    if normalized < Config.MinAmount or normalized > Config.MaxAmount then
        return
    end

    if xPlayer.getAccount('bank').money < normalized then
        return
    end

    xPlayer.removeAccountMoney('bank', normalized)
    xPlayer.addMoney(normalized)

    TriggerClientEvent('sunlite_banking:update', source, getAmounts(xPlayer))
end)
