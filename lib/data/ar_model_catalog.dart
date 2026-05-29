import '../models/ar_model_item.dart';

/// Robot GLB models under `assets/models/robots/`.
/// Scales are tuned per mesh bounds with [androidScaleFactor: 1.0].
class ArModelCatalog {
  static const models = <ArModelItem>[
    // ArModelItem(
    //   id: 'quaternius_robot',
    //   displayName: 'Quaternius Bot',
    //   assetPath: 'assets/models/robots/quaternius_robot.glb',
    //   defaultScale: 15.0,
    // ),
    // ArModelItem(
    //   id: 'xbot',
    //   displayName: 'X-Bot',
    //   assetPath: 'assets/models/robots/xbot.glb',
    //   defaultScale: 0.05,
    // ),
    // ArModelItem(
    //   id: 'mech_soldier',
    //   displayName: 'Mech Soldier',
    //   assetPath: 'assets/models/robots/mech_soldier.glb',
    //   defaultScale: 0.01,
    // ),
    // ArModelItem(
    //   id: 'rigged_figure',
    //   displayName: 'Rigged Bot',
    //   assetPath: 'assets/models/robots/rigged_figure.glb',
    //   defaultScale: 1.0,
    // ),
    // ArModelItem(
    //   id: 'rigged_simple',
    //   displayName: 'Simple Bot',
    //   assetPath: 'assets/models/robots/rigged_simple.glb',
    //   defaultScale: 0.16,
    // ),
    // Uncomment after manual Sketchfab GLB import (see assets/models/robots/sketchfab/README.md):
    ArModelItem(
      id: 'robotic_dog',
      displayName: 'Robotic Dog',
      assetPath: 'assets/models/robots/sketchfab/robotic_dog.glb',
      defaultScale: 0.16,
    ),
    ArModelItem(
      id: 'another_robot',
      displayName: 'Another Robot',
      assetPath: 'assets/models/robots/sketchfab/another_robot.glb',
      defaultScale: 0.16,
    ),
    ArModelItem(
      id: 'robot_character',
      displayName: 'Robot Character',
      assetPath: 'assets/models/robots/sketchfab/robot_character.glb',
      defaultScale: 0.16,
    ),
    // ArModelItem(
    //   id: 'lagst_robot',
    //   displayName: 'Lagst Robot',
    //   assetPath: 'assets/models/robots/sketchfab/lagst_robot.glb',
    //   defaultScale: 1.0,
    // ),
    ArModelItem(
      id: 'brain_stem',
      displayName: 'Brain Mech',
      assetPath: 'assets/models/robots/brain_stem.glb',
      defaultScale: 0.35,
    ),
    ArModelItem(
      id: 'ion_drive',
      displayName: 'Ion Drive',
      assetPath: 'assets/models/robots/ion_drive.glb',
      defaultScale: 0.2,
    ),
    ArModelItem(
      id: 'michelle_mech',
      displayName: 'Humanoid Bot',
      assetPath: 'assets/models/robots/michelle_mech.glb',
      defaultScale: 1.0,
    ),
    ArModelItem(
      id: 'cyber_fox',
      displayName: 'Cyber Fox',
      assetPath: 'assets/models/robots/cyber_fox.glb',
      defaultScale: 0.01,
    ),
    ArModelItem(
      id: 'aerial_mech',
      displayName: 'Aerial Mech',
      assetPath: 'assets/models/robots/aerial_mech.glb',
      defaultScale: 0.005,
    ),
  ];

  static ArModelItem byId(String id) {
    return models.firstWhere((model) => model.id == id);
  }

  static String defaultModelId = models.first.id;
}
