import 'dart:async';
import 'dart:isolate';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/calendar.dart';
import '../data/daily_puzzle.dart';
import '../models/level.dart';

class TodayNotifier extends StateNotifier<DateTime>
    with WidgetsBindingObserver {
  TodayNotifier({DateTime? now}) : super(calendarDate(now ?? DateTime.now())) {
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
  }

  void setToday(DateTime date) {
    final today = calendarDate(date);
    if (today != state) {
      state = today;
    }
    _scheduleMidnight();
  }

  Timer? _timer;

  void refresh() {
    final today = calendarDate(DateTime.now());
    if (today != state) {
      state = today;
    }
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    _timer?.cancel();
    final now = DateTime.now();
    final nextMidnight = nextCalendarDay(now);
    final wait = nextMidnight.difference(now) + const Duration(seconds: 1);
    _timer = Timer(wait, refresh);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refresh();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

final todayDateProvider = StateNotifierProvider<TodayNotifier, DateTime>((ref) {
  return TodayNotifier();
});

final dailyLevelProvider = FutureProvider<Level>((ref) {
  final today = ref.watch(todayDateProvider);
  return Isolate.run(() => generateDailyLevel(today));
});
