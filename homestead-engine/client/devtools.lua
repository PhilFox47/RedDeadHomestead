RegisterCommand('hhpos',function()
    local ped=PlayerPedId(); local p=GetEntityCoords(ped)
    print(('vector4(%.3f, %.3f, %.3f, %.2f)'):format(p.x,p.y,p.z,GetEntityHeading(ped)))
end,false)
