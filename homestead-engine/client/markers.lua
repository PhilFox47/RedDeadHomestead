local M={}; HH.Client.Markers=M
function M.clear(m)
    if m.blip and DoesBlipExist(m.blip) then RemoveBlip(m.blip) end
    m.blip=nil
end
function M.update(m)
    M.clear(m)
    if m.stage<0 then return end
    local d=m.def; local s=d.stages[m.stage+1]
    if d.graph then
        s=nil; for i,obj in ipairs(d.stages) do if obj.required~=false and HH.Objectives.open(d,m,i) then s=obj; break end end
    end
    local a,label
    if s then a=s.at; label=s.marker or s.label else a=d.finish; label=d.finishMarker or 'Return to quest giver' end
    if s and s.search then
        local center=s.search.center
        m.blip=BlipAddForRadius(joaat('BLIP_STYLE_AREA'),center.x,center.y,center.z,s.search.radius)
        if m.blip and m.blip~=0 then Citizen.InvokeNative(0x9CB1A1623062F402,m.blip,CreateVarString(10,'LITERAL_STRING',label)) end
        return
    end
    m.blip=BlipAddForCoords(1664425300,a.x,a.y,a.z)
    SetBlipSprite(m.blip,joaat('blip_ambient_npc'),true); SetBlipScale(m.blip,0.2)
    Citizen.InvokeNative(0x9CB1A1623062F402,m.blip,label)
end
