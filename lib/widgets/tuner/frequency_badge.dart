import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/colors.dart';
import '../../providers/tuner_provider.dart';
import '../neumorphic/neu_inset.dart';

/// Inset pill showing the detected frequency in Hz.
class FrequencyBadge extends StatelessWidget {
  const FrequencyBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TunerProvider>();
    final freq = provider.detectedFrequency;
    final display = freq > 0 ? '${freq.toStringAsFixed(1)} Hz' : '-- Hz';

    return NeuInset(
      borderRadius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Text(
        display,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: NeuColors.textSecondary,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
