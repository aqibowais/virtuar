import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:ar_flutter_plugin_plus/widgets/ar_view.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import '../data/ar_model_catalog.dart';
import '../models/ar_model_item.dart';
import '../models/placed_object.dart';
import '../widgets/ar_hud.dart';
import '../widgets/model_dock.dart';

class ArSessionScreen extends StatefulWidget {
  const ArSessionScreen({super.key});

  @override
  State<ArSessionScreen> createState() => _ArSessionScreenState();
}

class _ArSessionScreenState extends State<ArSessionScreen> {
  ARSessionManager? _sessionManager;
  ARObjectManager? _objectManager;
  ARAnchorManager? _anchorManager;

  final List<PlacedObject> _placedObjects = [];
  final ValueNotifier<int> _uiRevision = ValueNotifier(0);

  String _selectedModelId = ArModelCatalog.defaultModelId;
  String? _selectedObjectId;
  bool _showPlanes = false;
  bool _showScanHint = true;
  bool _isPlacing = false;
  double _pinchStartFactor = 1.0;
  int _activePointers = 0;
  bool _pinchActive = false;

  @override
  void dispose() {
    _sessionManager?.dispose();
    _uiRevision.dispose();
    super.dispose();
  }

  void _notifyUi() => _uiRevision.value++;

  PlacedObject? get _selectedObject {
    final id = _selectedObjectId;
    if (id == null) {
      return null;
    }
    for (final object in _placedObjects) {
      if (object.id == id) {
        return object;
      }
    }
    return null;
  }

  int get _selectedScalePercent {
    final selected = _selectedObject;
    if (selected == null) {
      return 100;
    }
    return (selected.userScaleFactor * 100).round();
  }

  void _onArViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    _sessionManager = sessionManager;
    _objectManager = objectManager;
    _anchorManager = anchorManager;

    sessionManager.onInitialize(
      showFeaturePoints: false,
      showPlanes: _showPlanes,
      showWorldOrigin: false,
      showAnimatedGuide: false,
      autoHideCoachingOverlay: true,
      handleTaps: true,
      handlePans: true,
      handleRotation: true,
    );
    objectManager.onInitialize(androidScaleFactor: 1.0, iosScaleFactor: 1.0);

    sessionManager.onPlaneOrPointTap = _onPlaneOrPointTapped;
    objectManager.onNodeTap = _onNodeTapped;
  }

  Future<void> _applySessionSettings() async {
    await _sessionManager?.onInitialize(
      showFeaturePoints: false,
      showPlanes: _showPlanes,
      showWorldOrigin: false,
      showAnimatedGuide: false,
      autoHideCoachingOverlay: true,
      handleTaps: true,
      handlePans: true,
      handleRotation: true,
    );
  }

  Future<void> _togglePlanes() async {
    _showPlanes = !_showPlanes;
    await _applySessionSettings();
    _notifyUi();
  }

  Future<void> _onPlaneOrPointTapped(List<ARHitTestResult> hits) async {
    if (_isPlacing || _objectManager == null || _anchorManager == null) {
      return;
    }

    final planeHits = hits
        .where((hit) => hit.type == ARHitTestResultType.plane)
        .toList();
    if (planeHits.isEmpty) {
      return;
    }

    await _placeObjectAtHit(planeHits.first);
  }

  void _onNodeTapped(List<String> nodeNames) {
    if (nodeNames.isEmpty) {
      return;
    }
    final tappedId = nodeNames.first;
    if (_placedObjects.any((object) => object.id == tappedId)) {
      _selectedObjectId = tappedId;
      _notifyUi();
    }
  }

  Future<void> _placeObjectAtHit(ARHitTestResult hit) async {
    final model = ArModelCatalog.byId(_selectedModelId);
    _isPlacing = true;

    try {
      final anchor = ARPlaneAnchor(transformation: hit.worldTransform);
      final didAddAnchor = await _anchorManager!.addAnchor(anchor);
      if (didAddAnchor != true) {
        return;
      }

      final objectId = const Uuid().v4();
      final node = _createNode(
        model: model,
        objectId: objectId,
        scale: model.defaultScale,
      );
      final didAddNode =
          await _objectManager!.addNode(node, planeAnchor: anchor);
      if (didAddNode != true) {
        await _anchorManager!.removeAnchor(anchor);
        return;
      }

      _placedObjects.add(
        PlacedObject(
          id: objectId,
          modelId: model.id,
          node: node,
          anchor: anchor,
          baseScale: model.defaultScale,
        ),
      );
      _selectedObjectId = objectId;
      _showScanHint = false;
      _notifyUi();
    } finally {
      _isPlacing = false;
    }
  }

  ARNode _createNode({
    required ArModelItem model,
    required String objectId,
    required double scale,
  }) {
    return ARNode(
      name: objectId,
      type: NodeType.localGLB,
      uri: model.assetPath,
      scale: vm.Vector3.all(scale),
      position: vm.Vector3.zero(),
      rotation: vm.Vector4(1, 0, 0, 0),
    );
  }

  void _applyScale(PlacedObject object, double userScaleFactor) {
    object.userScaleFactor = userScaleFactor.clamp(0.25, 4.0);
    object.node.scale = vm.Vector3.all(object.effectiveScale);
    _notifyUi();
  }

  void _onScaleStart(ScaleStartDetails details) {
    final selected = _selectedObject;
    if (selected == null) {
      return;
    }
    _pinchStartFactor = selected.userScaleFactor;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final selected = _selectedObject;
    if (selected == null || !_pinchActive) {
      return;
    }
    _applyScale(selected, _pinchStartFactor * details.scale);
  }

  void _onPointerDown(PointerDownEvent event) {
    _activePointers++;
    if (_activePointers >= 2 && _selectedObjectId != null) {
      _pinchActive = true;
      _pinchStartFactor = _selectedObject?.userScaleFactor ?? 1.0;
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    _activePointers = (_activePointers - 1).clamp(0, 10);
    if (_activePointers < 2) {
      _pinchActive = false;
    }
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _activePointers = (_activePointers - 1).clamp(0, 10);
    if (_activePointers < 2) {
      _pinchActive = false;
    }
  }

  Future<void> _onModelSelected(String modelId) async {
    _selectedModelId = modelId;

    final selected = _selectedObject;
    if (selected == null || selected.modelId == modelId) {
      _notifyUi();
      return;
    }

    await _replaceObjectModel(selected, modelId);
  }

  Future<void> _replaceObjectModel(
    PlacedObject placedObject,
    String modelId,
  ) async {
    final model = ArModelCatalog.byId(modelId);
    final preservedScale = placedObject.userScaleFactor;
    await _objectManager?.removeNode(placedObject.node);

    placedObject.modelId = modelId;
    placedObject.baseScale = model.defaultScale;
    placedObject.userScaleFactor = preservedScale;

    final replacementNode = _createNode(
      model: model,
      objectId: placedObject.id,
      scale: placedObject.effectiveScale,
    );
    final didAddNode = await _objectManager!.addNode(
      replacementNode,
      planeAnchor: placedObject.anchor,
    );

    if (didAddNode != true) {
      return;
    }

    placedObject.node = replacementNode;
    _notifyUi();
  }

  Future<void> _deleteSelected() async {
    final selected = _selectedObject;
    if (selected == null) {
      return;
    }

    _objectManager?.removeNode(selected.node);
    await _anchorManager?.removeAnchor(selected.anchor);

    _placedObjects.remove(selected);
    _selectedObjectId =
        _placedObjects.isEmpty ? null : _placedObjects.last.id;
    if (_placedObjects.isEmpty) {
      _showScanHint = true;
    }
    _notifyUi();
  }

  Future<void> _resetScene() async {
    for (final object in List<PlacedObject>.from(_placedObjects)) {
      _objectManager?.removeNode(object.node);
      await _anchorManager?.removeAnchor(object.anchor);
    }

    _placedObjects.clear();
    _selectedObjectId = null;
    _showScanHint = true;
    _notifyUi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Listener(
        onPointerDown: _onPointerDown,
        onPointerUp: _onPointerUp,
        onPointerCancel: _onPointerCancel,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ARView(
              onARViewCreated: _onArViewCreated,
              planeDetectionConfig: PlaneDetectionConfig.horizontal,
            ),
            if (_selectedObjectId != null)
              IgnorePointer(
                ignoring: !_pinchActive,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScaleUpdate,
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ArHud(
                showPlanes: _showPlanes,
                onTogglePlanes: _togglePlanes,
                onClearScene: _resetScene,
                hasObjects: _placedObjects.isNotEmpty,
                scanHint: _showScanHint
                    ? 'Scan a flat surface, then tap to place'
                    : null,
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ListenableBuilder(
                listenable: _uiRevision,
                builder: (context, _) {
                  return ModelDock(
                    selectedModelId: _selectedModelId,
                    placedObjects: _placedObjects,
                    selectedObjectId: _selectedObjectId,
                    selectedScalePercent: _selectedScalePercent,
                    onModelSelected: _onModelSelected,
                    onObjectSelected: (objectId) {
                      _selectedObjectId = objectId;
                      _notifyUi();
                    },
                    onDeleteSelected: _deleteSelected,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
