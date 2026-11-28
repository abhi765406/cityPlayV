# City Stories — Android open-city prototype

An original, low-poly open-city action-adventure prototype. It is **inspired by the open-world genre**, not a copy of GTA V. It currently includes a procedural city, third-person walking, Android touch buttons, an intro story scene, a mission marker, a delivery mission, and a basic reward/mission-complete flow.

## Important scope note
A full GTA V-sized game—with its huge authored world, licensed-quality assets, voice acting, cinematic cutscenes, vehicles, police/traffic AI, and dozens of missions—cannot realistically be produced as a complete APK from one starter project. This repository is a small playable foundation to extend. It does not include GTA V assets or story.

## Build APK with GitHub Actions
1. Create a GitHub repository.
2. Upload all files from this ZIP to the repository root (keep `.github/workflows/build-android.yml`).
3. Commit/push to `main` or `master`.
4. Open **Actions** → **Build Android APK** → select the latest successful run.
5. Under **Artifacts**, download `CityStories-Android-APK`. Extract the artifact ZIP to get `CityStories-debug.apk`.
6. Install on an ARM64 Android device. You may need to allow installation from your browser/file manager.

You can also start a build manually using **Actions → Build Android APK → Run workflow**.

## Controls
- PC testing: WASD to move, E to interact.
- Android: directional touch controls and ACTION button.
- Walk to the gold ring at the plaza and press E/ACTION. Go to the destination around (-28, -28), then return to the plaza.

## Engine
Built with Godot 4.3 (open-source engine). Blender can be used later to create custom 3D models, animations, and props; Blender itself is not the runtime engine for the Android game.

## Known prototype limitations
- No vehicle driving yet; cars are decorative props.
- No save/load, minimap, combat, police, traffic simulation, voice acting, or full cinematic camera system.
- The touch UI and export setup may need adjustment depending on the Godot/Android SDK versions. The GitHub Actions run is the definitive test; this ZIP is source code, not a prebuilt APK.
