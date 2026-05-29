---
name: Virtuar AR Demo Plan
overview: "Transform the fresh virtuar Flutter template into an Android ARCore demo using `ar_flutter_plugin_plus`: tap detected planes to place sample GLB models, control them with gestures, replace via a toolbar, then extend to multiple independently selectable objects."
todos:
  - id: setup-android-deps
    content: Add ar_flutter_plugin_plus, permission_handler, vector_math; configure minSdk 24, camera/AR manifest, debuggable=false; bundle sample GLB assets
    status: pending
  - id: app-shell
    content: Replace counter template with HomeScreen (intro + permission gate) and ArScreen scaffold
    status: pending
  - id: ar-session
    content: "Implement ARView session init: plane detection, tap handler, coaching overlay"
    status: pending
  - id: single-object
    content: Tap-to-place single GLB with anchor; toolbar model picker and replace/delete/reset
    status: pending
  - id: gestures
    content: Enable pan/rotate/pinch gestures on the active placed object via ARObjectManager
    status: pending
  - id: multi-object
    content: PlacedObject registry, tap-to-select, place multiple objects, per-object replace/delete, reset all
    status: pending
  - id: demo-polish
    content: Dark AR theme, selection chip, plane toggle, update widget test, document device demo steps in README
    status: pending
isProject: false
---

# Virtuar AR Implementation Plan

## Current state

[virtuar](c:\App_Dev\virtuar) is a stock Flutter counter template:

- Single file: [`lib/main.dart`](c:\App_Dev\virtuar\lib\main.dart)
- No AR dependencies in [`pubspec.yaml`](c:\App_Dev\virtuar\pubspec.yaml)
- Android uses default `minSdk = flutter.minSdkVersion` and no camera/AR permissions in [`android/app/src/main/AndroidManifest.xml`](c:\App_Dev\virtuar\android\app\src\main\AndroidManifest.xml)

**Important constraint:** ARCore requires a **physical Android device** (API 24+, Google Play Services for AR). Emulators are unreliable for this demo.

---

## Recommended stack

| Piece | Choice | Why |
|-------|--------|-----|
| AR plugin | [`ar_flutter_plugin_plus`](https://pub.dev/packages/ar_flutter_plugin_plus) ^1.1.3 | You asked for AR Flutter Plugin Plus; actively maintained fork of the original plugin with plane placement, GLB support, and gesture transforms |
| Permissions | `permission_handler` | Runtime camera permission before opening AR |
| Math | `vector_math` | 3D transforms (plugin dependency pattern) |

We will **not** use the original `ar_flutter_plugin` (0.7.3, unmaintained) or Android-only `arcore_flutter_plus` unless the plus fork fails to build on Flutter 3.35.1.

---

## Target architecture

```mermaid
flowchart TD
    HomeScreen -->|Start AR| ArScreen
    ArScreen --> ARView
    ARView --> SessionMgr[ARSessionManager]
    ARView --> ObjectMgr[ARObjectManager]
    ARView --> AnchorMgr[ARAnchorManager]
    ArScreen --> Catalog[ArModelCatalog]
    ArScreen --> State[PlacedObjectRegistry]
    ArScreen --> ControlBar[ArControlBar]
    ControlBar -->|pick model| Catalog
    ControlBar -->|delete / reset| State
    State -->|add/remove/select| ObjectMgr
    PlaneTap -->|place or select| State
    Gestures -->|pan/rotate/scale| ObjectMgr
```

### Proposed file layout

```
lib/
  main.dart                    # MaterialApp, theme, routes
  screens/
    home_screen.dart           # Short intro + "Start AR" CTA
    ar_screen.dart             # ARView + session lifecycle
  models/
    ar_model_item.dart         # id, displayName, assetPath
    placed_object.dart         # id, modelId, node reference
  data/
    ar_model_catalog.dart      # 2-3 bundled sample GLBs
  widgets/
    ar_control_bar.dart        # model picker, delete, reset, selection chip
assets/
  models/
    duck.glb                   # Khronos / sample asset
    chair.glb
    cube.glb
```

Keep scope tight: no Firebase, cloud anchors, or image tracking for the professor demo.

---

## Phase 1 — Android + plugin foundation

### 1. Dependencies and assets

Update [`pubspec.yaml`](c:\App_Dev\virtuar\pubspec.yaml):

```yaml
dependencies:
  ar_flutter_plugin_plus: ^1.1.3
  permission_handler: ^11.3.1
  vector_math: ^2.1.4

flutter:
  assets:
    - assets/models/
```

Add 2–3 small CC0/sample GLB files under `assets/models/` (e.g. Khronos `Duck.glb`, a simple chair, a cube). These render reliably in professor demos without custom modeling work.

### 2. Android configuration

**[`android/app/build.gradle.kts`](c:\App_Dev\virtuar\android\app\build.gradle.kts)**

- Set `minSdk = 24` (ARCore requirement)
- Add `debug { isDebuggable = false }` inside `buildTypes` — the plugin documents an ARCore tracking bug when `debuggable=true`; this matters even for `flutter run` demos

**[`android/app/src/main/AndroidManifest.xml`](c:\App_Dev\virtuar\android\app\src\main\AndroidManifest.xml)**

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera.ar" android:required="true" />
```

Inside `<application>`:

```xml
<meta-data android:name="com.google.ar.core" android:value="required" />
```

### 3. App shell

Replace counter UI in [`lib/main.dart`](c:\App_Dev\virtuar\lib\main.dart) with:

- App title: **Virtuar**
- Theme tuned for dark AR overlay (dark scaffold, light control bar)
- Routes: `HomeScreen` → `ArScreen`

**[`home_screen.dart`](c:\App_Dev\virtuar\lib\screens\home_screen.dart)** — brief bullets for your presentation:

- Point camera at a flat surface
- Tap to place objects
- Use gestures to move/rotate/scale
- Switch models from the bottom bar

On "Start AR", request camera permission; if denied, show a clear error dialog.

---

## Phase 2 — Single-object placement, replace, and control (MVP demo)

This is the core story for your professor: **detect space → place → manipulate → swap model**.

### AR session setup (`ar_screen.dart`)

Pattern from the plugin examples:

1. Embed `ARView` full-screen with `PlaneDetectionConfig.horizontalAndVertical`
2. In `onARViewCreated`, capture:
   - `ARSessionManager`
   - `ARObjectManager`
   - `ARAnchorManager`
3. Call `arSessionManager.onInitialize(showPlanes: true, handleTaps: true, ...)`
4. Enable gestures on `ARObjectManager` (pan / rotation / pinch handlers the plugin exposes)

### Placement flow

```dart
// Pseudocode — mirrors plugin example "Objects & Anchors on Planes"
onPlaneOrPointTap(hits) {
  if (hits.isEmpty) return;
  final hit = hits.first;
  final anchor = ARPlaneAnchor(transformation: hit.worldTransform);
  arAnchorManager.addAnchor(anchor);
  arObjectManager.addNode(
    ARNode(
      type: NodeType.localGLTF2, // or webGLB depending on asset packaging
      uri: selectedModel.assetPath,
      scale: Vector3(0.2, 0.2, 0.2),
      position: Vector3(0, 0, 0),
      rotation: Vector4(1, 0, 0, 0),
    ),
    planeAnchor: anchor,
  );
}
```

**Replace behavior (single-object mode):**

- Keep one `PlacedObject? _activeObject`
- Before placing a new object (or when user taps "Replace" after picking a new model), call `removeNode` + `removeAnchor` on the existing instance, then place fresh
- Toolbar shows currently selected model thumbnail/name

### Gesture control (your choice)

- **Pan** → translate on plane
- **Pinch** → uniform scale
- **Two-finger rotate** → yaw rotation

No sliders needed; the bottom toolbar handles non-gesture actions only.

### Bottom toolbar (`ar_control_bar.dart`)

| Control | Action |
|---------|--------|
| Model chips (duck / chair / cube) | Set `selectedModel`; if object exists → replace in place |
| Delete | Remove active object |
| Reset scene | Remove all anchors/nodes, clear selection |
| Hint text | "Move phone to find surfaces" / "Tap plane to place" |

Optional: toggle plane mesh visibility for clearer explanation during the presentation.

---

## Phase 3 — Multiple objects (next feature)

Extend the same screen; no new routes.

### State model

```dart
class PlacedObject {
  final String id;           // uuid
  final String modelId;
  ARNode node;
  ARPlaneAnchor anchor;
  bool isSelected;
}
```

Maintain `List<PlacedObject> _objects` and `String? _selectedId`.

### Interaction rules

| User action | Result |
|-------------|--------|
| Tap empty detected plane | Place **new** object using current model (do not delete others) |
| Tap existing object | Select it (highlight via scale outline or status chip); gestures apply only to selected |
| Pick different model in toolbar | Replace **selected** object's model, or if none selected, change default for next placement |
| Delete | Remove selected object only |
| Reset | Clear all |

### Selection hit-testing

Use plugin node tap callbacks (`onNodeTap` / hit-test against placed nodes — exact API name from plugin docs during implementation). If node-level taps are flaky, fallback: maintain last-placed as selected and add a horizontal "placed objects" list in the toolbar to switch selection explicitly (good for demos).

### Professor-friendly demo script (built into UI)

1. Scan room → planes appear  
2. Place duck  
3. Place chair elsewhere → **two objects coexist**  
4. Tap chair → rotate/scale with gestures  
5. Swap chair → cube via toolbar  
6. Delete duck → chair remains  

---

## UX wireframe (single screen)

```
┌─────────────────────────────┐
│  Virtuar AR          [planes]│  ← optional toggle
│                              │
│      (live camera + AR)      │
│                              │
│   "Tap a surface to place"   │  ← coaching overlay, fades after first place
├─────────────────────────────┤
│ Selected: Chair              │
│ [Duck] [Chair] [Cube]        │  ← model picker
│ [Delete] [Reset scene]       │
└─────────────────────────────┘
```

---

## Testing and demo checklist

1. **Build:** `fvm flutter pub get` then `fvm flutter run` on a physical ARCore phone
2. **Permission:** deny/allow camera once to verify graceful handling
3. **Tracking:** move device slowly; confirm planes render
4. **Place:** tap floor/table; model anchors and stays when walking around
5. **Gestures:** pan/rotate/scale selected object
6. **Replace:** switch model via toolbar
7. **Multi:** place 3 objects, select each, delete one, reset all
8. **Fallback:** if tracking is jittery in debug, run `fvm flutter run --release` for the presentation

Update [`test/widget_test.dart`](c:\App_Dev\virtuar\test\widget_test.dart) to smoke-test `HomeScreen` renders (ARView stays manual/device-tested).

---

## Risks and mitigations

| Risk | Mitigation |
|------|------------|
| ARCore tracking jitter in debug | `isDebuggable = false` in debug buildType; use release for final demo |
| Plugin build issues on Flutter 3.35.1 | Pin `ar_flutter_plugin_plus: ^1.1.3`; check plugin example app if Gradle conflicts |
| GLB fails to load | Start with Khronos-validated `.glb`; keep files under ~5 MB |
| Tap selects plane instead of object | Add explicit selection list in toolbar for reliable demo |
| Device lacks ARCore | Show unsupported dialog on startup via `ArCoreAvailability` check if plugin exposes it |

---

## Implementation order (recommended)

1. Android config + dependencies + sample assets  
2. Home screen + permission gate  
3. AR screen with plane detection only (empty scene)  
4. Single-object tap-to-place  
5. Gestures on placed object  
6. Toolbar: model picker + replace + delete + reset  
7. Multi-object registry + selection + per-object delete  
8. Polish: coaching text, dark theme, home-screen talking points  

Phases 1–6 deliver a solid professor demo; phase 7 adds the "multiple objects" feature you called out as next.
