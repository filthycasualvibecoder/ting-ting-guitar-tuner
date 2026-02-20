import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../models/tuner_state.dart';
import '../../providers/tuner_provider.dart';

/// Central circle that displays the detected note name.
///
/// Changes its background glow color based on tuning status:
/// yellow (flat), red (sharp), green (in-tune), muted gray (idle).
class NoteCircle extends StatelessWidget {
  const NoteCircle({super.key});

  Color _colorForStatus(TuneStatus status) {
    switch (status) {
      case TuneStatus.flat:
        return TuneColors.flat;
      case TuneStatus.sharp:
        return TuneColors.sharp;
      case TuneStatus.inTune:
        return TuneColors.inTune;
      case TuneStatus.idle:
        return TuneColors.idle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TunerProvider>();
    final note = provider.detectedNote;
    final octave = provider.detectedOctave;
    final status = provider.tuneStatus;
    final accentColor = _colorForStatus(status);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: NeuColors.background,
        shape: BoxShape.circle,
        boxShadow: [
          // Neumorphic shadows
          BoxShadow(
            color: NeuColors.shadowDark,
            offset: const Offset(6, 6),
            blurRadius: 12,
          ),
          BoxShadow(
            color: NeuColors.shadowLight,
            offset: const Offset(-6, -6),
            blurRadius: 12,
          ),
          // Color glow
          if (status != TuneStatus.idle)
            BoxShadow(
              color: accentColor.withValues(alpha: 0.4),
              blurRadius: 24,
              spreadRadius: 2,
            ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.w700,
                color: status == TuneStatus.idle
                    ? NeuColors.textSecondary
                    : accentColor,
                height: 1.1,
              ),
              child: Text(note),
            ),
            if (note != '-')
              Text(
                '$octave',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: NeuColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
