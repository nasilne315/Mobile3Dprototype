# Mobile3DPrototype

Minimal Godot 4 project for the supplied Quaternius character asset.

## Requested animation set
The intended non-root-motion GLB contains only these clips:
- `Walk_Loop` — walk
- `Sprint_Loop` — run
- `Jump_Start`, `Jump_Loop`, `Jump_Land` — jump sequence

No movement controller, joystick, test map, camera system, or unrelated animation clips are part of this scope.

## Asset
Place the trimmed GLB at:
`assets/characters/UAL1_Standard_WalkRunJump.glb`

Open this folder in Godot 4 with the Compatibility renderer. Godot imports the GLB and exposes its animation clips through the imported scene.

## License
The supplied archive identifies the Quaternius Universal Animation Library as CC0 1.0. See `LICENSE-ASSET.txt`.
