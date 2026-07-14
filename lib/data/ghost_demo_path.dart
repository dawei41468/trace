import '../models/level.dart';

/// Serpentine solution for the level 1 (3×3) grid starting at (0, 0).
const List<GridPos> kLevel1GhostPath = [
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