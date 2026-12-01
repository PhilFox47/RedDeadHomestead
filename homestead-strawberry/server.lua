local C=HHWagon
local D=HHWagonMission
local Q,A,N=D.questId,'hh_str_amos_reed','hh_str_nell_reed'
local objectives={}
for _,stage in ipairs(D.stages) do objectives[#objectives+1]={id=stage.objective,type='custom',label=stage.label,count=1} end
local function req(name) return {custom={{name=name}}} end
local function qstate(s) return {quests={{id=Q,state=s}}} end
local function leave() return {id='leave',label='See you around.'} end
local quest = {
    id=Q, name='A Late Wagon (Co-op)', enabled=true, ordered=true, repeatable=false, autoComplete=false,
    description='Amos Reed is worried about his daughter Nell. Your posse shares this job. Find her abandoned wagon on the way toward the station, inspect it, speak to Nell nearby and report back to Amos. Follow the mission map marker.',
    objectives=objectives, reward={money={{type='cash',amount=C.reward}}},
}
local amos = {
    id=A,name='Amos Reed',title='Retired Teamster',model=C.amosModel,coords=C.amos,enabled=true,distance=3.0,
    blip={enabled=true,sprite='blip_ambient_npc'},start='hello',
    starts={{node='ready',requires=qstate('ready')},{node='active',requires=qstate('active')},{node='finished',requires=qstate('completed')}},
    nodes={
        hello={text="You're not from around here, are you? My girl Nell was due back before noon. The stablehand says her wagon was seen on the road, but she never brought the freight in. I could use some help.",choices={{id='offer',label='We can look for her.',next='offer'},leave()}},
        offer={text="Head down toward the train station. Look for an abandoned wagon. If Nell's hurt, find out where she is and let me know.",choices={{id='accept',label='Count me in.',startQuest=Q,requires=req('hh_wagon_join'),next='accepted'},leave()}},
        accepted={text="Much obliged. Follow the marker on your map. Your posse shares the job.",choices={leave()}},
        active={text="Check the wagon on the way toward the station. If Nell is there, find out what happened.",choices={leave()}},
        ready={text="You're back! Is she all right? Tell me what you found.",choices={{id='handin',label='Nell is safe. The wagon broke down.',turnInQuest=Q,requires=req('hh_wagon_finish'),action='hh_wagon_finish_other',lock='show'},leave()}},
        finished={text="Nell's got my stubborn streak. Thank you both for looking after her. I owe you a kindness.",choices={leave()}},
    },
}
local nell = {
    id=N,name='Nell Reed',title='Freight Driver',model=C.nellModel,coords=C.nell,enabled=true,distance=3.0,start='hello',
    nodes={hello={text="Easy now. The wheel gave out and the horses bolted. I got clear, but I reckon my father's wearing a hole in the road waiting for me. Tell him I'm safe. I'll wait here until I can get the wagon fixed.",choices={{id='report',label='We will tell Amos you are safe.',requires=req('hh_wagon_stage_2'),action='hh_wagon_advance_2',lock='show'},leave()}}},
    requires=req('hh_wagon_visible_2'),
}

local pay=HHPayrollMission
local payQ=pay.questId
local payObjectives={}
for _,stage in ipairs(pay.stages) do if stage.required~=false then payObjectives[#payObjectives+1]={id=stage.objective,type='custom',label=stage.label,count=HH.Objectives.total(stage)} end end
local payQuest={id=payQ,name=pay.title,enabled=true,ordered=pay.journalOrdered==true,repeatable=false,autoComplete=false,
    description='A ranch hand was robbed on the road southwest of Valentine. Find the camp in the marked area, recover the payroll ledger and return to Amos. Dealing with the bandits is optional.',
    objectives=payObjectives,reward={money={{type='cash',amount=18}}}}
local function payState(state) return {quests={{id=payQ,state=state}}} end
for _,node in pairs(amos.nodes) do
    table.insert(node.choices,1,{id='payroll_offer',label='Heard about any other work?',next='payroll_offer',requires=payState('available')})
    table.insert(node.choices,1,{id='payroll_ready',label='I found the missing payroll ledger.',next='payroll_ready',requires=payState('ready')})
    table.insert(node.choices,1,{id='payroll_active',label='About that missing payroll...',next='payroll_active',requires=payState('active')})
end
amos.nodes.payroll_offer={text="A friend of mine was bringing the ranch wages into town when three men stopped him. He made it back, but they took the payroll book. Without it, nobody knows what they're owed. He saw the men heading southwest, toward the river. They had a canvas shelter and a crate with them. Think you could find the camp? Be careful. Those fellows aren't the talking kind.",choices={{id='accept_payroll',label='We will find the ledger.',startQuest=payQ,requires=req('hh_payroll_join'),next='payroll_accepted'},leave()}}
amos.nodes.payroll_accepted={text="I'll mark the stretch of country he described. That's all I know, so you'll have to look around. The book should be in their supplies. No need to fight if you can get it another way. Come back in one piece.",choices={leave()}}
amos.nodes.payroll_active={text="Southwest of town, somewhere within that stretch of country on your map. Look for a small camp. Bring the ledger back, not the money. The ranchers can settle that themselves.",choices={leave()}}
amos.nodes.payroll_ready={text="That's his book, all right. Now those men can be paid what they're owed. You did a good thing today.",choices={{id='handin_payroll',label='Here is the ledger.',turnInQuest=payQ,requires=req('hh_payroll_finish'),action='hh_payroll_finish_other',next='payroll_result',lock='show'},leave()}}
amos.nodes.payroll_result={text="That's his book, all right. Now those men can be paid what they're owed. What happened to the thieves?",choices={
    {id='zero',label="I brought the book back. I can't tell you that any of them are dead.",next='payroll_zero',requires=req('hh_payroll_defeat_bandits_zero')},
    {id='partial',label='Some of them fell. I cannot vouch for the rest.',next='payroll_partial',requires=req('hh_payroll_defeat_bandits_partial')},
    {id='full',label='All three are dead.',next='payroll_full',requires=req('hh_payroll_defeat_bandits_full')},leave()}}
amos.nodes.payroll_zero={text="The book's what matters. No need to spill more blood than a man has to. Much obliged.",choices={leave()}}
amos.nodes.payroll_partial={text="Then there may still be trouble on that road. But you've done what I asked. Keep your eyes open out there.",choices={leave()}}
amos.nodes.payroll_full={text="Guess those three won't be troubling the ranch hands again. You've done honest folk a kindness.",choices={leave()}}
HH.Server.AddMission(D,quest,{amos,nell})
HH.Server.AddMission(pay,payQuest,{})
RegisterCommand('hhpayrollstatus',function(src) HH.Server.Status(src,pay.id) end,false)
RegisterCommand('hhwagonstatus',function(src) HH.Server.Status(src,D.id) end,false)
