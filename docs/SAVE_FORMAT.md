# Save Format

The live shop uses `user://salvage-shop.json`. The JSON envelope contains an integer `version` and a `state` dictionary. The current version is 2. Version 1 can migrate older material keys and item fields.

- `items` holds independent instance IDs, definition IDs, original condition, current recipe step, localized progress marks, repair quality, favorite status, and display assignments. A customer order ID denotes a loan.
- `discoveries`, `claims` and `stats` hold journal history, one-time rewards and progress counters. Collection ownership is calculated from restored items.
- `upgrades`, `stage`, `research_nodes`, and `relationships` track business and workshop progression.
- `orders`, `order_status`, `market_sold`, and `daily_counts` preserve active requests, order outcomes, purchased listings, and calendar objectives.
- `expeditions`, `automation`, `logical_time` and `last_seen` preserve ongoing work and the last accepted wall clock. Settings and tutorial/story flags stay in the same save.

Each save writes and validates a temporary file before renaming it onto the primary path. A valid previous primary becomes the backup. Startup checks the primary, then a valid temporary save if primary recovery is needed, then the backup. Invalid files are copied to uniquely suffixed recovery files before replacement. A transaction whose save fails restores the last committed in-memory state and surfaces the error. Manual backup restore validates the same schema.

Calendar state follows the last accepted wall time. Production time under a single catch-up is capped at eight hours by default. Clock rollback never advances either clock. Completed expeditions retain their original reward results until claimed, and successful claims remove the pending entry. Automation leaves the item in the workshop for the player to appraise.
