# Development Roadmap

## Milestone 0 — Project foundation
- [x] Confirm game direction and platform.
- [x] Create GitHub repository.
- [x] Add initial design and project structure.
- [ ] Import and run the project in Godot 4.
- [ ] Validate project settings and baseline scene.

## Milestone 1 — Prototype 0.1: 3D world and camera
- [ ] Create a readable test terrain and lighting.
- [ ] Implement free-orbit strategy camera.
- [ ] Add camera pan, pitch limits, zoom limits, and overview reset.
- [ ] Add placeholder city blocks and roads.
- [x] Add selectable placeholder units.
- [x] Add left-click selection and click-to-move orders on the ground.
- [ ] Verify mouse selection and camera input do not conflict in Godot.
- [ ] Add obstacle-aware pathfinding and collision avoidance.
- [ ] Export Windows 64-bit test build.

**Acceptance criteria:** the project opens without errors; the camera orbits, pans, raises/lowers, zooms smoothly, respects pitch/distance limits, and can reset; units can be selected and ordered to move across open ground; the Windows build launches on a clean test folder. Source implementation is committed; runtime validation remains pending.

## Milestone 2 — World interaction
- [ ] Selection and contextual information panels.
- [ ] Unit movement on navigable terrain.
- [ ] Basic pathfinding and collision avoidance.
- [ ] Map layers and strategic overlays.

## Milestone 3 — Nation and economy
- [ ] Country/province data model.
- [x] Initial treasury, income, upkeep, food, and steel simulation foundation (runtime validation pending).
- [x] First build action: industrial district purchase (runtime validation pending).
- [x] Population display and local campaign save/load foundation (runtime validation pending).
- [ ] Construction queues, province infrastructure, population growth, and stability.

## Milestone 4 — Military simulation
- [ ] Unit classes and formations.
- [ ] Orders, movement, and supply.
- [ ] Abstract combat resolution and battle presentation.
- [ ] Land, air, and naval force foundations.

## Milestone 5 — Diplomacy and AI
- [ ] Relations, treaties, trade, and sanctions.
- [ ] AI country goals and decision loop.
- [ ] Events, crises, and negotiation outcomes.

## Milestone 6 — Multiplayer
- [ ] Server-authoritative simulation.
- [ ] Lobby and session lifecycle.
- [ ] Command validation and synchronization.
- [ ] Disconnect/reconnect and basic anti-cheat safeguards.

## Milestone 7 — Release
- [ ] Performance and compatibility pass.
- [ ] Accessibility and settings.
- [ ] Original audio, models, animations, and UI polish.
- [ ] Windows 64-bit export and clean-machine test.
