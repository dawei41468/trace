import 'package:flutter_test/flutter_test.dart';
import 'package:trace/models/game_state.dart';
import 'package:trace/models/level.dart';
import 'package:trace/models/move_result.dart';
import 'package:trace/models/stars.dart';
import 'package:trace/providers/game_provider.dart';

void main() {
  const level = Level(id: 99, rows: 3, cols: 3, start: GridPos(0, 0));

  test('rejects non-adjacent and revisit moves', () {
    final notifier = GameNotifier(GameState.initial(level));

    expect(notifier.handleCell(const GridPos(0, 0)), MoveResult.extended);
    expect(notifier.handleCell(const GridPos(0, 2)), MoveResult.rejected);
    expect(notifier.handleCell(const GridPos(0, 1)), MoveResult.extended);
    expect(notifier.handleCell(const GridPos(0, 1)), MoveResult.none);
    expect(notifier.state.path.length, 2);
  });

  test('backtrack removes the last step and counts backtracks', () {
    final notifier = GameNotifier(GameState.initial(level));

    notifier.handleCell(const GridPos(0, 0));
    notifier.handleCell(const GridPos(0, 1));
    expect(notifier.handleCell(const GridPos(0, 0)), MoveResult.backtracked);
    expect(notifier.state.path, [const GridPos(0, 0)]);
    expect(notifier.state.backtrackCount, 1);
  });

  test('wins when every playable cell is visited once', () {
    final notifier = GameNotifier(GameState.initial(level));
    final snake = <GridPos>[
      const GridPos(0, 0),
      const GridPos(0, 1),
      const GridPos(0, 2),
      const GridPos(1, 2),
      const GridPos(1, 1),
      const GridPos(1, 0),
      const GridPos(2, 0),
      const GridPos(2, 1),
      const GridPos(2, 2),
    ];

    for (final cell in snake) {
      notifier.handleCell(cell);
    }

    expect(notifier.state.isWon, isTrue);
    expect(notifier.state.path.length, level.playableCells);
    expect(notifier.state.starsEarned, 3);
  });

  test('undo lowers star rating', () {
    final notifier = GameNotifier(GameState.initial(level));

    notifier.handleCell(const GridPos(0, 0));
    notifier.handleCell(const GridPos(0, 1));
    notifier.undo();
    notifier.handleCell(const GridPos(0, 1));
    notifier.handleCell(const GridPos(0, 2));
    notifier.handleCell(const GridPos(1, 2));
    notifier.handleCell(const GridPos(1, 1));
    notifier.handleCell(const GridPos(1, 0));
    notifier.handleCell(const GridPos(2, 0));
    notifier.handleCell(const GridPos(2, 1));
    notifier.handleCell(const GridPos(2, 2));

    expect(notifier.state.isWon, isTrue);
    expect(notifier.state.starsEarned, lessThan(3));
  });

  test('undo and reset restore playing state', () {
    final notifier = GameNotifier(GameState.initial(level));

    notifier.handleCell(const GridPos(0, 0));
    notifier.handleCell(const GridPos(0, 1));
    notifier.undo();
    expect(notifier.state.path.length, 1);
    expect(notifier.state.undoCount, 1);

    notifier.reset();
    expect(notifier.state.path, isEmpty);
    expect(notifier.state.undoCount, 0);
  });

  test('reset after a win starts a new attempt', () {
    final notifier = GameNotifier(GameState.initial(level));
    const snake = <GridPos>[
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

    for (final cell in snake) {
      notifier.handleCell(cell);
    }
    expect(notifier.state.isWon, isTrue);

    notifier.reset();
    expect(notifier.state.isWon, isFalse);
    expect(notifier.state.path, isEmpty);
    expect(notifier.state.undoCount, 0);
    expect(notifier.state.backtrackCount, 0);
    expect(notifier.state.starsEarned, 0);
  });

  test('calculateStars awards three stars for a clean solve', () {
    expect(calculateStars(backtrackCount: 0, undoCount: 0), 3);
    expect(calculateStars(backtrackCount: 1, undoCount: 1), 2);
    expect(calculateStars(backtrackCount: 5, undoCount: 0), 1);
  });
}
