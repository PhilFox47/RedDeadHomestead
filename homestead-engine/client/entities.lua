local E={}; HH.Client.Entities=E
function E.clear(p)
    if p.object and DoesEntityExist(p.object) then
        pcall(function() exports['rsg-target']:removeLocalEntity(p.object,p.target) end)
        DeleteEntity(p.object)
    end
    p.object=nil
end
function E.create(m,p,index)
    if p.spawning or p.failed or p.object then return end
    p.spawning=true
    local hash=joaat(p.def.model)
    local ok,err=pcall(function()
        assert(IsModelValid(hash),'invalid prop model '..p.def.model)
        RequestModel(hash,false)
        local deadline=GetGameTimer()+8000
        while not HasModelLoaded(hash) and GetGameTimer()<deadline do Wait(20) end
        assert(HasModelLoaded(hash),'prop model load timed out')
        if not HH.Client.Cleanup.wanted(m,p,index) then return end
        local a=p.def.at
        local z=a.z
        if p.def.snapGround then
            RequestCollisionAtCoord(a.x,a.y,a.z)
            local untilAt=GetGameTimer()+2500
            repeat
                local ok,gz=GetGroundZFor_3dCoord(a.x,a.y,a.z+100.0,false)
                if ok and math.abs(gz-a.z)<=55 then z=gz; break end
                Wait(100)
            until GetGameTimer()>untilAt
        end
        if not HH.Client.Cleanup.wanted(m,p,index) then return end
        p.object=CreateObject(hash,a.x,a.y,z,false,false,false,false,false)
        assert(p.object and DoesEntityExist(p.object),'prop not created')
        SetEntityAsMissionEntity(p.object,true,true); SetEntityHeading(p.object,a.w or 0)
        if p.def.ground~=false then PlaceObjectOnGroundProperly(p.object,true) end
        FreezeEntityPosition(p.object,true)
        if p.def.decorative then return end
        exports['rsg-target']:addLocalEntity(p.object,{{name=p.target,icon='fa-solid fa-magnifying-glass',label=p.def.interaction or 'Investigate',distance=4.0,
            canInteract=function() return m.stage>=0 and HH.Objectives.open(m.def,m,index) end,
            onSelect=function() TriggerServerEvent(HH.event..'inspect',m.def.id,index) end}})
    end)
    SetModelAsNoLongerNeeded(hash); p.spawning=false
    if not ok then p.failed=true; p.retryAt=GetGameTimer()+10000; E.clear(p); HH.log('Prop spawn: '..tostring(err)); if m.def.stages[index].fallback and not p.warned then p.warned=true; TriggerEvent('RSGCore:Client:Notify',{title=m.def.title,description='If the quest object is missing, stand near its location and use /hhrecover.',type='inform',duration=7000}) end end
end
