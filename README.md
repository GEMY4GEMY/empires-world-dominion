# EMPIRES: WORLD DOMINION

A modern 3D real-time strategy game focused on nation-building, military operations, economics, and international diplomacy.

## Project direction
- **Engine:** Godot 4.x
- **Platform:** Windows 10/11, 64-bit
- **World:** Modern fictional geopolitical setting
- **Camera:** Free 3D strategy camera (360-degree orbit, zoom, pan, and elevation)
- **Modes:** Single-player first; multiplayer designed into the architecture and implemented after the core simulation is stable
- **Visual direction:** Original assets and identity; no copied Stronghold assets

## Current milestone
**Prototype 0.2 — World, Camera, and Unit Orders**
1. Establish a 3D test environment and placeholder city.
2. Implement free camera navigation.
3. Add selectable test units and click-to-move orders.
4. Validate in Godot, then export and test a Windows build.

The current GitHub source contains the initial prototype implementation. It has not yet been runtime-tested in the Godot editor.

## Repository layout
- `docs/` — game design and technical planning
- `scenes/` — Godot scenes
- `scripts/` — gameplay and engine scripts
- `assets/` — original models, materials, audio, and UI
- `data/` — data-driven countries, buildings, units, and resources
- `tests/` — test plans and automated tests

## Getting started
1. Install Godot 4.x (standard build).
2. Clone this repository.
3. Import the repository folder in Godot using `project.godot`.
4. Open the main scene and run the project.

The prototype is an early foundation, not a finished game. Features are added incrementally and validated before moving to the next milestone.
