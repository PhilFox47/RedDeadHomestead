local C=HH.Client
local missions={}
local wasLoggedIn=false
local function hud()
    local rows={}
    if LocalPlayer.state.isLoggedIn then
        for _,m in pairs(missions) do if m.def.graph and m.stage>=0 then
            for i,s in ipairs(m.def.stages) do if s.required==false and HH.Objectives.unlocked(m.def,m,i) then
                rows[#rows+1]={title=m.def.title,label=s.label,count=HH.Objectives.count(m.def,m,i),total=HH.Objectives.total(s)}
            end end
        end end
    end
    TriggerEvent('homestead-engine:objectivesHud',HH.resource,rows)
end
RegisterCommand('hhrecover',function()
    local pos=GetEntityCoords(PlayerPedId())
    for _,m in pairs(missions) do if m.stage>=0 and m.def.graph then
        for i,s in ipairs(m.def.stages) do if s.fallback and HH.Objectives.open(m.def,m,i) then
            local a=s.at; local dist=s.planar and ((pos.x-a.x)^2+(pos.y-a.y)^2)^0.5 or #(pos-vector3(a.x,a.y,a.z))
            if dist<=(s.radius or 6.0) and (not s.planar or math.abs(pos.z-a.z)<=60) then TriggerServerEvent(HH.event..'inspect',m.def.id,i); return end
        end end
    end end
end,false)
function C.AddMission(def)
    HH.validate(def); assert(not missions[def.id],'duplicate mission')
    local m={def=def,stage=-1,props={},progress={}}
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
    local m=missions[id]; if not m then return end
    if m.def.graph and type(value)=='table' and type(value.progress)=='table' then
        local changed=m.stage<0
        for i,s in ipairs(m.def.stages) do if (m.progress[s.objective] or 0)~=(value.progress[s.objective] or 0) then changed=true end end
        if not changed then return end
        m.stage=0; m.progress=value.progress
    else
        if type(value)~='number' or value%1~=0 or value < -1 or value>#m.def.stages or value==m.stage then return end
        m.stage=value; if value<0 then m.progress={} end
    end
    for _,p in pairs(m.props) do p.failed=false end
    C.Markers.update(m); hud()
end)
CreateThread(function()
    while true do
        Wait(750)
        local pos=GetEntityCoords(PlayerPedId())
        local loggedIn=not not LocalPlayer.state.isLoggedIn
        if loggedIn~=wasLoggedIn then wasLoggedIn=loggedIn; hud() end
        for _,m in pairs(missions) do for i,p in pairs(m.props) do C.Cleanup.tick(m,p,p.index or i,pos) end end
    end
end)
AddEventHandler('onResourceStop',function(name)
    if name~=HH.resource then return end
    TriggerEvent('homestead-engine:objectivesHud',HH.resource,{})
    for _,m in pairs(missions) do
        m.stage=-1; for _,p in pairs(m.props) do C.Entities.clear(p) end; C.Markers.clear(m)
    end
end)
