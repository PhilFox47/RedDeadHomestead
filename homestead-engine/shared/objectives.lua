-- Graph objectives coexist with the original ordered-stage format.
local O={}; HH.Objectives=O
function O.total(s) return s.kind=='encounter' and #s.enemies or 1 end
function O.count(d,r,i)
    if not r then return 0 end
    if not d.graph then return r.stage>=i and 1 or 0 end
    return (r.progress or {})[d.stages[i].objective] or 0
end
function O.done(d,r,i) return O.count(d,r,i)>=(d.graph and O.total(d.stages[i]) or 1) end
function O.unlocked(d,r,i)
    if not r then return false end
    if not d.graph then return r.stage>=i-1 end
    for _,id in ipairs(d.stages[i].after or {}) do if not O.done(d,r,d.objectiveIndex[id]) then return false end end
    return true
end
function O.open(d,r,i) return r and not r.finished and O.unlocked(d,r,i) and not O.done(d,r,i) end
function O.ready(d,r)
    if not r then return false end
    for i,s in ipairs(d.stages) do if s.required~=false and not O.done(d,r,i) then return false end end
    return true
end
function O.validate(d)
    if not d.graph then return end
    local index,visiting,visited={}, {}, {}; local required,encounters=0,0
    for i,s in ipairs(d.stages) do
        index[s.objective]=i
        assert(s.required==nil or type(s.required)=='boolean','invalid required flag')
        assert(s.after==nil or type(s.after)=='table','invalid dependencies')
        if s.required~=false then required=required+1 end
        if s.kind=='encounter' then encounters=encounters+1 end
        if s.kind=='discover' then assert(type(s.radius)=='number' and s.radius>0,'discovery radius required') end
        if s.fallback then assert(s.kind=='investigate','fallback must be an investigation') end
    end
    assert(required>0,'mission needs required objectives')
    assert(encounters<=1,'one encounter per mission supported')
    local function visit(i)
        assert(not visiting[i],'cyclic objective dependencies')
        if visited[i] then return end
        visiting[i]=true; local s=d.stages[i]; local seen={}
        for _,id in ipairs(s.after or {}) do
            local j=index[id]; assert(j and not seen[id],'unknown or duplicate objective dependency')
            assert(s.required==false or d.stages[j].required~=false,'required objective depends on optional objective')
            seen[id]=true; visit(j)
        end
        visiting[i]=nil; visited[i]=true
    end
    for i=1,#d.stages do visit(i) end
    if d.journalOrdered then
        local previous
        for _,s in ipairs(d.stages) do if s.required~=false then
            if previous then
                local found=false; for _,id in ipairs(s.after or {}) do if id==previous then found=true end end
                assert(found,'ordered journal must follow required dependency chain')
            end
            previous=s.objective
        end end
    end
    d.objectiveIndex=index
end
function O.init(d,r)
    if not d.graph then return end
    r.progress=r.progress or {}; r.kills=r.kills or {}; r.contributions=r.contributions or {}
end
function O.set(d,r,i,n)
    if not d.graph then r.stage=i; r.contributions={}; return end
    local s=d.stages[i]; r.progress[s.objective]=math.min(O.total(s),math.max(O.count(d,r,i),n))
end
function O.contributions(d,r,i)
    if not d.graph then return r.contributions end
    local id=d.stages[i].objective; r.contributions[id]=r.contributions[id] or {}; return r.contributions[id]
end
function O.kill(d,r,i,slot)
    local s=d.stages[i]
    local id=s.objective; r.kills[id]=r.kills[id] or {}; local kills=r.kills[id]; local key=tostring(slot)
    assert(type(slot)=='number' and slot%1==0 and slot>=1 and slot<=#s.enemies,'invalid encounter slot')
    if kills[key] then return false end
    kills[key]=true; local count=0; for _ in pairs(kills) do count=count+1 end
    O.set(d,r,i,count); return true
end
function O.killed(d,r,i,slot) return r.kills and r.kills[d.stages[i].objective] and r.kills[d.stages[i].objective][tostring(slot)]==true end
