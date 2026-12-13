# Economy Prototype — Milestone 3 Foundation

This prototype adds the first local nation simulation loop.

## Starting nation
- Treasury: 12,000
- Population: 85,000
- Food: 1,800
- Steel: 650
- Industrial districts: 1

## Simulation
- One in-game day advances every 15 real-time seconds.
- Daily income and upkeep update the treasury.
- Food production is reduced by population consumption.
- Steel production adds 15 units per day.
- Industrial districts increase daily income and upkeep.

## Player action
- Build an industrial district for 2,500 treasury.
- The HUD displays treasury, population, food, steel, daily income/upkeep, and district count.

## Campaign persistence
- Save Campaign writes JSON to the operating system's Godot user data directory as `user://empires_save.json`.
- Load Campaign restores the saved economy values.
- Save files remain local to the Windows user profile and are not part of the game installation folder.

## Current limits
This is an economy foundation, not a finished economic simulation. There are no taxes by province, trade routes, resource prices, population growth, building placement, or AI economy yet. Runtime validation and Windows 7 testing remain required.
