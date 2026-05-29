# Virtuar

An Android ARCore demo built with Flutter and [`ar_flutter_plugin_plus`](https://pub.dev/packages/ar_flutter_plugin_plus). Place 3D models on detected surfaces, manipulate them with gestures, swap models, and manage multiple objects in the scene.

## Requirements

- Flutter 3.35.1 via FVM
- Physical Android device with Google Play Services for AR
- Android API 24+

Emulators are not recommended for AR testing.

## Getting started

```bash
fvm flutter pub get
fvm flutter run
```

If tracking feels unstable during development, use a release build for demos:

```bash
fvm flutter run --release
```

## Demo flow

1. Open the app and tap **Start AR**.
2. Grant camera permission.
3. Move the phone slowly until AR planes appear on flat surfaces.
4. Tap a detected surface to place the selected model.
5. Tap a placed object to select it, then drag or rotate with gestures.
6. Use the bottom toolbar to switch models, delete the selected object, or reset the scene.
7. Place multiple objects on different surfaces and switch between them using the placed-object chips.

## Bundled models

Eight robot/mech GLB models ship under `assets/models/robots/` (CC0 / sample assets from Quaternius, Khronos, and Three.js examples).

| Model | Description |
|-------|-------------|
| Quaternius Bot | Low-poly animated robot |
| X-Bot | Mixamo-style humanoid robot |
| Mech Soldier | Armored mech character |
| Rigged Bot / Simple Bot | Khronos rigged test characters |
| Brain Mech | Mechanical brainstem prop |
| Ion Drive | Sci-fi engine prop |
| Humanoid Bot | Humanoid character mesh |

### Sketchfab robots (manual import)

Sketchfab requires a logged-in download; the app cannot fetch those files automatically. After you download GLB from Sketchfab, follow [`assets/models/robots/sketchfab/README.md`](assets/models/robots/sketchfab/README.md) for these models:

- [Robotic dog with QZB95 rifle](https://sketchfab.com/3d-models/robotic-dog-with-qzb95-rifle-09e67814516e4500a9c6b2d396ba42ca)
- [Another Robot](https://sketchfab.com/3d-models/another-robot-b5187425ddb14676a93ab21f050e0e6f)
- [Robot character](https://sketchfab.com/3d-models/robot-character-2fe59c8ef49547d2a1e0a65506701a7e)
- [Robot (Lagst)](https://sketchfab.com/3d-models/robot-435566387be94cbfbc623c3d45241769)

**Why `robot.glb` failed before:** the asset path in the catalog did not match the file on disk, and the 29 MB Sketchfab export used extensions/compression that are heavy for mobile AR. Use the smaller bundled robots first, or re-export Sketchfab models as GLB without Draco.

## Project structure

```
lib/
  main.dart
  screens/
    home_screen.dart
    ar_screen.dart
  models/
    ar_model_item.dart
    placed_object.dart
  data/
    ar_model_catalog.dart
  widgets/
    ar_control_bar.dart
```

## Android notes

- `minSdk` is set to 24 for ARCore.
- For the smoothest ARCore tracking during demos, prefer `fvm flutter run --release` (some devices have tracking issues in debug builds).
