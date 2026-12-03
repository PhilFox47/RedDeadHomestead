# Red Dead Homestead

A cooperative PvE adventure for RedM and RSG Core. One shared frontier, a shared story, and independent players. Built for a small private household server, not a public roleplay economy.

**Baseline:** Homestead Engine 0.1.3 + Valentine Content 0.3.2. Early development; live testing is essential.

## What is here

- `homestead-engine/` — reusable mission runtime, persistent posse, quest synchronization, world props, encounters, markers and developer tools.
- `homestead-strawberry/` — the original content resource (now set in Valentine). The resource name is intentionally retained to preserve persisted quest data.
- `homestead-tutorial/` — opt-in, individual onboarding quests (0.2.0); see [tutorial installation](homestead-tutorial/README.md).
- `docs/` — installation, architecture, quest design, testing and roadmap.
- `tests/` — offline Lua regression tests with mocked RedM/RSG services and the original RSG quest validator (provided separately).

The repository root is intended to be the server's `resources/[homestead]` group. It is not a full FXServer installation.

## Getting started

Requires RedM with OneSync, RSG Core, rsg-target and rsg-npcdialog (validated against 3.1.1). Install those separately; this repository does not ship RSG or server secrets.

See [Installation and updates](docs/INSTALLATION.md) for cloning, preserving existing state, updating safely and creating the permanent posse.

Start after the RSG dependencies:

```cfg
ensure homestead-engine
ensure homestead-strawberry
```

## Current quests

| Quest | Location | Gameplay |
| --- | --- | --- |
| A Late Wagon | Valentine | Investigate a wagon, find Nell, return to Amos. |
| The Missing Payroll | Outside Valentine | Search an area, fight three bandits, recover a ledger, return to Amos. |

Shared quest acceptance, progress and turn-in work even when posse members are apart. Offline members are synchronized on login. The current payroll quest is still linear; the optional combat redesign is planned for 0.2.0.

## Project documentation

- [AGENTS.md](AGENTS.md) — mandatory project rules for contributors and coding agents.
- [Quest design guidelines](docs/QUEST_DESIGN.md) — the intended gameplay standard.
- [Architecture and API](docs/ARCHITECTURE.md) — current implementation and constraints.
- [Testing and playtesting](docs/TESTING.md) — how to verify changes.
- [Roadmap](docs/ROADMAP.md) — next work and acceptance criteria.
- [Changelog](CHANGELOG.md) — version history.

Game-facing text, identifiers, code comments and documentation are in English. Do not commit credentials, runtime data, personal character IDs, database dumps or third-party resources. No license has been selected yet.
