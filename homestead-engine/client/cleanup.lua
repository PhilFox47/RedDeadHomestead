local C={}; HH.Client.Cleanup=C
function C.wanted(m,p,index)
    if not LocalPlayer.state.isLoggedIn then return false end
    if m.def.graph then
        if m.stage<0 then return false end
        return HH.Objectives.unlocked(m.def,m,index) and (p.def.keepUntilFinish or HH.Objectives.open(m.def,m,index))
    end
    return m.stage>=(p.def.visibleFrom or index-1) and m.stage<=(p.def.visibleThrough or index-1)
end
function C.tick(m,p,index,pos)
    local E=HH.Client.Entities
    local a=p.def.at; local dist=#(pos-vector3(a.x,a.y,a.z))
    if C.wanted(m,p,index) then
        if p.object and not DoesEntityExist(p.object) then p.object=nil end
        if p.failed and p.retryAt and GetGameTimer()>=p.retryAt then p.failed=false end
        if dist<60 then E.create(m,p,index) elseif dist>85 then E.clear(p); p.failed=false end
    else
        -- Optional cosmetic linger: only an already-spawned local prop survives; no interaction or respawn.
        if not (p.def.linger and p.object and LocalPlayer.state.isLoggedIn and dist<=85 and (m.stage>=0 or m.def.graph)) then E.clear(p) end
        p.failed=false
    end
end
