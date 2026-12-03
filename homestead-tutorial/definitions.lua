-- Pure definition builder: persistence, validation of replies and quest progress belong to rsg-npcdialog.
function HHBuildTutorial(config, lessons)
    local npcId = 'hh_tutorial_walter'
    local function leave() return {id='leave',label='See you around.'} end
    local function back(node) return {id='back',label='Back to the lessons.',next=node} end
    local function state(id, s) return {quests={{id=id,state=s}}} end
    local function questId(id) return 'hh_tutorial_'..id..'_v1' end
    local nodes, quests, menu = {}, {}, {}
    local npc = {
        id=npcId, name='Walter Whitmore', title='Retired Stationmaster',
        model=config.model, coords=config.walter, enabled=true, distance=3.0,
        blip={enabled=true,sprite='blip_ambient_npc'}, start='hello', nodes=nodes,
    }
    nodes.hello={text="Welcome to Valentine. I'm Walter Whitmore, formerly of the railroad. What would you like to learn? Start with finding your bearings; then take the other lessons in any order. You can always ask for a reminder.",choices=menu}
    for _,lesson in ipairs(lessons) do
        local id, qid = lesson.id, questId(lesson.id)
        local home, accepted, finished = id..'_menu', id..'_accepted', id..'_finished'
        local objectives, choices = {}, {}
        local quest={id=qid,name=lesson.name,description=lesson.description,enabled=true,
            ordered=false,repeatable=false,autoComplete=false,objectives=objectives}
        if id~='welcome' then quest.requires=state(questId('welcome'),'completed') end
        if lesson.visit then
            objectives[#objectives+1]={id='orientation',type='visit',label='Visit the marked spot near Amos Reed',
                coords=config.orientation,radius=config.orientationRadius,blip=true,count=1}
        end
        quests[#quests+1]=quest
        menu[#menu+1]={id=id,label=lesson.name,next=home}
        nodes[home]={text=lesson.intro..(id~='welcome' and '\n\n[Complete Welcome to Valentine to start this quest. Advice remains available.]' or ''),choices=choices}
        choices[#choices+1]={id='accept',label='Start this tutorial.',startQuest=qid,next=accepted}
        nodes[accepted]={text="Take your time. Read the journal for your objectives, try each exercise outside our conversation, and come back to tell me how it went. You can practice the lessons in any order.",choices={back(home),leave()}}
        for _,step in ipairs(lesson.steps) do
            local node=id..'_'..step.id
            choices[#choices+1]={id=step.id,label=step.title,next=node}
            objectives[#objectives+1]={id=step.id,type='talk',label=step.label,npc=npcId,node=node,choice='confirm',count=1}
            nodes[node]={text=step.speech..'\n\n[Controls / Practice]\n'..step.hint,choices={
                {id='practice',label='I will try that now.'},
                {id='confirm',label=step.confirm,requires=state(qid,'active'),next=home},
                back(home),leave()
            }}
        end
        choices[#choices+1]={id='finish',label='I have completed the lesson.',turnInQuest=qid,next=finished}
        choices[#choices+1]=back('hello')
        choices[#choices+1]=leave()
        nodes[finished]={text=lesson.finish,choices={back('hello'),leave()}}
    end
    menu[#menu+1]=leave()
    return quests,npc
end
