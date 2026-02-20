import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../constants/tunings.dart';
import '../models/tuning_standard.dart';
import '../providers/tuner_provider.dart';
import '../widgets/neumorphic/neu_button.dart';

/// Screen to select a different tuning standard.
class TuningStandardsScreen extends StatelessWidget {
  const TuningStandardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TunerProvider>();
    final currentId = provider.selectedTuning.id;

    return Scaffold(
      backgroundColor: NeuColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 16, 0),
              child: Row(
                children: [
                  NeuButton(
                    onPressed: () => Navigator.of(context).pop(),
                    padding: const EdgeInsets.all(12),
                    borderRadius: 14,
                    child: const Icon(Icons.arrow_back_rounded,
                        color: NeuColors.textPrimary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: const Text(
                      'Tuning Standards',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: NeuColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── List ─────────────────────────────────────────────
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: allTuningStandards.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final tuning = allTuningStandards[index];
                  final isSelected = tuning.id == currentId;

                  return _TuningTile(
                    tuning: tuning,
                    isSelected: isSelected,
                    onTap: () {
                      provider.selectTuning(tuning);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TuningTile extends StatelessWidget {
  final TuningStandard tuning;
  final bool isSelected;
  final VoidCallback onTap;

  const _TuningTile({
    required this.tuning,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NeuButton(
      onPressed: onTap,
      isActive: isSelected,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      child: Row(
        children: [
          // Indicator dot
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? TuneColors.inTune : NeuColors.shadowDark,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tuning.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NeuColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tuning.description,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: NeuColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            const Icon(Icons.check_circle, color: TuneColors.inTune, size: 24),
        ],
      ),
    );
  }
}
