import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../models/tuner_state.dart';
import '../../providers/tuner_provider.dart';

/// Dynamic text guiding the user: "TIGHTEN", "LOOSEN", "PERFECT", or "PLAY A STRING".
///
/// Color matches the tuning status (yellow / red / green / gray).
class GuidanceText extends StatelessWidget {
  const GuidanceText({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TunerProvider>();
    final status = provider.tuneStatus;

    final String text;
    final Color color;

    switch (status) {
      case TuneStatus.flat:
        text = 'TIGHTEN';
        color = TuneColors.flat;
        break;
      case TuneStatus.sharp:
        text = 'LOOSEN';
        color = TuneColors.sharp;
        break;
      case TuneStatus.inTune:
        text = 'PERFECT';
        color = TuneColors.inTune;
        break;
      case TuneStatus.idle:
        text = 'PLAY A STRING';
        color = TuneColors.idle;
        break;
    }

    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 250),
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 3,
      ),
      child: Text(text),
    );
  }
}
