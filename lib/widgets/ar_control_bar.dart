import 'package:flutter/material.dart';

import '../data/ar_model_catalog.dart';
import '../models/ar_model_item.dart';
import '../models/placed_object.dart';

class ArControlBar extends StatelessWidget {
  const ArControlBar({
    super.key,
    required this.selectedModelId,
    required this.placedObjects,
    required this.selectedObjectId,
    required this.onModelSelected,
    required this.onObjectSelected,
    required this.onDeleteSelected,
    required this.onResetScene,
  });

  final String selectedModelId;
  final List<PlacedObject> placedObjects;
  final String? selectedObjectId;
  final ValueChanged<String> onModelSelected;
  final ValueChanged<String> onObjectSelected;
  final VoidCallback onDeleteSelected;
  final VoidCallback onResetScene;

  @override
  Widget build(BuildContext context) {
    final selectedModel = ArModelCatalog.byId(selectedModelId);
    PlacedObject? selectedObject;
    if (selectedObjectId != null) {
      for (final object in placedObjects) {
        if (object.id == selectedObjectId) {
          selectedObject = object;
          break;
        }
      }
    }

    return Material(
      color: Colors.black.withValues(alpha: 0.72),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                selectedObject == null
                    ? 'Next placement: ${selectedModel.displayName}'
                    : 'Selected: ${ArModelCatalog.byId(selectedObject.modelId).displayName}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ArModelCatalog.models.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final model = ArModelCatalog.models[index];
                    return _ModelChip(
                      model: model,
                      isSelected: model.id == selectedModelId,
                      onTap: () => onModelSelected(model.id),
                    );
                  },
                ),
              ),
              if (placedObjects.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Placed objects',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: placedObjects
                        .map(
                          (object) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                ArModelCatalog.byId(object.modelId).displayName,
                              ),
                              selected: object.id == selectedObjectId,
                              onSelected: (_) => onObjectSelected(object.id),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          selectedObjectId == null ? null : onDeleteSelected,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed:
                          placedObjects.isEmpty ? null : onResetScene,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModelChip extends StatelessWidget {
  const _ModelChip({
    required this.model,
    required this.isSelected,
    required this.onTap,
  });

  final ArModelItem model;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(model.displayName),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
    );
  }
}
