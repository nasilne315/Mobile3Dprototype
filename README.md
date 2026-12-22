# Mobile3DPrototype

Godot 4 third-person Android character prototype.

## Controls
- Left virtual joystick: move in the direction relative to the camera.
- Hold the running icon: sprint.
- Hold the down-arrow icon: crouch/crawl animation if the imported asset contains a matching clip.
- Crouch keeps the character low and prevents standing under an obstacle.
- Tap the up-arrow icon: jump with CharacterBody3D physics.
- Tap the circular-arrow icon while moving: roll.
- Tap the hand icon near the gate: interact and open/close the gate.
- Sprint consumes stamina; the green bar at the top-left shows the current stamina.
- Drag the upper/right screen area: rotate the third-person camera.
- Desktop test: mouse drag rotates the camera, Space jumps, R rolls and E interacts.

## Character and world
- Independent world root, static ground, and player CharacterBody3D.
- Modular Kenney retro-medieval courtyard with tiled floor, perimeter walls, corner towers, gate, stairs and decorative props.
- Side parkour lane with a raised wooden deck, stairs, railings, ladder prop and a crouch-only low tunnel.
- The courtyard gate opens and closes through a proximity-based interaction.
- 120 × 120 metre fallback ground with collision around the courtyard.
- Acceleration/deceleration, direction-facing rotation, gravity, floor snapping and jump velocity.
- Faster ground movement, preserved horizontal jump momentum and controllable air movement.
- Sprint stamina drain and automatic regeneration.
- Dynamic standing/crouching capsule collision with overhead clearance checks.
- Walk/run/jump animation names are resolved by substring to tolerate imported GLB naming prefixes.
- Crouch/crawl clips are selected only if present in the imported animation library.

## Android export
One universal APK is configured for both `armeabi-v7a` (32-bit) and `arm64-v8a` (64-bit):
`build/Mobile3DPrototype-universal.apk`

## Validation status
The source and export workflow are committed. GitHub Actions performs a headless Godot import/launch validation before export. A successful APK export confirms packaging, not real-device gameplay. Touch controls, camera feel, model scale/orientation and animation mapping still require on-device testing.

## Character asset
`assets/characters/UAL1_Standard.glb`
The controller uses the full bundled asset so Idle, Walk, Jog_Fwd, Sprint, Crouch_Fwd, Crouch_Idle, Roll and jump clips can be resolved when present.

## Environment assets
Selected GLB models from the Kenney Retro Medieval Kit are included under `assets/kenney/`. The accompanying `assets/kenney/License.txt` identifies the kit as CC0 1.0.

## License
The supplied Universal Animation Library archive identifies the asset as CC0 1.0. See `LICENSE-ASSET.txt`.
