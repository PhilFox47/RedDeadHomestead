# Homestead Engine 0.1.3

Reusable mission, posse, encounter, entity and UI modules for RedM and RSG. Load the engine before content. See the root [installation guide](../docs/INSTALLATION.md), [architecture](../docs/ARCHITECTURE.md), [testing](../docs/TESTING.md) and [changelog](../CHANGELOG.md).

0.1.3 changes death detection only relative to 0.1.2: zero server health is no longer treated as death. The network owner observes IsEntityDead and the server validates and deduplicates reports. This private-server trust model is not cheat-proof. Live RedM confirmation is pending. The current runtime still requires all ordered stages; optional objectives are planned for 0.2.0.

Keep the engine resource name, content resource names, IDs and KVP keys stable. Never delete persistent storage to replay a mission. No RSG source modification is required.
