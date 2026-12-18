# Testing

Use Godot 4.7.2 or a compatible Godot 4 build. Run these commands from the repository root.

```sh
godot --headless --path . --script tests/core_suite.gd
godot --headless --path . --script tests/economy_simulation.gd
```

The macOS app binary can stand in for `godot` when it is absent from the shell path.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --log-file /tmp/salvage-core.log --script tests/core_suite.gd
```

The core checks cover the 60 definitions and all seven mechanics, both Tin Robot decisions, collections and bonus limits, upgrade and research gates, the notebook and final invention, deterministic sourcing, ownership and order delivery, free salvage and full inventory recovery, expeditions, offline limits, and save corruption and temporary-file recovery. Test saves live in a unique temporary directory.

The economy runner executes six strategies over five fixed seeds, deliberately varying player budget, willingness to sell, session length, and automation. It exits with a failing status if a strategy cannot finish the story, if the collector cannot finish all eight collections, or if an automation strategy fails to complete any assisted work. See [Economy](ECONOMY.md) for the progression results.

## Rendered QA

The following flags exercise a fresh, deterministic save in memory. The default screenshot folder is Godot's local game data directory. Pass an absolute QA directory to keep results somewhere else.

```sh
godot --path . --resolution 1280x720 -- --scenario suite --qa-dir=/tmp/salvage-qa
godot --path . --resolution 2340x1080 -- --scenario layout --qa-dir=/tmp/salvage-layout
godot --headless --path . -- --scenario input --qa-dir=/tmp/salvage-input
godot --headless --path . -- --scenario interface --qa-dir=/tmp/salvage-ui
godot --headless --path . --script tools/verify_object_models.gd
godot --headless --path . --script tools/workshop_qa.gd -- --check
```

The rendered suite captures the main menu, opening, workshop stages, all seven interaction screens, comparison and sale decisions, and management views. `input` sends pointer events to the real bench controls and checks that completed areas persist after leaving the bench. `interface` clicks free salvage, an order, and an upgrade. The layout scenario checks control bounds and captures standard and larger UI.

Additional deterministic scenarios include `benchmark`, `first-restoration`, `midgame`, `fully-upgraded`, `full-inventory`, `completed-collection`, `rare-discovery`, `market`, `orders`, and `endgame`.
