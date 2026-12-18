lib.callback.register('ody-housetransfer:GetClosestHouse', function()
    local oldPropertyId = exports['qs-housing']:GetClosestHouse()
    local newPropertyId = exports.nolag_properties:GetCurrentPropertyId()
    return oldPropertyId, newPropertyId
end)

lib.callback.register('ody-housetransfer:ConfirmTransfer', function()
    return lib.alertDialog({
        header = 'Transfer House?',
        content = 'Are you sure you want to transfer your house to the new housing system? This action is irreversible, and you will lose access to your desktop if you have not moved it. Your furniture will also not be transferred, so please sell it all. We will not be compensating for lost furniture should you choose to transfer without selling it. Your house stash will be available in your updated house once you place a stash location. You will also need to relog after the transfer is complete. If you have any questions or concerns, please create a bug report ticket.',
        centered = true,
        cancel = true
    })
end)