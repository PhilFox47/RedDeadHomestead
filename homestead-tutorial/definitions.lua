-- Pure definition builder: persistence, validation of replies and quest progress belong to rsg-npcdialog.
function HHBuildTutorial(config, lessons, host)
    host = host or 'walter'
    local isDoctor = host == 'doctor'
    local npcId = isDoctor and 'hh_tutorial_doctor' or 'hh_tutorial_walter'
    local function leave() return {id='leave',label='See you around.'} end
    local function back(node) return {id='back',label='Back to the lessons.',next=node} end
    local function state(id, s) return {quests={{id=id,state=s}}} end
    local function questId(id) return 'hh_tutorial_'..id..'_v1' end
    local nodes, quests, menu = {}, {}, {}
    local npc = {
        id=npcId, name=isDoctor and 'Dr. Edwin Mercer' or 'Walter Whitmore', title=isDoctor and 'Valentine Physician' or 'Retired Stationmaster',
        model=isDoctor and config.doctorModel or config.model, coords=isDoctor and config.doctor or config.walter, enabled=true, distance=3.0,
        blip={enabled=true,sprite=isDoctor and 'blip_shop_doctor' or 'blip_ambient_npc'}, start='hello', nodes=nodes,
    }
    nodes.hello={text=isDoctor and "Come in. I can explain how to care for injuries and what to do in an emergency." or "Welcome to Valentine. I'm Walter Whitmore, formerly of the railroad. What would you like to learn? Start with finding your bearings; then take the other lessons in any order. You can always ask for a reminder.",choices=menu}
    local menus={foundations={},field={},industry={}}
    if not isDoctor then
        menu[#menu+1]={id='foundations',label='Getting Started',next='chapter_one'}
        menu[#menu+1]={id='work',label='Making a Living',next='chapter_two'}
        nodes.chapter_one={text="First learn the ways of town and trail. Pick a lesson.",choices=menus.foundations}
        nodes.chapter_two={text="There's more than one way to earn your keep. Which trade interests you?",choices={
            {id='field',label='Hunting, fishing and field work',next='work_field'},
            {id='industry',label='Resources, farming and industry',next='work_industry'},
            back('hello'),leave()
        }}
        nodes.work_field={text="These are the trades that keep a traveller moving and fed.",choices=menus.field}
        nodes.work_industry={text="Work with the land and its resources. Some trades take time and an investment.",choices=menus.industry}
    end
    for _,lesson in ipairs(lessons) do
      if (lesson.host or 'walter') == host then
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
        if lesson.bankVisit then
            objectives[#objectives+1]={id='bank_visit',type='visit',label='Visit the Valentine bank',
                coords=config.bank,radius=config.bankRadius,blip=true,count=1}
        end
        quests[#quests+1]=quest
        local isWork=lesson.chapter==2
        local parent=isDoctor and 'hello' or (isWork and 'work_'..lesson.group or 'chapter_one')
        local destination=isDoctor and menu or (isWork and assert(menus[lesson.group]) or menus.foundations)
        destination[#destination+1]={id=id,label=lesson.name,next=home}
        nodes[home]={text=lesson.intro..(id~='welcome' and '\n\n[Complete Welcome to Valentine to start this quest. Advice remains available.]' or ''),choices=choices}
        choices[#choices+1]={id='accept',label='Start this tutorial.',startQuest=qid,next=isWork and home or accepted}
        if not isWork then nodes[accepted]={text="Take your time. Read the journal for your objectives, try each exercise outside our conversation, and come back to tell me how it went. You can practice the lessons in any order.",choices={back(home),leave()}} end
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
        choices[#choices+1]=back(parent)
        choices[#choices+1]=leave()
        nodes[finished]={text=lesson.finish,choices={back(parent),leave()}}
      end
    end
    if not isDoctor then
        for key,choices in pairs(menus) do
            choices[#choices+1]=back(key=='foundations' and 'hello' or 'chapter_two')
            choices[#choices+1]=leave()
        end
        menu[#menu+1]={id='doctor_referral',label='Where can I find a doctor?',next='doctor_referral'}
        nodes.doctor_referral={text="Doctor Edwin Mercer keeps a practice in Valentine, near the sheriff's office. Look for the doctor's map marker. He'll explain how to manage wounds and what to do in an emergency.",choices={back('hello'),leave()}}
    end
    menu[#menu+1]=leave()
    return quests,npc
end
