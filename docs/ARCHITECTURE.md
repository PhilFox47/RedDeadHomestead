# Architecture — baseline 0.1.3

## Resource boundaries

The repository is a RedM resource group, with two sibling resources. Start the engine before the content and after the RSG dependencies. The engine is not an isolated single runtime for all content: content manifests load shared/server/client engine Lua files using @homestead-engine paths. Each content resource has its own Lua environment, event prefix and persistence namespace. The engine itself runs the permanent posse service and developer command.

| File / module | Responsibility |
| --- | --- |
| shared/bootstrap.lua | HH namespace, mission definition validation, resource-scoped event prefix. |
| server/posse.lua (engine) | Console-only enrollment, persistent citizen IDs, partner marker updates. |
| server/coop.lua | Membership, online players, journal state, distance and participation checks. |
| server/storage.lua | KVP load/save with basic state validation. |
| server/runtime.lua | Mission registration, ordered stages, mirrored journal, completion, offline reconciliation. |
| server/encounters.lua | Single selected host, network registration, owner death reports, deduplication, retry and cleanup. |
| client/runtime.lua | Mission scenes, prop and encounter registration. |
| client/entities.lua | Local prop creation, target interactions and deletion. |
| client/cleanup.lua | Distance and stage-dependent prop lifetime. |
| client/markers.lua | Point or radius blip for current stage. |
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

RSG quest definitions are non-repeatable, ordered, autoComplete=false and have one count=1 custom objective per stage in this version. All stages must complete before turn-in. The runtime persists one integer stage index and contributions; arbitrary objective graphs and optional native journal objectives are not implemented yet. Do not fake optional support by marking an objective complete when it has not been achieved.

## Persistence and security

The engine KVP homestead_posse_v1 stores one fixed household with one or two character IDs. Content resource KVP stores quest runs by definition key (members, stage, contributions, finished). RSG stores the actual per-character journal and reward state. Resource names and mission keys matter, regardless of the filesystem path.

The server checks membership, acting player position, routing bucket where relevant, active state, registered network IDs and tokens. Encounter death reports come from the network owner and are deduplicated; a zero server health value is not proof of death. This is a private-server trust model, not hardened public-server anti-cheat.

Completion mirrors RSG's existing payout path, including offline reconciliation. A hard crash during cash/database/KVP writes is not guaranteed atomic exactly-once. Do not claim otherwise. Back up the DB and FXServer KVP data.

## Known limitations

One fixed posse, no invite/switch/leave/reset UI; no independent arbitrary parties. No shared inventory. One linear stage at a time per mission. Optional objectives, individual combat counters in the journal and outcome-based dialogue are planned. Static props are local copies; combat enemies are networked; moving NPCs, escorts, vehicles and shared dialogue UI are not implemented. An unfinished encounter may reset after resource restart or losing a live entity. Existing quest IDs remain completed. Position and native behavior need live verification.

Prefer an objective-based runtime extension over adding mission-specific exceptions. See the roadmap for the next iteration.
