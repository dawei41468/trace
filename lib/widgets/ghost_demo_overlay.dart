import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/ghost_demo_path.dart';
import '../models/level.dart';
import '../theme.dart';

class GhostDemoOverlay extends StatefulWidget {
  const GhostDemoOverlay({
    super.key,
    required this.level,
    required this.onFinished,
  });

  final Level level;
  final VoidCallback onFinished;

  @override
  State<GhostDemoOverlay> createState() => _GhostDemoOverlayState();
}

class _GhostDemoOverlayState extends State<GhostDemoOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 2800),
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              widget.onFinished();
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.level.rows != 3 || widget.level.cols != 3) {
      return const SizedBox.shrink();
    }

    final palette = context.trace;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = Curves.easeInOut.transform(_controller.value);
        final visibleCells = (progress * kLevel1GhostPath.length).ceil().clamp(
          1,
          kLevel1GhostPath.length,
        );
        final partial = kLevel1GhostPath.sublist(0, visibleCells);
        final fingerCell = kLevel1GhostPath[visibleCells - 1];

        return LayoutBuilder(
          builder: (context, constraints) {
            final side = math.min(constraints.maxWidth, constraints.maxHeight);
            final cellW = side / widget.level.cols;
            final cellH = side / widget.level.rows;

            Offset centerFor(GridPos cell) => Offset(
              cell.col * cellW + cellW / 2,
              cell.row * cellH + cellH / 2,
            );

            final points = partial.map(centerFor).toList();
            final finger = centerFor(fingerCell);

            return Center(
              child: IgnorePointer(
                child: CustomPaint(
                  size: Size(side, side),
                  painter: _GhostPainter(
                    palette: palette,
                    points: points,
                    finger: finger,
                    cellSize: cellW,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _GhostPainter extends CustomPainter {
  _GhostPainter({
    required this.palette,
    required this.points,
    required this.finger,
    required this.cellSize,
  });

  final TracePalette palette;
  final List<Offset> points;
  final Offset finger;
  final double cellSize;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length >= 2) {
      final paint = Paint()
        ..color = palette.accent.withValues(alpha: 0.35)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      for (var i = 0; i < points.length - 1; i++) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }

    canvas.drawCircle(
      finger,
      cellSize * 0.18,
      Paint()..color = palette.ink.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      finger,
      cellSize * 0.08,
      Paint()..color = palette.ink.withValues(alpha: 0.4),
    );
  }

  @override
  bool shouldRepaint(covariant _GhostPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.finger != finger;
  }
}
