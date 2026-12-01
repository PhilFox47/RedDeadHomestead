# Quest design guidelines

## Purpose

Red Dead Homestead is a cooperative Western adventure and life-sim, not a sequence of mandatory errands. Missions should feel like situations in a believable world: characters have motives, places tell stories, and player actions can matter. A small interesting quest is better than a long checklist. Build for short solo sessions as well as a shared evening.

## 1. Goals, not scripts

Define the necessary outcome, then ask which actions actually need to be mandatory. Finding a camp, dealing with its occupants and recovering an object are three different objectives. A player who retrieves a stolen book without fighting has succeeded just as much as a player who fights through the camp.

- Make genuinely necessary objectives required; make additional challenges optional.
- Keep objectives granular, with clear labels, independent counters and prerequisites.
- Allow parallel objectives and different solutions when sensible.
- Do not require unnecessary kills just to advance a stage. Never silently force a combat solution because the engine is easier to write that way.
- Optional goals should not appear failed just because the main goal advanced. Define when they expire (e.g. quest hand-in) and communicate the outcome.
- Only award extra money for optional actions if there is a good narrative/economic reason. Do not make violence the automatic optimal reward path.

## 2. Shared progress, independent players

The permanent posse shares Homestead missions. One member accepts on behalf of both. The other can be elsewhere, offline, or doing another quest. Each objective uses a participation mode:

| Mode | Meaning | Example |
| --- | --- | --- |
| any (default) | One member can complete the objective for all. | Recover a ledger, find a clue, talk to a witness. |
| all | Each member must contribute; time and location may differ. | Each obtains a personal item. |
| together | All members must be online and present at the relevant location. | A scene or mechanic that genuinely requires both. |

Only the acting player needs to be at an ordinary interaction. Turn-in is shared; each member receives the intended reward once, including after offline reconciliation. Individual inventory, finances and horses remain individual. A single-player session must be possible without changing the posse. Any together requirement must be explicit, justified and designed with solo/offline behavior in mind.

## 3. Exploration and world design

- For unknown destinations, prefer offset search areas, approximate directions, landmarks, visible clues and environmental storytelling. Never leak a hidden exact coordinate through a marker or GPS. For known places (e.g. Amos's home), exact markers are fine.
- Search radius should match the quality of the clue and terrain. Avoid vast empty circles and arbitrary hidden pixel hunts.
- Place locations with narrative and spatial logic: a missing person should not be standing within obvious reach of the worried quest giver. Space clues so the player actually investigates.
- Make the quest physically legible: an abandoned wagon, scattered cargo, a campfire or a witness should support what the dialogue says.
- Use /hhpos and live scouting for placement, ground level, roads, line of sight and collision. Document approximate positions as unverified until playtested.

## 4. Failure, recovery and immersion

A spawn failure, disconnected partner or missing entity must not permanently block a quest. Critical objects must have a retry or equivalent recovery route. Prefer fail-forward outcomes; a failed optional objective is not a failed mission. Never count a missing entity as killed. A reset must not erase unrelated quests or award money again.

Keep props, bodies and NPCs plausible across phase transitions; remove them out of sight when no relevant player is nearby. Handle resource stops, disconnects, streaming and cleanup. Networked entities have a single authoritative encounter; cosmetic props may be local if their state is synchronized.

## 5. Characters, dialogue and consequences

Give each quest giver a concrete motive, a distinctive voice and something at stake. Write concise, period-appropriate English dialogue; let the environment convey some of the information. Provide context before an objective and believable reactions afterwards.

Record observable outcomes, not assumptions. A survivor count of unknown status is not proof that someone was spared or escaped. Use stored outcomes for dialogue variation and, where useful, later callbacks. Maintain the same outcome for both players. Avoid fake choices that always lead to the same response, or branches that promise more than the engine supports.

## 6. Rewards and pacing

Rewards should reflect difficulty, travel, time, risk and the actual server economy, not arbitrary inflation. Keep both posse members' reward eligibility consistent. Progression should give players reasons to explore, build a home and return to recurring characters. Avoid repetitive fetch quests without a narrative or mechanical twist.

## 7. Quest design template

Before implementation, define:

- Title, premise, quest giver, location and motivation.
- Required objectives, optional objectives, dependencies and participation modes.
- Discoverable world clues and marker policy for each phase.
- Encounters, alternate routes, retries and fallback behavior.
- State/outcome variables, dialogue variants, rewards and consequences.
- Entity spawn/cleanup rules and what persists across disconnects/restarts.
- Solo, separated coop and together playtest cases, including technical failures.

## 8. Reference implementation: The Missing Payroll (0.2.0)

```text
Find the camp (required; search area, no exact marker)
    |
    +-- Defeat the bandits (0/3, optional)
    |
    +-- Recover the ledger (required)
           |
           +-- Return the ledger to Amos (required)
                   |
                   +-- Resolve combat outcome: 0 / 1–2 / 3 confirmed kills
```

Camp discovery is independent of combat and unlocks both the optional bandit counter and the ledger interaction. Recovering the ledger unlocks return, even if no enemy spawned. Combat may remain active until hand-in. Amos reacts to the confirmed count; do not claim survivors died or escaped if their status is unknown. The core reward is the same ($18 per member).

Implemented in 0.2.0 with required discovery and recovery in the native RSG journal, optional combat in a separate HUD, and a return/turn-in phase at Amos. The quest keeps the original search area and $18 reward. Confirmed kills are saved individually, including across encounter retries. Dialogue reacts to the frozen confirmed outcome after hand-in. Live verification is still pending; see [testing](TESTING.md).
