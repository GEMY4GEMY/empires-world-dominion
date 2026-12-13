# Technical Architecture

## Principles
- Keep presentation separate from authoritative simulation.
- Prefer data-driven definitions for countries, units, buildings, and resources.
- Use small, testable systems with explicit ownership of state.
- Avoid hard dependencies between camera, UI, selection, and simulation.
- Keep multiplayer compatibility in mind without prematurely implementing networking.

## Suggested runtime layers
1. **Presentation:** 3D scenes, camera, animation, effects, UI.
2. **Interaction:** selection, input mapping, player commands.
3. **Simulation:** economy, construction, movement, combat, diplomacy.
4. **AI:** goals, evaluation, planning, and command generation.
5. **Persistence:** versioned save data.
6. **Networking (later):** authoritative server, validated commands, snapshots/events.

## Initial scene tree target
```text
WorldPrototype (Node3D)
├── Environment
│   ├── Sun (DirectionalLight3D)
│   ├── WorldEnvironment
│   └── Ground
├── TestCity
├── TestUnits
├── CameraRig
│   └── Camera3D
└── UI
```

## Prototype camera contract
The camera rig owns navigation input and camera transform only. It does not select units, issue orders, or modify simulation state. Mouse orbit is active only while the configured orbit button is held. UI focus should prevent camera input from consuming interface interactions.

## Multiplayer direction
When multiplayer begins, clients send intent/commands; the server validates and applies them. Clients do not directly author authoritative economy, diplomacy, ownership, or combat outcomes.
