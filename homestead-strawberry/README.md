# Valentine Content 0.3.2

The legacy resource name homestead-strawberry is retained for compatibility with the existing KVP namespace and quest history. Content is now set in Valentine. Requires homestead-engine, rsg-core, rsg-target and rsg-npcdialog.

- A Late Wagon: Amos Reed, abandoned wagon, Nell Reed and return to Amos; $10 per member.
- The Missing Payroll: ask Amos “Heard about any other work?”, search southwest of Valentine, defeat three thieves, recover the ledger and return; $18 per member. The ledger is a logical quest flag, not a physical inventory item. Combat is mandatory in this baseline; see the planned redesign in the [quest guidelines](../docs/QUEST_DESIGN.md).

Mission files are in quests/. Shared positions for A Late Wagon are in config.lua. NPC/quest registration and dialogue are in server.lua. Keep stable IDs and use /hhpos for placement. /hhwagonstatus and /hhpayrollstatus show the current shared state.

See [architecture](../docs/ARCHITECTURE.md) for the engine API and [quest design](../docs/QUEST_DESIGN.md) before authoring content.
