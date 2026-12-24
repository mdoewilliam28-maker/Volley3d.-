# VOLLEY 3D

A Godot 4 3D volleyball prototype targeting Android.

## Included
- Procedurally built 3D indoor court and net.
- Six players per side with basic teammate/opponent AI.
- Keyboard and touchscreen controls.
- Serve, jump, set, spike and block actions.
- Ball rigid-body physics and rally scoring.
- Android debug APK build workflow.

## Run locally
1. Install Godot 4.3.
2. Import this folder using `project.godot`.
3. Press Play.

## Android build
The GitHub Actions workflow **Build Android APK** runs on pushes to `main` and can also be started manually from Actions. It exports an ARM64 debug APK and uploads it as the artifact `VOLLEY-3D-Android-debug`.

To download: open the repository's **Actions** tab, select the successful **Build Android APK** run, then download its artifact.

## Controls
Desktop: WASD / arrow keys to move; Space to jump; F to serve; J to spike; K to set; L to block.
Android: left-side touch joystick and on-screen action buttons.

## Current limitations
This is an early prototype, not a finished commercial volleyball simulation. Character visuals/animation and AI are basic. Rotation, full three-touch sequences, libero behavior, sets/tournaments, sound, online multiplayer and physical-device QA remain future work. The APK is a debug build and is not Play Store release-signed.
