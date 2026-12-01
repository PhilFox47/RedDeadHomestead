# Roadmap

The roadmap is a living record of agreed next steps, not a promise of implementation.

## Baseline (engine 0.1.3, content 0.3.2)

- Permanent household posse, shared acceptance/progress/turn-in, offline reconciliation and partner markers: previously playtested by the project owner in 0.1.1.
- Static props, investigation, offset search areas, spawned network enemies: basic live behavior reported working.
- Encounter death hotfix: offline verified, real RedM confirmation pending. Previous 0.1.2 incorrectly treated zero server health as death.

## Next: 0.2.0 — non-linear quest design

Replace the single stage cursor with reusable independent objective state and dependencies. Keep existing working behavior and stable IDs unless a deliberate test reset is agreed. The owner previously indicated no migration was needed for the early test quests; do not apply that as a blanket rule for future data.

Acceptance criteria:

- Distinct discovery, encounter and recovery objectives; parallel availability after discovery.
- Required vs optional completion, individual counters, dependency validation (including invalid references and cycles), persistent outcomes.
- The Missing Payroll: discover camp; optional defeat bandits (0/3); required recover ledger; return to Amos even if none killed or spawn fails.
- Optional combat stays active until hand-in; Amos responds to 0, 1–2 or 3 confirmed kills. Core reward unchanged.
- Correct shared/offline progress, server-side validation, deduplication and recovery.
- RSG quest journal compatibility or honest separate optional-objective UI. Never mark optional kills complete artificially.
- Live playtest plus regression suite.

## Later (in gameplay-driven order)

- World building: multiple clues, improved sites, fallback interactions, level placement tools, natural cleanup.
- Living NPCs: shared moving NPCs, escorts, vehicles, ownership and recovery.
- Encounters: richer AI behavior, rescue missions, ambushes, alternative approaches.
- Campaign: recurring characters, consequences, homestead/ranch progression, meaningful rewards.
- Reliability: reset/abandon UX, safer state/payout transactions, more robust testing as the game grows.

Avoid building a general-purpose editor or huge framework before a real mission demonstrates the need.
