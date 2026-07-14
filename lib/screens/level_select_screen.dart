import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/levels.dart';
import '../data/worlds.dart';
import '../providers/progress_provider.dart';
import '../theme.dart';
import '../widgets/star_rating.dart';

class LevelSelectScreen extends ConsumerWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final palette = context.trace;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Levels'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/'),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: kWorlds.length,
        itemBuilder: (context, worldIndex) {
          final world = kWorlds[worldIndex];
          final levels = kLevels
              .where(
                (level) =>
                    level.id >= world.startLevel && level.id <= world.endLevel,
              )
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (worldIndex > 0) const SizedBox(height: 24),
              Text(
                world.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                world.subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.muted,
                    ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemCount: levels.length,
                itemBuilder: (context, index) {
                  final level = levels[index];
                  final unlocked = progress.isUnlocked(level.id);
                  final isCurrent = progress.lastPlayed == level.id;
                  final stars = progress.starsFor(level.id);

                  return _LevelTile(
                    levelId: level.id,
                    unlocked: unlocked,
                    isCurrent: isCurrent,
                    stars: stars,
                    onTap: unlocked
                        ? () => context.go('/play?level=${level.id}')
                        : null,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.levelId,
    required this.unlocked,
    required this.isCurrent,
    required this.stars,
    required this.onTap,
  });

  final int levelId;
  final bool unlocked;
  final bool isCurrent;
  final int stars;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;
    final borderColor = isCurrent
        ? palette.accent
        : unlocked
            ? palette.gridLine
            : palette.locked;
    final textColor = unlocked ? palette.ink : palette.muted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: isCurrent ? 2 : 1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$levelId',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: textColor,
                      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                    ),
              ),
              if (stars > 0) ...[
                const SizedBox(height: 4),
                StarRating(stars: stars, size: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}