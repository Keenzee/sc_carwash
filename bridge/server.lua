Bridge = {}
local framework = nil

if GetResourceState('qbx_core') == 'started' then
    framework = 'qbx'
elseif GetResourceState('qb-core') == 'started' then
    framework = 'qb'
    QBCore = exports['qb-core']:GetCoreObject()
elseif GetResourceState('es_extended') == 'started' then
    framework = 'esx'
    ESX = exports['es_extended']:getSharedObject()
end

local function isAccountAllowed(account)
    for _, acc in ipairs(Config.AllowedAccounts) do
        if acc == account then
            return true
        end
    end
    return false
end

function Bridge.RemoveMoney(src, amount, account)
    if amount <= 0 then return true end

    local payAccount = isAccountAllowed(account) and account or Config.DefaultAccount

    if framework == 'qbx' then
        return exports.qbx_core:RemoveMoney(src, payAccount, amount, 'car-wash')
    elseif framework == 'qb' then
        local Player = QBCore.Functions.GetPlayer(src)
        if not Player then return false end
        return Player.Functions.RemoveMoney(payAccount, amount, 'car-wash')
    elseif framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return false end

        if payAccount == 'bank' then
            if xPlayer.getAccount('bank').money >= amount then
                xPlayer.removeAccountMoney('bank', amount)
                return true
            end
        else
            if xPlayer.getMoney() >= amount then
                xPlayer.removeMoney(amount)
                return true
            end
        end
        return false
    end

    return false
end