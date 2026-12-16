lib.callback.register('sc_carwash:purchaseProgram', function(source, programId, account)
    local selectedProgram = nil

    for _, prog in ipairs(Config.Programs) do
        if prog.id == programId then
            selectedProgram = prog
            break
        end
    end

    if not selectedProgram then
        return false
    end

    return Bridge.RemoveMoney(source, selectedProgram.price, account)
end)