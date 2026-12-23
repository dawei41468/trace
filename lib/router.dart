import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'data/play_access.dart';
import 'providers/progress_provider.dart';
import 'screens/about_screen.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/level_select_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';

GoRouter createRouter(WidgetRef ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      if (state.uri.path != '/play') return null;
      final progress = ref.read(progressProvider);
      final levelId = resolvedCampaignLevelId(
        levelParam: state.uri.queryParameters['level'],
        lastPlayed: progress.lastPlayed,
        highestUnlocked: progress.highestUnlocked,
      );
      if (levelId == null) return '/levels';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/play',
        builder: (context, state) {
          final progress = ref.read(progressProvider);
          final levelId = resolvedCampaignLevelId(
            levelParam: state.uri.queryParameters['level'],
            lastPlayed: progress.lastPlayed,
            highestUnlocked: progress.highestUnlocked,
          );
          return GameScreen(levelId: levelId);
        },
      ),
      GoRoute(
        path: '/daily',
        builder: (context, state) => const GameScreen(isDaily: true),
      ),
      GoRoute(
        path: '/levels',
        builder: (context, state) => const LevelSelectScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(path: '/stats', builder: (context, state) => const StatsScreen()),
      GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Page not found: ${state.uri}'))),
  );
}
