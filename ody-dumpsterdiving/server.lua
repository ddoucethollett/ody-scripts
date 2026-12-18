local QBCore <const> = exports['qb-core']:GetCoreObject()
local lootTables <const> = require 'data.lootTables'
local config <const> require 'data.config'

local searchedDumpsters = {}

RegisterNetEvent('ody-dumpsterdiving:SearchDumpster', function(netId)
    if searchedDumpsters[netId] then
        TriggerClientEvent('ox_lib:notify', source, { icon = 'fas fa-dumpster', description = "You've already searched this dumpster, try another one." })
        return
    end

    local entity = NetworkGetEntityFromNetworkId(netId)
    local coords = GetEntityCoords(GetPlayerPed(source))

    if not entity then return end
    if #(coords - GetEntityCoords(entity)) >= 4.0 then return end

    local currentLevel <const> = lib.callback.await('ody-skills:client:GetLevel', source, 'Trash')

    for item, data in pairs(lootTables) do
        if lib.table.contains(data.levels, currentLevel) and math.random(0, 100) <= data.chance[currentLevel] then
            local amount <const> = math.random(data.amount[1], data.amount[2])

            if exports.ox_inventory:CanCarryItem(source, item, amount) then
                exports.ox_inventory:AddItem(source, item, amount)
            else
                TriggerClientEvent('ox_lib:notify', source, { icon = 'fas fa-dumpster', description = "You picked up something heavy and dropped it on yourself, OUCH!" })
                exports.ox_inventory:CustomDrop('Trash', {{ item, amount }}, coords, 1, 30000, nil, `hei_prop_heist_binbag`)
                SetPedToRagdoll(GetPlayerPed(source), 5000, 5000, 0, false, false, false)
            end

            TriggerClientEvent('ody-dumpsterdiving:GiveExploitableXP', source, config.experienceRewards[currentLevel])
            break
        else
            TriggerClientEvent('ox_lib:notify', source, { icon = 'fas fa-dumpster', description = "You searched the dumpster and didn't find anything." })
            break
        end
    end

    if next(searchedDumpsters) == nil then
        lib.timer(90 * 60000, function() -- 90 Minutes
            table.wipe(searchedDumpsters)
        end, true)
    end

    searchedDumpsters[netId] = true
end)