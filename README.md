# ZERO POINT

Cinematic sci-fi action prototype for Android, built with Godot 4.3+.

## Included
- Procedurally generated 3D night city, layered skyline, emissive road markings, fog and glow.
- 40-second opening cinematic with camera movement, story captions and an approaching rescue dropship.
- 3D player character and hostile robot units.
- Basic combat loop and touch controls.
- Android-compatible GL Compatibility renderer.

## Run locally
1. Install Godot 4.3 or later and matching export templates.
2. Import `project.godot`.
3. Run the main scene.

## Android build
The repository includes a GitHub Actions workflow to export an APK using Godot's Android export preset. Open **Actions**, run **Build Android APK**, then download the `ZERO-POINT-android` artifact from the completed workflow.

This is an early playable vertical slice, not a finished AAA game. Geometry is procedural placeholder art; bespoke high-detail character, vehicle and enemy assets, animation, audio, level design and performance testing remain future production work.

Build workflow: `.github/workflows/android.yml` exports the Android preset and uploads the APK artifact when the build succeeds.
