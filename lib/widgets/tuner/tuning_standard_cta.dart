import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../providers/tuner_provider.dart';
import '../neumorphic/neu_button.dart';

/// Pill-shaped button showing the current tuning name.
/// Tapping navigates to the TuningStandardsScreen.
class TuningStandardCTA extends StatelessWidget {
  const TuningStandardCTA({super.key});

  @override
  Widget build(BuildContext context) {
    final tuning = context.watch<TunerProvider>().selectedTuning;

    return NeuButton(
      borderRadius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      onPressed: () {
        Navigator.of(context).pushNamed('/tuning-standards');
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.music_note_rounded,
            size: 20,
            color: NeuColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Text(
            tuning.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: NeuColors.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: NeuColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
