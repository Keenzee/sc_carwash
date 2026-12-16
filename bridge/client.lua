ClientBridge = {}

local function getTargetSystem()
    if Config.Target ~= 'auto' then
        return Config.Target
    end

    if GetResourceState('ox_target') == 'started' then
        return 'ox_target'
    elseif GetResourceState('qb-target') == 'started' then
        return 'qb-target'
    end

    return 'textui'
end

function ClientBridge.AddStationInteraction(id, coords, entity, label, textUiLabel, onInteract)
    local targetSys = getTargetSystem()

    if targetSys == 'ox_target' then
        if entity and DoesEntityExist(entity) then
            exports.ox_target:addLocalEntity(entity, {
                {
                    name = 'sc_carwash_' .. id,
                    icon = 'fa-solid fa-soap',
                    label = label,
                    distance = 2.5,
                    onSelect = onInteract
                }
            })
        else
            exports.ox_target:addSphereZone({
                coords = vec3(coords.x, coords.y, coords.z + 1.0),
                radius = 1.4,
                options = {
                    {
                        name = 'sc_carwash_zone_' .. id,
                        icon = 'fa-solid fa-soap',
                        label = label,
                        distance = 2.5,
                        onSelect = onInteract
                    }
                }
            })
        end
    elseif targetSys == 'qb-target' then
        if entity and DoesEntityExist(entity) then
            exports['qb-target']:AddTargetEntity(entity, {
                options = {
                    {
                        icon = 'fas fa-soap',
                        label = label,
                        action = onInteract
                    }
                },
                distance = 2.5
            })
        else
            exports['qb-target']:AddCircleZone('sc_carwash_' .. id, vec3(coords.x, coords.y, coords.z + 1.0), 1.4, {
                name = 'sc_carwash_' .. id,
                useZ = true
            }, {
                options = {
                    {
                        icon = 'fas fa-soap',
                        label = label,
                        action = onInteract
                    }
                },
                distance = 2.5
            })
        end
    else
        -- Zero-loop ox_lib zone fallback pro servery bez targetu
        lib.zones.sphere({
            coords = vec3(coords.x, coords.y, coords.z + 1.0),
            radius = 2.2,
            onEnter = function()
                lib.showTextUI(textUiLabel, { icon = 'soap' })
            end,
            onExit = function()
                lib.hideTextUI()
            end,
            inside = function()
                if IsControlJustReleased(0, 38) then
                    lib.hideTextUI()
                    onInteract()
                end
            end
        })
    end
end