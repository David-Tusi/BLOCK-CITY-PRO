<div align="center">

# BLOCK CITY PRO 🚗🌆
### 3D Android city-exploration prototype

</div>

This repository now includes a separate Godot 4.3 3D project and a GitHub Actions workflow to export an Android APK. The older HTML/WebView build is not the new Godot 3D APK.

## Build APK from Android (no PC)
1. Open [GitHub Actions](https://github.com/David-Tusi/BLOCK-CITY-PRO/actions).
2. Choose **Build BLOCK CITY PRO 3D Android APK**.
3. Tap **Run workflow** if available, or wait for the push-triggered build.
4. When the run finishes with a green check, open it and scroll to **Artifacts**.
5. Download **BLOCK-CITY-PRO-3D-ANDROID-APK**, extract the ZIP, and install the APK on your Android phone.

## Project files
- `godot/` — Godot project, procedural 3D city, player and camera scripts.
- `godot/export_presets.cfg` — Android export preset.
- `godot/icon.svg` — BLOCK CITY PRO app/game icon.
- `.github/workflows/android-apk.yml` — cloud Android APK build pipeline.

## Current prototype scope
This is an early 3D exploration prototype with generated buildings, roads, parks, trees, a decorative vehicle, a simple player/camera and touch movement UI. It is not yet a complete GTA-like game: proper driving physics, detailed character/vehicle assets, story missions, save system and real online multiplayer still need development. Online play requires a separate server/backend and network synchronization.

The generated APK is a debug/test build, not a Play Store release-signed package.
