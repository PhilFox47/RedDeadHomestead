# Architecture — 0.2.0

## Resource boundaries

The repository is a RedM resource group, with two sibling resources. Start the engine before the content and after the RSG dependencies. The engine is not an isolated single runtime for all content: content manifests load shared/server/client engine Lua files using @homestead-engine paths. Each content resource has its own Lua environment, event prefix and persistence namespace. The engine itself runs the permanent posse service and developer command.

| File / module | Responsibility |
| --- | --- |
| shared/bootstrap.lua | HH namespace, mission definition validation, resource-scoped event prefix. |
| shared/objectives.lua | Linear compatibility and graph dependency validation, objective counts, availability and persistent encounter slots. |
| server/posse.lua (engine) | Console-only enrollment, persistent citizen IDs, partner marker updates. |
| server/coop.lua | Membership, online players, journal state, distance and participation checks. |
| server/storage.lua | KVP load/save with basic state validation. |
| server/runtime.lua | Mission registration, linear or graph progress, discovery, mirrored required journal, completion, offline reconciliation. |
| server/encounters.lua | Single selected host, network registration, owner death reports, deduplication, retry and cleanup. |
| client/runtime.lua | Mission scenes, prop and encounter registration. |
| client/entities.lua | Local prop creation, target interactions and deletion. |
| client/cleanup.lua | Distance and stage-dependent prop lifetime. |
| client/markers.lua | Point or radius blip for the current required objective, or hand-in. |
| client/objectives_hud.lua and html/objectives.html (engine) | Passive optional objective counters for all content resources. |
| client/encounters.lua | Spawn, network-owner AI and observed death reporting. |
| client/posse.lua | Partner blip and timeout/removal. |
| client/devtools.lua | /hhpos coordinate capture. |

Content definitions live in homestead-strawberry/quests, with NPC dialogs and RSG registrations in server.lua. See the two existing quests for working examples. The legacy name does not indicate the current town; keep it stable.

## Current API

- Server: HH.Server.AddMission(def, quest, npcs), HH.Server.Status(src, id).
- Client: HH.Client.AddMission(def).
- Engine export: GetPosseMembers() returns the fixed household's citizen IDs.
- Def: id, title, prefix, questId, key, start, finish, partnerRadius, stages; optional startMessage and finishMarker.
- Stages: kind (investigate, dialogue or encounter), objective, label, at, participation (any by default, all, together), marker and message; radius / planar as appropriate.
- Investigate: prop with model, at, interaction, optional visibleFrom, visibleThrough, snapGround, ground, linger.
- Encounter: any participation only, enemies (1–8 definitions with model, weapon, at, optional accuracy), optional spawnRadius, alertRadius, decor. Decor entries are local props and should set decorative=true.
- Search: stage.search = { center = vector3(...), radius = number }. Only a radius blip is drawn; current objective definitions omit exact RSG coordinates.
- Dialogue: RSG custom conditions/actions named prefix_stage_N, prefix_visible_N and prefix_advance_N; start and finish use prefix_join, prefix_finish and prefix_finish_other.

### Objective graph mode

Existing definitions without `graph=true` retain the ordered integer stage cursor and original storage format. Add `graph=true` for independent objectives in the existing stages array. Each objective has a unique objective ID, `required` (defaults to true) and `after` (array of prerequisite IDs). Graph validation rejects missing or duplicate dependencies, cycles, required objectives that depend on optional ones, and more than one encounter per mission in this release.

```lua
{kind='discover', objective='find_camp', label='Find the camp', at=camp, radius=38.0, planar=true},
{kind='encounter', objective='defeat_bandits', label='Defeat the bandits',
 required=false, after={'find_camp'}, at=camp, enemies=enemySpecs},
{kind='investigate', objective='recover_ledger', label='Recover the ledger',
 after={'find_camp'}, at=crate, prop=crateSpec, fallback=true},
```

Discovery is a server-side proximity check. Investigate/dialogue complete independently when their dependencies are satisfied; any/all/together still apply. Encounters derive their count from enemy slots. The server persists each confirmed slot, never counts missing entities as dead, and retries with the remaining slots only. Optional objectives remain available until successful turn-in, at which point progress is frozen. Completion ignores optional counts.

RSG 3.1.1's validator strips unknown objective fields and its isReady checks every registered objective. Only required custom objectives are registered; optional counts are rendered in the separate engine HUD, not fabricated in the native journal. Use journalOrdered=true when the required objective sequence is a direct dependency chain; otherwise RSG's unordered journal may show objectives before their engine prerequisites are satisfied. Required multi-count objectives are mirrored only upon completion to avoid overcounting from RSG's additive API. Graph availability is always checked by the engine, regardless of journal presentation.

The HUD uses local client events and never has input focus or progression authority. /hhobjectives toggles visibility. Graph investigate props support keepUntilFinish=true and linger=true. Props retry model creation; fallback=true enables /hhrecover at the same server-validated location and only while the objective is open. The latter is a logical investigation alternative, not a bypass for prerequisites, proximity or membership. The current marker policy selects the first available required objective in definition order, and preserves a search radius where configured.

Outcome conditions for graph encounters are registered as prefix_objective_zero, prefix_objective_partial and prefix_objective_full; they read the frozen confirmed count after hand-in. The payroll dialogue offers the matching report and reaction. Count zero means no confirmed kills, not proof all NPCs survived.

The payroll v2 is a deliberate new test revision with new quest ID/key so the completed v1 can be replayed. v1 data is retained, but its obsolete definition is no longer registered and therefore may not appear in the native journal. No migration of its old cursor is attempted. A Late Wagon and posse IDs/keys are unchanged.

## Persistence and security

The engine KVP homestead_posse_v1 stores one fixed household with one or two character IDs. Content resource KVP stores quest runs by definition key (members, stage, contributions, finished; graph mode additionally stores progress by objective ID and kills by enemy slot). RSG stores the actual per-character journal and reward state. Resource names and mission keys matter, regardless of the filesystem path.

The server checks membership, acting player position, routing bucket where relevant, active state, registered network IDs and tokens. Encounter death reports come from the network owner and are deduplicated; a zero server health value is not proof of death. This is a private-server trust model, not hardened public-server anti-cheat.

Completion mirrors RSG's existing payout path, including offline reconciliation. A hard crash during cash/database/KVP writes is not guaranteed atomic exactly-once. Do not claim otherwise. Back up the DB and FXServer KVP data.

## Known limitations

One fixed posse, no invite/switch/leave/reset UI; no independent arbitrary parties. No shared inventory. Graph mode supports parallel objectives and separate optional counters. One encounter per mission, no general OR-dependency/branching logic yet; required multi-count progress is mirrored at completion only. No native optional journal rows. Outcome dialogue exists for payroll, but downstream campaign consequences are not implemented. Static props are local copies; combat enemies are networked; moving NPCs, escorts, vehicles and shared dialogue UI are not implemented. An unfinished encounter may reset after resource restart or losing a live entity. Existing quest IDs remain completed. Position and native behavior need live verification.

Prefer extending the objective-based runtime over mission-specific exceptions. See the roadmap for the next iteration.
