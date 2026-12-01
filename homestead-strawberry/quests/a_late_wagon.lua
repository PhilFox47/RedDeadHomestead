local C=HHWagon
HHWagonMission={
    id='late_wagon', title='A Late Wagon', prefix='hh_wagon',
    questId='hh_val_late_wagon_freedom_test1',
    key='late_wagon_freedom_test1',
    start=C.amos, finish=C.amos, partnerRadius=C.partnerRadius,
    startMessage='Your posse has accepted the job. Inspect the abandoned wagon near Valentine Station.',
    finishMarker='A Late Wagon - Return to Amos',
    stages={
        {kind='investigate',participation='any',objective='inspect',label='Inspect the abandoned wagon',at=C.wagon,
         marker='A Late Wagon - Investigate',message='The wheel is broken. Nell must be nearby. Look for her.',
         prop={model=C.wagonModel,at=C.wagon,interaction='Inspect abandoned wagon',visibleThrough=1,linger=true}},
        {kind='dialogue',participation='any',objective='find_nell',label='Find Nell and learn what happened',at=C.nell,
         marker='A Late Wagon - Nell Reed',message='Nell is safe. Return to Amos.'},
    }
}
