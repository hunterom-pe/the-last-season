# The Last Season · Technical Implementation Plan

Version 0.8 · December 14, 2026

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

## Day One slice

The Day One scene inherits the Day Zero world layout. The day controller owns shift progress, the player reports the interaction target under its camera ray, and scene targets use stable IDs. The shift supplies objective text, the active target, and the dialogue displayed by the HUD. The environment applies each day's opening lighting and tweens from daylight to dusk after the shift ends.

- **Progression.** Complete the Day Zero log and press N. Day One starts inside the same cab in daylight.
- **Objectives.** Survey the horizon from the marked front-deck station, read the wall map, record the observation, exchange text over the desk radio, and close the log. Interacting with an out-of-order object leaves progress unchanged.
- **Time and replay.** Closing the log advances the scene to dusk. Restart restores the current day's opening position, objective, and lighting, including during the dusk transition.

## Day One evening round

Closing the shift starts the dusk transition and prompts one last weather check. Crossing onto the front deck completes the round, even if Norman walks backward while watching the cab. The lookout reveals the second enamel mug once the entire padded tabletop is outside the camera frustum. The mug stays until restart. The HUD acknowledges the round, and the player can find the change on returning to the desk.

Run `godot --headless --path . --script res://tests/evening_round.gd` from the project directory. The regression covers Day Zero, premature deck visits, a desk at the edge of the screen, repeated visits, and restarting before and after the change.

## Day Two morning call

Press N when prompted after the evening round, or run `scenes/day_two.tscn` directly. Both routes open in daylight with two mugs and the local district sheet. Check the map early, answer the radio, sight the saddle at the survey plate, check the map, report the bearing, and enter the sheet number in the log.

The shared frame, interaction area, terrain seed and scene layout keep their Day One positions. The map face swaps between two illustrated district sheets after the radio call when the padded frame leaves the camera frustum. Restart cancels a pending change or restores the local chart after a completed one.

Run `godot --headless --path . --script res://tests/district_map.gd` for the early check, visible-edge case, objective order, and restart cases.

## Day Two afternoon · District line

Begin with N after logging the morning bearing, or open `scenes/trail_round.tscn` directly. The outing opens in the cab with the basin sheet and both mugs. R restarts the afternoon errand.

The afternoon ridge paints the lower draw into the ground mesh, clears its corridor, and gives the two rock cuts matching local topography. The sign arms a downhill-only crossing. After each physics movement, the fork tests the player's actual segment against the lower cut plane, its width and ground height. A valid crossing translates the player into the upper cut, keeping camera orientation, velocity, lateral position and distance traveled past the plane. Each subsequent downhill lap is eligible. The first crossing makes the desk log available. Returning uphill to the tower and writing the entry ends the errand.

Playtest by walking from the tower to the sign, following the marked fork twice, and retracing the approach to the cab. The split pine should come into view ahead each time. Run `godot --headless --path . --script res://tests/trail_crossing.gd` to check crossing direction, lateral and vertical limits, momentum, objective order and restart.

## First night watch

Finish the afternoon log and press N, or launch `scenes/night_watch.tscn` directly. The inherited ridge keeps both mugs and the basin sheet. Answering the radio drives a 14-second sky and lighting transition. The procedural sky draws the stars and moon independently of the ground fog. A shaded cab lamp guides the return.

Check that the radio, deck survey and log advance in order, that the moon and stars are visible above the deck, and that the stairs and doorway can be walked in both directions. Waiting leaves the current duty open. R restores evening light and the first call, including during the fade. Run `godot --headless --path . --script res://tests/night_watch.gd` to exercise the objective and lighting states.

## Day Three · Dawn

After the night log, N opens `scenes/dawn.tscn`. F6 provides direct entry with the same two mugs and basin map. The compass on the front rail enables a heading display. World north is −Z and east is +X. The dawn controller checks camera direction, pitch and deck position on each sighting. E confirms east, then the south saddle. The saddle check starts a seven-second transition. The shader and directional light share one western sun direction. Waiting holds the current objective.

Run `godot --headless --path . --script res://tests/dawn.gd`. Check that incorrect bearings, looking down, standing indoors and premature logging cannot advance the sequence. Verify that R restores the compass objective and eastern glow during and after sunrise. In a rendered playthrough, check that the 184° notch is visible and that the disk clears the trees at 270° before writing the log.

## Day Three · Morning call

Writing the bearings reveals both numbers and a box around 270° on the desk page. The two radio interactions open the call and transmit only visibility. The final step in `LookoutShift` holds two replies. The shift records the selected reply once and completes when the player chooses. R clears the reply and the page.

Run `godot --headless --path . --script res://tests/dawn.gd` for the order of events, both answers and replay. In a rendered run, aim at the radio after the report, look back at the book, then face the radio again. The prompt should return. Check that E, a released cursor and key presses aimed away from the radio leave the choice open. Check 1 and 2 on separate runs for distinct closing lines.

## Subsequent milestones

1. Tune the path, scale, traversal and sightlines from a Day Zero playtest. Replace placeholders selectively.
2. Extend the Day One objective sequence into repeatable day and night shifts. Advance time from authored objectives or deliberate rest and track learned landmarks.
3. Use the first two anomalies as reference cases for later scheduling and checkpoint replay.
4. Develop radio dialogue, night atmosphere and rare sightings once the day-to-night loop works. Add inventory only if objectives require it.

## Anomaly architecture

Introduce this layer in milestone 3. Give each anomaly a stable ID and a Godot Resource definition with day and objective prerequisites, an authored trigger or deterministic selection weight, a repeat policy, a priority and affected world targets. Keep a director responsible for scheduling and conflict resolution. Dedicated targets apply, restore and report variants using stable scene IDs. Terrain, sky, props and radio presentation each own their own transitions.

- Trail links pair authored connectors and preserve entry offset, heading and momentum. Loop traversal repeats until the authored release condition. Activate only on safe crossing boundaries and provide a recovery route.
- Sky variants override visual presets for scale or direction. The narrative shift state drives the actual objective clock.
- Prop variants are authored alternatives attached to the same anchor. Apply or restore swaps away from direct player observation. Keep collision and interaction aligned with the active version.
- Record seed, objective phase, chosen variants and resolved IDs in checkpoint state. Rebuild world variants idempotently in a stable order on load. Author essential beats and use the seed for optional variation.

Day Zero exposes scene boundaries for these systems. Implement and test scheduling, persistence and alternate geography when the first anomaly needs them.

[Godot command-line reference](https://docs.godotengine.org/en/4.6/tutorials/editor/command_line_tutorial.html)
