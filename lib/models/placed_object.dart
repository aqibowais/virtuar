import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';

class PlacedObject {
  PlacedObject({
    required this.id,
    required this.modelId,
    required this.node,
    required this.anchor,
  });

  final String id;
  String modelId;
  ARNode node;
  ARPlaneAnchor anchor;
}
