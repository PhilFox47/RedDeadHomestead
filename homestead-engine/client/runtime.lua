local C=HH.Client
local missions={}
function C.AddMission(def)
    HH.validate(def); assert(not missions[def.id],'duplicate mission')
    local m={def=def,stage=-1,props={}}
    for i,s in ipairs(def.stages) do
        if s.kind=='investigate' then m.props[i]={def=s.prop,target=HH.resource..'_'..def.id..'_'..i} end
    end
    for i,s in ipairs(def.stages) do
        for j,prop in ipairs(s.decor or {}) do m.props[100*i+j]={def=prop,index=i,target=HH.resource..'_'..def.id..'_decor_'..i..'_'..j} end
    end
    missions[def.id]=m
    if C.Encounters then C.Encounters.add(m) end
end
RegisterNetEvent(HH.event..'scene',function(id,value)
    local m=missions[id]; if not m or type(value)~='number' or value%1~=0 or value < -1 or value>#m.def.stages or value==m.stage then return end
    m.stage=value
    for _,p in pairs(m.props) do p.failed=false end
    C.Markers.update(m)
end)
CreateThread(function()
    while true do
        Wait(750)
        local pos=GetEntityCoords(PlayerPedId())
        for _,m in pairs(missions) do for i,p in pairs(m.props) do C.Cleanup.tick(m,p,p.index or i,pos) end end
    end
end)
AddEventHandler('onResourceStop',function(name)
    if name~=HH.resource then return end
    for _,m in pairs(missions) do
        m.stage=-1; for _,p in pairs(m.props) do C.Entities.clear(p) end; C.Markers.clear(m)
    end
end)
