import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../providers/tuner_provider.dart';
import '../neumorphic/neu_button.dart';

/// A 3×2 grid of buttons for selecting specific strings to tune.
///
/// Tapping a string locks pitch detection to that string's target frequency.
/// Tapping the same string again unlocks it (auto-detect mode).
class StringSelector extends StatelessWidget {
  const StringSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TunerProvider>();
    final strings = provider.selectedTuning.strings;
    final selectedIdx = provider.selectedStringIndex;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: List.generate(strings.length, (index) {
        final s = strings[index];
        final isActive = selectedIdx == index;

        return NeuButton(
          width: 72,
          height: 72,
          borderRadius: 18,
          isActive: isActive,
          padding: EdgeInsets.zero,
          onPressed: () => provider.selectString(index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.note,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isActive ? TuneColors.inTune : NeuColors.textPrimary,
                ),
              ),
              Text(
                s.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: NeuColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
