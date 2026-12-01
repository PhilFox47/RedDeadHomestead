# Changelog

## Engine 0.2.0 / Content 0.4.0

- Added opt-in objective graphs with independent required/optional state, dependency validation, proximity discovery and parallel availability; retained linear compatibility.
- Redesigned The Missing Payroll: find camp, optional bandits (0/3), recover ledger, return to Amos. Outcome-specific post-turn-in dialogue and unchanged $18 per member.
- Added separate passive optional objective HUD and `/hhobjectives`; RSG native journal tracks required goals only.
- Confirmed enemy slots persist through retry/restart; missing enemies never count as kills. Optional progress freezes on completion. Prop creation retries and `/hhrecover` provides a proximity-validated alternate recovery interaction.
- Deliberate new payroll v2 test quest ID/key; old data is retained but old definition no longer registered. No migration; A Late Wagon/posse unchanged.
- Lua 5.4 syntax, original RSG 3.1.1 validator and extended offline regression suite passed. Live RedM and NUI verification pending.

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
