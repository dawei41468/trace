import 'package:flutter/material.dart';

import '../models/level.dart';
import '../theme.dart';

class TracePainter extends CustomPainter {
  TracePainter({
    required this.level,
    required this.path,
    required this.palette,
    required this.pulseScale,
    this.hoveredCell,
    this.rejectCell,
    this.rejectOpacity = 0,
    this.segmentProgress = 1,
    this.startPulse = 0,
    this.showStartPulse = false,
  });

  final Level level;
  final List<GridPos> path;
  final TracePalette palette;
  final double pulseScale;
  final GridPos? hoveredCell;
  final GridPos? rejectCell;
  final double rejectOpacity;
  final double segmentProgress;
  final double startPulse;
  final bool showStartPulse;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / level.cols;
    final cellH = size.height / level.rows;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(pulseScale);
    canvas.translate(-size.width / 2, -size.height / 2);

    final gridPaint = Paint()
      ..color = palette.gridLine
      ..strokeWidth = 1;

    for (var c = 0; c <= level.cols; c++) {
      final x = c * cellW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var r = 0; r <= level.rows; r++) {
      final y = r * cellH;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (hoveredCell != null) {
      final hover = hoveredCell!;
      final rect = Rect.fromLTWH(
        hover.col * cellW + 2,
        hover.row * cellH + 2,
        cellW - 4,
        cellH - 4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()..color = palette.accent.withValues(alpha: 0.12),
      );
    }

    if (rejectCell != null && rejectOpacity > 0) {
      final reject = rejectCell!;
      final rect = Rect.fromLTWH(
        reject.col * cellW + 2,
        reject.row * cellH + 2,
        cellW - 4,
        cellH - 4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()
          ..color = palette.accent.withValues(alpha: 0.35 * rejectOpacity),
      );
    }

    final blockedPaint = Paint()
      ..color = palette.blocked
      ..style = PaintingStyle.fill;
    final hatchPaint = Paint()
      ..color = palette.blockedHatch
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    for (final cell in level.blocked) {
      final rect = Rect.fromLTWH(
        cell.col * cellW + 1,
        cell.row * cellH + 1,
        cellW - 2,
        cellH - 2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        blockedPaint,
      );
      _drawHatch(canvas, rect, hatchPaint);
    }

    Offset? tipCenter;

    if (path.length >= 2) {
      final pathPaint = Paint()
        ..color = palette.accent
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final points = path
          .map(
            (cell) => Offset(
              cell.col * cellW + cellW / 2,
              cell.row * cellH + cellH / 2,
            ),
          )
          .toList();

      final progress = segmentProgress.clamp(0.0, 1.0);
      final fullSegments = points.length - 2;
      for (var i = 0; i < fullSegments; i++) {
        canvas.drawLine(points[i], points[i + 1], pathPaint);
      }

      final from = points[points.length - 2];
      final to = points[points.length - 1];
      tipCenter = Offset.lerp(from, to, progress)!;
      canvas.drawLine(from, tipCenter, pathPaint);
    }

    final start = level.start;
    final startCenter = Offset(
      start.col * cellW + cellW / 2,
      start.row * cellH + cellH / 2,
    );
    final startRadius =
        cellW * (0.16 + (showStartPulse ? 0.03 * startPulse : 0));
    canvas.drawCircle(
      startCenter,
      startRadius,
      Paint()
        ..color = palette.accent.withValues(
          alpha: showStartPulse ? 0.55 + 0.45 * startPulse : 1,
        ),
    );

    if (path.isNotEmpty) {
      tipCenter ??= Offset(
        path.last.col * cellW + cellW / 2,
        path.last.row * cellH + cellH / 2,
      );
      canvas.drawCircle(
        tipCenter,
        cellW * 0.12,
        Paint()..color = palette.accent,
      );
    }

    canvas.restore();
  }

  void _drawHatch(Canvas canvas, Rect rect, Paint paint) {
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
    );
    const spacing = 6.0;
    final diagonal = rect.width + rect.height;
    for (var d = -diagonal; d < diagonal; d += spacing) {
      canvas.drawLine(
        Offset(rect.left + d, rect.top),
        Offset(rect.left + d + rect.height, rect.bottom),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant TracePainter oldDelegate) {
    return oldDelegate.path != path ||
        oldDelegate.level != level ||
        oldDelegate.palette != palette ||
        oldDelegate.pulseScale != pulseScale ||
        oldDelegate.hoveredCell != hoveredCell ||
        oldDelegate.rejectCell != rejectCell ||
        oldDelegate.rejectOpacity != rejectOpacity ||
        oldDelegate.segmentProgress != segmentProgress ||
        oldDelegate.startPulse != startPulse ||
        oldDelegate.showStartPulse != showStartPulse;
  }
}