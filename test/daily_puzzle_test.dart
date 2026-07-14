import 'package:flutter_test/flutter_test.dart';
import 'package:trace/data/daily_puzzle.dart';
import 'package:trace/models/level.dart';

void main() {
  test('daily puzzle is solvable for sample dates', () {
    final dates = [
      DateTime(2026, 1, 1),
      DateTime(2026, 7, 14),
      DateTime(2026, 12, 31),
    ];

    for (final date in dates) {
      final level = generateDailyLevel(date);
      expect(level.id, kDailyLevelId);
      expect(level.rows, inInclusiveRange(5, 6));
      expect(level.cols, inInclusiveRange(5, 6));
      expect(
        _isSolvable(level),
        isTrue,
        reason: 'Daily puzzle unsolvable for $date',
      );
    }
  });

  test('daily puzzle is deterministic per date', () {
    final date = DateTime(2026, 7, 14);
    expect(generateDailyLevel(date), generateDailyLevel(date));
  });

  test('daily puzzle changes across dates', () {
    final a = generateDailyLevel(DateTime(2026, 7, 14));
    final b = generateDailyLevel(DateTime(2026, 7, 15));
    expect(a == b, isFalse);
  });
}

bool _isSolvable(Level level) {
  return _isSolvableRaw(
    rows: level.rows,
    cols: level.cols,
    blocked: level.blocked,
    start: level.start,
  );
}

const _dirs = <(int, int)>[(0, 1), (0, -1), (1, 0), (-1, 0)];

bool _isSolvableRaw({
  required int rows,
  required int cols,
  required List<GridPos> blocked,
  required GridPos start,
}) {
  final blockedSet = blocked.map((c) => (c.row, c.col)).toSet();
  final startTuple = (start.row, start.col);
  if (blockedSet.contains(startTuple)) return false;

  final target = rows * cols - blockedSet.length;
  var remaining = 500000;

  bool dfs(List<(int, int)> path, Set<(int, int)> visited) {
    if (remaining-- <= 0) return false;
    if (path.length == target) return true;

    final (row, col) = path.last;
    final neighbors = <(int, (int, int))>[];

    for (final (dr, dc) in _dirs) {
      final next = (row + dr, col + dc);
      if (next.$1 < 0 ||
          next.$1 >= rows ||
          next.$2 < 0 ||
          next.$2 >= cols ||
          blockedSet.contains(next) ||
          visited.contains(next)) {
        continue;
      }

      var degree = 0;
      for (final (dr2, dc2) in _dirs) {
        final alt = (next.$1 + dr2, next.$2 + dc2);
        if (alt.$1 >= 0 &&
            alt.$1 < rows &&
            alt.$2 >= 0 &&
            alt.$2 < cols &&
            !blockedSet.contains(alt) &&
            !visited.contains(alt) &&
            alt != next) {
          degree++;
        }
      }
      neighbors.add((degree, next));
    }

    neighbors.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, next) in neighbors) {
      path.add(next);
      visited.add(next);
      if (dfs(path, visited)) return true;
      visited.remove(next);
      path.removeLast();
    }
    return false;
  }

  return dfs([(start.row, start.col)], {startTuple});
}