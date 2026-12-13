# Game Design — EMPIRES: WORLD DOMINION

## High concept
A modern 3D real-time grand strategy game in which the player governs a nation, develops its economy and infrastructure, manages armed forces, and navigates a changing international order.

## Pillars
1. **Nation building:** cities, infrastructure, public services, industry, energy, and logistics.
2. **Strategic warfare:** land, air, and naval forces; command, supply, territory, and defensive planning.
3. **Diplomacy:** treaties, alliances, trade, sanctions, negotiations, crises, and reputation.
4. **Living world:** independent AI nations with goals, capabilities, relationships, and changing priorities.
5. **Readable strategy:** a clear interface, selectable entities, useful map overlays, and adjustable camera scale.

## World and setting
The setting is a fictional contemporary world. Countries, leaders, flags, maps, and organizations will be original fictional creations. This gives the project creative flexibility and avoids implying that real-world countries or people are controlled by the game.

## Camera and controls
The game world is fully 3D. The strategy camera supports:
- Full horizontal orbit.
- Adjustable pitch and zoom.
- WASD camera-relative movement.
- Q/E rotation.
- R/F elevation adjustment.
- Mouse-wheel zoom.
- Right-mouse drag orbit.
- A key to return to the strategic overview.
- Optional edge scrolling, configurable in settings.

The camera is independent from simulation, selection, and unit command systems.

## Core simulation
The simulation is data-driven and divided into independent systems:
- Country and province ownership.
- Population and public stability.
- Treasury, income, expenses, trade, and resources.
- Construction and infrastructure.
- Military organization, movement, supply, and combat resolution.
- Diplomacy and international relations.
- AI decision-making.

## Game modes
- **Single-player:** one human-controlled nation against AI nations. This is the first playable target.
- **Multiplayer:** planned from the start, implemented after the single-player simulation is stable. The intended model is server-authoritative: the server validates commands and owns authoritative game state.

## Scope discipline
The first prototype is deliberately small: a test terrain, a controllable camera, a few placeholder structures, and selectable test units. Global simulation, advanced combat, and online play are not part of Prototype 0.1.
