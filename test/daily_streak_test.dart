import 'package:flutter_test/flutter_test.dart';
import 'package:trace/data/calendar.dart';
import 'package:trace/providers/progress_provider.dart';

void main() {
  test('dailyStreak counts consecutive completed days', () {
    const state = ProgressState(
      highestUnlocked: 1,
      lastPlayed: 1,
      tutorialDismissed: true,
      levelStars: {},
      dailyStarsByDate: {'2026-07-14': 3, '2026-07-13': 2, '2026-07-12': 1},
    );

    expect(state.dailyStreak(DateTime(2026, 7, 14)), 3);
    expect(state.dailyStreak(DateTime(2026, 7, 15)), 3);
  });

  test('dailyStreak uses yesterday when today is incomplete', () {
    const state = ProgressState(
      highestUnlocked: 1,
      lastPlayed: 1,
      tutorialDismissed: true,
      levelStars: {},
      dailyStarsByDate: {'2026-07-13': 2, '2026-07-12': 1},
    );

    expect(state.dailyStreak(DateTime(2026, 7, 14)), 2);
  });

  test('stats helpers aggregate campaign and daily progress', () {
    const state = ProgressState(
      highestUnlocked: 5,
      lastPlayed: 3,
      tutorialDismissed: true,
      levelStars: {1: 3, 2: 2, 3: 1},
      dailyStarsByDate: {'2026-07-14': 2, '2026-07-13': 3},
    );

    expect(state.totalStars, 6);
    expect(state.clearedCount, 3);
    expect(state.bestDailyStars, 3);
  });

  test('dailyStreak crosses month boundaries on calendar days', () {
    const state = ProgressState(
      highestUnlocked: 1,
      lastPlayed: 1,
      tutorialDismissed: true,
      levelStars: {},
      dailyStarsByDate: {'2026-03-01': 3, '2026-02-28': 2, '2026-02-27': 1},
    );

    expect(state.dailyStreak(DateTime(2026, 3, 1)), 3);
    expect(state.dailyStreak(DateTime(2026, 3, 2)), 3);
  });

  test('previousCalendarDay walks local calendar dates', () {
    expect(
      previousCalendarDay(DateTime(2026, 3, 1, 15, 30)),
      DateTime(2026, 2, 28),
    );
    expect(previousCalendarDay(DateTime(2026, 1, 1)), DateTime(2025, 12, 31));
    expect(calendarDate(DateTime(2026, 7, 14, 23, 59)), DateTime(2026, 7, 14));
  });
}
