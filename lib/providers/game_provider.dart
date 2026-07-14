import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_state.dart';
import '../models/level.dart';
import '../models/move_result.dart';
import '../models/stars.dart';

class GameNotifier extends StateNotifier<GameState> {
  GameNotifier(super.initialState);

  bool _isAdjacent(GridPos a, GridPos b) {
    final dr = (a.row - b.row).abs();
    final dc = (a.col - b.col).abs();
    return dr + dc == 1;
  }

  MoveResult handleCell(GridPos cell) {
    if (state.isWon) return MoveResult.none;

    final level = state.level;
    if (!level.isPlayable(cell.row, cell.col)) return MoveResult.none;

    if (state.path.isEmpty) {
      if (cell == level.start) {
        state = state.copyWith(path: [cell]);
        _checkWin();
        return MoveResult.extended;
      }
      return MoveResult.rejected;
    }

    final tip = state.pathTip!;
    if (cell == tip) return MoveResult.none;

    if (state.path.length >= 2) {
      final previous = state.path[state.path.length - 2];
      if (cell == previous) {
        final updated = List<GridPos>.from(state.path)..removeLast();
        state = state.copyWith(
          path: updated,
          status: GameStatus.playing,
          backtrackCount: state.backtrackCount + 1,
        );
        return MoveResult.backtracked;
      }
    }

    if (state.isVisited(cell.row, cell.col)) return MoveResult.rejected;
    if (!_isAdjacent(tip, cell)) return MoveResult.rejected;

    final updated = List<GridPos>.from(state.path)..add(cell);
    state = state.copyWith(path: updated);
    _checkWin();
    return MoveResult.extended;
  }

  void undo() {
    if (state.isWon || state.path.isEmpty) return;
    final updated = List<GridPos>.from(state.path)..removeLast();
    state = state.copyWith(
      path: updated,
      status: GameStatus.playing,
      undoCount: state.undoCount + 1,
    );
  }

  void reset() {
    if (state.isWon) return;
    state = GameState.initial(state.level);
  }

  void _checkWin() {
    if (state.path.length != state.level.playableCells) return;

    for (var row = 0; row < state.level.rows; row++) {
      for (var col = 0; col < state.level.cols; col++) {
        if (!state.level.isPlayable(row, col)) continue;
        if (!state.isVisited(row, col)) return;
      }
    }

    final stars = calculateStars(
      backtrackCount: state.backtrackCount,
      undoCount: state.undoCount,
    );
    state = state.copyWith(status: GameStatus.won, starsEarned: stars);
  }
}

final gameProvider =
    StateNotifierProvider.family<GameNotifier, GameState, Level>((ref, level) {
  return GameNotifier(GameState.initial(level));
});