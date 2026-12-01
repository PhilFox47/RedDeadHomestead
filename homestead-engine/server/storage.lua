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
    return r
end
function HH.Server.Storage.save(def, run)
    SetResourceKvp(def.key, json.encode(run))
end
