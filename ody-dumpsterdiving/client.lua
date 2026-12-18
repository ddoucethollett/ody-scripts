local QBCore <const> = exports['qb-core']:GetCoreObject()
local config <const> = require 'data.config'

local function SearchDumpster(entity)
    local netId = NetworkGetEntityIsNetworked(entity) and NetworkGetNetworkIdFromEntity(entity)

    if not netId then
        local coords <const> = GetEntityCoords(entity)
        entity = GetClosestObjectOfType(coords.x, coords.y, coords.z, 0.1, GetEntityModel(entity), true, true, true)
        netId = entity ~= 0 and NetworkGetNetworkIdFromEntity(entity)
    end

    local currentLevel <const> = exports['ody-skills']:GetLevel('Trash')

    if netId then
        if lib.progressBar({
            duration = config.searchTimes[currentLevel],
            label = 'Searching Dumpster',
            useWhileDead = false,
            allowRagdoll = false,
            allowSwimming = false,
            allowCuffed = false,
            allowFalling = false,
            canCancel = true,
            anim = { dict = 'amb@prop_human_bum_bin@idle_b', clip = 'idle_d' },
            disable = { move = true, car = true, combat = true, mouse = false, sprint = true }

        }) then
            TriggerServerEvent('ody-dumpsterdiving:SearchDumpster', netId)
        end
    end
end

RegisterNetEvent('ody-dumpsterdiving:GiveExploitableXP', function(amount)
    exports['ody-skills']:UpdateSkill('Trash', amount)
end)

exports.ox_target:addModel(config.dumpsters, {
    icon = 'fas fa-dumpster',
    label = 'Search Dumpster',
    onSelect = function(data) SearchDumpster(data.entity) end,
    distance = 2
})