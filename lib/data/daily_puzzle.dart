import 'dart:math';

import '../models/level.dart';

/// Campaign levels use ids 1–40. Daily puzzles use [kDailyLevelId].
const int kDailyLevelId = 0;

String dailyDateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String formatDailyDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

const _dirs = <(int, int)>[(0, 1), (0, -1), (1, 0), (-1, 0)];

bool _isSolvable({
  required int rows,
  required int cols,
  required List<GridPos> blocked,
  required GridPos start,
  int nodeLimit = 500000,
}) {
  final blockedSet = blocked.map((c) => (c.row, c.col)).toSet();
  final startTuple = (start.row, start.col);
  if (blockedSet.contains(startTuple)) return false;

  final target = rows * cols - blockedSet.length;
  var remaining = nodeLimit;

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

List<GridPos> _corners(int rows, int cols) => [
      const GridPos(0, 0),
      GridPos(0, cols - 1),
      GridPos(rows - 1, 0),
      GridPos(rows - 1, cols - 1),
    ];

/// Deterministic, solvable daily puzzle for [date].
Level generateDailyLevel(DateTime date) {
  final seed = date.year * 10000 + date.month * 100 + date.day;
  final rng = Random(seed);

  for (var attempt = 0; attempt < 400; attempt++) {
    final size = 5 + rng.nextInt(2); // 5 or 6
    final blockCount = 1 + rng.nextInt(3); // 1–3

    final cells = <GridPos>[
      for (var row = 0; row < size; row++)
        for (var col = 0; col < size; col++) GridPos(row, col),
    ];
    cells.shuffle(rng);
    final blocked = cells.take(blockCount).toList();

    final starts = _corners(size, size)..shuffle(rng);
    for (final start in starts) {
      if (blocked.contains(start)) continue;
      if (_isSolvable(
        rows: size,
        cols: size,
        blocked: blocked,
        start: start,
      )) {
        return Level(
          id: kDailyLevelId,
          rows: size,
          cols: size,
          start: start,
          blocked: blocked,
        );
      }
    }
  }

  // Guaranteed fallback for any date.
  return const Level(
    id: kDailyLevelId,
    rows: 5,
    cols: 5,
    start: GridPos(0, 0),
    blocked: [GridPos(2, 2)],
  );
}