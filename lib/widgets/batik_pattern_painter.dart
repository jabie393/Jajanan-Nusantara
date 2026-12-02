import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lightweight CustomPainter rendering soft, organic Javanese batik-inspired
/// tonal silhouettes (flowing parang waves and delicate floral ornaments)
/// without harsh geometric wireframes or GPU-heavy blur filters.
class BatikPatternPainter extends CustomPainter {
  const BatikPatternPainter({
    this.highlightColor = const Color(0x16FFFFFF),
    this.shadowColor = const Color(0x1F032B2E),
    this.goldAccentColor = const Color(0x12E5C158),
  });

  final Color highlightColor;
  final Color shadowColor;
  final Color goldAccentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint softFill = Paint()
      ..color = shadowColor
      ..style = PaintingStyle.fill;

    final Paint waveStroke = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final Paint delicateDot = Paint()
      ..color = goldAccentColor
      ..style = PaintingStyle.fill;

    // 1. Flowing diagonal parang-inspired organic ribbons.
    const double bandSpacing = 92.0;
    final double diagonalExtent = size.width + size.height;

    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.5);
    canvas.rotate(-math.pi / 6);
    canvas.translate(-diagonalExtent * 0.6, -diagonalExtent * 0.6);

    final int bands = (diagonalExtent * 1.2 / bandSpacing).ceil();
    for (int i = 0; i < bands; i++) {
      final double yBase = i * bandSpacing;
      final Path ribbon = Path()..moveTo(0, yBase);
      const double step = 64.0;
      for (double x = 0; x < diagonalExtent * 1.25; x += step) {
        ribbon.quadraticBezierTo(
          x + step * 0.25,
          yBase - 18,
          x + step * 0.5,
          yBase,
        );
        ribbon.quadraticBezierTo(
          x + step * 0.75,
          yBase + 18,
          x + step,
          yBase,
        );
      }
      canvas.drawPath(ribbon, waveStroke);

      // Soft organic leaf silhouettes nestled along alternating ribbons.
      for (double x = 24; x < diagonalExtent * 1.2; x += step * 1.5) {
        final double yOffset = (i.isEven ? 24.0 : -24.0);
        _drawOrganicLeafCluster(
          canvas,
          Offset(x, yBase + yOffset),
          softFill,
          delicateDot,
        );
      }
    }
    canvas.restore();
  }

  void _drawOrganicLeafCluster(
    Canvas canvas,
    Offset center,
    Paint fillPaint,
    Paint dotPaint,
  ) {
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * (math.pi / 2) + math.pi / 4);

      final Path petal = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(10, -9, 24, 0)
        ..quadraticBezierTo(10, 9, 0, 0)
        ..close();

      canvas.drawPath(petal, fillPaint);
      canvas.restore();
    }

    canvas.drawCircle(center, 2.6, dotPaint);
  }

  @override
  bool shouldRepaint(covariant BatikPatternPainter oldDelegate) {
    return oldDelegate.highlightColor != highlightColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.goldAccentColor != goldAccentColor;
  }
}
