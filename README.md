# Mobile 3D Prototype

Godot 4 third-person mobile prototype targeting older Android devices.

## Features
- Lightweight 3D test area using the Compatibility renderer.
- Third-person camera with touch-drag look.
- On-screen movement joystick and jump button.
- Keyboard support for desktop testing.
- Optional Quaternius Universal Animation Library character import.

## Add the character
The supplied archive identifies the Universal Animation Library as CC0 1.0. Extract the **non-root-motion** file:
`Unreal-Godot/UAL1_Standard.glb`

Upload it to this repository at:
`assets/characters/UAL1_Standard.glb`

Until that binary file is added, the project displays a capsule placeholder.

## Run
Open this folder in Godot 4.3 or newer and press Play.

## Android
GitHub Actions is configured to export a debug APK for 32-bit ARM (`armeabi-v7a`). The APK is not considered device-tested until installed and tested on the actual tablet. Device compatibility also depends on Android version and graphics driver.

## Performance
The project uses the Compatibility renderer, simple geometry, and minimal materials for low-memory devices.

## Asset license
Universal Animation Library by Quaternius. The supplied archive states CC0 1.0 Universal. See `LICENSE-ASSET.txt`.
