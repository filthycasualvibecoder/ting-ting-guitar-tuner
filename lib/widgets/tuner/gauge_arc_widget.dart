import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/tuner_state.dart';
import '../../providers/tuner_provider.dart';
import 'gauge_arc_painter.dart';

/// Widget that wraps the GaugeArcPainter and drives its animation.
///
/// Uses an AnimationController to smoothly interpolate the marker position
/// whenever the cent deviation changes.
class GaugeArcWidget extends StatefulWidget {
  const GaugeArcWidget({super.key});

  @override
  State<GaugeArcWidget> createState() => _GaugeArcWidgetState();
}

class _GaugeArcWidgetState extends State<GaugeArcWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _markerAnimation;
  double _currentTarget = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _markerAnimation = AlwaysStoppedAnimation(0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double newTarget) {
    if ((newTarget - _currentTarget).abs() < 0.001) return;

    _markerAnimation = Tween<double>(
      begin: _markerAnimation.value,
      end: newTarget,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _currentTarget = newTarget;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TunerProvider>();

    // Convert cents (-50..+50) to normalized position (-1..+1)
    final normalizedPos = (provider.centDeviation / 50.0).clamp(-1.0, 1.0);
    final tuneStatus = provider.tuneStatus;

    // Trigger animation on change
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animateTo(normalizedPos);
    });

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: const Size(double.infinity, 200),
          painter: GaugeArcPainter(
            markerPosition: _markerAnimation.value,
            tuneStatus: tuneStatus,
          ),
        );
      },
    );
  }
}
