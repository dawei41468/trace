import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/settings_provider.dart';
import 'router.dart';
import 'theme.dart';

class TraceApp extends ConsumerWidget {
  const TraceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = buildRouter();

    return MaterialApp.router(
      title: 'Trace',
      debugShowCheckedModeBanner: false,
      theme: buildTraceTheme(dark: false),
      darkTheme: buildTraceTheme(dark: true),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}