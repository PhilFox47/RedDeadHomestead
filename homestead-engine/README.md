# Homestead Engine 0.2.0

Reusable mission, posse, encounter, entity and UI modules for RedM and RSG. Load the engine before content. See the root [installation guide](../docs/INSTALLATION.md), [architecture](../docs/ARCHITECTURE.md), [testing](../docs/TESTING.md) and [changelog](../CHANGELOG.md).

0.2.0 adds opt-in objective graphs, independent required/optional progress, discovery, saved encounter counts and a separate passive optional-objective HUD. Original linear missions are still supported. Use /hhobjectives to toggle the HUD. /hhrecover is a proximity-validated alternate interaction for explicitly fallback-enabled investigations. RSG 3.1.1 native objectives are always required; optional goals are not added to that journal. One encounter per graph mission is supported for now.

Keep the engine resource name, content resource names, IDs and KVP keys stable. Never delete persistent storage to replay a mission. No RSG source modification is required. Offline regression tests and original RSG validator passed; live verification pending. The private-server death-report trust model and crash-atomicity limitations still apply.
