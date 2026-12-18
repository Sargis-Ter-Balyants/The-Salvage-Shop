# Implementation status

The Salvage Shop is playable from Grandfather's letter through the Museum of Forgotten Things. Godot 4.7.2 is the verified development engine. The game includes the offline catalog, the interactive restoration bench, and the shop management loop.

| Phase | Status | Evidence |
|---|---|---|
| 1. Project, architecture and benchmark | Completed | Main scene, development standards, and rendered benchmark |
| 2. Workshop, lighting and asset foundation | Completed | Five room variants, seven physical stations, camera and weather, reusable asset builders |
| 3. Tin Robot loop | Completed | Pointer-driven tutorial through the first choice and upgrade, plus storage and save tests |
| 4. Restoration and persistent progress | Completed | Seven interactive recipes, saved contact, styling and testing feedback, before-and-after review |
| 5. Full collectible library | Completed | 60 typed definitions and original models, 120 rendered catalog views |
| 6. Inventory, display and collections | Completed | Search, filters, sorting, favorite protection, capacity, slot swapping, and eight milestone sets |
| 7. Economy, customers and market | Completed | Five illustrated sourcing routes, direct purchases and crates, recovery paths, eight customers, daily market |
| 8. Workshop progression and research | Completed | Five physical stages, 25 upgrades, and three research branches |
| 9. Expeditions, assistants and offline progress | Completed | Persistent time-based jobs, bounded catch-up and idempotent claims |
| 10. Tutorial, narrative and objectives | Completed | Story finale, 35 achievements, three daily tasks, and a weekly challenge |
| 11. Interface, accessibility, and sound | Completed | Responsive pages and navigation, separate sound buses, synthesized Foley, music, and configurable interaction assistance |
| 12. Regression and balance | Completed | 379 core checks, 30 deterministic economy runs, model and workshop checks, and pointer and interface scenarios |
| 13. Rendered visual QA | Completed | Three refinement passes, 34 integrated captures, and seven requested layout sizes |
| 14. Export and profiling | Completed | Signed Android debug APK, verified PCK, macOS and Linux export settings, Apple M2 profile |
| Physical Android and iOS verification | Blocked | ADB found no attached device. The Mac has no Android emulator. iOS signing and device launch were outside this local verification. |

The bench uses shared projected regions and localized material feedback. Tin Robot and Wooden Radio have individually articulated service covers. The timing bands in the brief are playtest targets. Scripted input verifies reachability and persistence, and does not measure natural player pace. See [Testing](TESTING.md), [Performance](PERFORMANCE.md), and [Export](EXPORT.md) for commands and evidence.
