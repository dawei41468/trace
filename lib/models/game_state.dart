import 'level.dart';

enum GameStatus { playing, won }

class GameState {
  const GameState({
    required this.level,
    required this.path,
    required this.status,
    this.backtrackCount = 0,
    this.undoCount = 0,
    this.starsEarned = 0,
  });

  final Level level;
  final List<GridPos> path;
  final GameStatus status;
  final int backtrackCount;
  final int undoCount;
  final int starsEarned;

  factory GameState.initial(Level level) => GameState(
        level: level,
        path: [],
        status: GameStatus.playing,
      );

  bool get isWon => status == GameStatus.won;

  bool isVisited(int row, int col) =>
      path.any((cell) => cell.row == row && cell.col == col);

  GridPos? get pathTip => path.isEmpty ? null : path.last;

  GameState copyWith({
    Level? level,
    List<GridPos>? path,
    GameStatus? status,
    int? backtrackCount,
    int? undoCount,
    int? starsEarned,
  }) {
    return GameState(
      level: level ?? this.level,
      path: path ?? this.path,
      status: status ?? this.status,
      backtrackCount: backtrackCount ?? this.backtrackCount,
      undoCount: undoCount ?? this.undoCount,
      starsEarned: starsEarned ?? this.starsEarned,
    );
  }
}