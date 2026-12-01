# Testing and playtesting

Tests are deliberately separated from real RedM verification. Never describe a mock as proof of native behavior or successful database persistence.

## Offline tests

Use Lua 5.4 and a local checkout of the compatible rsg-npcdialog source (baseline 3.1.1). The validator is used directly from that external source; the repo does not redistribute RSG.

Run from repository root:

```sh
lua5.4 tests/coop.lua "/path/to/rsg-npcdialog"
lua5.4 tests/encounters.lua "/path/to/rsg-npcdialog"
```

Use lua instead if that executable is Lua 5.4. Parse each Lua source with luac -p (one file per invocation). The tests simulate server events, quest API and network entities, and invoke the actual RSG validator. Do not run them as RedM resources.

The regression suite covers shared acceptance, independent actions, outsider rejection, offline sync/payout, repeated sync, all/together checks, marker distribution, encounter registration and deduplication, zero server health regression, and offset search markers. 0.2.0 additionally exercises graph discovery, dependency rejection, parallel optional/recovery objectives, zero/partial/full outcomes, independent turn-in, offline payout, persistent confirmed slots, missing enemy retry, cancellation after completion and client HUD/fallback state. Both scripts passed locally under Lua 5.4 with the supplied RSG 3.1.1 validator. These are targeted mocks, not comprehensive integration tests; real NUI, native combat, networking and DB/KVP behavior remain to be verified in RedM.

## Live checklist

- Load both resources with no errors, enroll only if necessary, check existing progress.
- Accept from one member, partner far away/offline; verify shared journal.
- Progress independently; reconnect an offline partner and confirm sync.
- Verify interaction distance, required participation mode, turn-in and reward exactly once in ordinary operation.
- Verify markers, model placement, collision, visible cleanup, network ownership, NPC AI and no duplicate spawns.
- Test restart/disconnect during a mission; document recovery behavior.
- Test one deliberate failure (missing prop, missing enemy, partner offline), plus regression of previously working quests.

For 0.2.0 test the payroll route without combat, partial and full combat, missing/unregistered enemy, parallel objectives, partner at a different location, correct optional counter/hand-in and outcome dialogue. The v2 quest has a new ID so the old completed v1 does not block the first new playtest. Use isolated fixtures for repeated outcomes; do not delete live progress. The required journal must become ready with incomplete optional goals. Check the separate HUD (toggle /hhobjectives), its position relative to other UI, and /hhrecover near the supplies if the model fails. Confirm the search circle remains until recovery and the only exact marker afterwards is Amos.

## Reporting

Include commit/version, environment, commands, results, errors and untested areas. Distinguish syntax, validator, mocked logic and live results. Do not change the live DB or delete persistent KVP just to repeat a test. Use isolated test IDs or a dedicated test server when necessary.
