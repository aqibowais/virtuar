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
import '../widgets/ar_control_bar.dart';

class ArScreen extends StatefulWidget {
  const ArScreen({super.key});

  @override
  State<ArScreen> createState() => _ArScreenState();
}

class _ArScreenState extends State<ArScreen> {
  ARSessionManager? _sessionManager;
  ARObjectManager? _objectManager;
  ARAnchorManager? _anchorManager;

  final List<PlacedObject> _placedObjects = [];
  String _selectedModelId = ArModelCatalog.defaultModelId;
  String? _selectedObjectId;
  bool _showPlanes = true;
  bool _showCoaching = true;
  bool _isPlacing = false;

  @override
  void dispose() {
    _sessionManager?.dispose();
    super.dispose();
  }

  PlacedObject? get _selectedObject {
    if (_selectedObjectId == null) {
      return null;
    }
    for (final object in _placedObjects) {
      if (object.id == _selectedObjectId) {
        return object;
      }
    }
    return null;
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
      handleTaps: true,
      handlePans: true,
      handleRotation: true,
    );
    objectManager.onInitialize(androidScaleFactor: 1.0, iosScaleFactor: 1.0);

    sessionManager.onPlaneOrPointTap = _onPlaneOrPointTapped;
    objectManager.onNodeTap = _onNodeTapped;
  }

  Future<void> _updatePlaneVisibility(bool showPlanes) async {
    setState(() => _showPlanes = showPlanes);
    await _sessionManager?.onInitialize(
      showFeaturePoints: false,
      showPlanes: showPlanes,
      showWorldOrigin: false,
      handleTaps: true,
      handlePans: true,
      handleRotation: true,
    );
  }

  Future<void> _onPlaneOrPointTapped(List<ARHitTestResult> hits) async {
    if (_isPlacing || _objectManager == null || _anchorManager == null) {
      return;
    }

    final planeHits = hits
        .where((hit) => hit.type == ARHitTestResultType.plane)
        .toList();
    if (planeHits.isEmpty) {
      _sessionManager?.onError('No plane detected. Move the device slowly.');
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
      setState(() => _selectedObjectId = tappedId);
    }
  }

  Future<void> _placeObjectAtHit(ARHitTestResult hit) async {
    final model = ArModelCatalog.byId(_selectedModelId);
    setState(() => _isPlacing = true);

    try {
      final anchor = ARPlaneAnchor(transformation: hit.worldTransform);
      final didAddAnchor = await _anchorManager!.addAnchor(anchor);
      if (didAddAnchor != true) {
        _sessionManager?.onError('Could not anchor object to the surface.');
        return;
      }

      final objectId = const Uuid().v4();
      final node = _createNode(model: model, objectId: objectId);
      final didAddNode =
          await _objectManager!.addNode(node, planeAnchor: anchor);
      if (didAddNode != true) {
        await _anchorManager!.removeAnchor(anchor);
        _sessionManager?.onError('Could not load the 3D model.');
        return;
      }

      setState(() {
        _placedObjects.add(
          PlacedObject(
            id: objectId,
            modelId: model.id,
            node: node,
            anchor: anchor,
          ),
        );
        _selectedObjectId = objectId;
        _showCoaching = false;
      });
    } finally {
      if (mounted) {
        setState(() => _isPlacing = false);
      }
    }
  }

  ARNode _createNode({
    required ArModelItem model,
    required String objectId,
  }) {
    return ARNode(
      name: objectId,
      type: NodeType.localGLB,
      uri: model.assetPath,
      scale: vm.Vector3.all(model.defaultScale),
      position: vm.Vector3.zero(),
      rotation: vm.Vector4(1, 0, 0, 0),
    );
  }

  Future<void> _onModelSelected(String modelId) async {
    setState(() => _selectedModelId = modelId);

    final selected = _selectedObject;
    if (selected == null || selected.modelId == modelId) {
      return;
    }

    await _replaceObjectModel(selected, modelId);
  }

  Future<void> _replaceObjectModel(
    PlacedObject placedObject,
    String modelId,
  ) async {
    final model = ArModelCatalog.byId(modelId);
    await _objectManager?.removeNode(placedObject.node);

    final replacementNode = _createNode(
      model: model,
      objectId: placedObject.id,
    );
    final didAddNode = await _objectManager!.addNode(
      replacementNode,
      planeAnchor: placedObject.anchor,
    );

    if (didAddNode != true) {
      _sessionManager?.onError('Could not replace the selected object.');
      return;
    }

    setState(() {
      placedObject.modelId = modelId;
      placedObject.node = replacementNode;
    });
  }

  Future<void> _deleteSelected() async {
    final selected = _selectedObject;
    if (selected == null) {
      return;
    }

    _objectManager?.removeNode(selected.node);
    await _anchorManager?.removeAnchor(selected.anchor);

    setState(() {
      _placedObjects.remove(selected);
      _selectedObjectId =
          _placedObjects.isEmpty ? null : _placedObjects.last.id;
      if (_placedObjects.isEmpty) {
        _showCoaching = true;
      }
    });
  }

  Future<void> _resetScene() async {
    for (final object in List<PlacedObject>.from(_placedObjects)) {
      _objectManager?.removeNode(object.node);
      await _anchorManager?.removeAnchor(object.anchor);
    }

    setState(() {
      _placedObjects.clear();
      _selectedObjectId = null;
      _showCoaching = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ARView(
            onARViewCreated: _onArViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
          ),
          if (_showCoaching)
            Align(
              alignment: Alignment.topCenter,
              child: SafeArea(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _placedObjects.isEmpty
                        ? 'Move your phone to detect surfaces, then tap to place an object.'
                        : 'Tap another surface to place more objects.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.55),
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Virtuar AR',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton.filledTonal(
                      onPressed: () => _updatePlaneVisibility(!_showPlanes),
                      icon: Icon(
                        _showPlanes ? Icons.grid_on : Icons.grid_off,
                      ),
                      tooltip: 'Toggle planes',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.55),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: ArControlBar(
              selectedModelId: _selectedModelId,
              placedObjects: _placedObjects,
              selectedObjectId: _selectedObjectId,
              onModelSelected: _onModelSelected,
              onObjectSelected: (objectId) {
                setState(() => _selectedObjectId = objectId);
              },
              onDeleteSelected: _deleteSelected,
              onResetScene: _resetScene,
            ),
          ),
        ],
      ),
    );
  }
}
