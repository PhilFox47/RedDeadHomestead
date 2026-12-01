local blip,last,lastUpdate
local function clear()
    if blip and DoesBlipExist(blip) then RemoveBlip(blip) end
    blip=nil; last=nil
end
RegisterNetEvent('homestead-engine:posseMarker',function(p)
    lastUpdate=GetGameTimer()
    if not p or not LocalPlayer.state.isLoggedIn then clear(); return end
    local pos=vector3(p.x,p.y,p.z)
    if last and blip and DoesBlipExist(blip) and #(pos-last)<3 then return end
    clear(); last=pos
    blip=BlipAddForCoords(1664425300,p.x,p.y,p.z)
    SetBlipSprite(blip,joaat('blip_ambient_npc'),true); SetBlipScale(blip,0.3)
    Citizen.InvokeNative(0x9CB1A1623062F402,blip,'Posse: '..(p.name or 'Partner'))
end)
CreateThread(function() while true do Wait(2000); if not LocalPlayer.state.isLoggedIn or (lastUpdate and GetGameTimer()-lastUpdate>6500) then clear() end end end)
AddEventHandler('onResourceStop',function(n) if n==GetCurrentResourceName() then clear() end end)
