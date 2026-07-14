class GridPos {
  const GridPos(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridPos && row == other.row && col == other.col;

  @override
  int get hashCode => Object.hash(row, col);
}

class Level {
  const Level({
    required this.id,
    required this.rows,
    required this.cols,
    required this.start,
    this.blocked = const [],
  });

  final int id;
  final int rows;
  final int cols;
  final GridPos start;
  final List<GridPos> blocked;

  int get playableCells => rows * cols - blocked.length;

  bool isBlocked(int row, int col) =>
      blocked.any((cell) => cell.row == row && cell.col == col);

  bool isPlayable(int row, int col) =>
      row >= 0 &&
      row < rows &&
      col < cols &&
      col >= 0 &&
      !isBlocked(row, col);

  bool get isDaily => id == 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Level &&
          id == other.id &&
          rows == other.rows &&
          cols == other.cols &&
          start == other.start &&
          _blockedEquals(blocked, other.blocked);

  @override
  int get hashCode => Object.hash(id, rows, cols, start, Object.hashAll(blocked));

  static bool _blockedEquals(List<GridPos> a, List<GridPos> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}