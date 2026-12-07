# The Last Season · Technical Implementation Plan

Version 0.1 · December 7, 2026

## Day Zero

Use Godot 4.x Standard, GDScript and the Compatibility renderer for an initial macOS target. Compose a single playable scene from a first-person player, terrain and vegetation, lookout, sunset lighting and an objective controller. Use metres as Godot units. Keep random placement deterministic so tuning and playtests run against the same ridge.

| Component | Responsibility |
| --- | --- |
| Day Zero scene | Compose the ridge, tower, environment, player spawn and UI. Own the arrival objective and checkpoint reset. |
| Player | Own captured mouse look, movement and gravity. Cast a short interaction ray from the camera. |
| Ridge | Generate walkable terrain and collision from the same surface. Build a readable split between path, forest floor and distance scenery. |
| Lookout | Build the cab, exterior supports, stairs, rails, collision and analog furnishings. Use inclined stair collision for smooth traversal. |
| Sunset | Supply the fixed sky, sun and ambient fill. |
| Desk log | Complete the arrival objective when inspected within reach. |

## Acceptance criteria

- Import and start the main scene in Godot 4 on macOS. Click inside the game window to engage keyboard movement and mouse look. Escape releases the cursor, click recaptures it, and R returns to the trailhead.
- Follow the dirt path from the trailhead to the tower. Terrain supports the player and solid trees or structural obstructions block movement.
- Ascend and descend the stairs using normal movement. The deck, rails, walls, floor and open doorway support a continuous route into the cab.
- Read the objective, find the desk log, inspect it with E and see arrival complete. Continue walking afterwards.
- Identify the tower and path through warm sunset light. See the wooded ridge and distant silhouettes from the lookout. Judge legibility and movement feel in a human playtest.
- Restart the run and see the same normal baseline, including one mug, a local wall map, a silent radio and fixed sunset.

## Subsequent milestones

1. Tune the path, scale, traversal and sightlines from a Day Zero playtest. Replace placeholders selectively.
2. Introduce typed objective and shift state. Advance time from authored objectives or deliberate rest. Put lighting presets under an environment controller and track learned landmarks.
3. Add a first small anomaly sequence and verify that a reproducible seed, checkpoint replay and exit route agree.
4. Develop radio dialogue, night atmosphere and rare sightings once the day-to-night loop works. Add inventory only if objectives require it.

## Anomaly architecture

Introduce this layer in milestone 3. Give each anomaly a stable ID and a Godot Resource definition with day and objective prerequisites, an authored trigger or deterministic selection weight, a repeat policy, a priority and affected world targets. Keep a director responsible for scheduling and conflict resolution. Dedicated targets apply, restore and report variants using stable scene IDs. Terrain, sky, props and radio presentation each own their own transitions.

- Trail links pair authored connectors and preserve entry offset, heading and momentum. Loop traversal repeats until the authored release condition. Activate only on safe crossing boundaries and provide a recovery route.
- Sky variants override visual presets for scale or direction. The narrative shift state drives the actual objective clock.
- Prop variants are authored alternatives attached to the same anchor. Apply or restore swaps away from direct player observation. Keep collision and interaction aligned with the active version.
- Record seed, objective phase, chosen variants and resolved IDs in checkpoint state. Rebuild world variants idempotently in a stable order on load. Author essential beats and use the seed for optional variation.

Day Zero exposes scene boundaries for these systems. Implement and test scheduling, persistence and alternate geography when the first anomaly needs them.

[Godot command-line reference](https://docs.godotengine.org/en/4.6/tutorials/editor/command_line_tutorial.html)
