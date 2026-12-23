import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_state.dart';
import '../models/level.dart';
import '../models/move_result.dart';
import '../providers/game_provider.dart';
import '../theme.dart';
import 'trace_painter.dart';

class TraceGrid extends ConsumerStatefulWidget {
  const TraceGrid({
    super.key,
    required this.level,
    required this.pulseScale,
    this.onMove,
  });

  final Level level;
  final double pulseScale;
  final void Function(MoveResult result)? onMove;

  @override
  ConsumerState<TraceGrid> createState() => _TraceGridState();
}

class _TraceGridState extends ConsumerState<TraceGrid>
    with TickerProviderStateMixin {
  GridPos? _hoveredCell;
  GridPos? _rejectCell;
  GridPos? _lastRejectedCell;
  late final AnimationController _rejectController;
  late final AnimationController _segmentController;
  late final AnimationController _startPulseController;

  @override
  void initState() {
    super.initState();
    _rejectController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() => setState(() {}));
    _segmentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    )..addListener(() => setState(() {}));
    _startPulseController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1400),
          )
          ..addListener(() => setState(() {}))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rejectController.dispose();
    _segmentController.dispose();
    _startPulseController.dispose();
    super.dispose();
  }

  GridPos? _cellAt(
    Offset localPosition,
    Size size, {
    bool playableOnly = true,
  }) {
    final cellW = size.width / widget.level.cols;
    final cellH = size.height / widget.level.rows;
    final col = (localPosition.dx / cellW).floor();
    final row = (localPosition.dy / cellH).floor();
    if (row < 0 ||
        row >= widget.level.rows ||
        col < 0 ||
        col >= widget.level.cols) {
      return null;
    }
    if (playableOnly && !widget.level.isPlayable(row, col)) return null;
    return GridPos(row, col);
  }

  void _flashReject(GridPos cell) {
    _rejectCell = cell;
    _rejectController.forward(from: 0);
  }

  void _emitReject(GridPos cell) {
    if (_lastRejectedCell == cell) return;
    _lastRejectedCell = cell;
    _flashReject(cell);
    widget.onMove?.call(MoveResult.rejected);
  }

  void _handlePosition(Offset localPosition, Size size) {
    final hovered = _cellAt(localPosition, size, playableOnly: false);
    if (hovered != _hoveredCell) {
      setState(() => _hoveredCell = hovered);
    }

    final anyCell = _cellAt(localPosition, size, playableOnly: false);
    if (anyCell != null && !widget.level.isPlayable(anyCell.row, anyCell.col)) {
      _emitReject(anyCell);
      return;
    }

    final cell = _cellAt(localPosition, size);
    if (cell == null) return;

    final result = ref
        .read(gameProvider(widget.level).notifier)
        .handleCell(cell);
    if (result == MoveResult.extended) {
      _lastRejectedCell = null;
      _segmentController.forward(from: 0);
    } else if (result == MoveResult.rejected) {
      _emitReject(cell);
      return;
    } else if (result == MoveResult.backtracked) {
      _lastRejectedCell = null;
    }
    if (result != MoveResult.none) {
      widget.onMove?.call(result);
    }
  }

  void _clearHover() {
    _lastRejectedCell = null;
    if (_hoveredCell != null) {
      setState(() => _hoveredCell = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider(widget.level));
    final palette = context.trace;
    final showStartPulse = gameState.path.isEmpty && !gameState.isWon;

    ref.listen<GameState>(gameProvider(widget.level), (previous, next) {
      if (next.isWon && !(previous?.isWon ?? false)) {
        _segmentController.value = 1.0;
      }
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        final size = Size(side, side);

        return Center(
          child: SizedBox(
            width: side,
            height: side,
            child: Semantics(
              label:
                  'Puzzle grid, ${widget.level.rows} by ${widget.level.cols}',
              value:
                  '${gameState.path.length} of ${widget.level.playableCells} cells traced',
              child: GestureDetector(
                onTapDown: (details) =>
                    _handlePosition(details.localPosition, size),
                onTapUp: (_) => _clearHover(),
                onTapCancel: _clearHover,
                onPanStart: (details) =>
                    _handlePosition(details.localPosition, size),
                onPanUpdate: (details) =>
                    _handlePosition(details.localPosition, size),
                onPanEnd: (_) => _clearHover(),
                onPanCancel: _clearHover,
                child: CustomPaint(
                  painter: TracePainter(
                    level: widget.level,
                    path: gameState.path,
                    palette: palette,
                    pulseScale: widget.pulseScale,
                    hoveredCell: _hoveredCell,
                    rejectCell: _rejectCell,
                    rejectOpacity: 1 - _rejectController.value,
                    segmentProgress: gameState.isWon
                        ? 1.0
                        : Curves.easeOut.transform(_segmentController.value),
                    startPulse: _startPulseController.value,
                    showStartPulse: showStartPulse,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
