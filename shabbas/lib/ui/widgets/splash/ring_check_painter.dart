import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/shabbas_colors.dart';

/// Paints the 4 concentric rings and the gold check from
/// Shabbas-Brand-Kit/01-logo/shabbas-emblem.svg, in the shared 1000x1000
/// coordinate box (scaled to [size] by the painter). [ringProgress] and
/// [checkProgress] (0..1) reveal each stroke like the SVG's dash-offset
/// "draws on" animation.
class RingCheckPainter extends CustomPainter {
  final double ringProgress;
  final double checkProgress;

  const RingCheckPainter({required this.ringProgress, required this.checkProgress});

  static const _rings = [
    (radius: 334.0, color: ShabbasColors.navy, width: 8.0),
    (radius: 316.0, color: ShabbasColors.orange, width: 6.0),
    (radius: 302.0, color: ShabbasColors.teal, width: 4.0),
    (radius: 290.0, color: ShabbasColors.amber, width: 5.0),
  ];

  static const _checkPoints = [Offset(436, 428), Offset(486, 480), Offset(612, 362)];

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 1000;
    canvas.scale(k);

    if (ringProgress > 0) {
      for (final ring in _rings) {
        final paint = Paint()
          ..color = ring.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring.width
          ..strokeCap = StrokeCap.round;
        final rect = Rect.fromCircle(center: const Offset(500, 500), radius: ring.radius);
        final sweep = 2 * math.pi * ringProgress;
        canvas.drawArc(rect, -math.pi / 2, sweep, false, paint);
      }
    }

    if (checkProgress > 0) {
      final path = Path()
        ..moveTo(_checkPoints[0].dx, _checkPoints[0].dy)
        ..lineTo(_checkPoints[1].dx, _checkPoints[1].dy)
        ..lineTo(_checkPoints[2].dx, _checkPoints[2].dy);
      final revealed = _extractUpTo(path, checkProgress);

      final halo = Paint()
        ..color = ShabbasColors.cream
        ..style = PaintingStyle.stroke
        ..strokeWidth = 46
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final stroke = Paint()
        ..color = ShabbasColors.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 28
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(revealed, halo);
      canvas.drawPath(revealed, stroke);
    }
  }

  Path _extractUpTo(Path path, double fraction) {
    final metrics = path.computeMetrics().toList();
    final result = Path();
    for (final metric in metrics) {
      result.addPath(metric.extractPath(0, metric.length * fraction), Offset.zero);
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant RingCheckPainter oldDelegate) =>
      oldDelegate.ringProgress != ringProgress || oldDelegate.checkProgress != checkProgress;
}
