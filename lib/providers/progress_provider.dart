import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/daily_puzzle.dart';
import '../data/levels.dart';

const _highestUnlockedKey = 'highest_unlocked_level';
const _lastPlayedKey = 'last_played_level';
const _soundEnabledKey = 'sound_enabled';
const _tutorialDismissedKey = 'tutorial_dismissed';
const _starsPrefix = 'stars_level_';
const _dailyStarsPrefix = 'daily_stars_';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main()');
});

class ProgressState {
  const ProgressState({
    required this.highestUnlocked,
    required this.lastPlayed,
    required this.soundEnabled,
    required this.tutorialDismissed,
    required this.levelStars,
    required this.dailyStarsByDate,
  });

  final int highestUnlocked;
  final int lastPlayed;
  final bool soundEnabled;
  final bool tutorialDismissed;
  final Map<int, int> levelStars;
  final Map<String, int> dailyStarsByDate;

  bool isUnlocked(int levelId) => levelId <= highestUnlocked;

  int starsFor(int levelId) => levelStars[levelId] ?? 0;

  bool isDailyComplete(DateTime date) =>
      dailyStarsByDate.containsKey(dailyDateKey(date));

  int dailyStarsFor(DateTime date) =>
      dailyStarsByDate[dailyDateKey(date)] ?? 0;

  /// Consecutive days with a completed daily puzzle, counting back from today
  /// (or from yesterday if today isn't done yet).
  int dailyStreak(DateTime today) {
    var streak = 0;
    var date = isDailyComplete(today)
        ? today
        : today.subtract(const Duration(days: 1));

    while (isDailyComplete(date)) {
      streak++;
      date = date.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get totalStars =>
      levelStars.values.fold<int>(0, (sum, stars) => sum + stars);

  int get clearedCount => levelStars.length;

  int get bestDailyStars {
    if (dailyStarsByDate.isEmpty) return 0;
    return dailyStarsByDate.values.reduce((a, b) => a > b ? a : b);
  }
}

class ProgressNotifier extends StateNotifier<ProgressState> {
  ProgressNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static ProgressState _load(SharedPreferences prefs) {
    final stars = <int, int>{};
    for (final level in kLevels) {
      final value = prefs.getInt('$_starsPrefix${level.id}');
      if (value != null) stars[level.id] = value;
    }

    final dailyStars = <String, int>{};
    for (final key in prefs.getKeys()) {
      if (key.startsWith(_dailyStarsPrefix)) {
        final value = prefs.getInt(key);
        if (value != null) {
          dailyStars[key.substring(_dailyStarsPrefix.length)] = value;
        }
      }
    }

    return ProgressState(
      highestUnlocked: prefs.getInt(_highestUnlockedKey) ?? 1,
      lastPlayed: prefs.getInt(_lastPlayedKey) ?? 1,
      soundEnabled: prefs.getBool(_soundEnabledKey) ?? true,
      tutorialDismissed: prefs.getBool(_tutorialDismissedKey) ?? false,
      levelStars: stars,
      dailyStarsByDate: dailyStars,
    );
  }

  ProgressState _copy({
    int? highestUnlocked,
    int? lastPlayed,
    bool? soundEnabled,
    bool? tutorialDismissed,
    Map<int, int>? levelStars,
    Map<String, int>? dailyStarsByDate,
  }) {
    return ProgressState(
      highestUnlocked: highestUnlocked ?? state.highestUnlocked,
      lastPlayed: lastPlayed ?? state.lastPlayed,
      soundEnabled: soundEnabled ?? state.soundEnabled,
      tutorialDismissed: tutorialDismissed ?? state.tutorialDismissed,
      levelStars: levelStars ?? state.levelStars,
      dailyStarsByDate: dailyStarsByDate ?? state.dailyStarsByDate,
    );
  }

  Future<void> unlockThrough(int levelId) async {
    if (levelId <= state.highestUnlocked) return;
    final next = levelId.clamp(1, kLevels.length);
    state = _copy(highestUnlocked: next);
    await _prefs.setInt(_highestUnlockedKey, next);
  }

  Future<void> setLastPlayed(int levelId) async {
    state = _copy(lastPlayed: levelId);
    await _prefs.setInt(_lastPlayedKey, levelId);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    state = _copy(soundEnabled: enabled);
    await _prefs.setBool(_soundEnabledKey, enabled);
  }

  Future<void> dismissTutorial() async {
    if (state.tutorialDismissed) return;
    state = _copy(tutorialDismissed: true);
    await _prefs.setBool(_tutorialDismissedKey, true);
  }

  Future<void> resetTutorial() async {
    state = _copy(tutorialDismissed: false);
    await _prefs.setBool(_tutorialDismissedKey, false);
  }

  Future<void> recordStars(int levelId, int stars) async {
    final current = state.starsFor(levelId);
    if (stars <= current) return;

    final updated = Map<int, int>.from(state.levelStars)..[levelId] = stars;
    state = _copy(levelStars: updated);
    await _prefs.setInt('$_starsPrefix$levelId', stars);
  }

  Future<void> recordDailyStars(DateTime date, int stars) async {
    final key = dailyDateKey(date);
    final current = state.dailyStarsByDate[key] ?? 0;
    if (stars <= current) return;

    final updated = Map<String, int>.from(state.dailyStarsByDate)
      ..[key] = stars;
    state = _copy(dailyStarsByDate: updated);
    await _prefs.setInt('$_dailyStarsPrefix$key', stars);
  }

  Future<void> resetAllProgress() async {
    for (final level in kLevels) {
      await _prefs.remove('$_starsPrefix${level.id}');
    }
    for (final key in _prefs.getKeys()) {
      if (key.startsWith(_dailyStarsPrefix)) {
        await _prefs.remove(key);
      }
    }
    await _prefs.setInt(_highestUnlockedKey, 1);
    await _prefs.setInt(_lastPlayedKey, 1);
    await _prefs.setBool(_tutorialDismissedKey, false);

    state = ProgressState(
      highestUnlocked: 1,
      lastPlayed: 1,
      soundEnabled: state.soundEnabled,
      tutorialDismissed: false,
      levelStars: {},
      dailyStarsByDate: {},
    );
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, ProgressState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ProgressNotifier(prefs);
});