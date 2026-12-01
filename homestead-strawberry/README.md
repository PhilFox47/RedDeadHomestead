# Valentine Content 0.4.0

The legacy resource name homestead-strawberry is retained for compatibility with the existing KVP namespace and quest history. Content is now set in Valentine. Requires homestead-engine 0.2.0, rsg-core, rsg-target and rsg-npcdialog.

- A Late Wagon: Amos Reed, abandoned wagon, Nell Reed and return to Amos; $10 per member. Existing ID/key unchanged.
- The Missing Payroll v2: ask Amos “Heard about any other work?”, find the hidden camp southwest of Valentine, optionally defeat up to three bandits, recover the ledger and return; $18 per member regardless of combat. The ledger is a logical quest flag. The optional counter remains active until hand-in; Amos reacts to zero, partial or full confirmed kills. The new v2 ID/key is a deliberate replay revision; no old v1 data is deleted or migrated. The retired v1 definition is not registered.

Mission files are in quests/. Shared positions for A Late Wagon are in config.lua. NPC/quest registration and dialogue are in server.lua. /hhpos captures placement; /hhwagonstatus and /hhpayrollstatus show shared state. /hhobjectives toggles the optional HUD and /hhrecover works near the ledger location if the crate fails.

See [architecture](../docs/ARCHITECTURE.md) for the engine API and [quest design](../docs/QUEST_DESIGN.md) before authoring content. Live 0.2.0 playtest pending.
