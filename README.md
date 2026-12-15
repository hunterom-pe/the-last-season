# The Last Season

New Mexico, 1989. Norman returns for one last season as a Forest Service lookout. Follow the trail through the ponderosas, climb the lookout stairs and sign the arrival log at the desk. Day One follows with a normal lookout shift on the same ridge.

## Run on macOS

1. Open the Godot 4.6 Standard Project Manager, choose **Import**, and select this folder's `project.godot`.
2. Open the project, run the main scene with **F5**, and click inside the game window to begin. Procedural scenery is built when the scene starts.
3. Walk to the tower, enter the cab and aim at the logbook until the prompt appears. Press **E** to sign it, then **N** to begin Day One. Follow the new objectives from the front deck to the radio and back to the log. Closing the shift brings on dusk. Step out onto the front deck for one last weather check, then return to the cab. Press **N** when ready for Day Two. To play the morning radio call directly, open `scenes/day_two.tscn` in Godot and press **F6**. After logging the morning bearing, press **N** to walk the district line. You can start that outing directly with **F6** in `scenes/trail_round.tscn`.

After logging the district line, press **N** for the first night watch. To test it directly, open `scenes/night_watch.tscn` and press **F6**. Use **E** at the radio, look up from the south deck as the stars appear, use the survey plate, then write the night log.

Press **N** after the night log to rest until dawn, or open `scenes/dawn.tscn` and press **F6**. Step onto the front deck and check the brass compass beside the South Ridge plate with **E**. Look up and use the heading at the top right to sight east and then the saddle. Press **E** at each prompt. Find the sun, take its bearing and return to the log.

After logging the sunrise, aim at the desk radio. Press **E** to answer and **E** again to give the visibility report. When the replies appear, press **1** to ask a question or **2** to sign off. You can look back at the log as long as you like. Aim at the radio again to bring the replies back.

A workspace-local copy of Godot 4.6.3 Standard was used for validation. From this project directory, run it with:

```sh
../../work/godot-verification/Godot.app/Contents/MacOS/Godot --path .
```

The project uses the Compatibility renderer and has no asset downloads or add-on dependencies. If moving the project out of this workspace, open it with your own [Godot 4.6.3 Standard copy](https://godotengine.org/download/archive/4.6.3-stable/).

## Controls

| Input | Action |
| --- | --- |
| Left click | Capture the mouse |
| W, A, S, D | Walk |
| Mouse | Look |
| Shift | Move faster |
| E | Use the object in the interaction prompt |
| 1 / 2 | Choose a reply when prompted at the desk radio |
| N | Begin the next shift when prompted |
| R | Restart the current day while the mouse is captured |
| Escape | Release the mouse |

## Project files

- [Living Game Design Document](docs/GAME_DESIGN.md)
- [Technical plan and acceptance criteria](docs/IMPLEMENTATION.md)
- `scenes/day_zero.tscn` composes the ridge, tower, player and HUD. `scenes/day_one.tscn` reuses that layout for the first shift.
- `scripts/lookout_shift.gd` defines the objective order and on-screen dialogue. `scripts/sunset.gd` applies the opening light and dusk transition.

The Day Zero sunset is fixed. Day One introduces one text-only radio companion and begins in daylight. Day Two begins with both mugs on the desk and a radio request to confirm yesterday’s sighting.
