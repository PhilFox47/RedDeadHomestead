local dir='./'
local rsg=assert(arg and arg[1], 'Usage: lua tests/encounters.lua <rsg-npcdialog directory>')..'/'
function vector3(x,y,z) return {x=x,y=y,z=z} end
function vector4(x,y,z,w) return {x=x,y=y,z=z,w=w} end
function GetCurrentResourceName() return 'homestead-strawberry' end
World={Weathers={}}
dofile(rsg..'shared/config.lua'); dofile(rsg..'server/validate.lua')
dofile(dir..'homestead-engine/shared/bootstrap.lua'); dofile(dir..'homestead-strawberry/config.lua'); dofile(dir..'homestead-strawberry/quests/a_late_wagon.lua'); dofile(dir..'homestead-strawberry/quests/a_missing_payroll.lua')
local definitions={}; HH.Server.AddMission=function(def,q,npcs)
    HH.validate(def); local cleaned,err=Validate.Quest(q); assert(cleaned,err)
    for _,npc in ipairs(npcs) do local n,err=Validate.NPC(npc); assert(n,err) end
    definitions[def.id]={def=def,quest=q,npcs=npcs}
end
function RegisterCommand() end
dofile(dir..'homestead-strawberry/server.lua')
assert(definitions.late_wagon and definitions.missing_payroll)
print('RSG validator: both quests and both NPCs passed')
local m=definitions.missing_payroll
local players={1,2}; local pos={[1]=m.def.stages[1].at,[2]={x=0,y=0,z=0}}
local entities,events,handlers={}, {},{}
HH.Server.Coop={online=function() return players end,near=function(src,a,r) local b=pos[src]; return b and ((b.x-a.x)^2+(b.y-a.y)^2)^.5<=r end,active=function() return true end,member=function(_,s) return s==1 or s==2 end,player=function(s) return pos[s] end}
HH.Server.missions={[m.def.id]=m}; m.run={stage=0,members={'a','b'},finished=false};m.registered=true
function RegisterNetEvent(name,fn) handlers[name]=fn end
function AddEventHandler() end
function TriggerClientEvent(name,src,...) events[#events+1]={name=name,src=src,args={...}} end
function GetPlayerRoutingBucket() return 0 end
function GetEntityRoutingBucket() return 0 end
function GetEntityType() return 1 end
function GetEntityModel(e) return entities[e].model end
function NetworkGetEntityOwner() return 1 end
function GetEntityCoords(e) return entities[e].at end
function NetworkGetEntityFromNetworkId(id) return entities[id] and id or 0 end
function DoesEntityExist(id) return entities[id]~=nil end
function GetEntityHealth(id) return entities[id].health end
function GetPlayers() return {'1','2'} end
function GetPlayerPed(s) return s+100 end
function Entity(e) return {state=entities[e].state} end
function joaat(s) return s end
function DeleteEntity(e) entities[e]=nil end
local stage=m.def.stages[1]
dofile(dir..'homestead-engine/server/encounters.lua')
local E=HH.Server.Encounters; local advances=0; local function advance(i) advances=advances+1;m.run.stage=i end
E.tick(m,advance); assert(m.encounter.host==1 and #events==1)
E.tick(m,advance); assert(#events==1,'no second spawn')
local ids={11,12,13}
for i,id in ipairs(ids) do local state={}; function state:set(k,v) self[k]=v end; entities[id]={model=stage.enemies[i].model,at=stage.enemies[i].at,health=0,state=state} end
source=2; handlers[HH.event..'encounterRegister'](m.def.id,1,m.encounter.token,ids); assert(not m.encounter.registered)
source=1; handlers[HH.event..'encounterRegister'](m.def.id,1,m.encounter.token,ids); assert(m.encounter.registered and #m.encounter.slots==3)
E.tick(m,advance); assert(advances==0,'zero server health is not death')
local report=handlers[HH.event..'encounterDeath']; local token=m.encounter.token
source=2; report(m.def.id,token,11); assert(not m.encounter.slots[1].dead,'non-owner rejected')
source=1; report(m.def.id,token+1,11); report(m.def.id,token,99); assert(not m.encounter.slots[1].dead,'invalid token and id rejected')
report(m.def.id,token,11); report(m.def.id,token,11); E.tick(m,advance); assert(advances==0 and m.encounter.slots[1].dead and not m.encounter.slots[2].dead)
report(m.def.id,token,12); E.tick(m,advance); assert(advances==0)
report(m.def.id,token,13); E.tick(m,advance); assert(advances==1 and m.run.stage==1)
E.tick(m,advance); assert(advances==1 and entities[11],'corpses linger')
pos[1]={x=0,y=0,z=0}; E.tick(m,advance); assert(not m.encounter and not entities[11] and not entities[12] and not entities[13]); E.tick(m,advance); assert(advances==1 and not m.encounter)
print('Encounter mock: single spawn, non-host rejected, owner-confirmed death validation, zero server health ignored, no premature advance, one completion, linger and cleanup passed')
-- Confirm search radius uses displaced centre, no exact objective point.
local markers={}; HH.Client={}; function BlipAddForRadius(style,x,y,z,r) markers[#markers+1]={x=x,y=y,z=z,r=r}; return 1 end
function BlipAddForCoords() error('exact target marker should not be created for search') end
function DoesBlipExist() return true end
function RemoveBlip() end
function CreateVarString(_,_,s) return s end
Citizen={InvokeNative=function() end}
dofile(dir..'homestead-engine/client/markers.lua'); local cm={def=m.def,stage=0}; HH.Client.Markers.update(cm); cm.stage=1; HH.Client.Markers.update(cm)
assert(#markers==2 and markers[1].x~=stage.at.x and markers[2].x==markers[1].x)
assert(((markers[1].x-stage.at.x)^2+(markers[1].y-stage.at.y)^2)^.5<markers[1].r)
print('Marker mock: displaced search circle in both stages, no point marker passed')
