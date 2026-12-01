local base='./'
local rsg=assert(arg and arg[1], 'Usage: lua tests/coop.lua <rsg-npcdialog directory>')..'/'
local coords_mt={__sub=function(a,b) return vector3(a.x-b.x,a.y-b.y,a.z-b.z) end,__len=function(a) return math.sqrt(a.x*a.x+a.y*a.y+a.z*a.z) end}
function vector3(x,y,z) return setmetatable({x=x,y=y,z=z},coords_mt) end
function vector4(x,y,z,w) local v=vector3(x,y,z); v.w=w; return v end
local current='homestead-engine'
local kvp,handlers,commands,threads,network,client,conditions,actions={},{},{},{},{},{},{},{}
local online={[1]=true,[2]=true,[3]=true}; local pos={}; local buckets={}; local states={}; local paid={}; local registered={}
local function copy(t) if type(t)~='table' then return t end local o={} for k,v in pairs(t) do o[k]=copy(v) end return o end
local jsonData={}; json={encode=function(v) local k=tostring(#jsonData+1); jsonData[#jsonData+1]=copy(v); return k end,decode=function(k) return copy(jsonData[tonumber(k)]) end}
function GetResourceKvpString(k) return kvp[current..k] end
function SetResourceKvp(k,v) kvp[current..k]=v end
function GetCurrentResourceName() return current end
function GetResourceState() return 'started' end
function GetPlayers() local a={} for i=1,3 do if online[i] then a[#a+1]=tostring(i) end end return a end
function GetPlayerName(s) return 'Player '..s end
function GetPlayerPed(s) return online[s] and s or 0 end
function GetEntityCoords(s) return pos[s] or vector3(10000,10000,0) end
function GetPlayerRoutingBucket(s) return buckets[s] or 0 end
function RegisterCommand(n,f) commands[n]=f end
function AddEventHandler(n,f) handlers[n]=handlers[n] or {}; table.insert(handlers[n],f) end
function TriggerEvent(n,...) for _,f in ipairs(handlers[n] or {}) do f(...) end end
function RegisterNetEvent(n,f) network[n]=f end
local scenes={}
function TriggerClientEvent(n,s,...)
    client[n]=client[n] or {}; client[n][s]={...}
    if n:sub(-6)==':scene' then local id,stage=...; scenes[s]=scenes[s] or {}; scenes[s][id]=stage end
end
function SetTimeout(_,f) f() end
function CreateThread(f) threads[#threads+1]=coroutine.create(f) end
function Wait() coroutine.yield() end
local exp={}; exports=setmetatable({}, {__call=function(_,name,fn) exp[name]=fn end})
exports['rsg-core']={GetCoreObject=function() return {Functions={GetPlayer=function(s) return online[s] and {PlayerData={citizenid='CID'..s,metadata={}}} or nil end}} end}
exports['homestead-engine']={GetPosseMembers=function() return exp.GetPosseMembers() end}
local function get(s,q) if not online[s] then return nil end return states[s..q] and states[s..q].state or 'available' end
local api={}
exports['rsg-npcdialog']=api
function api:RegisterCondition(n,f) conditions[n]=f; return true end
function api:RegisterAction(n,f) actions[n]=f; return true end
function api:RegisterQuest(q) local d,e=Validate.Quest(q); assert(d,e); registered[q.id]=d; return true end
function api:RegisterNPC(n) local d,e=Validate.NPC(n); assert(d,e); return true end
function api:GetQuestState(s,q) return get(s,q) end
function api:StartQuest(s,q) if get(s,q)~='available' then return false end; states[s..q]={state='active',progress={}}; TriggerEvent('rsg-npcdialog:server:questStarted',s,q); return true end
function api:AddQuestProgress(s,q,o,n) local a=states[s..q]; if not a or a.state~='active' then return false end; for _,obj in ipairs(registered[q].objectives) do if not a.progress[obj.id] then if obj.id==o then a.progress[o]=true; break elseif registered[q].ordered then return false end end end; for _,obj in ipairs(registered[q].objectives) do if not a.progress[obj.id] then return true end end; a.state='ready'; return true end
function api:CompleteQuest(s,q) if get(s,q)~='ready' then return false end; states[s..q].state='completed'; paid[s]=(paid[s] or 0)+1; TriggerEvent('rsg-npcdialog:server:questCompleted',s,q); return true end
dofile(rsg..'shared/config.lua'); dofile(rsg..'server/world.lua'); dofile(rsg..'server/validate.lua')
dofile(base..'homestead-engine/server/posse.lua')
commands.hhposse(9,{'1','2'}); assert(#exp.GetPosseMembers()==0)
commands.hhposse(0,{'1','2'}); assert(#exp.GetPosseMembers()==2)
commands.hhposse(0,{'3'}); assert(exp.GetPosseMembers()[1]=='CID1')
current='homestead-strawberry'
for _,p in ipairs({'homestead-engine/shared/bootstrap.lua','homestead-engine/shared/objectives.lua','homestead-strawberry/config.lua','homestead-strawberry/quests/a_late_wagon.lua','homestead-strawberry/quests/a_missing_payroll.lua','homestead-engine/server/storage.lua','homestead-engine/server/coop.lua','homestead-engine/server/runtime.lua','homestead-strawberry/server.lua'}) do dofile(base..p) end
TriggerEvent('onResourceStart',current)
local d=HHWagonMission; local q=d.questId; local m=HH.Server.missions[d.id]
local function tick() local c=threads[2]; local ok,e=coroutine.resume(c); assert(ok,e) end
local function inspect(s) source=s; network[HH.event..'inspect'](d.id,1) end
assert(conditions.hh_wagon_join(1)); assert(not conditions.hh_wagon_join(3))
assert(api:StartQuest(1,q)); tick(); tick(); assert(get(2,q)=='active' and get(3,q)=='available' and m.run.stage==0)
assert(scenes[2][d.id]==0)
-- two players far apart, outsider and distant actor rejected
pos[1]=d.stages[1].at; pos[3]=pos[1]; inspect(3); inspect(2); assert(m.run.stage==0)
inspect(1); assert(m.run.stage==1 and states['2'..q].progress.inspect)
-- partner logs out, first player finishes entirely alone
online[2]=false; pos[1]=d.stages[2].at; assert(conditions.hh_wagon_stage_2(1)); actions.hh_wagon_advance_2(1); assert(m.run.stage==2 and get(1,q)=='ready')
pos[1]=d.finish; assert(conditions.hh_wagon_finish(1)); assert(api:CompleteQuest(1,q)); assert(m.run.finished and paid[1]==1 and not paid[2]); actions.hh_wagon_finish_other(1)
-- later reconnect -> grant exactly once, no need to go to Amos
online[2]=true; tick(); tick(); assert(paid[2]==1 and get(2,q)=='completed'); assert(paid[1]==1)
local saved=HH.Server.Storage.load(d); assert(saved.finished and saved.stage==2)
-- new mission mock for all/together (use same validated definition with unique keys)
local d2=copy(d); d2.id='test_modes'; d2.key='test_modes'; d2.questId='test_modes'; d2.prefix='test_modes'; d2.stages[1].participation='all'; d2.stages[2].participation='together'
local q2=copy(m.quest); q2.id=d2.questId; HH.Server.AddMission(d2,q2,{}); TriggerEvent('onResourceStart',current)
local m2=HH.Server.missions[d2.id]; assert(api:StartQuest(1,q2.id)); tick(); assert(get(2,q2.id)=='active')
local function ins(s) source=s; network[HH.event..'inspect'](d2.id,1) end
pos[1]=d2.stages[1].at; ins(1); ins(1); assert(m2.run.stage==0 and m2.run.contributions.CID1)
pos[2]=d2.stages[1].at; ins(2); assert(m2.run.stage==1)
pos[1]=d2.stages[2].at; pos[2]=vector3(9999,9999,0); assert(not conditions.test_modes_stage_2(1)); pos[2]=pos[1]; buckets[2]=1; assert(not conditions.test_modes_stage_2(1)); buckets[2]=0; assert(conditions.test_modes_stage_2(1)); actions.test_modes_advance_2(1); assert(m2.run.stage==2)
print('PASS: enrollment, RSG validator, shared acceptance, independent actions, outsider rejection, offline payout, repeated sync, all/together, saved state')
-- Separate mission: partner absent even at acceptance, late login, hand-in at distance.
local d3=copy(d); d3.id='offline_start'; d3.key='offline_start'; d3.questId='offline_start'; d3.prefix='offline_start'
local q3=copy(m.quest); q3.id=d3.questId; HH.Server.AddMission(d3,q3,{}); TriggerEvent('onResourceStart',current)
local m3=HH.Server.missions[d3.id]; online[2]=false; assert(api:StartQuest(1,q3.id)); tick(); assert(m3.run.stage==0 and get(2,q3.id)==nil)
pos[1]=d3.stages[1].at; source=1; network[HH.event..'inspect'](d3.id,1); assert(m3.run.stage==1)
online[2]=true; pos[2]=vector3(9999,9999,0); tick(); assert(get(2,q3.id)=='active' and states['2'..q3.id].progress.inspect)
pos[1]=d3.stages[2].at; actions.offline_start_advance_2(1); pos[1]=d3.finish; assert(conditions.offline_start_finish(1)); assert(api:CompleteQuest(1,q3.id)); assert(get(2,q3.id)=='completed' and paid[1]==2 and paid[2]==2); tick(); assert(paid[2]==2)
local c=threads[1]; assert(coroutine.resume(c)); assert(coroutine.resume(c)); assert(client['homestead-engine:posseMarker'][1][1].name=='Player 2'); assert(not client['homestead-engine:posseMarker'][3]); online[2]=false; assert(coroutine.resume(c)); assert(client['homestead-engine:posseMarker'][1][1]==nil)
print('PASS: offline from start, late join, online distant payout, map marker distribution and disconnect')
-- The redesigned payroll is completable even if the encounter never registers.
local O=HH.Objectives; local pay=HHPayrollMission; local pm=HH.Server.missions[pay.id]; local pq=pay.questId
online[2]=true; pos[1]=pay.start; pos[2]=vector3(9999,9999,0)
assert(conditions.hh_payroll_join(1)); assert(api:StartQuest(1,pq)); tick(); assert(get(2,pq)=='active')
assert(#pm.quest.objectives==2 and pm.quest.objectives[1].id=='find_camp' and pm.quest.objectives[2].id=='recover_ledger')
assert(not O.open(pay,pm.run,2) and not O.open(pay,pm.run,3))
source=2; network[HH.event..'inspect'](pay.id,3); assert(not O.done(pay,pm.run,3))
pos[1]=pay.stages[1].at; tick(); assert(O.done(pay,pm.run,1) and O.open(pay,pm.run,2) and O.open(pay,pm.run,3))
assert(states['1'..pq].progress.find_camp and states['2'..pq].progress.find_camp and not states['1'..pq].progress.defeat_bandits)
-- Outsider at crate cannot progress; partner can, independently of the first player.
pos[3]=pay.stages[3].at; source=3; network[HH.event..'inspect'](pay.id,3); assert(not O.done(pay,pm.run,3))
pos[1]=pay.finish; pos[2]=pay.stages[3].at; source=2; network[HH.event..'inspect'](pay.id,3)
assert(O.ready(pay,pm.run) and O.open(pay,pm.run,2) and get(1,pq)=='ready' and get(2,pq)=='ready')
-- No kills and no spawned enemies: still pays both, including offline partner.
online[2]=false; assert(conditions.hh_payroll_finish(1)); assert(api:CompleteQuest(1,pq)); assert(pm.run.finished)
assert(conditions.hh_payroll_defeat_bandits_zero(1) and not conditions.hh_payroll_defeat_bandits_full(1))
assert(not HH.Server.RecordKill(pm,2,1)); assert(O.count(pay,pm.run,2)==0)
local before=paid[2]; online[2]=true; tick(); tick(); assert(paid[2]==before+1 and get(2,pq)=='completed')
assert(conditions.hh_payroll_defeat_bandits_zero(2))
-- Fresh graph fixtures for partial and full combat; same data model and RSG validation.
for _,killCount in ipairs({1,3}) do
    local gd=copy(pay); gd.id='graph_'..killCount; gd.key=gd.id; gd.questId=gd.id; gd.prefix=gd.id
    local gq=copy(pm.quest); gq.id=gd.questId; HH.Server.AddMission(gd,gq,{}); TriggerEvent('onResourceStart',current)
    local gm=HH.Server.missions[gd.id]; pos[1]=gd.start; pos[2]=vector3(9999,9999,0)
    assert(api:StartQuest(1,gq.id)); tick(); pos[1]=gd.stages[1].at; tick()
    assert(O.open(gd,gm.run,2)); assert(HH.Server.RecordKill(gm,2,1)); assert(O.count(gd,gm.run,2)==1)
    HH.Server.RecordKill(gm,2,1); assert(O.count(gd,gm.run,2)==1)
    pos[2]=gd.stages[3].at; source=2; network[HH.event..'inspect'](gd.id,3); assert(O.ready(gd,gm.run))
    for slot=2,killCount do assert(HH.Server.RecordKill(gm,2,slot)) end
    local loaded=HH.Server.Storage.load(gd); assert(O.count(gd,loaded,2)==killCount and O.killed(gd,loaded,2,1))
    pos[1]=gd.finish; assert(api:CompleteQuest(1,gq.id)); assert(gm.run.finished and O.count(gd,gm.run,2)==killCount)
    assert(conditions[gd.prefix..'_defeat_bandits_'..(killCount==3 and 'full' or 'partial')](1))
end
local bad=copy(pay); bad.stages[1].after={'recover_ledger'}; assert(not pcall(HH.validate,bad),'cycle must fail')
bad=copy(pay); bad.stages[3].after={'missing'}; assert(not pcall(HH.validate,bad),'unknown dependency must fail')
bad=copy(pay); bad.stages[3].after={'defeat_bandits'}; assert(not pcall(HH.validate,bad),'required cannot depend on optional')
print('PASS: graph discovery, parallel objectives, zero/partial/full outcomes, outsider rejection, persistence, offline reward, dependency validation')
