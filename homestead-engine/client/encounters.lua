-- Only the server-selected client spawns. Network owners run AI; everyone observes the same peds.
local C=HH.Client
local E={}; C.Encounters=E
local missions,pending,states,assigned={},{},{},{}
function E.add(m) missions[m.def.id]=m end
local function removePending(id,p)
    if pending[id]~=p then return end
    pending[id]=nil
    for _,ped in ipairs(p.peds) do if DoesEntityExist(ped) then DeleteEntity(ped) end end
end
local function check(id,p) assert(pending[id]==p,'spawn cancelled') end
local function spawn(id,p,spec)
    check(id,p)
    local a=spec.at; local hash=joaat(spec.model)
    assert(IsModelValid(hash),'invalid enemy model '..spec.model)
    RequestModel(hash,false)
    local deadline=GetGameTimer()+8000
    while not HasModelLoaded(hash) and GetGameTimer()<deadline do Wait(20); check(id,p) end
    assert(HasModelLoaded(hash),'enemy model load timed out')
    RequestCollisionAtCoord(a.x,a.y,a.z)
    local z=a.z; local found=false; deadline=GetGameTimer()+2500
    repeat
        local hit,gz=GetGroundZFor_3dCoord(a.x,a.y,a.z+100.0,false)
        if hit and math.abs(gz-a.z)<=55 then z=gz; found=true; break end
        Wait(100); check(id,p)
    until GetGameTimer()>deadline
    assert(found,'ground not streamed at enemy spawn')
    local ped=CreatePed(hash,a.x,a.y,z,a.w or 0,true,true,false,false)
    SetModelAsNoLongerNeeded(hash)
    assert(ped and ped~=0 and DoesEntityExist(ped),'enemy creation failed')
    p.peds[#p.peds+1]=ped
    Citizen.InvokeNative(0x283978A15512B2FE,ped,true)
    SetEntityAsMissionEntity(ped,true,true)
    PlaceEntityOnGroundProperly(ped,true)
    SetPedRelationshipGroupHash(ped,joaat('REL_CRIMINALS'))
    SetPedAccuracy(ped,spec.accuracy or 20)
    GiveWeaponToPed(ped,joaat(spec.weapon),100,true,true,0,false,0.5,1.0,0,false,0.0,false)
    SetPedCombatAttributes(ped,5,true); SetPedCombatAttributes(ped,46,true); SetPedKeepTask(ped,true)
    deadline=GetGameTimer()+3000
    while not NetworkGetEntityIsNetworked(ped) and GetGameTimer()<deadline do NetworkRegisterEntityAsNetworked(ped); Wait(20); check(id,p) end
    assert(NetworkGetEntityIsNetworked(ped),'enemy not networked')
    local net=NetworkGetNetworkIdFromEntity(ped); assert(net and net>0,'missing enemy network id')
    return net
end
RegisterNetEvent(HH.event..'encounterSpawn',function(id,index,token,indices)
    local m=missions[id]; local stage=m and m.def.stages[index]
    if not stage or stage.kind~='encounter' or pending[id] then return end
    local p={token=token,peds={},ids={}}; pending[id]=p
    CreateThread(function()
        local ok,err=pcall(function()
            for i,slot in ipairs(indices or {}) do p.ids[i]=spawn(id,p,stage.enemies[slot]) end
            -- Wait for replication; retry registration until server acknowledges.
            local deadline=GetGameTimer()+12000
            repeat check(id,p); TriggerServerEvent(HH.event..'encounterRegister',id,index,token,p.ids); Wait(1000)
            until p.acked or pending[id]~=p or GetGameTimer()>deadline
            if p.acked then return end
            assert(pending[id]~=p,'enemy registration timeout')
        end)
        if not ok and pending[id]==p then HH.log('Encounter spawn: '..tostring(err)); removePending(id,p); TriggerServerEvent(HH.event..'encounterFailed',id,token) end
    end)
end)
RegisterNetEvent(HH.event..'encounterAck',function(id,token)
    local p=pending[id]; if p and p.token==token then p.acked=true; pending[id]=nil end
end)
RegisterNetEvent(HH.event..'encounterCancel',function(id,token)
    local p=pending[id]; if p and p.token==token then removePending(id,p) end
end)
RegisterNetEvent(HH.event..'encounterState',function(id,data)
    if not missions[id] then return end
    if data then data.received=GetGameTimer(); states[id]=data else states[id]=nil end
end)
CreateThread(function()
    while true do
        Wait(750)
        local live={}
        for id,data in pairs(states) do
            if GetGameTimer()-data.received>7000 then states[id]=nil else
                for _,net in ipairs(data.ids) do
                    if NetworkDoesEntityExistWithNetworkId(net) then
                        local ped=NetworkGetEntityFromNetworkId(net)
                        if ped~=0 and DoesEntityExist(ped) and NetworkHasControlOfEntity(ped) and Entity(ped).state.hhEncounter==data.tag then
                            if IsEntityDead(ped) then
                                -- Retry until the server removes this ID from the live list.
                                TriggerServerEvent(HH.event..'encounterDeath',id,data.token,net)
                            else
                                local pos=GetEntityCoords(ped); local nearest,dist=nil,math.huge
                                for _,src in ipairs(data.targets) do
                                    local player=GetPlayerFromServerId(src)
                                    if player~=-1 then
                                        local target=GetPlayerPed(player)
                                        if target~=0 and not IsEntityDead(target) then
                                            local d=#(pos-GetEntityCoords(target)); if d<dist then nearest,dist=target,d end
                                        end
                                    end
                                end
                                if nearest and (dist<=data.alertRadius or GetEntityHealth(ped)<GetEntityMaxHealth(ped) or assigned[net]) then
                                    live[net]=true
                                    if not assigned[net] or assigned[net].target~=nearest or assigned[net].ped~=ped then
                                        ClearPedTasks(ped); TaskCombatPed(ped,nearest,0,16); SetPedKeepTask(ped,true)
                                        assigned[net]={target=nearest,ped=ped}
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        for net in pairs(assigned) do if not live[net] then assigned[net]=nil end end
    end
end)
AddEventHandler('onResourceStop',function(name)
    if name~=HH.resource then return end
    for id,p in pairs(pending) do removePending(id,p) end
end)
