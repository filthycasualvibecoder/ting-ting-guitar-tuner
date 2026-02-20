import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/colors.dart';
import '../providers/tuner_provider.dart';
import '../widgets/tuner/gauge_arc_widget.dart';
import '../widgets/tuner/note_circle.dart';
import '../widgets/tuner/guidance_text.dart';
import '../widgets/tuner/frequency_badge.dart';
import '../widgets/tuner/string_selector.dart';
import '../widgets/tuner/tuning_standard_cta.dart';

/// Main tuner screen integrating all tuner components.
///
/// On first visit, requests microphone permission and starts listening.
/// Layout (top to bottom):
///   - Tuning standard CTA (pill button)
///   - Gauge arc with animated marker
///   - Note circle (center)
///   - Guidance text ("TIGHTEN" / "LOOSEN" / "PERFECT")
///   - Frequency badge (Hz)
///   - String selector grid
class TunerScreen extends StatefulWidget {
  const TunerScreen({super.key});

  @override
  State<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends State<TunerScreen> with WidgetsBindingObserver {
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Delay mic permission request until after splash screen (2.5s + small buffer)
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) _requestMicPermission();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final provider = context.read<TunerProvider>();
    if (state == AppLifecycleState.paused) {
      provider.stopListening();
    } else if (state == AppLifecycleState.resumed) {
      // Re-check permission when returning from Settings
      _requestMicPermission();
    }
  }

  Future<void> _requestMicPermission() async {
    final status = await Permission.microphone.request();
    final granted = status.isGranted;

    setState(() {
      _permissionGranted = granted;
    });

    if (granted && mounted) {
      context.read<TunerProvider>().startListening();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeuColors.background,
      body: SafeArea(
        child: _buildTuner(),
      ),
    );
  }

  Widget _buildTuner() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // ── Mic permission banner (if needed) ──────────────
            if (!_permissionGranted)
              _buildMicBanner(),

            // ── Tuning standard pill ─────────────────────────────
            const TuningStandardCTA(),

            const SizedBox(height: 24),

            // ── Gauge arc ────────────────────────────────────────
            const SizedBox(
              height: 200,
              width: double.infinity,
              child: GaugeArcWidget(),
            ),

            // ── Note circle (overlaps slightly with gauge) ───────
            Transform.translate(
              offset: const Offset(0, -30),
              child: const NoteCircle(),
            ),

            const SizedBox(height: 4),

            // ── Guidance text ────────────────────────────────────
            const GuidanceText(),

            const SizedBox(height: 16),

            // ── Frequency badge ──────────────────────────────────
            const FrequencyBadge(),

            const SizedBox(height: 36),

            // ── String selector ──────────────────────────────────
            const StringSelector(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMicBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: TuneColors.flat.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TuneColors.flat.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.mic_off_rounded, size: 20, color: TuneColors.flat),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Microphone access needed for tuning',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: NeuColors.textPrimary,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => openAppSettings(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: TuneColors.flat,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Enable',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
