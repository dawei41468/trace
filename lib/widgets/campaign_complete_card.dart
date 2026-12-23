import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import 'star_rating.dart';

class CampaignCompleteCard extends StatelessWidget {
  const CampaignCompleteCard({
    super.key,
    required this.stars,
    required this.onReplay,
  });

  final int stars;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            border: Border.all(color: palette.accent, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                'You traced them all',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '40 levels complete',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: 16),
              StarRating(stars: stars, size: 32),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Home'),
                  ),
                  TextButton(onPressed: onReplay, child: const Text('Replay')),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => context.go('/daily'),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.accent,
                    ),
                    child: const Text('Daily puzzle'),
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
