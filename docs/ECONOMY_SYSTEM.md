# Economy, Buildings, Army, and Combat Prototype — Milestone 6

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
| Military | 3,200 | 150 | Enables recruitment |

## Army recruitment
A player-built military base is required.
| Unit | Treasury | Steel | Population | Role |
|---|---:|---:|---:|---|
| Infantry | 500 | 25 | 100 | Basic ground unit |
| Armor | 1,400 | 80 | 250 | Heavier, slower ground unit |

Friendly recruited units are saved with the campaign roster. Prototype starting units and hostile test forces are not counted as recruited army units.

## Combat prototype
- Friendly units are selected by left-click.
- Left-clicking a hostile unit while a friendly unit is selected issues an attack order.
- Friendly units approach the target, stop inside their attack range, and deal damage on a timed cooldown.
- Hostile test units automatically seek and attack the nearest friendly unit.
- Units have health; a unit is removed when health reaches zero.
- Infantry and armor have different speed, health, damage, and range.
- Red models represent hostile forces; blue/green models represent player forces.

## Campaign persistence
- Save file: `user://empires_campaign.json`.
- Stores economy, building type and X/Z position, and recruited army unit type and X/Z position.
- Loading restores the economy and reconstructs buildings and recruited units.
- Older version 2 building saves remain supported.

## Current limitations
This is an early combat prototype, not a complete battle system. It has no projectiles, firing animations, hit effects, formations, navigation/pathfinding, terrain cover, morale, capture/occupation, enemy nation strategy, or naval/air forces. Test enemy units are currently placed at fixed map positions. Runtime validation and Windows 7 SP1 x64 testing are still required.


## Combat UI update — Milestone 0.6
- Every friendly and hostile unit displays a floating health bar above its model.
- The bar updates immediately when damage is received.
- Health color changes from green to yellow to red as health decreases.
- Infantry and armor health bars are positioned at different heights to match their models.
- Health bars are visual indicators only; they do not yet show numeric health values.
