# Homestead Tutorial 0.3.0

A New Life on the Frontier: eighteen individual onboarding quests from Walter Whitmore and Dr. Edwin Mercer in Valentine. All state belongs to rsg-npcdialog 3.1.1 and is per character; no Homestead posse state, SQL migration, custom items or upstream patches. Existing story quests are untouched.

## Installation

After merging/deploying the branch, add `ensure homestead-tutorial` below the existing Homestead resources in server.cfg, then `refresh` and `ensure homestead-tutorial` in txAdmin. Dependencies must already be running. Look for the registration message for eighteen quests. This resource is opt-in; it is not started merely by pulling the repository.

Walter's initial position is an **unscouted estimate** near the existing Valentine wagon scene. The model is from the installed dialogue documentation, not live-tested here. If necessary use /hhpos at the desired standing position, edit config.lua and restart only homestead-tutorial. Existing quest IDs remain stable. Doctor Mercer uses the upstream RSG Medic Valentine office point as a provisional standing position; check heading, collision and height. The bank visit uses the public Valentine bank reference, not a verified local coordinate. The tutorial does not install a pump or add shop stock. The orientation visit uses Amos's existing configured position; it requires no conversation with Amos and no active story quest.

## Quest design

| Quest | Required objectives (any order within a quest) | Reward |
|---|---|---|
| Welcome to Valentine | Target/dialogue, radial/HUD, journal/navigation self-reports; one server-checked visit near Amos | Access to other tutorials |
| Bread and Butter | Store inspection/provisions, inventory/hotbar, consumption self-reports | Knowledge |
| A Faithful Companion | Stable, call/ride/dismiss, stats/care, tack self-reports | Knowledge |
| Dressed for the Frontier | Wardrobe and outfit self-reports | Knowledge |
| A Penny Saved | Bank visit, account, transactions and service self-reports | Knowledge |
| Water for the Road | Canteen, refill and safe drinking self-reports | Knowledge |
| The Price of Living | Condition, supplies and emergency self-reports at Dr. Mercer | Knowledge |

Welcome is the only prerequisite. The seventeen follow-up quests are independent. There are no optional tracked objectives, combat, forced purchases, payments or repeatable reward loops. Each confirmation records exactly one native talk objective, **not proof** that the corresponding UI or gameplay action occurred. Visit is checked by the upstream server. Technical instructions are clearly separated from Walter's period dialogue. Completed or not-yet-unlocked lessons remain readable; confirmations only appear while active. No flags are used; abandon/reaccept follows RSG behavior.

Existing supplies, horse and clothing are valid. If a configured shop, wardrobe or horse is not available, return later without claiming completion; the tutorial does not fix upstream configuration. Walter and Dr. Mercer each stay at one location, all NPC/marker lifetime is upstream-managed. No mission-specific entities or cleanup.

Controls are based on the owner's installed config output for inventory 3.6.0, target 3.1.0, radial 3.3.0, HUD 3.4.1, stables 3.7.3 and npcdialog 3.1.1. Mapped defaults may differ from personal bindings. Banking is owner-confirmed; medicine and canteen/wells require live verification. Doctor Mercer is an advice/quest NPC, not a healing service. Native /automedic remains responsible for emergency rescue if enabled. References: https://www.rsgcore.com/docs/rsg-banking/ ; https://www.rsgcore.com/docs/rsg-medic/ ; https://www.rsgcore.com/docs/rsg-canteen/ ; https://github.com/Rexshack-RedM/rsg-medic/blob/main/shared/config.lua . Local settings may differ.

## Chapter II: Making a Living

Walter's main dialogue now has separate chapter menus, with Chapter II split into field work and industry to stay below the upstream limit of nine choices and 100 nodes per NPC. The original quest, objective, NPC and lesson node IDs are unchanged. Chapter II is independently available after Welcome; no other Chapter I lesson is mandatory. Each new quest has three native talk objectives (self-reported practice), no new visit coordinates, no payout, no forced purchases. The underlying RSG contracts, property, money and items remain individual and controlled by upstream. No new hard dependency, item registration, NPC spawn, shop edits or event hooks are introduced.

| Quest | Required exercise reports | Upstream resource(s) |
|---|---|---|
| Living Off the Land | Hunt and recover game; Butcher or trapper; Sell or keep your harvest | hunting |
| Something's Biting | Rod and bait; Cast and hook; Reel and use your catch | fishing / fishmonger |
| A Fire in the Wilderness | Stove or campfire; Cook and collect food; Crafting book | cooking / crafting |
| Honest Work | Wanted board; Track and apprehend; Deliver or abandon | bountyhunter |
| Special Delivery | Foreman and contract; Deliver the wagon; Payment and return loads | deliveries |
| Mother Nature's Bounty | Find and pick herbs; Mortar and pestle; Use or trade herbs | herbalist |
| Timber! | Tools and trees; Chop and process logs; Trees and wagon sales | lumberjack |
| Beneath the Surface | Foreman and mine lease; Workers and upkeep; Smelting | mining / smelting |
| All That Glitters | Gold pan and river; Pan for gold; Move on and use the result | goldpanning |
| Seeds of Tomorrow | Seeds and placement; Water and fertiliser; Harvest and future care | farming / wellpump |
| Sweet as Honey | Hive and queen; Feed, water and smoke; Honey and beeswax | beekeeper |

References: public README files of [Rexshack-RedM](https://github.com/Rexshack-RedM) resources listed above and [fishing DOCS/config](https://github.com/Rexshack-RedM/rsg-fishing). Fishing default keys are upstream, not verified local bindings. The owner confirmed hunting and bounty hunting; other Chapter II activities are not locally confirmed. The scripts do not configure missing merchants, tools, jobs, stations or pumps. If an exercise cannot be done because of missing local setup, leave it active and return; do not falsely confirm completion. Inspection alternatives are explicit for expensive/long-running systems (mine lease, crop growth, colony growth). No time estimates, yields or prices are hardcoded.

Live check for each new quest: open both menu levels, accept as A only, confirm B has no progress, practice each available exercise, confirm one reply twice (must not increment twice), reconnect and finish; review completed instructions. Verify all 11 names are accessible, old lesson progress is preserved, missing local services don't block other quests and the native systems pay at most their own normal reward. Test with both players acting independently; no shared tutorial payout or requirement for both to be online.

## Testing

Run `lua5.4 tests/tutorial.lua` from repo root for pure definition checks. This is not a substitute for the upstream validator or a live test. Live checklist:
- Verify registration, model, ground position, targeting and NPC blip.
- Accept Welcome on character A, verify B has no progress. A and B can both accept and do exercises in different orders.
- Confirm a lesson twice; it must only count once. Visit Amos with one character; the other's visit must remain incomplete.
- Turn in Welcome only when all four objectives are done. Verify seventeen follow-ups unlock independently, no money/items are taken or awarded.
- Abandon/reaccept an incomplete tutorial, reconnect and restart the resource; check native journal persistence and completed lesson review.
- Restart rsg-npcdialog and ensure registration is restored (or ensure homestead-tutorial if dependency stop cascades).
- Verify each exercise on the actual local shop, horse and wardrobe setup; check existing posse story progress is unchanged.
- Check bank visit in the actual interior and test deposit/withdrawal with a small sum if affordable. Confirm that there is no duplicate payout.
- Check doctor placement and independent medicine quest acceptance; verify no action heals, consumes items, changes jobs or revives. Check existing native emergency options without deliberately injuring either player.
- Verify canteen item is registered and stocked, pump targeting or shallow-water fill works, metadata changes and clean water/purification works. If any are unavailable, keep the quest open; document local configuration before enabling a concrete pump marker.

Rollback: stop homestead-tutorial and remove its ensure line; leave its native quest records intact. No DB reset.
