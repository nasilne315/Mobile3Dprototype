# Mobile3DPrototype

Godot 4 third-person mobile character prototype.

## Included in the project
- Empty 24 × 24 test ground with collision.
- Third-person follow camera.
- Character model from the supplied Universal Animation Library GLB.
- Touch controls: four directional buttons, hold-to-run, and jump.
- Walk, sprint, jump-start, jump-loop, and jump-land animation selection.
- Compatibility renderer for older/mobile graphics hardware.

## Character asset
The trimmed asset is stored at:
`assets/characters/UAL1_Standard_WalkRunJump.glb`

Animation clips used:
- `Walk_Loop`
- `Sprint_Loop`
- `Jump_Start`
- `Jump_Loop`
- `Jump_Land`

## Open
Open this repository as a Godot 4 project and run `Main.tscn`.

## Important status
The project files have been added, but this prototype has not yet been run in the Godot editor or tested on a 32-bit Android device. An APK has not been built. Android export still requires a compatible Godot version, Android build template, SDK setup, and a device test.

## License
The supplied archive identifies the Universal Animation Library as CC0 1.0. See `LICENSE-ASSET.txt`.
