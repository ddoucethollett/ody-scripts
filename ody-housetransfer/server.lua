local QBCore = exports['qb-core']:GetCoreObject()

lib.addCommand('transferhouse', {
    help = "Transfers the current house you're at to the new housing system"
}, function (source)
    local oldPropertyId, newPropertyId = lib.callback.await('ody-housetransfer:GetClosestHouse', source)
    if not oldPropertyId then return TriggerClientEvent('QBCore:Notify', source, "You are not near a house created with the old system.", 'error') end

    local dialog = lib.callback.await('ody-housetransfer:ConfirmTransfer', source)
    if dialog == 'cancel' then return TriggerClientEvent('QBCore:Notify', source, "You canceled the house transfer process. Your house remains on the old system and will be scheduled for deletion on January 31, 2025, if you choose not to transfer.", 'inform') end

    local oldPropertyData = MySQL.single.await('SELECT hl.*, ph.* FROM houselocations hl LEFT JOIN player_houses ph ON hl.name = ph.house WHERE hl.name = ?', { oldPropertyId })
    if not oldPropertyData then return TriggerClientEvent('QBCore:Notify', source, "Something went wrong! Please create a bug report ticket. (Error ID: 66687)", 'error') end
    if oldPropertyData.mlo then return TriggerClientEvent('QBCore:Notify', source, "MLO houses need to be manually transferred. Please create a bug report ticket.", 'error') end

    if not newPropertyId then return TriggerClientEvent('QBCore:Notify', source, "This house isn't set up using the new system. Please create a bug report ticket.", 'error') end

    local player = QBCore.Functions.GetPlayer(source)
    if not player then return TriggerClientEvent('QBCore:Notify', source, "Something went wrong! Please create a bug report ticket. (Error ID: 35816)", 'error') end

    if player.PlayerData.citizenid ~= oldPropertyData.owner then return TriggerClientEvent('QBCore:Notify', source, "You are not the owner of this house. Nice try, bucko!", 'error') end

    --local newPropertyPrice = MySQL.scalar.await('SELECT price FROM properties_prices WHERE property_id = ?', { newPropertyId })
    --local newPropertyOwnerInsertId = MySQL.insert.await('INSERT INTO properties_owners (property_id, type, identifier, purchase_date, purchase_price, note) VALUES (?, ?, ?, CURDATE(), ?, ?)', { newPropertyId, 'user', player.PlayerData.citizenid, lib.math.round(newPropertyPrice, 0), 'Transfer from qs-housing' })

    local newKeyholders = {}
    local oldKeyholders = json.decode(oldPropertyData.keyholders)
    for _, keyholder in pairs(oldKeyholders) do
        if keyholder ~= player.PlayerData.citizenid then
            newKeyholders[keyholder] = {
                manage_property_keys = false,
                manage_interactable_points = false,
                manage_property_security = false,
                manage_property_renters = false,
                manage_property_settings = false,
                manage_property_furniture = false
            }
        end
    end

    --MySQL.update.await('UPDATE properties SET keyholders = ?, ownerid = ? WHERE id = ?', { json.encoode(newKeyholders), newPropertyOwnerInsertId, newPropertyId })

    --MySQL.transaction.await({ 'DELETE FROM houselocations WHERE name = @name', 'DELETE FROM player_houses WHERE house = @name' }, { name = oldPropertyId })

    TriggerClientEvent('QBCore:Notify', source, "You must relog to complete the transfer. You will be disconnected in 10 seconds.", 'success')

    --Citizen.SetTimeout(10000, function()
    --    DropPlayer(source --[[@as string]], 'House Transfer Complete')
    --end)

    local oldPropertyInventory = exports.ox_inventory:GetInventoryItems(oldPropertyId)
    print(json.encode(oldPropertyInventory))

    --local testHouseData = MySQL.query.await('SELECT * FROM ox_inventory')
    --print(json.encode(testHouseData, {indent = true}))
end)