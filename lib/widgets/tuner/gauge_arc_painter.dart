import 'dart:math';
import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../models/tuner_state.dart';

/// CustomPainter that draws the semi-circular tuning gauge.
///
/// Layout:
///  - A thick arc spanning 180° (from 9 o'clock to 3 o'clock)
///  - Tick marks at regular intervals around the arc
///  - A static target marker at 12 o'clock (0 cents)
///  - A moving marker whose angle is driven by [markerPosition] (-1 to +1)
///  - The moving marker's inner dot color reflects [tuneStatus]
class GaugeArcPainter extends CustomPainter {
  /// Normalized marker position: -1.0 = full left (flat), +1.0 = full right (sharp), 0 = center
  final double markerPosition;
  final TuneStatus tuneStatus;

  GaugeArcPainter({
    required this.markerPosition,
    required this.tuneStatus,
  });

  // ── Arc geometry ─────────────────────────────────────────────────
  static const double _startAngle = pi;         // 9 o'clock
  static const double _sweepAngle = pi;         // to 3 o'clock
  static const int _totalTicks = 40;
  static const int _majorTickEvery = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.9);
    final radius = size.width * 0.42;

    _drawArcTrack(canvas, center, radius);
    _drawTicks(canvas, center, radius);
    _drawTargetMarker(canvas, center, radius);
    _drawMovingMarker(canvas, center, radius);
  }

  /// Draw the background arc track.
  void _drawArcTrack(Canvas canvas, Offset center, double radius) {
    final trackPaint = Paint()
      ..color = NeuColors.shadowDark.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      _startAngle,
      _sweepAngle,
      false,
      trackPaint,
    );
  }

  /// Draw tick marks around the arc.
  void _drawTicks(Canvas canvas, Offset center, double radius) {
    for (int i = 0; i <= _totalTicks; i++) {
      final fraction = i / _totalTicks;
      final angle = _startAngle + fraction * _sweepAngle;
      final isMajor = i % _majorTickEvery == 0;

      final innerRadius = radius - (isMajor ? 14 : 8);
      final outerRadius = radius + (isMajor ? 3 : 0);

      final p1 = Offset(
        center.dx + innerRadius * cos(angle),
        center.dy + innerRadius * sin(angle),
      );
      final p2 = Offset(
        center.dx + outerRadius * cos(angle),
        center.dy + outerRadius * sin(angle),
      );

      final tickPaint = Paint()
        ..color = NeuColors.shadowDark.withValues(alpha: isMajor ? 0.5 : 0.25)
        ..strokeWidth = isMajor ? 2.5 : 1.5
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  /// Draw the static target marker at 12 o'clock.
  void _drawTargetMarker(Canvas canvas, Offset center, double radius) {
    const targetAngle = _startAngle + _sweepAngle / 2; // 12 o'clock

    final markerCenter = Offset(
      center.dx + radius * cos(targetAngle),
      center.dy + radius * sin(targetAngle),
    );

    // Outer ring
    final ringPaint = Paint()
      ..color = NeuColors.textPrimary.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(markerCenter, 8, ringPaint);

    // Inner dot
    final dotPaint = Paint()..color = NeuColors.textPrimary.withValues(alpha: 0.5);
    canvas.drawCircle(markerCenter, 3, dotPaint);

    // Small label "0" below the marker
    final textPainter = TextPainter(
      text: TextSpan(
        text: '0',
        style: TextStyle(
          color: NeuColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(markerCenter.dx - textPainter.width / 2,
          markerCenter.dy - radius * 0.15 - textPainter.height),
    );
  }

  /// Draw the moving marker that tracks the detected pitch.
  void _drawMovingMarker(Canvas canvas, Offset center, double radius) {
    // Map -1..+1 to the arc angle range
    final normalizedPos = markerPosition.clamp(-1.0, 1.0);
    final fraction = (normalizedPos + 1) / 2; // 0..1
    final angle = _startAngle + fraction * _sweepAngle;

    final markerCenter = Offset(
      center.dx + radius * cos(angle),
      center.dy + radius * sin(angle),
    );

    final Color dotColor;
    switch (tuneStatus) {
      case TuneStatus.flat:
        dotColor = TuneColors.flat;
        break;
      case TuneStatus.sharp:
        dotColor = TuneColors.sharp;
        break;
      case TuneStatus.inTune:
        dotColor = TuneColors.inTune;
        break;
      case TuneStatus.idle:
        dotColor = TuneColors.idle;
        break;
    }

    // Outer glow
    final glowPaint = Paint()
      ..color = dotColor.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(markerCenter, 14, glowPaint);

    // Outer white ring
    final outerPaint = Paint()..color = Colors.white;
    canvas.drawCircle(markerCenter, 12, outerPaint);

    // Shadow on the marker
    final shadowPaint = Paint()
      ..color = NeuColors.shadowDark.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(markerCenter.translate(1, 1), 11, shadowPaint);

    // White fill again (on top of shadow)
    canvas.drawCircle(markerCenter, 11, outerPaint);

    // Inner colored dot
    final innerPaint = Paint()..color = dotColor;
    canvas.drawCircle(markerCenter, 7, innerPaint);
  }

  @override
  bool shouldRepaint(covariant GaugeArcPainter oldDelegate) {
    return oldDelegate.markerPosition != markerPosition ||
        oldDelegate.tuneStatus != tuneStatus;
  }
}
