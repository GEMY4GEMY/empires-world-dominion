# Windows Build and Delivery

The intended player experience is a self-contained Windows 10/11 x64 download. Players should not need to install Godot or a separate runtime.

## Automated build

GitHub Actions builds the Windows export whenever a commit is pushed to `main`, and can also be started manually from the Actions tab.

The workflow:
1. Downloads the matching Godot 4.3 command-line editor and export templates on the hosted runner.
2. Imports the project in headless editor mode.
3. Exports the Windows Desktop 64-bit build.
4. Packages the executable into a ZIP artifact.

The game executable embeds the PCK when supported by the export preset. If the exporter emits additional required files, the packaging step must include those files too.

## Important status

A successful workflow run is required before a playable build can be claimed. The artifact is a test build, not a declaration that the full game is complete. Runtime testing on Windows is still required.

## Planned full-game milestones

- Core game loop: start a new campaign, choose a country, and save/load.
- World simulation: regions, cities, population, resources, production, and upkeep.
- Construction: place buildings, roads, utilities, and military facilities.
- Military: unit selection, formations, pathfinding, combat, logistics, and naval/air forces.
- AI opponents: economy, expansion, diplomacy, and warfare.
- Diplomacy and trade: treaties, alliances, sanctions, trade routes, espionage, and reputation.
- User interface: campaign map, construction menus, research, diplomacy, army management, and settings.
- Multiplayer: a later server-authoritative phase after the single-player simulation is stable.
