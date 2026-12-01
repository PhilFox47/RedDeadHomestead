local S=HH.Server
local P,store=S.Coop,S.Storage
local api=exports['rsg-npcdialog']
local missions={}; S.missions=missions
local function active(m,src) return m.registered and P.active(m,src) end
local function save(m) store.save(m.def,m.run) end
local function sync(m,src)
    local joined=P.member(m,src) and active(m,src) and not m.run.finished
    TriggerClientEvent(HH.event..'scene',src,m.def.id,joined and m.run.stage or -1)
end
local function mirror(m,src)
    if not P.member(m,src) then return end
    local state=P.state(m,src)
    if state=='available' then api:StartQuest(src,m.def.questId) end
    if active(m,src) then
        for i=1,m.run.stage do api:AddQuestProgress(src,m.def.questId,m.def.stages[i].objective,1) end
        if m.run.finished and P.state(m,src)=='ready' then api:CompleteQuest(src,m.def.questId) end
    end
end
local function broadcast(m,message)
    for _,s in ipairs(P.online(m)) do mirror(m,s); sync(m,s); if message then P.notify(m,s,message) end end
end
local function guarded(m,fn)
    if m.lock then return false end
    m.lock=true; local ok,err=pcall(fn); m.lock=false
    if not ok then HH.log('Mission error: '..tostring(err)) end
    return ok
end
local function formParty(m)
    if m.run then return end
    local ids=P.group(); if #ids==0 then return end
    for _,v in ipairs(GetPlayers()) do local s=tonumber(v)
        if P.contains(ids,P.cid(s)) and active(m,s) then
            m.run={members=ids,stage=0,contributions={},finished=false}; save(m); broadcast(m,m.def.startMessage); return
        end
    end
end
local function canStep(m,src,i)
    local stage=m.def.stages[i]
    return m.registered and not m.lock and m.run and not m.run.finished and m.run.stage==i-1 and P.member(m,src) and active(m,src)
        and P.near(src,stage.at,stage.radius or 6.0,stage.planar)
        and (stage.participation~='together' or P.together(m,src,stage.at))
        and (stage.participation~='all' or not m.run.contributions[P.cid(src)])
end
local function step(m,src,i)
    if not canStep(m,src,i) then P.notify(m,src,'This objective is not available yet.','error'); return false end
    return guarded(m,function()
        local stage=m.def.stages[i]
        if stage.participation=='all' then
            m.run.contributions[P.cid(src)]=true
            for _,id in ipairs(m.run.members) do if not m.run.contributions[id] then save(m); P.notify(m,src,'Your contribution is saved. Your partner can complete theirs later.'); return end end
        end
        m.run.stage=i; m.run.contributions={}; save(m); broadcast(m,stage.message)
    end)
end
local function finishOther(m,src)
    if not m.registered or not m.run or m.run.finished or m.run.stage~=#m.def.stages or not P.member(m,src) or P.state(m,src)~='completed' then return end
    -- Called after the original RSG payout; persist completion before mirroring.
    guarded(m,function() m.run.finished=true; save(m); broadcast(m,'Your posse completed the mission.') end)
end
local function register(m)
    m.registered=false
    local d=m.def; local prefix=d.prefix
    assert(api:RegisterCondition(prefix..'_join',function(src) return m.registered and P.eligible(src) and not m.run, 'Ask the server owner to configure your posse.' end))
    assert(api:RegisterCondition(prefix..'_finish',function(src) return m.registered and not m.lock and m.run and not m.run.finished and m.run.stage==#d.stages and P.member(m,src) and P.near(src,d.finish,6.0),'Return to the quest giver.' end))
    assert(api:RegisterAction(prefix..'_finish_other',function(src) finishOther(m,src) end))
    for i,stage in ipairs(d.stages) do
        if stage.kind=='dialogue' then
            assert(api:RegisterCondition(prefix..'_stage_'..i,function(src) return canStep(m,src,i),'This objective is not available yet.' end))
            assert(api:RegisterCondition(prefix..'_visible_'..i,function(src) return m.registered and P.member(m,src) and not m.run.finished and m.run.stage>=i-1 and active(m,src) end))
            assert(api:RegisterAction(prefix..'_advance_'..i,function(src) step(m,src,i) end))
        end
    end
    local ok,err=api:RegisterQuest(m.quest); assert(ok,err)
    for _,npc in ipairs(m.npcs) do ok,err=api:RegisterNPC(npc); assert(ok,err) end
    m.registered=true; HH.log('Registered '..d.title..' ['..d.questId..'] (engine '..HH.version..')')
end
function S.AddMission(def,quest,npcs)
    HH.validate(def); assert(not missions[def.id],'duplicate mission')
    assert(quest.id==def.questId and quest.autoComplete==false and quest.repeatable==false and quest.ordered==true,'incompatible quest')
    assert(#quest.objectives==#def.stages,'objective count mismatch')
    for i,o in ipairs(quest.objectives) do assert(o.type=='custom' and o.count==1 and o.id==def.stages[i].objective,'objective mismatch') end
    missions[def.id]={def=def,quest=quest,npcs=npcs,run=store.load(def),registered=false,lock=false}
end
AddEventHandler('onResourceStart',function(name)
    if name~=HH.resource and name~='rsg-npcdialog' then return end
    SetTimeout(700,function()
        if GetResourceState('rsg-npcdialog')~='started' then return end
        for _,m in pairs(missions) do if not m.registered then local ok,err=pcall(register,m); if not ok then HH.log('Registration failed: '..tostring(err)) end end end
    end)
end)
AddEventHandler('onResourceStop',function(name) if name=='rsg-npcdialog' then for _,m in pairs(missions) do m.registered=false; TriggerClientEvent(HH.event..'scene',-1,m.def.id,-1) end end end)
AddEventHandler('rsg-npcdialog:server:questCompleted',function(src,id)
    for _,m in pairs(missions) do if m.def.questId==id then finishOther(m,src) end end
end)
RegisterNetEvent(HH.event..'inspect',function(id,index)
    local src=source; if type(id)~='string' or type(index)~='number' then return end
    local m=missions[id]; local stage=m and m.def.stages[index]
    if stage and stage.kind=='investigate' then step(m,src,index) end
end)
CreateThread(function()
    while true do
        Wait(2000)
        for _,m in pairs(missions) do
            if m.registered and not m.lock then guarded(m,function()
                formParty(m)
                if S.Encounters then
                    S.Encounters.tick(m,function(i)
                        if m.run and not m.run.finished and m.run.stage==i-1 then
                            m.run.stage=i; m.run.contributions={}; save(m); broadcast(m,m.def.stages[i].message)
                        end
                    end)
                end
                if m.run and not m.run.finished and m.run.stage==#m.def.stages then
                    for _,s in ipairs(P.online(m)) do if P.state(m,s)=='completed' then m.run.finished=true; save(m); break end end
                end
                for _,v in ipairs(GetPlayers()) do local s=tonumber(v); if P.player(s) then mirror(m,s); sync(m,s) end end
            end) end
        end
    end
end)
function S.Status(src,id)
    local m=missions[id]; if not m then return end
    if src==0 then print(json.encode(m.run)); return end
    if m.registered then P.notify(m,src,('Journal: %s | Party: %s | Stage: %s'):format(tostring(P.state(m,src)),P.member(m,src) and 'joined' or 'not joined',P.member(m,src) and tostring(m.run.stage) or '-')) end
end
