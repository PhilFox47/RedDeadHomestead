local api=exports['rsg-npcdialog']
local resource=GetCurrentResourceName()
local generation=0

local function register()
    local quests,walter=HHBuildTutorial(HHTutorialConfig,HHTutorialLessons,'walter')
    local medicine,doctor=HHBuildTutorial(HHTutorialConfig,HHTutorialLessons,'doctor')
    for _,quest in ipairs(medicine) do quests[#quests+1]=quest end
    for _,quest in ipairs(quests) do
        local ok,err=api:RegisterQuest(quest)
        assert(ok,quest.id..': '..tostring(err))
    end
    for _,npc in ipairs({walter,doctor}) do
        local ok,err=api:RegisterNPC(npc)
        assert(ok,npc.id..': '..tostring(err))
    end
    print(('[%s] Registered %d individual tutorials, Walter Whitmore and Dr. Edwin Mercer (0.2.0)'):format(resource,#quests))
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
