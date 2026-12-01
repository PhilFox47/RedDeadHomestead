local S=HH.Server
local P,store,O=S.Coop,S.Storage,HH.Objectives
local api=exports['rsg-npcdialog']
local missions={}; S.missions=missions
local function active(m,src) return m.registered and P.active(m,src) end
local function save(m) store.save(m.def,m.run) end
local function sync(m,src)
    local joined=P.member(m,src) and active(m,src) and not m.run.finished
    local value=joined and m.run.stage or -1
    if joined and m.def.graph then value={progress=m.run.progress} end
    TriggerClientEvent(HH.event..'scene',src,m.def.id,value)
end
local function mirror(m,src)
    if not P.member(m,src) then return end
    local state=P.state(m,src)
    if state=='available' then api:StartQuest(src,m.def.questId) end
    if active(m,src) then
        for i,s in ipairs(m.def.stages) do
            local count=O.count(m.def,m.run,i)
            if s.required~=false and count>0 and (not m.def.graph or O.done(m.def,m.run,i)) then api:AddQuestProgress(src,m.def.questId,s.objective,count) end
        end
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
            m.run={members=ids,stage=0,contributions={},finished=false}; O.init(m.def,m.run); save(m); broadcast(m,m.def.startMessage); return
        end
    end
end
local function canStep(m,src,i)
    local stage=m.def.stages[i]
    return m.registered and not m.lock and m.run and not m.run.finished and O.open(m.def,m.run,i) and P.member(m,src) and active(m,src)
        and P.near(src,stage.at,stage.radius or 6.0,stage.planar)
        and (stage.participation~='together' or P.together(m,src,stage.at))
        and (stage.participation~='all' or not O.contributions(m.def,m.run,i)[P.cid(src)])
end
local function applyStep(m,src,i)
        local stage=m.def.stages[i]
        if stage.participation=='all' then
            local contributions=O.contributions(m.def,m.run,i); contributions[P.cid(src)]=true
            for _,id in ipairs(m.run.members) do if not contributions[id] then save(m); P.notify(m,src,'Your contribution is saved. Your partner can complete theirs later.'); return end end
        end
        O.set(m.def,m.run,i,O.total(stage)); save(m); broadcast(m,stage.message)
end
local function step(m,src,i)
    if not canStep(m,src,i) then P.notify(m,src,'This objective is not available yet.','error'); return false end
    return guarded(m,function() applyStep(m,src,i) end)
end
function S.RecordKill(m,i,slot)
    if m.lock or not O.open(m.def,m.run,i) then return false end
    return guarded(m,function()
        if O.kill(m.def,m.run,i,slot) then
            save(m); local s=m.def.stages[i]
            broadcast(m,('%s (%d/%d)'):format(s.label,O.count(m.def,m.run,i),O.total(s)))
        end
    end)
end
local function finishOther(m,src)
    if not m.registered or not m.run or m.run.finished or not O.ready(m.def,m.run) or not P.member(m,src) or P.state(m,src)~='completed' then return end
    -- Called after the original RSG payout; persist completion before mirroring.
    m.run.finished=true; save(m)
    if not m.lock then guarded(m,function() broadcast(m,'Your posse completed the mission.') end) end
end
local function register(m)
    m.registered=false
    local d=m.def; local prefix=d.prefix
    assert(api:RegisterCondition(prefix..'_join',function(src) return m.registered and P.eligible(src) and not m.run, 'Ask the server owner to configure your posse.' end))
    assert(api:RegisterCondition(prefix..'_finish',function(src) return m.registered and not m.lock and m.run and not m.run.finished and O.ready(d,m.run) and P.member(m,src) and P.near(src,d.finish,6.0),'Return to the quest giver.' end))
    assert(api:RegisterAction(prefix..'_finish_other',function(src) finishOther(m,src) end))
    for i,stage in ipairs(d.stages) do
        if d.graph and stage.kind=='encounter' then
            for _,band in ipairs({{name='zero',min=0,max=0},{name='partial',min=1,max=O.total(stage)-1},{name='full',min=O.total(stage),max=O.total(stage)}}) do
                assert(api:RegisterCondition(prefix..'_'..stage.objective..'_'..band.name,function(src)
                    if not m.registered or not P.member(m,src) or not m.run.finished then return false end
                    local n=O.count(d,m.run,i); return n>=band.min and n<=band.max
                end))
            end
        end
        if stage.kind=='dialogue' then
            assert(api:RegisterCondition(prefix..'_stage_'..i,function(src) return canStep(m,src,i),'This objective is not available yet.' end))
            assert(api:RegisterCondition(prefix..'_visible_'..i,function(src) return m.registered and P.member(m,src) and not m.run.finished and O.unlocked(d,m.run,i) and active(m,src) end))
            assert(api:RegisterAction(prefix..'_advance_'..i,function(src) step(m,src,i) end))
        end
    end
    local ok,err=api:RegisterQuest(m.quest); assert(ok,err)
    for _,npc in ipairs(m.npcs) do ok,err=api:RegisterNPC(npc); assert(ok,err) end
    m.registered=true; HH.log('Registered '..d.title..' ['..d.questId..'] (engine '..HH.version..')')
end
function S.AddMission(def,quest,npcs)
    HH.validate(def); assert(not missions[def.id],'duplicate mission')
    assert(quest.id==def.questId and quest.autoComplete==false and quest.repeatable==false and quest.ordered==(not def.graph or def.journalOrdered==true),'incompatible quest')
    local expected={}
    for _,s in ipairs(def.stages) do if s.required~=false then expected[#expected+1]=s end end
    assert(#quest.objectives==#expected,'objective count mismatch')
    for i,o in ipairs(quest.objectives) do assert(o.type=='custom' and o.count==(def.graph and O.total(expected[i]) or 1) and o.id==expected[i].objective,'objective mismatch') end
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
                if m.def.graph and m.run and not m.run.finished then
                    for i,s in ipairs(m.def.stages) do
                        if s.kind=='discover' and O.open(m.def,m.run,i) then
                            for _,src in ipairs(P.online(m)) do
                                if active(m,src) and P.near(src,s.at,s.radius,s.planar)
                                    and (s.participation~='together' or P.together(m,src,s.at))
                                    and (s.participation~='all' or not O.contributions(m.def,m.run,i)[P.cid(src)]) then applyStep(m,src,i) end
                                if not O.open(m.def,m.run,i) then break end
                            end
                        end
                    end
                end
                if S.Encounters then
                    S.Encounters.tick(m,function(i)
                        if O.open(m.def,m.run,i) then
                            O.set(m.def,m.run,i,m.def.graph and O.total(m.def.stages[i]) or 1); save(m); broadcast(m,m.def.stages[i].message)
                        end
                    end)
                end
                if m.run and not m.run.finished and O.ready(m.def,m.run) then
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
    if m.registered and m.def.graph and P.member(m,src) then
        local parts={}; for i,s in ipairs(m.def.stages) do parts[#parts+1]=('%s %d/%d%s'):format(s.label,O.count(m.def,m.run,i),O.total(s),s.required==false and ' (optional)' or '') end
        P.notify(m,src,table.concat(parts,' | ')); return
    end
    if m.registered then P.notify(m,src,('Journal: %s | Party: %s | Stage: %s'):format(tostring(P.state(m,src)),P.member(m,src) and 'joined' or 'not joined',P.member(m,src) and tostring(m.run.stage) or '-')) end
end
