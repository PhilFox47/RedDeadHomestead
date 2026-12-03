local api=exports['rsg-npcdialog']
local resource=GetCurrentResourceName()
local generation=0

local function register()
    local quests,npc=HHBuildTutorial(HHTutorialConfig,HHTutorialLessons)
    for _,quest in ipairs(quests) do
        local ok,err=api:RegisterQuest(quest)
        assert(ok,quest.id..': '..tostring(err))
    end
    local ok,err=api:RegisterNPC(npc)
    assert(ok,npc.id..': '..tostring(err))
    print(('[%s] Registered %d individual tutorials and Walter Whitmore (0.1.0)'):format(resource,#quests))
end

AddEventHandler('onResourceStart',function(name)
    if name~=resource and name~='rsg-npcdialog' then return end
    generation=generation+1
    local current=generation
    SetTimeout(700,function()
        if generation~=current or GetResourceState('rsg-npcdialog')~='started' then return end
        local ok,err=pcall(register)
        if not ok then print(('[%s] Registration failed: %s'):format(resource,tostring(err))) end
    end)
end)
