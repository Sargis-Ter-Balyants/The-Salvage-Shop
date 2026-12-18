# Economy

A new workshop starts with 150 coins, 20 scrap, five mechanical parts, and three electronic components. The Tin Robot, Wooden Radio, and Pocket Watch require no purchased materials. Restoring objects awards reputation, research, and some scrap. The order counter, supply bundles, and recycler convert work or coins into the other materials.

## Workshop gates

| Stage | Reputation | Expansion cost |
| --- | ---: | ---: |
| Grandfather's Shed | 0 | Free |
| Neighborhood Repair Shop | 7 | 160 |
| Vintage Restoration Studio | 28 | 580 |
| Master Artisan Workshop | 74 | 1,900 |
| Museum of Forgotten Things | 155 | 6,500 |

Workshop stage unlocks locations and advanced upgrades. Tool training and the research tree remain separate investments. Expansion grants extra materials and research, and retained salvage and displays move into the upgraded room.

## Sourcing and pricing

The five source pools have a deterministic, save-specific listing order. Five neighboring entries from that order appear each calendar day. Every ordinary object eventually appears in direct stock at its source. Once purchased, a listing remains sold for that day. A guaranteed Warehouse listing provides the journal required for the story. The Estate's final invention comes from its own story unlock.

Direct sourcing starts at 43% of base value for common salvage and rises to 73% for mythic salvage. Location and condition modify the quote. A restored sale applies condition-based craftsmanship, category demand, display bonuses, and purchased improvements to the base value. The regular market moves between −12% and +13%, while featured categories are +16% to +25%. Customer orders pay separately and use relationships and customer payout bonuses. Coins and material counts use whole units.

Unrestricted rarity weights are 48, 28, 15, 6, 2.5, and 0.5. Crates and expeditions draw only from available definitions in their source and normalize the remaining rarity weights. Recent misses raise the relative rare weight. Six consecutive low-rarity outcomes favor an undiscovered rare item where the source has one, and every fifth weighted draw favors an undiscovered item. Within each tier, undiscovered items carry more weight and owned duplicates carry less.

## The cost of keeping

A kept object forgoes its immediate quote. A displayed object contributes its defined effect while assigned. One copy of a definition contributes to each stat, and display bonuses cap at 30% per stat. Collection milestones require ownership of enough unique restored entries. Completion awards a permanent four percentage points to its stat, including after an entry is sold. Progress persists in the discovery journal after sale.

The economy always offers recovery through free salvage, material recovery, or a supplied repair order. A full inventory can release ordinary unfinished stock as material, sell restored stock, or move it to an open display slot. Customer loans occupy their own order space.

## Simulation

The simulator uses five deterministic seeds across six strategies. Restorations exercise the same API as the live bench. Virtual sessions advance market days, settle expedition timers, claim rewards, and buy ordinary stock. Each strategy must reach stage five and complete the story. The collector must also earn all eight permanent collection milestones, and the two automation strategies must finish an assisted job.

| Strategy | Museum day | Story day | Restorations at finish |
| --- | ---: | ---: | ---: |
| Always sell | 4–5 | 6–7 | 30–35 |
| Prefer collecting | 10–14 | 12–16 | 165–220, including all collections |
| Balanced | 4–5 | 6–7 | 30–35 |
| Minimal active play | 16–20 | 18–22 | 32–41 |
| Heavy automation | 10–11 | 12–13 | 33–35 |
| Frequent short sessions | 2 | 2 | 22 |

All 30 seeded runs passed. Simulated days start at zero. The agent chooses an order and sources stock with perfect access to prices, and restoration marks execute immediately in the simulator. These results measure progression and recovery, while active restoration duration and enjoyment require playtesting.
