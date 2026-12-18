# Architecture

`project.godot` launches `scenes/ui/salvage_shop.tscn` with the Mobile renderer. `SalvageShop` composes the local game service, the workshop camera and scene, the shop audio player, the recipe controls, and the screen router. All game transactions flow through the same renderer-independent API used in the core tests.

| Code | Responsibility |
|---|---|
| `scripts/core` | Catalog resources, owned-instance state, transactions, workshop and trade rules, timed progress, migration, and durable saves |
| `data` | Object definitions and character art |
| `scripts/workshop` | Room geometry, displays, lights, weather, camera, and selectable physical stations |
| `scripts/objects` | Original geometry construction, materials, animations, and cached thumbnail rendering |
| `scripts/restoration` | Interactive projected surface markers, gesture validation, progress, and localized finish feedback |
| `scripts/ui` | Responsive HUD and shop sheets, settings, confirmations, and deterministic launch scenarios |
| `scripts/audio` | Cue playback, ambience, music, and bus-level settings |

Owned objects retain persistent instance IDs, condition, recipe state, and assignment. Static object definitions are loaded into typed resources, indexed by slug, and shared between systems. Views use official service methods for all player transactions. The debug scenario runner operates on a separate, unsaved game instance.
