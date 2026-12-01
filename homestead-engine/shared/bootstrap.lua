HH = { version = '0.2.0', Server = {}, Client = {} }
-- Runs in the content resource's own Lua environment, preserving RSG ownership and KVP namespace.
HH.resource = GetCurrentResourceName()
HH.event = HH.resource .. ':hh:'
function HH.log(message) print(('[%s] %s'):format(HH.resource, tostring(message))) end
function HH.validate(def)
    assert(type(def) == 'table' and type(def.id) == 'string' and def.id:match('^[%w_%-]+$'), 'invalid mission id')
    assert(type(def.prefix) == 'string' and def.prefix:match('^[%w_%-]+$'), 'invalid mission prefix')
    assert(type(def.questId) == 'string' and type(def.key) == 'string', 'questId/key required')
    assert(def.start and def.finish and type(def.stages) == 'table' and #def.stages > 0, 'missing mission locations/stages')
    assert(type(def.partnerRadius) == 'number' and def.partnerRadius > 0, 'invalid partner radius')
    local ids = {}
    for i, stage in ipairs(def.stages) do
        assert(type(stage.objective) == 'string' and not ids[stage.objective], 'invalid or duplicate objective')
        ids[stage.objective] = true
        assert(def.graph or (stage.required~=false and stage.after==nil),'optional/dependent objectives require graph mode')
        assert(not stage.participation or stage.participation=='any' or stage.participation=='all' or stage.participation=='together', 'invalid participation')
        assert(stage.at and (stage.kind == 'investigate' or stage.kind == 'dialogue' or stage.kind == 'encounter' or (def.graph and stage.kind=='discover')), 'unsupported stage kind')
        if stage.search then assert(stage.search.center and type(stage.search.radius)=='number' and stage.search.radius>0, 'invalid search area') end
        if stage.kind == 'encounter' then
            assert((stage.participation or 'any')=='any' and type(stage.enemies)=='table' and #stage.enemies>0 and #stage.enemies<=8, 'invalid shared encounter')
            for _,enemy in ipairs(stage.enemies) do assert(enemy.at and type(enemy.model)=='string' and type(enemy.weapon)=='string','invalid enemy') end
        end
        if stage.kind == 'investigate' then assert(stage.prop and stage.prop.model and stage.prop.at, 'missing prop') end
        assert(type(stage.label) == 'string', 'missing objective label')
    end
    if def.graph then HH.Objectives.validate(def) end
    return def
end
