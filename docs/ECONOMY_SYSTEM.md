# Economy, Buildings, and Army Prototype — Milestone 5

## Nation economy
- Starting treasury: 12,000; population: 85,000; food: 1,800; steel: 650.
- One in-game day advances every 15 real-time seconds.
- Daily income = 450 + 120 per industrial district + 220 per commercial district.
- Daily upkeep = 180 + 35 per industrial + 40 per residential + 50 per commercial + 25 per agricultural + 130 per military base.
- Daily food change = 130 + 220 per farm - population consumption (one food per 1,000 people, rounded up).
- Daily steel change = 15 + 20 per industrial district.

## Placeable buildings

| Building | Treasury | Steel | Effect |
|---|---:|---:|---|
| Industrial | 2,500 | 100 | +120 income, +20 steel/day |
| Residential | 1,800 | 20 | +1,200 population |
| Commercial | 2,200 | 35 | +220 income/day |
| Agricultural | 1,600 | 15 | +220 food/day |
| Military | 3,200 | 150 | Enables army recruitment |

Buildings are placed by selecting a type in the nation panel and clicking a clear site. Roads, prototype city blocks, map bounds, and nearby player buildings are excluded.

## Army recruitment
Recruitment requires at least one player-built military base.

| Unit | Treasury | Steel | Population | Role |
|---|---:|---:|---:|---|
| Infantry | 500 | 25 | 100 | Basic mobile ground unit |
| Armor | 1,400 | 80 | 250 | Heavier, slower armored unit |

Units spawn beside the first military base. Both types can be selected and ordered to move with the current click-to-move controls. Infantry and armor have distinct 3D placeholder models.

## Campaign persistence
- Save file: `user://empires_campaign.json`.
- Stores economy, building type and X/Z position, and army unit type and X/Z position.
- Loading restores the economy and reconstructs buildings and army units.
- Older version 2 building saves remain supported.

## Current limitations
This is still a prototype. Army recruitment and movement are implemented, but unit combat, enemy forces, health, damage, formations, pathfinding, training queues, and military AI are not implemented yet. Visual models are placeholders. Export success does not prove runtime compatibility; test on Windows 7 SP1 x64 and later Windows versions is still required.
