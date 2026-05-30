import 'package:flutter/material.dart';

import '../data/ar_model_catalog.dart';
import '../models/ar_model_item.dart';
import '../models/placed_object.dart';
import '../theme/virtuar_theme.dart';

class ModelDock extends StatelessWidget {
  const ModelDock({
    super.key,
    required this.selectedModelId,
    required this.placedObjects,
    required this.selectedObjectId,
    required this.selectedScalePercent,
    required this.onModelSelected,
    required this.onObjectSelected,
    required this.onDeleteSelected,
    required this.onScaleChanged,
  });

  final String selectedModelId;
  final List<PlacedObject> placedObjects;
  final String? selectedObjectId;
  final int selectedScalePercent;
  final ValueChanged<String> onModelSelected;
  final ValueChanged<String> onObjectSelected;
  final VoidCallback onDeleteSelected;
  final ValueChanged<double> onScaleChanged;

  @override
  Widget build(BuildContext context) {
    PlacedObject? selectedObject;
    if (selectedObjectId != null) {
      for (final object in placedObjects) {
        if (object.id == selectedObjectId) {
          selectedObject = object;
          break;
        }
      }
    }

    final selectedModel = ArModelCatalog.byId(selectedModelId);

    return RepaintBoundary(
      child: Material(
        color: VirtuarTheme.surface.withValues(alpha: 0.92),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedObject == null
                                ? 'Place model'
                                : ArModelCatalog.byId(selectedObject.modelId)
                                    .displayName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selectedObject == null
                                ? 'Tap a surface to add ${selectedModel.displayName}'
                                : 'Drag to move · Rotate with two fingers · $selectedScalePercent%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selectedObject != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: selectedObject.userScaleFactor > 0.25
                                ? () => onScaleChanged(
                                      (selectedObject!.userScaleFactor - 0.1)
                                          .clamp(0.25, 4.0),
                                    )
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: VirtuarTheme.accent,
                            tooltip: 'Shrink',
                          ),
                          IconButton(
                            onPressed: selectedObject.userScaleFactor < 4.0
                                ? () => onScaleChanged(
                                      (selectedObject!.userScaleFactor + 0.1)
                                          .clamp(0.25, 4.0),
                                    )
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: VirtuarTheme.accent,
                            tooltip: 'Enlarge',
                          ),
                          IconButton.filledTonal(
                            onPressed: onDeleteSelected,
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  Colors.red.withValues(alpha: 0.18),
                              foregroundColor: Colors.redAccent,
                            ),
                            icon: const Icon(Icons.delete_outline, size: 20),
                          ),
                        ],
                      ),
                  ],
                ),
                if (selectedObject != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.zoom_out_map,
                          size: 16, color: Colors.white54),
                      Expanded(
                        child: Slider(
                          value: selectedObject.userScaleFactor,
                          min: 0.25,
                          max: 4.0,
                          divisions: 75,
                          label: '$selectedScalePercent%',
                          activeColor: VirtuarTheme.accent,
                          onChanged: onScaleChanged,
                        ),
                      ),
                      Text(
                        '$selectedScalePercent%',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ArModelCatalog.models.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final model = ArModelCatalog.models[index];
                      return _ModelPill(
                        model: model,
                        isSelected: model.id == selectedModelId,
                        onTap: () => onModelSelected(model.id),
                      );
                    },
                  ),
                ),
                if (placedObjects.length > 1) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: placedObjects.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final object = placedObjects[index];
                        final label =
                            ArModelCatalog.byId(object.modelId).displayName;
                        final isSelected = object.id == selectedObjectId;
                        return ChoiceChip(
                          label: Text(label, style: const TextStyle(fontSize: 12)),
                          selected: isSelected,
                          onSelected: (_) => onObjectSelected(object.id),
                          visualDensity: VisualDensity.compact,
                          selectedColor:
                              VirtuarTheme.accent.withValues(alpha: 0.25),
                          labelStyle: TextStyle(
                            color: isSelected ? VirtuarTheme.accent : Colors.white70,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModelPill extends StatelessWidget {
  const _ModelPill({
    required this.model,
    required this.isSelected,
    required this.onTap,
  });

  final ArModelItem model;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? VirtuarTheme.accent.withValues(alpha: 0.2)
          : Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected ? VirtuarTheme.accent : Colors.white12,
            ),
          ),
          child: Text(
            model.displayName,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? VirtuarTheme.accent : Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
