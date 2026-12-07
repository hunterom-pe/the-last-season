# The Last Season · Day Zero

New Mexico, 1989. Norman returns for one last season as a Forest Service lookout. Follow the trail through the ponderosas, climb the lookout stairs and sign the arrival log at the desk.

## Run on macOS

1. Open the Godot 4.6 Standard Project Manager, choose **Import**, and select this folder's `project.godot`.
2. Open the project, run the main scene with **F5**, and click inside the game window to begin. Procedural scenery is built when the scene starts.
3. Walk to the tower, enter the cab and aim at the logbook until the prompt appears. Press **E** to sign it.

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
| E | Sign the log when prompted |
| R | Restart Day Zero while the mouse is captured |
| Escape | Release the mouse |

## Project files

- [Living Game Design Document](docs/GAME_DESIGN.md)
- [Technical plan and acceptance criteria](docs/IMPLEMENTATION.md)
- `scenes/day_zero.tscn` composes the terrain, tower, player, sunset and objective.
- `scripts/` contains the player controller and deterministic world builders.

The Day Zero sunset is fixed. The cab includes a silent radio, one mug and a local map. The implementation plan covers objective-driven shifts and the later anomaly system.
