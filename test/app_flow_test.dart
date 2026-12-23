import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trace/app.dart';
import 'package:trace/data/levels.dart';
import 'package:trace/models/level.dart';
import 'package:trace/providers/daily_provider.dart';
import 'package:trace/providers/game_provider.dart';
import 'package:trace/providers/progress_provider.dart';
import 'package:trace/screens/game_screen.dart';
import 'package:trace/screens/home_screen.dart';
import 'package:trace/screens/level_select_screen.dart';
import 'package:trace/screens/settings_screen.dart';

Future<void> pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final shared = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(shared)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const TraceApp()),
  );
  await pumpFrames(tester);
  return container;
}

void go(WidgetTester tester, String location) {
  final context = tester.element(find.byType(Scaffold).first);
  GoRouter.of(context).go(location);
}

const _level1Snake = <GridPos>[
  GridPos(0, 0),
  GridPos(0, 1),
  GridPos(0, 2),
  GridPos(1, 2),
  GridPos(1, 1),
  GridPos(1, 0),
  GridPos(2, 0),
  GridPos(2, 1),
  GridPos(2, 2),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('locked campaign routes do not open the level', (tester) async {
    await pumpApp(tester, prefs: {'highest_unlocked_level': 1});

    go(tester, '/play?level=5');
    await pumpFrames(tester);

    expect(find.text('Level 5'), findsNothing);
    expect(find.byType(GameScreen), findsNothing);
    expect(find.byType(LevelSelectScreen), findsOneWidget);
  });

  testWidgets('reopening a won level starts a new attempt', (tester) async {
    final container = await pumpApp(
      tester,
      prefs: {
        'highest_unlocked_level': 1,
        'tutorial_dismissed': true,
        'ghost_demo_seen': true,
        'sound_enabled': false,
      },
    );

    go(tester, '/play?level=1');
    await pumpFrames(tester);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.text('0 / 9 cells'), findsOneWidget);

    final notifier = container.read(gameProvider(kLevels.first).notifier);
    for (final cell in _level1Snake) {
      notifier.handleCell(cell);
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(container.read(gameProvider(kLevels.first)).isWon, isTrue);

    go(tester, '/');
    await pumpFrames(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(GameScreen), findsNothing);

    go(tester, '/play?level=1');
    await pumpFrames(tester);

    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.text('0 / 9 cells'), findsOneWidget);
    expect(container.read(gameProvider(kLevels.first)).isWon, isFalse);
  });

  testWidgets('toggling dark mode keeps the settings route', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Settings'));
    await pumpFrames(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(SwitchListTile, 'Dark mode'));
    await pumpFrames(tester);

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('One path. Every cell.'), findsNothing);
  });

  testWidgets('daily puzzle opens after background generation', (tester) async {
    SharedPreferences.setMockInitialValues({'sound_enabled': false});
    final shared = await SharedPreferences.getInstance();
    const daily = Level(
      id: 0,
      rows: 5,
      cols: 5,
      start: GridPos(0, 0),
      blocked: [GridPos(2, 2)],
    );
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(shared),
        dailyLevelProvider.overrideWith((ref) async => daily),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TraceApp()),
    );
    await pumpFrames(tester);

    go(tester, '/daily');
    await pumpFrames(tester);

    expect(find.text('Daily Puzzle'), findsOneWidget);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('daily win after midnight records the new date', (tester) async {
    SharedPreferences.setMockInitialValues({'sound_enabled': false});
    final shared = await SharedPreferences.getInstance();
    const firstDaily = Level(
      id: 0,
      rows: 5,
      cols: 5,
      start: GridPos(0, 0),
      blocked: [GridPos(2, 2)],
    );
    const secondDaily = Level(
      id: 0,
      rows: 5,
      cols: 5,
      start: GridPos(0, 0),
      blocked: [GridPos(1, 1)],
    );
    final today = TodayNotifier(now: DateTime(2026, 12, 22));
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(shared),
        todayDateProvider.overrideWith((ref) => today),
        dailyLevelProvider.overrideWith((ref) async {
          final date = ref.watch(todayDateProvider);
          return date.day == 22 ? firstDaily : secondDaily;
        }),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TraceApp()),
    );
    await pumpFrames(tester);

    go(tester, '/daily');
    await pumpFrames(tester);

    final firstNotifier = container.read(gameProvider(firstDaily).notifier);
    for (final cell in _dailyPath) {
      firstNotifier.handleCell(cell);
    }
    await pumpFrames(tester);
    expect(
      container.read(progressProvider).isDailyComplete(DateTime(2026, 12, 22)),
      isTrue,
    );

    today.setToday(DateTime(2026, 12, 23));
    await pumpFrames(tester);
    expect(find.text('0 / 24 cells'), findsOneWidget);

    final secondNotifier = container.read(gameProvider(secondDaily).notifier);
    for (final cell in _dailyPathAroundOneOne) {
      secondNotifier.handleCell(cell);
    }
    await pumpFrames(tester);

    expect(
      container.read(progressProvider).isDailyComplete(DateTime(2026, 12, 23)),
      isTrue,
    );
  });
}

// 5×5 path that skips the center cell.
const _dailyPath = <GridPos>[
  GridPos(0, 0),
  GridPos(0, 1),
  GridPos(0, 2),
  GridPos(0, 3),
  GridPos(0, 4),
  GridPos(1, 4),
  GridPos(2, 4),
  GridPos(3, 4),
  GridPos(4, 4),
  GridPos(4, 3),
  GridPos(4, 2),
  GridPos(4, 1),
  GridPos(4, 0),
  GridPos(3, 0),
  GridPos(3, 1),
  GridPos(3, 2),
  GridPos(3, 3),
  GridPos(2, 3),
  GridPos(1, 3),
  GridPos(1, 2),
  GridPos(1, 1),
  GridPos(2, 1),
  GridPos(2, 0),
  GridPos(1, 0),
];

const _dailyPathAroundOneOne = <GridPos>[
  GridPos(0, 0),
  GridPos(0, 1),
  GridPos(0, 2),
  GridPos(0, 3),
  GridPos(0, 4),
  GridPos(1, 4),
  GridPos(2, 4),
  GridPos(3, 4),
  GridPos(4, 4),
  GridPos(4, 3),
  GridPos(4, 2),
  GridPos(4, 1),
  GridPos(4, 0),
  GridPos(3, 0),
  GridPos(3, 1),
  GridPos(3, 2),
  GridPos(3, 3),
  GridPos(2, 3),
  GridPos(1, 3),
  GridPos(1, 2),
  GridPos(2, 2),
  GridPos(2, 1),
  GridPos(2, 0),
  GridPos(1, 0),
];
