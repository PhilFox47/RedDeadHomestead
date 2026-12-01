-- A single passive optional-objective HUD for all content resources.
local groups,visible={},true
local function draw()
    local rows={}
    if visible and LocalPlayer.state.isLoggedIn then
        for _,group in pairs(groups) do for _,row in ipairs(group) do rows[#rows+1]=row end end
    end
    SendNUIMessage({type='hhObjectives',rows=rows})
end
AddEventHandler('homestead-engine:objectivesHud',function(resource,rows)
    if type(resource)~='string' or type(rows)~='table' then return end
    groups[resource]=rows; draw()
end)
RegisterCommand('hhobjectives',function() visible=not visible; draw() end,false)
AddEventHandler('onResourceStop',function(resource)
    if groups[resource] then groups[resource]=nil; draw() end
end)

-- Resend after the NUI page loads and after login/logout, even without progress changes.
CreateThread(function() while true do Wait(3000); draw() end end)
