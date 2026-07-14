import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/progress_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmResetProgress(BuildContext context, WidgetRef ref) async {
    final palette = context.trace;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This clears stars, unlocked levels, daily history, and tutorials. '
          'Settings like dark mode and sound are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Reset', style: TextStyle(color: palette.accent)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await ref.read(progressProvider.notifier).resetAllProgress();
    await ref.read(settingsProvider.notifier).resetGhostDemo();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Progress reset'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final settings = ref.watch(settingsProvider);
    final palette = context.trace;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            subtitle: const Text('Use dark theme'),
            value: settings.darkMode,
            activeThumbColor: palette.accent,
            onChanged: (enabled) {
              ref.read(settingsProvider.notifier).setDarkMode(enabled);
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Sound effects'),
            subtitle: const Text('Tap, backtrack, and solve sounds'),
            value: progress.soundEnabled,
            activeThumbColor: palette.accent,
            onChanged: (enabled) {
              ref.read(progressProvider.notifier).setSoundEnabled(enabled);
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Haptic feedback'),
            subtitle: const Text('Vibration on moves and wins'),
            value: settings.hapticsEnabled,
            activeThumbColor: palette.accent,
            onChanged: (enabled) {
              ref.read(settingsProvider.notifier).setHapticsEnabled(enabled);
            },
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Stats'),
            subtitle: const Text('Stars, progress, and streaks'),
            trailing: const Icon(Icons.bar_chart_rounded),
            onTap: () => context.push('/stats'),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Show tutorial again'),
            subtitle: const Text('Replay the hint and ghost demo on level 1'),
            trailing: const Icon(Icons.replay_rounded),
            onTap: () async {
              await ref.read(progressProvider.notifier).resetTutorial();
              await ref.read(settingsProvider.notifier).resetGhostDemo();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tutorial will show on level 1'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Reset progress'),
            subtitle: const Text('Clear stars, levels, and daily history'),
            trailing: Icon(Icons.delete_outline_rounded, color: palette.accent),
            onTap: () => _confirmResetProgress(context, ref),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('About Trace'),
            subtitle: const Text('Version, rules, and privacy'),
            trailing: const Icon(Icons.info_outline_rounded),
            onTap: () => context.push('/about'),
          ),
        ],
      ),
    );
  }
}