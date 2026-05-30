import 'package:flutter/material.dart';

import '../theme/virtuar_theme.dart';

class ArHud extends StatelessWidget {
  const ArHud({
    super.key,
    required this.showPlanes,
    required this.onTogglePlanes,
    required this.onClearScene,
    required this.onBack,
    required this.hasObjects,
    this.scanHint,
  });

  final bool showPlanes;
  final VoidCallback onTogglePlanes;
  final VoidCallback onClearScene;
  final VoidCallback onBack;
  final bool hasObjects;
  final String? scanHint;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                _GlassIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back to home',
                  onPressed: onBack,
                ),
                const SizedBox(width: 4),
                _GridToggleButton(
                  showPlanes: showPlanes,
                  onPressed: onTogglePlanes,
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: VirtuarTheme.surface.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Text(
                    'Virtuar',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const Spacer(),
                _GlassIconButton(
                  icon: Icons.delete_sweep_outlined,
                  tooltip: 'Clear scene',
                  onPressed: hasObjects ? onClearScene : null,
                ),
              ],
            ),
          ),
        ),
        if (scanHint != null)
          Padding(
            padding: const EdgeInsets.only(top: 12, left: 24, right: 24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: VirtuarTheme.surface.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                scanHint!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ),
      ],
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: VirtuarTheme.surface.withValues(alpha: 0.82),
        foregroundColor: Colors.white,
        disabledBackgroundColor: VirtuarTheme.surface.withValues(alpha: 0.4),
        disabledForegroundColor: Colors.white38,
      ),
      icon: Icon(icon, size: 22),
    );
  }
}

class _GridToggleButton extends StatelessWidget {
  const _GridToggleButton({
    required this.showPlanes,
    required this.onPressed,
  });

  final bool showPlanes;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: showPlanes ? 'Hide surface grid' : 'Show surface grid',
      style: IconButton.styleFrom(
        backgroundColor: showPlanes
            ? VirtuarTheme.accent.withValues(alpha: 0.25)
            : VirtuarTheme.surface.withValues(alpha: 0.82),
        foregroundColor: showPlanes ? VirtuarTheme.accent : Colors.white54,
      ),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          showPlanes ? Icons.grid_on_rounded : Icons.grid_off_rounded,
          key: ValueKey(showPlanes),
          size: 22,
        ),
      ),
    );
  }
}
