# VOLLEY 3D

Godot 4 3D volleyball prototype for Android and desktop.

## Prototype features
- Procedurally generated indoor court, net, posts, arena floor and lighting.
- Twelve on-court characters (six per team), with one user-controlled player.
- Desktop keyboard controls and Android touch controls.
- Serve, jump, set, spike and block actions.
- Basic teammate and opponent positioning AI.
- Rigid-body ball physics, court-contact detection and rally scoring.
- Quick-match scoreboard and rally status.

## Controls
Desktop: WASD / arrow keys to move; Space to jump; F to serve; J to spike; K to set; L to block.
Android: drag on the left half of the screen to move; use the action buttons on the right.

## Run
Install Godot 4.2 or later, import this folder by selecting project.godot, then press Play.

## Android export
Install Godot's Android export templates and configure Android SDK/JDK paths in Editor Settings. Create an Android export preset and export an APK. This repository currently contains source code; no compiled or device-tested APK is included.

## Limitations
This is an early playable foundation. Player models and animations are placeholders; AI is basic. Official rotation/three-touch rules, audio, tournament progression, online multiplayer and device performance testing remain future work.
