import 'package:flutter/material.dart';

import '../theme.dart';

class GameControls extends StatelessWidget {
  const GameControls({
    super.key,
    required this.onUndo,
    required this.onReset,
    required this.enabled,
  });

  final VoidCallback onUndo;
  final VoidCallback onReset;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ControlButton(
            label: 'Undo',
            icon: Icons.undo_rounded,
            onPressed: enabled ? onUndo : null,
          ),
          const SizedBox(width: 16),
          _ControlButton(
            label: 'Reset',
            icon: Icons.refresh_rounded,
            onPressed: enabled ? onReset : null,
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;
    final active = onPressed != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: active ? palette.ink : palette.locked,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: active ? palette.ink : palette.muted),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: active ? palette.ink : palette.muted,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}