local L = Locales[Config.Locale] or Locales['en']

local spawnedProps = {}
local isWashing = false
local activeVehicle = nil
local activeStation = nil
local nozzleObj = nil
local hoseRope = nil
local streamPtfx = nil
local splashPtfx = nil

local HOLD_DICT = 'amb@world_human_aa_coffee@base'
local HOLD_CLIP = 'base'

local function stopParticles()
    if streamPtfx then
        StopParticleFxLooped(streamPtfx, false)
        streamPtfx = nil
    end
    if splashPtfx then
        StopParticleFxLooped(splashPtfx, false)
        splashPtfx = nil
    end
end

local function cleanupWash()
    stopParticles()
    SendNUIMessage({ action = 'hideHud' })

    local ped = PlayerPedId()
    SetPedConfigFlag(ped, 122, false)
    StopAnimTask(ped, HOLD_DICT, HOLD_CLIP, 2.0)

    if hoseRope then
        DeleteRope(hoseRope)
        RopeUnloadTextures()
        hoseRope = nil
    end

    if nozzleObj and DoesEntityExist(nozzleObj) then
        DeleteEntity(nozzleObj)
        nozzleObj = nil
    end

    isWashing = false
    activeVehicle = nil
    activeStation = nil
end

local function lerpAngle(current, target, speed)
    local diff = (target - current + 180.0) % 360.0 - 180.0
    return current + diff * math.min(1.0, speed)
end

local function raycastFromCamera(distance)
    local camCoord = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(2)

    local rx = math.rad(camRot.x)
    local rz = math.rad(camRot.z)
    local dir = vec3(
        -math.sin(rz) * math.abs(math.cos(rx)),
        math.cos(rz) * math.abs(math.cos(rx)),
        math.sin(rx)
    )

    local dest = camCoord + (dir * distance)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(
        camCoord.x, camCoord.y, camCoord.z,
        dest.x, dest.y, dest.z,
        3,
        PlayerPedId(),
        4
    )

    local _, hit, hitCoords, _, entityHit = GetShapeTestResult(ray)
    return hit == 1, hitCoords, entityHit, dest
end

local function getStreamRotation(fromPos, toPos)
    local delta = toPos - fromPos
    local dist = #delta
    if dist < 0.001 then return 0.0, 0.0 end

    local dir = delta / dist
    local pitch = math.deg(math.asin(math.max(-1.0, math.min(1.0, dir.z))))
    local yaw = math.deg(math.atan(-dir.x, dir.y))
    return pitch, yaw
end

local function getHoseAnchorPos(stationData)
    if stationData and stationData.terminalObj and DoesEntityExist(stationData.terminalObj) then
        return GetOffsetFromEntityInWorldCoords(stationData.terminalObj, 0.28, 0.02, 0.98)
    end
    return stationData and (stationData.coords + vec3(0.0, 0.0, 0.98)) or GetEntityCoords(PlayerPedId())
end

local function getStageLabel(stageKey)
    if stageKey == 'foam' then return L.stage_foam end
    if stageKey == 'wax' then return L.stage_wax end
    return L.stage_water
end

local function buildLocalizedPrograms()
    local list = {}
    for _, prog in ipairs(Config.Programs) do
        local locProg = (L.programs and L.programs[prog.id]) or {}
        list[#list + 1] = {
            id = prog.id,
            price = prog.price,
            stagesCount = #prog.stages,
            title = locProg.title or prog.id,
            description = locProg.description or '',
            badge = locProg.badge or nil
        }
    end
    return list
end

local function openWashMenu(stationData)
    if isWashing then return end

    local veh = lib.getClosestVehicle(stationData.coords, Config.MaxVehicleDistance, false)
    if not veh or not DoesEntityExist(veh) then
        lib.notify({
            title = L.notify_title,
            description = L.no_vehicle,
            type = 'error'
        })
        return
    end

    activeVehicle = veh
    activeStation = stationData

    local rawDirt = GetVehicleDirtLevel(veh)
    local dirtPercent = (rawDirt <= 0.1) and 0 or math.min(100, math.max(1, math.floor((rawDirt / 15.0) * 100)))
    local dirtStatus = L.dirt_spotless
    if dirtPercent >= 65 then
        dirtStatus = L.dirt_heavy
    elseif dirtPercent >= 30 then
        dirtStatus = L.dirt_moderate
    elseif dirtPercent > 0 then
        dirtStatus = L.dirt_clean
    end

    PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    SetNuiFocus(true, true)

    SendNUIMessage({
        action = 'open',
        programs = buildLocalizedPrograms(),
        currency = Config.Currency,
        allowedAccounts = Config.AllowedAccounts,
        defaultAccount = Config.DefaultAccount,
        dirt = {
            percent = dirtPercent,
            status = dirtStatus
        },
        locale = {
            title = L.ui_title,
            subtitle = L.ui_subtitle,
            dirtLabel = L.ui_dirt_label,
            cash = L.ui_cash,
            bank = L.ui_bank,
            closeHint = L.ui_close_hint
        }
    })
end

local function startWashing(program)
    if not activeVehicle or not DoesEntityExist(activeVehicle) or not activeStation then return end

    isWashing = true
    local ped = PlayerPedId()

    lib.requestModel(Config.NozzleProp)
    lib.requestAnimDict(HOLD_DICT)
    lib.requestNamedPtfxAsset('core')

    SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
    SetPedConfigFlag(ped, 122, true)
    PlaySoundFrontend(-1, 'LOCAL_PLYR_CASH_COUNTER_COMPLETE', 'DLC_HEISTS_GENERAL_FRONTEND_SOUNDS', true)

    TaskPlayAnim(ped, HOLD_DICT, HOLD_CLIP, 8.0, -8.0, -1, 49, 0.0, false, false, false)

    local pedCoords = GetEntityCoords(ped)
    nozzleObj = CreateObject(Config.NozzleProp, pedCoords.x, pedCoords.y, pedCoords.z, true, true, false)
    AttachEntityToEntity(
        nozzleObj,
        ped,
        GetPedBoneIndex(ped, 57005),
        0.13, 0.04, -0.02,
        -80.0, -90.0, 0.0,
        true, true, false, true, 1, true
    )

    Wait(0)

    if Config.EnableHose and DoesEntityExist(nozzleObj) then
        RopeLoadTextures()
        local timeout = 0
        while not RopeAreTexturesLoaded() and timeout < 50 do
            Wait(10)
            timeout = timeout + 1
        end

        local anchorPos = getHoseAnchorPos(activeStation)
        local gripPos = GetOffsetFromEntityInWorldCoords(nozzleObj, 0.0, -0.14, -0.04)

        hoseRope = AddRope(
            anchorPos.x, anchorPos.y, anchorPos.z,
            0.0, 0.0, 0.0,
            Config.HoseLength,
            2,
            Config.HoseLength * 0.72,
            0.5,
            0.5,
            false,
            false,
            false,
            1.0,
            false
        )
        ActivatePhysics(hoseRope)

        local lastVert = GetRopeVertexCount(hoseRope) - 1
        PinRopeVertex(hoseRope, 0, anchorPos.x, anchorPos.y, anchorPos.z)
        PinRopeVertex(hoseRope, lastVert, gripPos.x, gripPos.y, gripPos.z)
    end

    lib.notify({
        title = L.notify_title,
        description = L.wash_started,
        type = 'inform'
    })

    local stages = program.stages or { 'water' }
    local totalStages = #stages
    local currentStageIdx = 1
    local currentStage = stages[currentStageIdx]
    local currentEffectName = nil
    local duration = program.duration or 14.0

    local startDirt = GetVehicleDirtLevel(activeVehicle)
    if startDirt < 1.0 then startDirt = 8.0 end

    local progress = 0.0
    local lastPercent = -1
    local lastAimState = nil
    local lastStageIdx = -1
    local lastPos = pedCoords
    local moveBonusTimer = 0

    SendNUIMessage({
        action = 'showHud',
        percent = 0,
        aiming = false,
        stageText = string.format(L.hud_stage, currentStageIdx, totalStages, getStageLabel(currentStage)),
        stageType = currentStage,
        locale = {
            aiming = L.hud_aiming,
            aimAway = L.hud_aim_away,
            moveTip = L.hud_move_tip,
            controls = L.hud_controls
        }
    })

    CreateThread(function()
        while isWashing do
            Wait(0)

            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)
            DisableControlAction(0, 264, true)
            DisablePlayerFiring(PlayerId(), true)

            if not DoesEntityExist(activeVehicle) or IsEntityDead(ped) then
                cleanupWash()
                break
            end

            local currentPedCoords = GetEntityCoords(ped)
            local anchorPos = getHoseAnchorPos(activeStation)

            if #(currentPedCoords - anchorPos) > Config.HoseLength then
                cleanupWash()
                lib.notify({
                    title = L.notify_title,
                    description = L.too_far,
                    type = 'warning'
                })
                break
            end

            if IsControlJustPressed(0, 73) then
                cleanupWash()
                lib.notify({
                    title = L.notify_title,
                    description = L.wash_cancelled,
                    type = 'warning'
                })
                break
            end

            if not IsEntityPlayingAnim(ped, HOLD_DICT, HOLD_CLIP, 3) then
                TaskPlayAnim(ped, HOLD_DICT, HOLD_CLIP, 8.0, -8.0, -1, 49, 0.0, false, false, false)
            end

            if hoseRope and DoesEntityExist(nozzleObj) then
                local gripPos = GetOffsetFromEntityInWorldCoords(nozzleObj, 0.0, -0.14, -0.04)
                local lastVert = GetRopeVertexCount(hoseRope) - 1
                PinRopeVertex(hoseRope, 0, anchorPos.x, anchorPos.y, anchorPos.z)
                PinRopeVertex(hoseRope, lastVert, gripPos.x, gripPos.y, gripPos.z)
            end

            if #(currentPedCoords - lastPos) > 0.03 then
                moveBonusTimer = 25
                lastPos = currentPedCoords
            elseif moveBonusTimer > 0 then
                moveBonusTimer = moveBonusTimer - 1
            end

            if GetEntitySpeed(ped) < 0.25 then
                local camHeading = GetGameplayCamRot(2).z
                SetEntityHeading(ped, lerpAngle(GetEntityHeading(ped), camHeading, 10.0 * GetFrameTime()))
            end

            local hit, hitCoords, entityHit, camDest = raycastFromCamera(Config.MaxSprayDistance + 2.5)
            local vehCoords = GetEntityCoords(activeVehicle)
            local distToVeh = #(currentPedCoords - vehCoords)

            local hitNearCar = hit and (#(hitCoords - vehCoords) <= 4.2)
            local isAimingAtCar = distToVeh <= Config.MaxSprayDistance and ((hit and entityHit == activeVehicle) or hitNearCar)
            local isPressingSpray = IsDisabledControlPressed(0, 24) or IsControlPressed(0, 24)

            if isPressingSpray then
                local forward = GetEntityForwardVector(ped)
                local nozzleTip = DoesEntityExist(nozzleObj)
                    and GetOffsetFromEntityInWorldCoords(nozzleObj, 0.0, 0.24, 0.03)
                    or (GetPedBoneCoords(ped, 57005, 0.0, 0.0, 0.0) + (forward * 0.34))

                local aimPoint = hit and hitCoords or camDest
                local toTarget = aimPoint - nozzleTip
                local distTarget = #toTarget
                if distTarget < 0.4 or ((toTarget.x * forward.x + toTarget.y * forward.y) / distTarget) < 0.25 then
                    aimPoint = nozzleTip + (forward * 3.0) + vec3(0.0, 0.0, -0.30)
                end

                local pitch, yaw = getStreamRotation(nozzleTip, aimPoint)
                local isFoam = (currentStage == 'foam')
                local desiredPtfx = isFoam and 'ent_sht_extinguisher' or 'water_cannon_jet'
                local desiredScale = isFoam and 0.36 or 0.45

                if currentEffectName ~= desiredPtfx then
                    stopParticles()
                    currentEffectName = desiredPtfx
                end

                if not streamPtfx then
                    UseParticleFxAssetNextCall('core')
                    streamPtfx = StartParticleFxLoopedAtCoord(
                        desiredPtfx,
                        nozzleTip.x, nozzleTip.y, nozzleTip.z,
                        pitch, 0.0, yaw,
                        desiredScale,
                        false, false, false, false
                    )
                else
                    SetParticleFxLoopedOffsets(streamPtfx, nozzleTip.x, nozzleTip.y, nozzleTip.z, pitch, 0.0, yaw)
                end

                if isAimingAtCar then
                    if hit then
                        if not splashPtfx then
                            UseParticleFxAssetNextCall('core')
                            splashPtfx = StartParticleFxLoopedAtCoord(
                                'bul_water_heli',
                                hitCoords.x, hitCoords.y, hitCoords.z,
                                0.0, 0.0, 0.0,
                                0.26,
                                false, false, false, false
                            )
                        else
                            SetParticleFxLoopedOffsets(splashPtfx, hitCoords.x, hitCoords.y, hitCoords.z, 0.0, 0.0, 0.0)
                        end
                    end

                    local speedMult = (moveBonusTimer > 0) and 1.35 or 1.0
                    local step = (100.0 / duration) * GetFrameTime() * speedMult
                    progress = math.min(100.0, progress + step)

                    local newStageIdx = math.min(totalStages, math.floor((progress / 100.0) * totalStages) + 1)
                    if newStageIdx ~= currentStageIdx and progress < 100.0 then
                        currentStageIdx = newStageIdx
                        currentStage = stages[currentStageIdx]
                        PlaySoundFrontend(-1, 'CONFIRM_BEEP', 'HUD_MINI_GAME_SOUNDSET', true)
                        lib.notify({
                            title = L.notify_title,
                            description = string.format(L.stage_next, getStageLabel(currentStage)),
                            type = 'inform'
                        })
                    end

                    if currentStage ~= 'foam' or totalStages == 1 then
                        local ratio = progress / 100.0
                        local newDirt = startDirt - ((startDirt - program.targetDirt) * ratio)
                        SetVehicleDirtLevel(activeVehicle, math.max(0.0, newDirt))
                    end

                    if progress >= 100.0 then
                        SetVehicleDirtLevel(activeVehicle, program.targetDirt)
                        WashDecalsFromVehicle(activeVehicle, 1.0)
                        if program.repairLight then
                            SetVehicleDeformationFixed(activeVehicle)
                        end
                        PlaySoundFrontend(-1, 'MEDAL_UP', 'HUD_MINI_GAME_SOUNDSET', true)
                        cleanupWash()
                        lib.notify({
                            title = L.notify_title,
                            description = L.wash_done,
                            type = 'success'
                        })
                        break
                    end
                else
                    if splashPtfx then
                        StopParticleFxLooped(splashPtfx, false)
                        splashPtfx = nil
                    end
                end
            else
                stopParticles()
            end

            local pct = math.floor(progress)
            if pct ~= lastPercent or isAimingAtCar ~= lastAimState or currentStageIdx ~= lastStageIdx then
                lastPercent = pct
                lastAimState = isAimingAtCar
                lastStageIdx = currentStageIdx
                SendNUIMessage({
                    action = 'updateHud',
                    percent = pct,
                    aiming = isAimingAtCar,
                    stageText = string.format(L.hud_stage, currentStageIdx, totalStages, getStageLabel(currentStage)),
                    stageType = currentStage
                })
            end
        end
    end)
end

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    activeVehicle = nil
    activeStation = nil
    cb('ok')
end)

RegisterNUICallback('selectProgram', function(data, cb)
    SetNuiFocus(false, false)
    local programId = data.programId
    local account = data.account or Config.DefaultAccount

    local selected = nil
    for _, prog in ipairs(Config.Programs) do
        if prog.id == programId then
            selected = prog
            break
        end
    end

    if not selected then
        cb('error')
        return
    end

    local success = lib.callback.await('sc_carwash:purchaseProgram', false, programId, account)
    if not success then
        PlaySoundFrontend(-1, 'ERROR', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
        lib.notify({
            title = L.notify_title,
            description = L.no_money,
            type = 'error'
        })
        activeVehicle = nil
        activeStation = nil
        cb('no_money')
        return
    end

    startWashing(selected)
    cb('ok')
end)

CreateThread(function()
    lib.requestModel(Config.TerminalProp)

    for i, station in ipairs(Config.Stations) do
        local c = station.coords
        local stationData = {
            coords = vec3(c.x, c.y, c.z),
            terminalObj = nil
        }

        if station.spawnProp then
            local foundGround, groundZ = GetGroundZFor_3dCoord(c.x, c.y, c.z + 2.0, false)
            local spawnZ = foundGround and groundZ or c.z

            local obj = CreateObject(Config.TerminalProp, c.x, c.y, spawnZ, false, false, false)
            SetEntityHeading(obj, c.w)
            PlaceObjectOnGroundProperly(obj)

            local finalPos = GetEntityCoords(obj)
            SetEntityCoords(obj, finalPos.x, finalPos.y, finalPos.z - 0.02, false, false, false, false)
            FreezeEntityPosition(obj, true)
            SetEntityInvincible(obj, true)
            spawnedProps[#spawnedProps + 1] = obj
            stationData.terminalObj = obj
        end

        if stationData.terminalObj and DoesEntityExist(stationData.terminalObj) then
            exports.ox_target:addLocalEntity(stationData.terminalObj, {
                {
                    name = 'sc_carwash_' .. i,
                    icon = 'fa-solid fa-soap',
                    label = L.target_label,
                    distance = 2.5,
                    onSelect = function()
                        openWashMenu(stationData)
                    end
                }
            })
        else
            exports.ox_target:addSphereZone({
                coords = vec3(c.x, c.y, c.z + 1.0),
                radius = 1.4,
                options = {
                    {
                        name = 'sc_carwash_zone_' .. i,
                        icon = 'fa-solid fa-soap',
                        label = L.target_label,
                        distance = 2.5,
                        onSelect = function()
                            openWashMenu(stationData)
                        end
                    }
                }
            })
        end

        if station.blip then
            local blip = AddBlipForCoord(c.x, c.y, c.z)
            SetBlipSprite(blip, 100)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.75)
            SetBlipColour(blip, 3)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(L.blip_name)
            EndTextCommandSetBlipName(blip)
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    cleanupWash()
    for _, obj in ipairs(spawnedProps) do
        if DoesEntityExist(obj) then
            DeleteEntity(obj)
        end
    end
end)