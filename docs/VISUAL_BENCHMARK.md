# Workshop visual benchmark

The baseline benchmark contains the workshop, vintage radio, Tin Robot, task lamp, tools, shelves, window, blueprints and photographs. The main game scene overlays the playable HUD. A room-only harness isolates geometry, composition and render metrics from UI and thumbnail rendering.

## Improvement passes

1. **Composition.** The first 1280 × 720 render showed the workbench clearly but trimmed the roof corner and placed a long exterior shadow across the foreground. The revised camera widened the view and lifted the framing. The steeper sun softened the shadow silhouette and left more space for the workshop navigation.
2. **Materials and detail.** The second render checked the brightened fill, softened grain and cabinet proportions at all five workshop stages. The third pass added worn surfaces to the shed, brass panel trim to the artisan workshop and a patterned runner to the museum. Larger cabinets hold actual restored objects across four groups.
3. **Interaction framing.** The inspection camera puts the mount at the center while leaving room for touch controls. The harness verifies projection after the camera moves, station selection, suppressed navigation during restoration and reduced-effects behavior. The integrated game QA covers the HUD and restoration controls.

| View | First capture | Revised room capture |
| --- | --- | --- |
| Opening | [Original opening](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/workshop-composition-v1.png) | [Revised opening](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/workshop-composition-v3.png) |
| Inspection | [Original damaged robot](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/workshop-bench-v1.png) | [Revised bench](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/workshop-bench-v3.png) |
| Museum | [First museum, six models](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/workshop-museum-v1.png) | [Revised museum, 24 models](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/workshop-final/workshop-stage-5.png) |

## Reproduce

```sh
godot --path . --script res://tools/workshop_qa.gd --resolution 1280x720
godot --headless --path . --script res://tools/workshop_qa.gd -- --check
```

The rendered command saves the five stages, restoration and evening rain to `user://workshop_qa`. Pass `-- --out /absolute/capture/directory` to choose another folder. It logs draw calls, primitives, video memory, node counts and presented frame interval for each capture.

## Room-only performance

The final sampling fixture rendered in Godot 4.7.2 Forward Mobile on Apple M2 with Metal at 1280 × 720 and vertical sync. These are mean presented frame intervals over 45 frames after warmup. Node counts and frame memory include the room harness. Platform and frame pacing limits mean this table cannot establish Android performance.

| Scene | Frame interval | Draws | Primitives | Video memory |
| --- | ---: | ---: | ---: | ---: |
| Opening | 17.07 ms | 149 | 112,374 | 73.9 MiB |
| Tin Robot restoration | 16.69 ms | 175 | 101,004 | 73.9 MiB |
| Museum with 24 distinct displayed objects | 16.71 ms | 293 | 309,410 | 82.0 MiB |

The first opening render measured 369 draws. Merging the home bench props by material reduced the number of draws to 149 after the other room revisions. Displayed models use the same batching approach and genuine restored materials. The inspected item remains individually articulated.

The 1024 × 768 fixture kept the room inside the frame at 4:3. The camera expands its orthographic framing on narrower aspect ratios while preserving the inspection center. [Tablet opening capture](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/workshop-tablet/workshop-opening.png)

## Full game captures

The integrated captures include the start menu, the stages from shed to museum, inventory and journal, all seven bench interactions, sourcing, market, orders, upgrades, settings, and the sell-or-display decision. All screenshots below are from rendered Godot sessions.

- Opening controls and bench composition before the final interface pass. [Opening baseline](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/pass-1/opening.png) · [Restoration baseline](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/pass-1/tin-robot-damaged.png)
- Final readable HUD and management layouts, with physical exhibits and illustrated sourcing routes. [Workshop stages and management screens](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/workshop-and-screens.png)
- Surface interactions, tool marks, replacement sockets, and the restored reveal. [Restoration and sell-or-keep screens](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/mechanics-and-decisions.png)
- The seven requested ratios rendered on M2, including 4:3 and ultrawide with enlarged UI. [Layout comparison](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/layout-comparison.png)
- The first two benchmark objects in both states and six ten-object family sheets. [Damaged and restored comparison](qa/catalog/benchmark_comparison.png) · [Family contact sheets](qa/catalog)
