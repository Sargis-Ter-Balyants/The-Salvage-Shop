# Performance

The project uses Godot Mobile with a single reusable 3D thumbnail viewport. The room batches compatible static prop geometry and displayed specimens. Animation and particle work is reduced through accessibility and video settings. The 30 FPS cap and scene resolution slider are available in Settings.

Profile the rendered game using the deterministic desktop scenario.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --resolution 1280x720 \
  -- --scenario performance --qa-dir=/tmp/salvage-performance
```

The report samples 120 frame intervals per view and records draw calls, primitives, nodes, estimated static heap and GPU video memory. The cap and display refresh affect frame intervals. See [visual benchmark](VISUAL_BENCHMARK.md) for standalone room measurements. Integrated measurements are tracked with the visual QA evidence.

## Integrated desktop measurements

Recorded on an Apple M2 MacBook Air with 8 GB of RAM, with Godot 4.7.2 Forward Mobile on Metal in a 1280 × 720 window. The final scenario used the 60 FPS setting and 120 frames per view after warmup.

| View | Median frame interval | 95th percentile | Draw calls | Primitives | Video memory | Nodes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Opening workshop | 16.64 ms | 17.52 ms | 196 | 117,756 | 87.7 MiB | 262 |
| Tin Robot restoration | 16.67 ms | 17.78 ms | 301 | 112,068 | 89.0 MiB | 345 |
| Museum with 24 displayed objects | 16.64 ms | 17.45 ms | 332 | 296,010 | 97.0 MiB | 420 |

All three short samples presented at approximately 60 FPS. Physical Android and iOS frame time, thermals, and memory remain unmeasured. [Raw desktop profile](/Users/meline/.codex/visualizations/2026/12/17/01a28671-02a5-7be3-a5ad-a5880a160a6b/performance-final/qa-performance.json)
