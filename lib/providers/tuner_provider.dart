import 'dart:async';
import 'package:flutter/foundation.dart';
import '../constants/tunings.dart';
import '../models/tuner_state.dart';
import '../models/tuning_standard.dart';
import '../services/audio_capture_service.dart';
import '../services/note_calculator.dart';
import '../services/pitch_detector.dart';

/// Central state manager for the tuner.
///
/// Listens to the AudioCaptureService pitch stream and converts raw frequency
/// data into user-facing state (note, cents, tuneStatus, etc.).
class TunerProvider extends ChangeNotifier {
  // ── Audio ──────────────────────────────────────────────────────────
  final AudioCaptureService _audioService = AudioCaptureService();
  StreamSubscription<PitchResult>? _pitchSub;

  // ── Tuning preset ──────────────────────────────────────────────────
  TuningStandard _selectedTuning = standardTuning;
  TuningStandard get selectedTuning => _selectedTuning;

  // ── Optionally locked to a specific string ─────────────────────────
  int? _selectedStringIndex;
  int? get selectedStringIndex => _selectedStringIndex;

  // ── Detected pitch info ────────────────────────────────────────────
  double _detectedFrequency = 0;
  double get detectedFrequency => _detectedFrequency;

  String _detectedNote = '-';
  String get detectedNote => _detectedNote;

  int _detectedOctave = 0;
  int get detectedOctave => _detectedOctave;

  double _centDeviation = 0;
  double get centDeviation => _centDeviation;

  double _clarity = 0;
  double get clarity => _clarity;

  TuneStatus _tuneStatus = TuneStatus.idle;
  TuneStatus get tuneStatus => _tuneStatus;

  bool _isListening = false;
  bool get isListening => _isListening;

  // ── Smoothing ──────────────────────────────────────────────────────
  static const double _smoothingFactor = 0.3; // EMA alpha
  double _smoothedCents = 0;

  // ── Idle timer ─────────────────────────────────────────────────────
  Timer? _idleTimer;
  static const Duration _idleTimeout = Duration(seconds: 2);

  // ── Public API ─────────────────────────────────────────────────────

  /// Start listening to microphone audio.
  Future<void> startListening() async {
    if (_isListening) return;
    _isListening = true;
    notifyListeners();

    print('[TunerProvider] Starting audio capture...');
    _pitchSub = _audioService.pitchStream.listen(
      _onPitchDetected,
      onError: (e) => print('[TunerProvider] Stream error: $e'),
    );
    try {
      await _audioService.start();
      print('[TunerProvider] Audio capture started successfully');
    } catch (e) {
      print('[TunerProvider] ERROR starting audio: $e');
      _isListening = false;
      notifyListeners();
    }
  }

  /// Stop listening.
  Future<void> stopListening() async {
    if (!_isListening) return;
    _isListening = false;
    await _audioService.stop();
    _pitchSub?.cancel();
    _pitchSub = null;
    _resetToIdle();
    notifyListeners();
  }

  /// Select a tuning preset.
  void selectTuning(TuningStandard tuning) {
    _selectedTuning = tuning;
    _selectedStringIndex = null;
    _resetToIdle();
    notifyListeners();
  }

  /// Lock to a specific string (or null to unlock).
  void selectString(int? index) {
    _selectedStringIndex = (index == _selectedStringIndex) ? null : index;
    notifyListeners();
  }

  // ── Internal ───────────────────────────────────────────────────────

  void _onPitchDetected(PitchResult result) {
    if (!result.isValid || result.clarity < 0.5) {
      // Low-quality signal — start idle countdown but don't clear immediately
      _startIdleTimer();
      return;
    }

    // Cancel idle countdown — we have good signal
    _idleTimer?.cancel();

    final frequency = result.frequency;
    final strings = _selectedTuning.strings;

    String note;
    int octave;
    double cents;

    if (_selectedStringIndex != null) {
      final target = strings[_selectedStringIndex!];
      cents = clampCents(centsFromTarget(frequency, target.frequency));
      note = target.note;
      octave = target.octave;
    } else {
      final closest = findClosestString(frequency, strings);
      final target = strings[closest.stringIndex];
      cents = clampCents(closest.cents);
      note = target.note;
      octave = target.octave;
    }

    // Exponential moving average smoothing
    _smoothedCents =
        _smoothingFactor * cents + (1 - _smoothingFactor) * _smoothedCents;

    _detectedFrequency = (frequency * 10).roundToDouble() / 10;
    _detectedNote = note;
    _detectedOctave = octave;
    _centDeviation = _smoothedCents;
    _clarity = result.clarity;
    _tuneStatus = getTuneStatus(_smoothedCents);

    notifyListeners();
  }

  void _startIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(_idleTimeout, () {
      _resetToIdle();
      notifyListeners();
    });
  }

  void _resetToIdle() {
    _detectedFrequency = 0;
    _detectedNote = '-';
    _detectedOctave = 0;
    _centDeviation = 0;
    _smoothedCents = 0;
    _clarity = 0;
    _tuneStatus = TuneStatus.idle;
    _idleTimer?.cancel();
  }

  @override
  void dispose() {
    stopListening();
    _audioService.dispose();
    _idleTimer?.cancel();
    super.dispose();
  }
}
