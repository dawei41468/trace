import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants.dart';
import '../theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.trace;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Trace',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Version $kAppVersion ($kAppBuild)',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: palette.muted,
                ),
          ),
          const SizedBox(height: 24),
          Text(
            'How to play',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Draw one continuous path through every cell exactly once. '
            'Move in four directions — no diagonals, no revisiting cells.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: palette.ink,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 24),
          Text(
            'Privacy',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Trace stores your progress locally on this device. '
            'There are no accounts, ads, analytics, or network requests.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: palette.ink,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}