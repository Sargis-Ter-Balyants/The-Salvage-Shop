# Object Catalog

The catalog lives in `data/object_catalog.tsv`. Each row supplies a display name, rarity, source, recipe, display effect, and original history. The catalog builds typed `SalvageObject` resources, derives unique lowercase IDs, prices and material costs, and attaches collection memberships. Owned instances retain an independent ID, condition, progress, quality and display slot.

| Source | Workshop stage |
| --- | ---: |
| Neighborhood Garage Sales | 1 |
| Local Flea Market | 2 |
| Abandoned Warehouse | 3 |
| Antique Auction House | 4 |
| Forgotten Inventor's Estate | 5 |

Recipe marks represent cleaning (C), rust removal (R), disassembly (U), component replacement (D), mechanical repair (G), polishing (F), and final testing (T).

## Clockwork Toys

| Object | Rarity | Source | Recipe |
| --- | --- | --- | --- |
| Tin Robot | Common | Garage | C, G, T |
| Wind-Up Duck | Common | Garage | C, G, F, T |
| Mechanical Monkey | Uncommon | Flea | C, U, D, G, T |
| Clockwork Train | Uncommon | Flea | C, U, D, G, T |
| Toy Airplane | Common | Garage | C, F, G, T |
| Jumping Frog | Common | Garage | C, R, G, T |
| Dancing Ballerina | Rare | Warehouse | C, U, D, F, G, T |
| Brass Beetle | Rare | Warehouse | C, R, U, D, G, T |
| Mechanical Elephant | Epic | Auction | C, R, U, D, G, F, T |
| Miniature Carousel | Legendary | Estate | C, R, U, D, G, F, T |

## Vintage Electronics

| Object | Rarity | Source | Recipe |
| --- | --- | --- | --- |
| Wooden Radio | Common | Garage | C, U, D, F, T |
| Pocket Radio | Common | Garage | C, D, T |
| Cassette Player | Uncommon | Flea | C, U, D, G, T |
| Film Camera | Uncommon | Flea | C, U, G, F, T |
| Rotary Telephone | Common | Garage | C, U, D, G, T |
| Portable Television | Rare | Warehouse | C, U, D, G, F, T |
| Record Player | Uncommon | Flea | C, R, U, G, F, T |
| Tape Recorder | Rare | Warehouse | C, U, D, G, F, T |
| Vacuum Tube Amplifier | Epic | Auction | C, R, U, D, G, F, T |
| Slide Projector | Legendary | Estate | C, R, U, D, G, F, T |

## Clocks & Timepieces

| Object | Rarity | Source | Recipe |
| --- | --- | --- | --- |
| Pocket Watch | Common | Garage | C, R, G, F, T |
| Alarm Clock | Common | Garage | C, R, G, T |
| Cuckoo Clock | Uncommon | Flea | C, U, D, G, F, T |
| Mantel Clock | Uncommon | Flea | C, R, U, G, F, T |
| Brass Stopwatch | Rare | Warehouse | C, R, U, D, G, T |
| Ship Chronometer | Rare | Warehouse | C, R, U, D, G, F, T |
| Astronomical Clock | Legendary | Estate | C, R, U, D, G, F, T |
| Mechanical Calendar | Rare | Warehouse | C, U, D, G, F, T |
| Antique Metronome | Common | Garage | C, G, F, T |
| Golden Pendulum Clock | Epic | Auction | C, R, U, D, G, F, T |

## Household Antiques

| Object | Rarity | Source | Recipe |
| --- | --- | --- | --- |
| Oil Lantern | Common | Garage | C, R, F, T |
| Coffee Grinder | Common | Garage | C, R, G, T |
| Typewriter | Uncommon | Flea | C, R, U, D, G, T |
| Sewing Machine | Uncommon | Flea | C, R, U, D, G, T |
| Desk Fan | Common | Garage | C, R, D, G, T |
| Brass Telescope | Rare | Warehouse | C, R, U, D, G, F, T |
| Music Box | Common | Garage | C, G, F, T |
| Antique Globe | Uncommon | Flea | C, U, F, G, T |
| Mechanical Cash Register | Epic | Auction | C, R, U, D, G, F, T |
| Porcelain Tea Set | Rare | Warehouse | C, D, F, T |

## Strange Inventions

| Object | Rarity | Source | Recipe |
| --- | --- | --- | --- |
| Magnetic Compass Machine | Uncommon | Flea | C, R, U, D, G, T |
| Miniature Steam Engine | Rare | Warehouse | C, R, U, D, G, F, T |
| Mechanical Calculator | Rare | Warehouse | C, R, U, D, G, F, T |
| Weather Prediction Device | Epic | Auction | C, R, U, D, G, F, T |
| Brass Orrery | Epic | Auction | C, R, U, D, G, F, T |
| Pneumatic Messenger | Rare | Warehouse | C, R, U, D, G, F, T |
| Mechanical Bird | Epic | Auction | C, R, U, D, G, F, T |
| Automatic Drawing Machine | Legendary | Estate | C, R, U, D, G, F, T |
| Crystal Receiver | Legendary | Estate | C, R, U, D, G, F, T |
| Perpetual Motion Sculpture | Legendary | Estate | C, R, U, D, G, F, T |

## Forgotten Relics

| Object | Rarity | Source | Recipe |
| --- | --- | --- | --- |
| Captain's Compass | Uncommon | Flea | C, R, U, G, F, T |
| Royal Music Box | Epic | Auction | C, R, U, D, G, F, T |
| Lost Inventor's Notebook | Rare | Warehouse | C, D, F, T |
| Silver Automaton | Legendary | Estate | C, R, U, D, G, F, T |
| Celestial Astrolabe | Epic | Auction | C, R, U, D, G, F, T |
| Ancient Mechanical Lock | Epic | Auction | C, R, U, D, G, F, T |
| Golden Clockwork Dragon | Mythic | Estate | C, R, U, D, G, F, T |
| Forgotten Observatory Model | Legendary | Estate | C, R, U, D, G, F, T |
| The First Thinking Machine | Mythic | Estate | C, R, U, D, G, F, T |
| Grandfather's Final Invention | Mythic | Story discovery | C, R, U, D, G, F, T |

