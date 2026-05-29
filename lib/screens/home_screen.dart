import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'ar_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _startAr(BuildContext context) async {
    final status = await Permission.camera.request();
    if (!context.mounted) {
      return;
    }

    if (status.isGranted) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const ArScreen()));
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera permission required'),
        content: const Text(
          'Virtuar needs camera access to run augmented reality. '
          'Please grant camera permission in system settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Virtuar'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Icon(
              Icons.view_in_ar,
              size: 88,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Augmented Reality Demo',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            const Text(
              '• Point your camera at a flat surface\n'
              '• Tap to place robot and mech models\n'
              '• Drag and rotate objects with gestures\n'
              '• Switch bots from the bottom toolbar',
              style: TextStyle(height: 1.6),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _startAr(context),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Start AR'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Requires a physical Android device with ARCore support.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
