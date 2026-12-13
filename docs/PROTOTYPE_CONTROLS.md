# Prototype Controls

## Camera
- **W / A / S / D:** Move the camera relative to its current heading.
- **Shift:** Move the camera faster.
- **Right mouse button + mouse movement:** Orbit the camera.
- **Mouse wheel:** Zoom in and out.
- **Q / E:** Rotate the camera horizontally.
- **R / F:** Raise/lower the camera zoom distance.
- **Home:** Reset to the strategic overview.

## Unit selection and commands
- **SELECT ALL:** Select every friendly infantry unit and tank.
- **ALL INFANTRY:** Select every friendly infantry unit.
- **ALL TANKS:** Select every friendly tank.
- **CLEAR:** Clear the current selection.
- **Left-click a friendly unit:** Select only that unit.
- **Shift + left-click a friendly unit:** Add it to the selection, or remove it if already selected.
- **Drag with the left mouse button:** Box-select friendly units inside the rectangle.
- **Left-click open ground:** Move all selected units in a spaced formation.
- **Left-click a hostile unit:** Order all selected units to attack that target.
- Selected units are marked with cyan selection rings.

## Current limitations
- Units are prototype placeholders, not final military models.
- Movement is direct-line movement over open terrain.
- Obstacle-aware pathfinding, formations, combat, and command queues are not implemented yet.
- Right mouse is reserved for camera orbit in this prototype.
- These controls require validation in the Godot editor; the current source has been committed; exported builds must still be tested in-game.
