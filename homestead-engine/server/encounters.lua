-- Shared, single-spawn encounters. The network owner reports each actual death; the server validates and deduplicates it.
local S,P,O=HH.Server,HH.Server.Coop,HH.Objectives
local E={}; S.Encounters=E
local serial=0
local function entity(id)
    local ent=NetworkGetEntityFromNetworkId(id)
    if ent and ent~=0 and DoesEntityExist(ent) then return ent end
end
local function owned(e,slot)
    local ent=entity(slot.id)
    if ent and GetEntityModel(ent)==slot.model and Entity(ent).state.hhEncounter==e.tag then return ent end
end
local function clear(m)
    local e=m.encounter; if not e then return end
    for _,slot in ipairs(e.slots or {}) do local ent=owned(e,slot); if ent then DeleteEntity(ent) end end
    if e.host then TriggerClientEvent(HH.event..'encounterCancel',e.host,m.def.id,e.token) end
    for _,src in ipairs(P.online(m)) do TriggerClientEvent(HH.event..'encounterState',src,m.def.id,false) end
    m.encounter=nil
end
local function nearby(m,stage,radius,bucket)
    local out={}
    for _,src in ipairs(P.online(m)) do
        if (bucket==nil or GetPlayerRoutingBucket(src)==bucket) and P.near(src,stage.at,radius,true) then out[#out+1]=src end
    end
    return out
end
local function launch(m,i,src)
    serial=serial+1
    local e={index=i,token=serial,tag=HH.resource..':'..m.def.id..':'..serial,host=src,bucket=GetPlayerRoutingBucket(src),deadline=os.time()+55,slots={}}
    e.indices={}
    for slot in ipairs(m.def.stages[i].enemies) do if not m.def.graph or not O.killed(m.def,m.run,i,slot) then e.indices[#e.indices+1]=slot end end
    if #e.indices==0 then return end
    m.encounter=e
    TriggerClientEvent(HH.event..'encounterSpawn',src,m.def.id,i,e.token,e.indices)
end
RegisterNetEvent(HH.event..'encounterRegister',function(id,index,token,ids)
    local src=source; local m=type(id)=='string' and S.missions[id]; local e=m and m.encounter
    if not e or e.host~=src or e.token~=token or e.index~=index or not m.registered or not m.run or m.run.finished or not O.open(m.def,m.run,index) or not P.member(m,src) then return end
    if e.registered then TriggerClientEvent(HH.event..'encounterAck',src,id,token); return end
    local stage=m.def.stages[index]
    if type(ids)~='table' or #ids~=#e.indices or not P.near(src,stage.at,(stage.spawnRadius or 100)+20,true) or GetPlayerRoutingBucket(src)~=e.bucket then return end
    local slots,seen={},{}
    for i,net in ipairs(ids) do
        if type(net)~='number' or net%1~=0 or net<=0 or seen[net] then return end
        seen[net]=true
        local ent=entity(net); local spec=stage.enemies[e.indices[i]]
        if not ent or GetEntityType(ent)~=1 or GetEntityModel(ent)~=joaat(spec.model) or NetworkGetEntityOwner(ent)~=src or GetEntityRoutingBucket(ent)~=e.bucket then return end
        for _,p in ipairs(GetPlayers()) do if GetPlayerPed(tonumber(p))==ent then return end end
        local pos=GetEntityCoords(ent)
        if ((pos.x-spec.at.x)^2+(pos.y-spec.at.y)^2)^0.5>12 or math.abs(pos.z-spec.at.z)>60 then return end
        if Entity(ent).state.hhEncounter then return end
        slots[i]={id=net,model=joaat(spec.model),dead=false,index=e.indices[i]}
    end
    for _,slot in ipairs(slots) do Entity(entity(slot.id)).state:set('hhEncounter',e.tag,true) end
    e.slots=slots; e.registered=true; e.lastNear=os.time()
    TriggerClientEvent(HH.event..'encounterAck',src,id,token)
    HH.log(('Encounter %s registered %d enemies'):format(id,#slots))
end)
-- RedM server health can be zero before a valid health sync. It must not be used as death evidence.
RegisterNetEvent(HH.event..'encounterDeath',function(id,token,net)
    local src=source; local m=type(id)=='string' and S.missions[id]; local e=m and m.encounter
    if not e or not e.registered or e.token~=token or type(net)~='number' or not m.registered or not m.run or m.run.finished or not O.open(m.def,m.run,e.index) or not P.member(m,src) or not P.active(m,src) then return end
    if GetPlayerRoutingBucket(src)~=e.bucket or not P.near(src,m.def.stages[e.index].at,150,true) then return end
    for _,slot in ipairs(e.slots) do
        if slot.id==net then
            if slot.dead then return end
            local ent=owned(e,slot)
            if not ent or NetworkGetEntityOwner(ent)~=src or GetEntityRoutingBucket(ent)~=e.bucket then return end
            if m.def.graph and not S.RecordKill(m,e.index,slot.index) then return end
            slot.dead=true
            local count=0; for _,other in ipairs(e.slots) do if other.dead then count=count+1 end end
            HH.log(('Encounter %s: confirmed death %d/%d (net %d)'):format(id,count,#e.slots,net))
            return
        end
    end
end)
RegisterNetEvent(HH.event..'encounterFailed',function(id,token)
    local m=type(id)=='string' and S.missions[id]; local e=m and m.encounter
    if e and not e.registered and e.host==source and e.token==token then clear(m); m.encounterRetry=os.time()+10 end
end)
function E.tick(m,advance)
    if not m.run then return end
    local i=m.run.stage+1
    if m.def.graph then
        i=nil; for j,s in ipairs(m.def.stages) do if s.kind=='encounter' and O.open(m.def,m.run,j) then i=j; break end end
    end
    local stage=i and m.def.stages[i]; local e=m.encounter; local now=os.time()
    if e then
        local old=m.def.stages[e.index]
        local close=nearby(m,old,150,e.bucket)
        if #close>0 then e.lastNear=now end
        if not e.registered then
            if not O.open(m.def,m.run,e.index) or now>=e.deadline or not P.member(m,e.host) or not P.player(e.host) then HH.log('Encounter spawn expired; retrying'); clear(m); m.encounterRetry=now+5 end
            return
        end
        if not O.open(m.def,m.run,e.index) or i~=e.index then
            -- Leave bodies in the world until the party has moved away; no instant disappearance.
            for _,src in ipairs(P.online(m)) do TriggerClientEvent(HH.event..'encounterState',src,m.def.id,false) end
            if #close==0 then clear(m) end
            return
        end
        if #close==0 and now-(e.lastNear or now)>90 then clear(m); return end
        local count,missing=0,false
        local ids={}
        for _,slot in ipairs(e.slots) do
            if not slot.dead then
                local ent=owned(e,slot)
                if not ent then missing=true end
            end
            if slot.dead then count=count+1 else ids[#ids+1]=slot.id end
        end
        if missing then
            e.missingSince=e.missingSince or now
            if now-e.missingSince>10 then clear(m); m.encounterRetry=now+5; HH.log('Encounter lost a living entity; resetting attempt') end
            return
        end
        e.missingSince=nil
        if count==#e.slots then
            for _,src in ipairs(P.online(m)) do TriggerClientEvent(HH.event..'encounterState',src,m.def.id,false) end
            advance(i); return
        end
        local targets={}
        for _,src in ipairs(close) do targets[#targets+1]=src end
        for _,src in ipairs(P.online(m)) do TriggerClientEvent(HH.event..'encounterState',src,m.def.id,{ids=ids,targets=targets,tag=e.tag,token=e.token,alertRadius=old.alertRadius or 45}) end
        return
    end
    if m.run.finished or not stage or stage.kind~='encounter' or now<(m.encounterRetry or 0) then return end
    for _,src in ipairs(nearby(m,stage,stage.spawnRadius or 100)) do if P.active(m,src) then launch(m,i,src); break end end
end
AddEventHandler('onResourceStop',function(name)
    if name~=HH.resource and name~='rsg-npcdialog' then return end
    for _,m in pairs(S.missions or {}) do clear(m) end
end)
