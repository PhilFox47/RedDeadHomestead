local RSG = exports['rsg-core']:GetCoreObject()
local api = exports['rsg-npcdialog']
local P = {}; HH.Server.Coop = P
function P.player(src) return RSG.Functions.GetPlayer(tonumber(src)) end
function P.cid(src) local p = P.player(src); return p and p.PlayerData.citizenid end
function P.state(m, src) return api:GetQuestState(src, m.def.questId) end
function P.active(m, src) local s=P.state(m,src); return s=='active' or s=='ready' end
function P.near(src, at, radius, planar)
    local p, ped = P.player(src), GetPlayerPed(src)
    if not p or not ped or ped==0 then return false end
    local meta=p.PlayerData.metadata or {}
    if meta.isdead or meta.inlaststand then return false end
    local ppos=GetEntityCoords(ped)
    if planar then return ((ppos.x-at.x)^2+(ppos.y-at.y)^2)^0.5<=radius and math.abs(ppos.z-at.z)<=60 end
    return #(ppos-vector3(at.x,at.y,at.z)) <= radius
end
function P.group() return exports['homestead-engine']:GetPosseMembers() end
function P.contains(ids,id) for _,v in ipairs(ids or {}) do if v==id then return true end end return false end
function P.member(m,src) return m.run and P.contains(m.run.members,P.cid(src)) or false end
function P.eligible(src) return P.contains(P.group(),P.cid(src)) end
function P.online(m)
    local out={}; for _,v in ipairs(GetPlayers()) do local s=tonumber(v); if P.member(m,s) then out[#out+1]=s end end; return out
end
function P.together(m,src,at)
    local members=P.online(m); if #members~=#m.run.members then return false end
    for _,s in ipairs(members) do if GetPlayerRoutingBucket(s)~=GetPlayerRoutingBucket(src) or not P.near(s,at,m.def.partnerRadius) or not P.active(m,s) then return false end end
    return true
end
function P.notify(m,src,text,kind)
    TriggerClientEvent('RSGCore:Client:Notify',src,{title=m.def.title,description=text,type=kind or 'inform',duration=6500})
end
