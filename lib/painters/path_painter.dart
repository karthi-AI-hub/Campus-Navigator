import 'package:flutter/material.dart';
import '../data/campus_data.dart';

/// Paints the campus graph edges and the calculated route path.
class PathPainter extends CustomPainter {
  final List<String> path;
  final double progress;

  PathPainter({required this.path, this.progress = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    // ── Draw ALL corridor edges (faint grey) ──
    final edgePaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.15)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final stairPaint = Paint()
      ..color = const Color(0xFFFF5722).withValues(alpha: 0.25)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final drawn = <String>{};

    for (final entry in adjacencyGraph.entries) {
      final fromPos = roomPositions[entry.key];
      if (fromPos == null) continue;
      for (final neighbor in entry.value) {
        final key = '${entry.key}|$neighbor';
        final revKey = '$neighbor|${entry.key}';
        if (drawn.contains(key) || drawn.contains(revKey)) continue;
        drawn.add(key);

        final toPos = roomPositions[neighbor];
        if (toPos == null) continue;

        final isStair = isStaircase(entry.key) || isStaircase(neighbor);
        canvas.drawLine(fromPos, toPos, isStair ? stairPaint : edgePaint);
      }
    }

    if (path.length < 2) return;

    // ── Draw the route polyline ──
    final pathPoints = path
        .where((name) => roomPositions.containsKey(name))
        .map((name) => roomPositions[name]!)
        .toList();
    if (pathPoints.length < 2) return;

    // Glow layer
    final glowPaint = Paint()
      ..color = const Color(0xFF4CAF50).withValues(alpha: 0.18)
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final fullRoutePath = Path()
      ..moveTo(pathPoints.first.dx, pathPoints.first.dy);
    for (var i = 1; i < pathPoints.length; i++) {
      fullRoutePath.lineTo(pathPoints[i].dx, pathPoints[i].dy);
    }

    final metrics = fullRoutePath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final totalLength = metric.length;
    final clampedProgress = progress.clamp(0.0, 1.0);
    final drawnLength = totalLength * clampedProgress;
    final routePath = metric.extractPath(0.0, drawnLength);

    canvas.drawPath(routePath, glowPaint);

    // Main path
    final pathPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(routePath, pathPaint);

    if (drawnLength > 0) {
      final tangent = metric.getTangentForOffset(drawnLength);
      if (tangent != null) {
        _drawMovingArrow(canvas, tangent.position, tangent.vector);
      }
    }

    // ── Start marker (green) ──
    _drawMarker(canvas, pathPoints.first, const Color(0xFF4CAF50));

    // ── End marker (red) ──
    _drawMarker(canvas, pathPoints.last, const Color(0xFFF44336));
  }

  void _drawMarker(Canvas canvas, Offset pos, Color color) {
    canvas.drawCircle(pos, 12, Paint()..color = color.withValues(alpha: 0.3));
    canvas.drawCircle(pos, 8, Paint()..color = color);
    canvas.drawCircle(pos, 4, Paint()..color = Colors.white);
  }

  void _drawMovingArrow(Canvas canvas, Offset tip, Offset direction) {
    final length = _sqrt(direction.dx * direction.dx + direction.dy * direction.dy);
    if (length == 0) return;

    final ndx = direction.dx / length;
    final ndy = direction.dy / length;
    const arrowSize = 12.0;
    const wing = 0.45;

    final p1 = Offset(
      tip.dx - arrowSize * ndx + arrowSize * ndy * wing,
      tip.dy - arrowSize * ndy - arrowSize * ndx * wing,
    );
    final p2 = Offset(
      tip.dx - arrowSize * ndx - arrowSize * ndy * wing,
      tip.dy - arrowSize * ndy + arrowSize * ndx * wing,
    );

    final glow = Paint()
      ..color = const Color(0xFF4CAF50).withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(tip, 10, glow);

    final shaft = Paint()
      ..color = const Color(0xFF2E7D32)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(tip.dx - arrowSize * ndx, tip.dy - arrowSize * ndy), tip, shaft);
    canvas.drawLine(p1, tip, shaft);
    canvas.drawLine(p2, tip, shaft);

    canvas.drawCircle(tip, 3.2, Paint()..color = Colors.white);
  }

  double _sqrt(double x) {
    // Newton's method — avoids dart:math import
    if (x <= 0) return 0;
    double r = x;
    for (int i = 0; i < 15; i++) {
      r = (r + x / r) / 2;
    }
    return r;
  }

  @override
  bool shouldRepaint(covariant PathPainter oldDelegate) {
    return oldDelegate.path != path || oldDelegate.progress != progress;
  }
}
