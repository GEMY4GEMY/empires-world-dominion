# Prototype Controls

## Camera
- **W / A / S / D:** Move the camera relative to its current heading.
- **Shift:** Move the camera faster.
- **Right mouse button + mouse movement:** Orbit the camera.
- **Mouse wheel:** Zoom in and out.
- **Q / E:** Rotate the camera horizontally.
- **R / F:** Raise/lower the camera zoom distance.
- **Home:** Reset to the strategic overview.

## Units
- **Left-click a blue unit:** Select it. A cyan ring indicates selection.
- **Left-click open ground:** Issue a move order to the selected unit.
- Selecting another unit changes the active selection.

## Current limitations
- Units are prototype placeholders, not final military models.
- Movement is direct-line movement over open terrain.
- Obstacle-aware pathfinding, formations, combat, and command queues are not implemented yet.
- Right mouse is reserved for camera orbit in this prototype.
- These controls require validation in the Godot editor; the source has been committed but not yet runtime-tested.
