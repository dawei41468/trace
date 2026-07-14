import '../models/level.dart';

/// Handcrafted levels — each verified solvable from its start position.
/// World 1 ramps grid size and introduces obstacles gradually.
const List<Level> kLevels = [
  // World 1: tutorial — growing grids, then first obstacles
  Level(id: 1, rows: 3, cols: 3, start: GridPos(0, 0)),
  Level(
    id: 2,
    rows: 3,
    cols: 3,
    start: GridPos(2, 2),
    blocked: [GridPos(1, 1)],
  ),
  Level(id: 3, rows: 4, cols: 4, start: GridPos(0, 0)),
  Level(
    id: 4,
    rows: 4,
    cols: 4,
    start: GridPos(0, 0),
    blocked: [GridPos(1, 2)],
  ),
  Level(
    id: 5,
    rows: 4,
    cols: 4,
    start: GridPos(0, 0),
    blocked: [GridPos(2, 3)],
  ),
  Level(id: 6, rows: 5, cols: 5, start: GridPos(0, 0)),
  Level(
    id: 7,
    rows: 5,
    cols: 5,
    start: GridPos(0, 0),
    blocked: [GridPos(2, 2)],
  ),
  Level(
    id: 8,
    rows: 5,
    cols: 5,
    start: GridPos(0, 0),
    blocked: [GridPos(1, 1)],
  ),
  Level(
    id: 9,
    rows: 5,
    cols: 5,
    start: GridPos(0, 0),
    blocked: [GridPos(1, 3)],
  ),
  Level(
    id: 10,
    rows: 6,
    cols: 6,
    start: GridPos(0, 0),
    blocked: [GridPos(2, 3)],
  ),

  // World 2: 5×5 with obstacles
  Level(
    id: 11,
    rows: 5,
    cols: 5,
    start: GridPos(4, 4),
    blocked: [GridPos(1, 3)],
  ),
  Level(
    id: 12,
    rows: 5,
    cols: 5,
    start: GridPos(4, 0),
    blocked: [GridPos(0, 2)],
  ),
  Level(
    id: 13,
    rows: 5,
    cols: 5,
    start: GridPos(4, 0),
    blocked: [GridPos(3, 3)],
  ),
  Level(
    id: 14,
    rows: 5,
    cols: 5,
    start: GridPos(0, 0),
    blocked: [GridPos(2, 0), GridPos(4, 3)],
  ),
  Level(
    id: 15,
    rows: 5,
    cols: 5,
    start: GridPos(4, 4),
    blocked: [GridPos(3, 1)],
  ),
  Level(
    id: 16,
    rows: 5,
    cols: 5,
    start: GridPos(0, 2),
    blocked: [GridPos(4, 2)],
  ),
  Level(
    id: 17,
    rows: 5,
    cols: 5,
    start: GridPos(2, 0),
    blocked: [GridPos(2, 4)],
  ),
  Level(
    id: 18,
    rows: 5,
    cols: 5,
    start: GridPos(0, 0),
    blocked: [GridPos(2, 1), GridPos(3, 1)],
  ),
  Level(
    id: 19,
    rows: 5,
    cols: 5,
    start: GridPos(4, 0),
    blocked: [GridPos(0, 4)],
  ),
  Level(
    id: 20,
    rows: 5,
    cols: 5,
    start: GridPos(0, 4),
    blocked: [GridPos(1, 1), GridPos(3, 2)],
  ),

  // World 3: 6×6
  Level(id: 21, rows: 6, cols: 6, start: GridPos(0, 0)),
  Level(
    id: 22,
    rows: 6,
    cols: 6,
    start: GridPos(0, 5),
    blocked: [GridPos(2, 2)],
  ),
  Level(
    id: 23,
    rows: 6,
    cols: 6,
    start: GridPos(5, 0),
    blocked: [GridPos(3, 3)],
  ),
  Level(
    id: 24,
    rows: 6,
    cols: 6,
    start: GridPos(0, 0),
    blocked: [GridPos(3, 2)],
  ),
  Level(
    id: 25,
    rows: 6,
    cols: 6,
    start: GridPos(0, 5),
    blocked: [GridPos(2, 4)],
  ),
  Level(
    id: 26,
    rows: 6,
    cols: 6,
    start: GridPos(0, 5),
    blocked: [GridPos(2, 0), GridPos(5, 4)],
  ),
  Level(
    id: 27,
    rows: 6,
    cols: 6,
    start: GridPos(0, 0),
    blocked: [GridPos(1, 4)],
  ),
  Level(
    id: 28,
    rows: 6,
    cols: 6,
    start: GridPos(3, 0),
    blocked: [GridPos(0, 3), GridPos(5, 3)],
  ),
  Level(
    id: 29,
    rows: 6,
    cols: 6,
    start: GridPos(0, 0),
    blocked: [GridPos(0, 3), GridPos(1, 3)],
  ),
  Level(
    id: 30,
    rows: 6,
    cols: 6,
    start: GridPos(0, 0),
    blocked: [GridPos(2, 3), GridPos(3, 1)],
  ),

  // World 4: 7×7 — gentle openers, then rising obstacle count
  Level(id: 31, rows: 7, cols: 7, start: GridPos(0, 0)),
  Level(
    id: 32,
    rows: 7,
    cols: 7,
    start: GridPos(0, 6),
    blocked: [GridPos(3, 3)],
  ),
  Level(
    id: 33,
    rows: 7,
    cols: 7,
    start: GridPos(6, 0),
    blocked: [GridPos(2, 4)],
  ),
  Level(
    id: 34,
    rows: 7,
    cols: 7,
    start: GridPos(0, 0),
    blocked: [GridPos(1, 3)],
  ),
  Level(
    id: 35,
    rows: 7,
    cols: 7,
    start: GridPos(6, 6),
    blocked: [GridPos(1, 3)],
  ),
  Level(
    id: 36,
    rows: 7,
    cols: 7,
    start: GridPos(3, 0),
    blocked: [GridPos(1, 3), GridPos(5, 3)],
  ),
  Level(
    id: 37,
    rows: 7,
    cols: 7,
    start: GridPos(0, 6),
    blocked: [GridPos(5, 1), GridPos(5, 2)],
  ),
  Level(
    id: 38,
    rows: 7,
    cols: 7,
    start: GridPos(6, 0),
    blocked: [GridPos(4, 0), GridPos(6, 5)],
  ),
  Level(
    id: 39,
    rows: 7,
    cols: 7,
    start: GridPos(3, 3),
    blocked: [GridPos(1, 1), GridPos(5, 5), GridPos(3, 0)],
  ),
  Level(
    id: 40,
    rows: 7,
    cols: 7,
    start: GridPos(0, 6),
    blocked: [GridPos(1, 1), GridPos(3, 0), GridPos(4, 6), GridPos(6, 3)],
  ),
];

Level? levelById(int id) {
  for (final level in kLevels) {
    if (level.id == id) return level;
  }
  return null;
}