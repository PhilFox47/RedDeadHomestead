-- Lua 5.4: lua5.4 tests/tutorial.lua (from repo root).
-- Pure structure and wiring checks, not the upstream validator or a RedM playtest.
function vector3(x,y,z) return {x=x,y=y,z=z} end
function vector4(x,y,z,w) return {x=x,y=y,z=z,w=w} end
dofile('homestead-tutorial/config.lua')
dofile('homestead-tutorial/lessons.lua')
dofile('homestead-tutorial/chapter2.lua')
dofile('homestead-tutorial/definitions.lua')
local quests,walter=HHBuildTutorial(HHTutorialConfig,HHTutorialLessons,'walter')
local med,doctor=HHBuildTutorial(HHTutorialConfig,HHTutorialLessons,'doctor')
assert(#quests==17 and #med==1)
for _,q in ipairs(med) do quests[#quests+1]=q end
local npcs={[walter.id]=walter,[doctor.id]=doctor}
assert(walter.nodes[walter.start] and doctor.nodes[doctor.start] and walter.nodes.doctor_referral)
local ids, objectives, visits = {},0,0
for _,q in ipairs(quests) do
    assert(not ids[q.id] and #q.id<=50 and #q.description<=1000)
    ids[q.id]=true
    assert(q.repeatable==false and q.autoComplete==false and q.ordered==false)
    assert(#q.objectives>=1 and #q.objectives<=10)
    if q.id=='hh_tutorial_welcome_v1' then assert(not q.requires)
    else assert(q.requires.quests[1].id=='hh_tutorial_welcome_v1' and q.requires.quests[1].state=='completed') end
    local seen={}
    for _,o in ipairs(q.objectives) do
        assert(not seen[o.id] and #o.label<=200 and o.count==1)
        seen[o.id]=true
        objectives=objectives+1
        if o.type=='talk' then
            local npc=npcs[o.npc]
            assert(npc and npc.nodes[o.node])
            assert((q.id=='hh_tutorial_medicine_v1') == (npc.id==doctor.id))
            local found=false
            for _,c in ipairs(npc.nodes[o.node].choices) do
                if c.id==o.choice then
                    assert(c.requires.quests[1].id==q.id and c.requires.quests[1].state=='active')
                    found=true
                end
            end
            assert(found)
        else
            assert(o.type=='visit' and o.coords and o.radius>=1 and o.radius<=200 and o.blip)
            visits=visits+1
        end
    end
end
local starts,finishes,count={},{},0
for _,npc in pairs(npcs) do
local npcCount=0
for id,node in pairs(npc.nodes) do
    count=count+1; npcCount=npcCount+1
    assert(#id<=50 and #node.text<=2000 and #node.choices<=9)
    local seen={}
    for _,c in ipairs(node.choices) do
        assert(not seen[c.id] and #c.id<=50 and #c.label<=300)
        seen[c.id]=true
        if c.next then assert(npc.nodes[c.next]) end
        if c.startQuest then assert(ids[c.startQuest]); starts[c.startQuest]=(starts[c.startQuest] or 0)+1 end
        if c.turnInQuest then assert(ids[c.turnInQuest]); finishes[c.turnInQuest]=(finishes[c.turnInQuest] or 0)+1 end
    end
end
assert(npcCount<=100, npc.id..' exceeds upstream node limit')
end
assert(count<=200 and objectives==56 and visits==2)
for id in pairs(ids) do assert(starts[id]==1 and finishes[id]==1) end
print(('Tutorial definitions: %d quests, %d objectives, %d nodes; OK'):format(#quests,objectives,count))
