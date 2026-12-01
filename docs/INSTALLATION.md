# Installation and updates

## Requirements

A running RedM / FXServer server with OneSync, RSG Core, rsg-target, and rsg-npcdialog (baseline validator version 3.1.1). The repository does not install these or MariaDB. You also need Git.

## Existing Windows installation

This repository is intended to be cloned directly into the resource group, not into a nested directory named RedDeadHomestead. Paths below match the example installation.

1. In txAdmin Live Console, stop content first, then engine:

```text
stop homestead-strawberry
stop homestead-engine
```

2. Back up the database, FXServer runtime/KVP storage and both original resources. The KVP store is outside the source folders; do not delete or reset it. If other resources are running from the group, stop those or the server before moving the whole group.

3. In PowerShell, inspect the target first:

```powershell
$group = 'H:\RedDeadHomestead\server-data\resources\[homestead]'
Get-ChildItem -LiteralPath $group -Force
```

If the directory already contains a Git checkout, do not clone over it. Inspect the remote/status instead. If it contains only the two Homestead resources, use the following to move the old group outside the resource tree and clone a clean checkout. If other custom resources exist, keep them and restore them separately before starting the server; do not accidentally commit them. Do not run these commands against an existing Git checkout.

```powershell
$backup = Join-Path 'H:\RedDeadHomestead\backups' ("homestead-before-git-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
Move-Item -LiteralPath $group -Destination $backup -ErrorAction Stop
git clone https://github.com/PhilFox47/RedDeadHomestead.git "$group"
if ($LASTEXITCODE -ne 0) { throw 'Clone failed; original group is in backup. Do not start resources yet.' }
git -C "$group" status --short --branch
```

Fresh installs can clone straight into an empty or nonexistent group directory. The cloned root should contain homestead-engine and homestead-strawberry directly, each with fxmanifest.lua. The docs and tests have no manifest and are not RedM resources.

4. Keep server.cfg start order after RSG dependencies:

```cfg
ensure homestead-engine
ensure homestead-strawberry
```

5. In txAdmin:

```text
refresh
ensure homestead-engine
ensure homestead-strawberry
```

Look for successful mission registrations for A Late Wagon and The Missing Payroll (engine 0.2.0). Existing posse and A Late Wagon state remain compatible when KVP/database and resource names are unchanged. Payroll v2 intentionally has a new test quest ID/key; its v1 data is not deleted or migrated and the old definition is no longer registered. No SQL import or new enrollment is required for an existing posse.

## Future updates

Stop content, then engine before changing live files. Ideally update between play sessions, not during an active encounter. From PowerShell:

```powershell
$group = 'H:\RedDeadHomestead\server-data\resources\[homestead]'
git -C "$group" status --short --branch
git -C "$group" pull --ff-only
```

If tracked files are locally modified, save/commit intentional changes before pulling; never use a destructive reset as a default solution. Stop if Git reports a conflict or pull failure. After a successful pull, run refresh and ensure both resources again in order. Git updates files; it does not reload running Lua scripts. Record the previous commit (git rev-parse HEAD) and back up state before updating. Roll back to a known commit only after reviewing persistence compatibility; restore database/KVP backups if required.

Do not store secrets in the repository. Avoid git add . in a live resource directory containing unrelated files.

## First-time posse enrollment only

Both intended characters must be connected once, anywhere on the map. In the server console:

```text
hhposse
hhposse ID1 ID2
```

Use the actual server IDs shown by the first command. Membership is fixed for this release. For a permanently single-character server, use only ID1. Do not do that if you intend to play together. No proximity restriction; do not re-enroll after updates.

## Debugging

- /hhpos: current coordinates and heading in F8.
- /hhwagonstatus: A Late Wagon journal / membership / stage.
- /hhpayrollstatus: The Missing Payroll journal / membership / stage.
- /hhobjectives: toggle the passive optional-objective HUD.
- /hhrecover: alternate recovery interaction near a missing quest prop, only for objectives with fallback enabled; position and progress are still validated server-side.
- F8 and txAdmin: inspect errors before restarting or deleting state.
