# Mobile3DPrototype

Godot 4 third-person Android character prototype.

## Controls
- Left virtual joystick: move in the direction relative to the camera.
- Hold the running icon: sprint.
- Hold the down-arrow icon: crouch/crawl animation if the imported asset contains a matching clip.
- Tap the up-arrow icon: jump with CharacterBody3D physics.
- Tap the circular-arrow icon while moving: roll.
- Drag the upper/right screen area: rotate the third-person camera.
- Desktop test: mouse drag rotates the camera, Space jumps and R rolls.

## Character and world
- Independent world root, static ground, and player CharacterBody3D.
- 120 × 120 metre ground with collision.
- Acceleration/deceleration, direction-facing rotation, gravity, floor snapping and jump velocity.
- Faster ground movement, preserved horizontal jump momentum and controllable air movement.
- Walk/run/jump animation names are resolved by substring to tolerate imported GLB naming prefixes.
- Crouch/crawl clips are selected only if present in the imported animation library.

## Android export
One universal APK is configured for both `armeabi-v7a` (32-bit) and `arm64-v8a` (64-bit):
`build/Mobile3DPrototype-universal.apk`

## Validation status
The source and export workflow are committed. GitHub Actions performs a headless Godot import/launch validation before export. A successful APK export confirms packaging, not real-device gameplay. Touch controls, camera feel, model scale/orientation and animation mapping still require on-device testing.

## Character asset
`assets/characters/UAL1_Standard_WalkRunJump.glb`
The currently bundled trimmed asset includes Walk_Loop, Sprint_Loop, Jump_Start, Jump_Loop and Jump_Land. Crouch/crawl will activate only if matching clips are present in a replacement/full animation asset.

## License
The supplied Universal Animation Library archive identifies the asset as CC0 1.0. See `LICENSE-ASSET.txt`.
