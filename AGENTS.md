# Red Dead Homestead — contributor instructions

Read this file and the linked documentation before making changes. These instructions also apply to AI-assisted development.

## Product goal

Build a relaxed, story-rich, private RedM PvE adventure for one or two players. Playing the game is the goal; building a huge framework is not. Add reusable mechanics when an actual quest needs them. Preserve working features and avoid unnecessary dependencies or speculative architecture.

## Required reading

- [Quest design](docs/QUEST_DESIGN.md) before writing or modifying missions, NPCs, dialogue or world encounters.
- [Architecture](docs/ARCHITECTURE.md) before changing engine behavior.
- [Testing](docs/TESTING.md) before publishing changes.
- [Installation](docs/INSTALLATION.md) when changing deployment, resource names or persistence.
- [Roadmap](docs/ROADMAP.md) for the next agreed feature.

## Non-negotiable rules

1. Shared progression, independent players. One posse member can accept, progress and turn in a normal mission for the whole posse, regardless of partner location or online state. Require both only with an explicit gameplay/story reason. Use any/all/together appropriately.
2. Model goals rather than prescribed actions. Do not require combat, a particular kill count or a particular route unless necessary for the story. Separate discovery, combat and recovery. Optional objectives must not block completion. Prefer meaningful alternative solutions and fail-forward behavior.
3. Search areas for unknown locations, exact markers for known destinations. A search circle must not reveal the actual target through its center, GPS or journal.
4. Use physical, readable world clues. Do not instantly despawn visible props or NPCs when a phase changes. Design cleanup, retries and fallbacks with the mission.
5. The server owns progression and rewards. Validate membership, active objectives, acting player location, routing bucket, registered entities and event identity; deduplicate actions and kills. Client death reports are observations, not proof of arbitrary kill counts. Never treat missing entities or unsynchronized health as deaths.
6. Keep reusable logic in the engine, narrative content in content resources. Do not patch upstream RSG without an explicit decision. Verify actual local or versioned upstream APIs; never invent natives or exports.
7. Keep existing resource names, quest IDs and KVP keys stable unless a documented, intentional migration/reset is agreed. Never reset live progression to make a test easier. New test IDs are acceptable only for clearly designated tests. Protect DB and KVP storage.
8. Keep player-facing dialogue natural, period-appropriate English. No modern slang in-world unless justified; avoid repetitive exposition and artificial grind.
9. Do not commit secrets, runtime state, credentials, personal IDs, private server configuration or third-party resource archives.
10. Test the change and report actual coverage and limits. Offline mocks are not a RedM playtest. Update relevant docs/changelog and versions when behavior changes.

## Git workflow

Main is the deployment branch. Import or small reviewed changes may be committed directly when explicitly requested. For substantial changes, use a short-lived feature branch and a pull request; inspect the diff, test, then merge when approved. Do not silently deploy to the live server or rewrite history. Keep commits coherent and avoid unrelated refactors.

For new quests, document the premise, required/optional objectives, dependency graph, failure/recovery behavior, participation modes, dialogue outcomes, rewards, and a short solo/coop playtest. Do not present planned API features as implemented. Any exception to these rules should be justified in the quest design or PR.
