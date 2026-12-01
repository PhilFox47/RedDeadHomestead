local C={}; HH.Client.Cleanup=C
function C.wanted(m,p,index)
    if not LocalPlayer.state.isLoggedIn then return false end
    return m.stage>=(p.def.visibleFrom or index-1) and m.stage<=(p.def.visibleThrough or index-1)
end
function C.tick(m,p,index,pos)
    local E=HH.Client.Entities
    local a=p.def.at; local dist=#(pos-vector3(a.x,a.y,a.z))
    if C.wanted(m,p,index) then
        if p.object and not DoesEntityExist(p.object) then p.object=nil end
        if dist<60 then E.create(m,p,index) elseif dist>85 then E.clear(p); p.failed=false end
    else
        -- Optional cosmetic linger: only an already-spawned local prop survives; no interaction or respawn.
        if not (p.def.linger and p.object and LocalPlayer.state.isLoggedIn and dist<=85 and m.stage>=0) then E.clear(p) end
        p.failed=false
    end
end
