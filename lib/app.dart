import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/settings_provider.dart';
import 'router.dart';
import 'theme.dart';

class TraceApp extends ConsumerStatefulWidget {
  const TraceApp({super.key});

  @override
  ConsumerState<TraceApp> createState() => _TraceAppState();
}

class _TraceAppState extends ConsumerState<TraceApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter(ref);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Trace',
      debugShowCheckedModeBanner: false,
      theme: buildTraceTheme(dark: false),
      darkTheme: buildTraceTheme(dark: true),
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}
