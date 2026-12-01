HH.Server.Storage = {}
function HH.Server.Storage.load(def)
    local raw = GetResourceKvpString(def.key)
    if not raw then return nil end
    local ok, r = pcall(json.decode, raw)
    assert(ok and type(r) == 'table' and type(r.members) == 'table' and (#r.members == 1 or #r.members == 2)
        and type(r.members[1]) == 'string' and (#r.members == 1 or (type(r.members[2]) == 'string' and r.members[1] ~= r.members[2]))
        and type(r.stage) == 'number' and r.stage % 1 == 0 and r.stage >= 0 and r.stage <= #def.stages,
        'invalid saved mission state for '..def.id..'; refusing to overwrite')
    r.contributions=r.contributions or {}; r.finished=r.finished==true
    if def.graph then
        assert(type(r.progress)=='table' and type(r.kills)=='table' and type(r.contributions)=='table','invalid graph state')
    end
    HH.Objectives.init(def,r)
    if def.graph then
        for i,s in ipairs(def.stages) do
            local n=r.progress[s.objective] or 0
            assert(type(n)=='number' and n%1==0 and n>=0 and n<=HH.Objectives.total(s),'invalid objective progress')
            if s.kind=='encounter' then
                local count=0
                for slot,v in pairs(r.kills[s.objective] or {}) do
                    local k=tonumber(slot); assert(v==true and k and k%1==0 and k>=1 and k<=#s.enemies,'invalid encounter slot'); count=count+1
                end
                assert(n==count,'invalid encounter progress')
            end
        end
        assert(not r.finished or HH.Objectives.ready(def,r),'finished graph has incomplete required objectives')
    end
    return r
end
function HH.Server.Storage.save(def, run)
    SetResourceKvp(def.key, json.encode(run))
end
