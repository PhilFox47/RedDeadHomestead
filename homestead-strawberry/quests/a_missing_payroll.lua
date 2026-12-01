-- Camp position is based on the RSG bountyhunter example hideout southwest of Valentine.
-- The search center is intentionally offset from the encounter. Tune coordinates with /hhpos if needed.
local camp=vector4(-560.0,480.0,105.0,0.0)
local search={center=vector3(-495.0,535.0,105.0),radius=155.0}
HHPayrollMission={
    id='missing_payroll', title='The Missing Payroll', prefix='hh_payroll',
    questId='hh_val_missing_payroll_v2', key='missing_payroll_v2', graph=true, journalOrdered=true,
    start=HHWagon.amos, finish=HHWagon.amos, partnerRadius=30.0,
    startMessage='Your posse has accepted the job. Search the marked area southwest of Valentine.',
    finishMarker='The Missing Payroll - Return to Amos',
    stages={
        {kind='discover',participation='any',objective='find_camp',label='Find the thieves’ camp',at=camp,planar=true,radius=38.0,
         search=search,marker='The Missing Payroll - Search area',message='You found the camp. Recover the ledger; dealing with the thieves is optional.',decor={
            {model='p_tent_leento01x',at=vector4(-560.0,488.0,105.0,190.0),snapGround=true,decorative=true,keepUntilFinish=true,linger=true},
            {model='p_campfire01x',at=vector4(-560.0,481.0,105.0,0.0),snapGround=true,decorative=true,keepUntilFinish=true,linger=true},
         }},
        {kind='encounter',participation='any',objective='defeat_bandits',label='Defeat the bandits',required=false,after={'find_camp'},at=camp,
         spawnRadius=100.0, alertRadius=45.0, enemies={
            {model='g_m_m_unibanditos_01',weapon='weapon_revolver_cattleman',at=vector4(-563.0,477.0,105.0,30.0),accuracy=20},
            {model='g_m_m_uniduster_01',weapon='weapon_revolver_cattleman',at=vector4(-555.0,484.0,105.0,190.0),accuracy=20},
            {model='g_m_m_unibanditos_01',weapon='weapon_repeater_carbine',at=vector4(-566.0,485.0,105.0,115.0),accuracy=20},
         }},
        {kind='investigate',participation='any',objective='recover_ledger',after={'find_camp'},fallback=true,label='Recover the payroll ledger from the supplies',at=vector4(-558.0,486.0,105.0,90.0),
         planar=true,radius=6.0,search=search,marker='The Missing Payroll - Search supplies',message='You recovered the payroll ledger. Return to Amos.',
         prop={model='p_cratetnt01x',at=vector4(-558.0,486.0,105.0,90.0),snapGround=true,interaction='Search supplies',keepUntilFinish=true,linger=true}},
    }
}
