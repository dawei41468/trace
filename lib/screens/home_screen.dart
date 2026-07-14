import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/daily_puzzle.dart';
import '../data/levels.dart';
import '../providers/daily_provider.dart';
import '../providers/progress_provider.dart';
import '../theme.dart';
import '../widgets/star_rating.dart';

String _dailySubtitle({
  required DateTime today,
  required bool dailyDone,
  required int streak,
}) {
  if (dailyDone) {
    return streak > 1 ? 'Completed · $streak-day streak' : 'Completed today';
  }
  if (streak > 0) {
    return '${formatDailyDate(today)} · $streak-day streak';
  }
  return formatDailyDate(today);
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final palette = context.trace;
    final today = ref.watch(todayDateProvider);
    final dailyDone = progress.isDailyComplete(today);
    final dailyStars = progress.dailyStarsFor(today);
    final streak = progress.dailyStreak(today);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.bar_chart_rounded),
                    tooltip: 'Stats',
                    onPressed: () => context.push('/stats'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_rounded),
                    tooltip: 'Settings',
                    onPressed: () => context.push('/settings'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Trace',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'One path. Every cell.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.muted,
                    ),
              ),
              const Spacer(),
              _PrimaryButton(
                label: 'Continue',
                subtitle: 'Level ${progress.lastPlayed}',
                icon: Icons.play_arrow_rounded,
                onPressed: () => context.go('/play?level=${progress.lastPlayed}'),
              ),
              const SizedBox(height: 16),
              _SecondaryButton(
                label: 'Daily Puzzle',
                subtitle: _dailySubtitle(
                  today: today,
                  dailyDone: dailyDone,
                  streak: streak,
                ),
                trailing: dailyDone
                    ? StarRating(stars: dailyStars, size: 16)
                    : (streak > 0
                        ? Text(
                            '🔥 $streak',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(color: palette.accent),
                          )
                        : null),
                icon: Icons.calendar_today_rounded,
                onPressed: () => context.go('/daily'),
              ),
              const SizedBox(height: 16),
              _SecondaryButton(
                label: 'All Levels',
                subtitle:
                    '${progress.highestUnlocked} of ${kLevels.length} unlocked',
                icon: Icons.grid_view_rounded,
                onPressed: () => context.go('/levels'),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;

    return Material(
      color: palette.accent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Icon(icon, color: palette.background, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: palette.background,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.background.withValues(alpha: 0.85),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onPressed,
    this.trailing,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onPressed;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            border: Border.all(color: palette.gridLine),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(icon, color: palette.ink),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: palette.ink,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: palette.muted,
                            ),
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}