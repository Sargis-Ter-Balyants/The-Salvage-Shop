# The Salvage Shop

The game is an offline landscape Godot 4 project. Use Godot 4.7.2 locally and keep Mobile as the default renderer. The main scene composes the UI, workshop stage, restoration interaction, and a typed, renderer-independent game service. Definitions are shared and immutable in gameplay. Owned objects are persistent instances.

- Keep transaction and save logic in `scripts/core`. UI and 3D scenes must consume the same game rules as headless tests.
- Make new restoration interactions reachable by mouse and touch. Apply progress only after meaningful actions on the object. Keep work resumable between launches.
- Keep both sale and display viable. Distinguish bonuses active while displayed from permanent collection rewards. Guarantee an escape route when money or storage runs low.
- Keep the workshop warm, tactile, and legible. Use original silhouettes, differentiated materials, and stable three-quarter framing. Keep choice buttons and navigation clear at phone width.
- Use typed GDScript and deterministic scenarios. Run the headless test and simulation commands in `docs/TESTING.md`. Inspect rendered changes at phone and desktop ratios.
- Maintain `docs/IMPLEMENTATION_STATUS.md`. Update the user with milestone status, an evidence-based progress estimate, and new blockers. Run export and verification checks before claiming platform support.
