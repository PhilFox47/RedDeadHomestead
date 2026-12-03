# Changelog

## Tutorial 0.3.0 — 2026-12-03

Added all eleven Chapter II Making a Living tutorials (33 native self-report objectives), including hunting, fishing, cooking/crafting, bounties, deliveries, herbs, lumber, mine management/smelting, gold panning, farming and beekeeping. Split Walter's menus by chapter and work category to respect native dialogue limits. Preserved existing quest/objective/node IDs. No upstream patches, added hard dependencies, rewards, item/merchant setup or new coordinates. Live availability and validator tests pending.

## Tutorial 0.2.0 — 2026-12-03

Added A Penny Saved, Water for the Road and The Price of Living; permanent advice NPC Dr. Edwin Mercer with native quest dialogue, and Walter's referral. New bank visit and nine self-report objectives. Existing quest/objective IDs are unchanged. No treatment service, new pump, forced purchase, payout or RSG patch; local medicine and canteen configuration and NPC placement still need playtesting.

## Tutorial 0.1.0 — 2026-12-03

Added opt-in Walter Whitmore onboarding with four per-character quests, native visit and self-reported practice objectives, and replayable advice. No changes to the existing engine or story content. NPC placement and live RSG integration require playtesting.

## Repository baseline — 2026-12-01

Imported the Lua source of Engine 0.1.3 hotfix and Valentine Content 0.3.2 without gameplay changes. Added project documentation, guidelines and portable regression tests. No migration, no RSG source import.

### Engine 0.1.3

Encounter death hotfix. Replaced server-health-based death detection with deduplicated reports from the owning client (IsEntityDead), validated against the active encounter, membership, location, model, tag, routing bucket and network owner. Offline tested; live confirmation pending. Content unchanged.

### Engine 0.1.2 / Content 0.3.2

Added displaced search-radius markers, shared network encounters and decorated camps. The Missing Payroll added with three enemies and a ledger recovery. Basic live search, encounter and hand-in worked; premature combat completion was reported and fixed in 0.1.3.

### Engine 0.1.1 / Content 0.3.1

Persistent household posse, independent shared quest actions, offline synchronization and rewards, partner map markers, any/all/together participation. Owner reported successful live test.

### Engine 0.1.0 / Content 0.3.0

Extracted reusable modules from the working Valentine prototype; separated narrative definitions and added distance-based cosmetic cleanup.

### Earlier prototypes

A Late Wagon started in Strawberry, moved to Valentine, and established shared acceptance/progress/reward proof of concept. These older ZIPs are not included in this repository.
