# Economy and Building Prototype — Milestone 4

This milestone expands the local nation economy with five placeable building categories and campaign persistence for their positions and types.

## Starting nation
- Treasury: 12,000
- Population: 85,000
- Food: 1,800
- Steel: 650
- Industrial districts: 1

## Building costs and effects

| Building | Treasury | Steel | Immediate effect | Ongoing effect |
|---|---:|---:|---|---|
| Industrial | 2,500 | 100 | Adds one industrial district | +120 income, +20 steel, +35 upkeep per day |
| Residential | 1,800 | 20 | Adds 1,200 population | +40 upkeep per day; increases food consumption |
| Commercial | 2,200 | 35 | Adds one commercial district | +220 income, +50 upkeep per day |
| Agricultural | 1,600 | 15 | Adds one agricultural district | +220 food, +25 upkeep per day |
| Military | 3,200 | 150 | Adds one military base | +130 upkeep per day |

## Simulation
- One in-game day advances every 15 real-time seconds.
- Daily income = 450 + 120 per industrial district + 220 per commercial district.
- Daily upkeep = 180 + 35 per industrial + 40 per residential + 50 per commercial + 25 per agricultural + 130 per military base.
- Daily food change = 130 + 220 per farm - population consumption (one food per 1,000 people, rounded up).
- Daily steel change = 15 + 20 per industrial district.
- Food cannot fall below zero.

## Placement
- Choose a building type from the nation panel, then click a clear ground location.
- Placement rejects the central roads, the existing prototype city blocks, out-of-bounds locations, and sites too close to another player-placed building.
- Each placed building gets a distinct placeholder visual.

## Campaign persistence
- Save Campaign writes the economy and each placed building's type and X/Z position to `user://empires_campaign.json`.
- Load Campaign restores the economy and reconstructs all saved buildings.
- Save files remain local to the operating system's Godot user data directory, not the installation folder.

## Current limits
This remains a playable systems prototype, not a finished strategy game. Building visuals are placeholders; there are no construction times, zoning, housing capacity, commercial demand, military unit production, pathfinding, combat, trade, or AI economy yet. Automated runtime validation and Windows 7 SP1 x64 testing remain required.
