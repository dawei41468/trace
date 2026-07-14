import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/levels.dart';
import '../providers/progress_provider.dart';
import '../theme.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final palette = context.trace;
    final totalStars = progress.totalStars;
    final maxStars = kLevels.length * 3;
    final cleared = progress.clearedCount;
    final streak = progress.dailyStreak(DateTime.now());
    final bestDaily = progress.bestDailyStars;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Stats'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _StatCard(
            icon: Icons.star_rounded,
            iconColor: palette.starFilled,
            label: 'Total stars',
            value: '$totalStars / $maxStars',
            subtitle: cleared == 0
                ? 'Complete levels to earn stars'
                : '${(totalStars / maxStars * 100).round()}% of all stars',
          ),
          const SizedBox(height: 12),
          _StatCard(
            icon: Icons.grid_on_rounded,
            iconColor: palette.accent,
            label: 'Levels cleared',
            value: '$cleared / ${kLevels.length}',
            subtitle: cleared == kLevels.length
                ? 'Campaign complete!'
                : '${kLevels.length - cleared} levels remaining',
          ),
          const SizedBox(height: 12),
          _StatCard(
            icon: Icons.local_fire_department_rounded,
            iconColor: const Color(0xFFE65100),
            label: 'Daily streak',
            value: streak == 0 ? '—' : '$streak day${streak == 1 ? '' : 's'}',
            subtitle: streak == 0
                ? 'Solve today\'s puzzle to start a streak'
                : 'Keep solving daily puzzles',
          ),
          const SizedBox(height: 12),
          _StatCard(
            icon: Icons.emoji_events_rounded,
            iconColor: palette.starFilled,
            label: 'Best daily',
            value: bestDaily == 0 ? '—' : '$bestDaily ★',
            subtitle: bestDaily == 0
                ? 'No daily puzzle completed yet'
                : bestDaily == 3
                    ? 'Perfect daily solve'
                    : 'Beat it with a 3★ run',
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.gridLine.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: palette.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}