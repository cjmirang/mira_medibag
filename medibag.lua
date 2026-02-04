local ESX = exports['es_extended']:getSharedObject()

local medibagState = 'none' -- 'none', 'holding', 'placed'
local placedBag = nil
local showingTextUI = false

local allowedVehicles = {
    -- pd
    [`2vd_vscout`] = true,
    [`2vd_buffaloevx`] = true,
    [`2vd_impaler5`] = true,
    [`2vd_buffalo2`] = true,
    [`2vd_scout2`] = true,
    [`2vd_granger2`] = true,
    [`2vd_vcaracara`] = true,
    [`2vd_buffalo4`] = true,
    [`2vd_gstsemxl1`] = true,
    [`2vd_vtorrence`] = true,
    [`2vd_aleutian`] = true,
    [`2vd_vscout`] = true,
    [`2vd_avstr`] = true,
    [`2vd_bbanshee3`] = true,
    [`2vd_bdorado2`] = true,
    [`2vd_bstx2`] = true,
    [`2vd_gstter1`] = true,
    [`2vd_gstvigzx4`] = true,
    [`2vd_icoquette4`] = true,
    [`2vd_terminus`] = true,
    -- ems
    [`2vd_aleutian2`] = true,
    [`2vd_dgranger2`] = true,
    [`2vd_vcaracara2`] = true,
    [`2vd_vsandking`] = true,
    [`2vd_vscout2`] = true,
    -- fd
    [`ambulance`] = true,
}

local allowedJobs = {
    ['ambulance'] = true,
    ['police'] = true,
    ['sheriff'] = true,
    ['lsfd'] = true,
    ['sahp'] = true,
}

local function hasAllowedJob()
    local playerJob = ESX.GetPlayerData().job
    if playerJob and allowedJobs[playerJob.name] then
        return true
    end
    return false
end

exports.ox_target:addGlobalVehicle({
    {
        name = 'take_medibag',
        bones = {'boot'},
        label = 'Vzít Medibag',
        icon = 'fas fa-briefcase-medical',
        distance = 2.0,
        canInteract = function(entity)
            return hasAllowedJob() and allowedVehicles[GetEntityModel(entity)] and medibagState == 'none'
        end,
        onSelect = function(data)
            medibagState = 'holding'
            ExecuteCommand('e medbag')
            ShowTextUI()
            ESX.ShowNotification('Vzals medibag.')
        end
    },
    {
        name = 'put_medibag',
        bones = {'boot'},
        label = 'Vrátit Medibag',
        icon = 'fas fa-briefcase-medical',
        distance = 2.0,
        canInteract = function(entity)
            return hasAllowedJob() and allowedVehicles[GetEntityModel(entity)] and medibagState == 'holding'
        end,
        onSelect = function(data)
            medibagState = 'none'
            ExecuteCommand('e c')
            HideTextUI()
            ESX.ShowNotification('Vrátil jsi medibag.')
        end
    }
})

exports.ox_target:addModel(`xm_prop_x17_bag_med_01a`, {
    {
        name = 'pickup_medibag',
        label = 'Zvednout Medibag',
        icon = 'fas fa-briefcase-medical',
        distance = 2.0,
        onSelect = function(data)
            if not hasAllowedJob() then
                ESX.ShowNotification('Nemáš oprávnění používat medibag.')
                return
            end

            if medibagState == 'placed' then
                DeleteEntity(data.entity)
                placedBag = nil
                medibagState = 'holding'
                ExecuteCommand('e medbag')
                ShowTextUI()
                ESX.ShowNotification('Zvedl jsi medibag.')
            else
                ESX.ShowNotification('Již máš medikit.')
            end
        end
    }
})

function ShowTextUI()
    if not showingTextUI then
        lib.showTextUI('[E] Položit Medibag', { position = 'left-center' })
        showingTextUI = true
    end
end

function HideTextUI()
    if showingTextUI then
        lib.hideTextUI()
        showingTextUI = false
    end
end

Citizen.CreateThread(function()
    while true do
        if medibagState == 'holding' then
            Wait(0)
            if IsControlJustReleased(0, 38) then -- E
                local coords = GetEntityCoords(PlayerPedId())
                local bag = CreateObject(`xm_prop_x17_bag_med_01a`, coords.x, coords.y, coords.z - 1.0, true, true, true)
                PlaceObjectOnGroundProperly(bag)
                FreezeEntityPosition(bag, true)
                placedBag = bag

                medibagState = 'placed'
                ExecuteCommand('e c')
                HideTextUI()
                ESX.ShowNotification('Položil jsi medibag.')
            end
        else
            Wait(500)
        end
    end
end)
