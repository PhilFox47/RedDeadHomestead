-- One persistent household per private server. Console-only enrollment.
local RSG=exports['rsg-core']:GetCoreObject()
local key='homestead_posse_v1'
local members={}
local raw=GetResourceKvpString(key)
if raw then
    local ok,v=pcall(json.decode,raw)
    assert(ok and type(v)=='table' and (#v==1 or #v==2) and type(v[1])=='string' and (#v==1 or (type(v[2])=='string' and v[2]~=v[1])), 'Invalid posse storage')
    members=v
end
local function cid(src) local p=RSG.Functions.GetPlayer(tonumber(src)); return p and p.PlayerData.citizenid end
exports('GetPosseMembers',function() local out={}; for i,v in ipairs(members) do out[i]=v end; return out end)
RegisterCommand('hhposse',function(src,args)
    if src~=0 then return end
    if #args==0 then
        print('[homestead-engine] Posse: '..json.encode(members))
        for _,id in ipairs(GetPlayers()) do print(('ID %s | %s | %s'):format(id,GetPlayerName(id),tostring(cid(id)))) end
        return
    end
    if #members>0 then print('[homestead-engine] Posse already configured; membership is fixed for this release.'); return end
    if #args>2 then print('Usage: hhposse ID1 [ID2]'); return end
    local new={}; for _,id in ipairs(args) do local c=cid(id); if not c or c==new[1] then print('Use distinct online character IDs.'); return end; new[#new+1]=c end
    SetResourceKvp(key,json.encode(new)); members=new
    print('[homestead-engine] Posse saved: '..json.encode(members))
end,true)
CreateThread(function()
    while true do
        Wait(2000)
        local online={}
        for _,v in ipairs(GetPlayers()) do local s=tonumber(v); local c=cid(s); if c and (c==members[1] or c==members[2]) then online[#online+1]=s end end
        for _,s in ipairs(online) do
            local other=nil
            for _,t in ipairs(online) do
                if t~=s and GetPlayerRoutingBucket(s)==GetPlayerRoutingBucket(t) then
                    local ped=GetPlayerPed(t); if ped~=0 then local p=GetEntityCoords(ped); other={x=p.x,y=p.y,z=p.z,name=GetPlayerName(t)} end
                end
            end
            TriggerClientEvent('homestead-engine:posseMarker',s,other)
        end
    end
end)
