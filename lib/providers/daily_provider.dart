import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/daily_puzzle.dart';
import '../models/level.dart';

final todayDateProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final dailyLevelProvider = Provider<Level>((ref) {
  final today = ref.watch(todayDateProvider);
  return generateDailyLevel(today);
});