import 'package:flutter/material.dart';

import '../theme.dart';

class TutorialHint extends StatelessWidget {
  const TutorialHint({
    super.key,
    required this.onDismiss,
  });

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onDismiss,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border.all(color: palette.gridLine),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Trace every cell. Don\'t cross your path.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: palette.ink,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.close_rounded, size: 18, color: palette.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}