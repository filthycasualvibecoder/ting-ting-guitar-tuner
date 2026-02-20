import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_audio_capture/flutter_audio_capture.dart';
import 'pitch_detector.dart';

/// Wraps flutter_audio_capture to provide a stream of PitchResult values.
///
/// Audio data flows:  Mic → flutter_audio_capture → Float32List → YIN → PitchResult
class AudioCaptureService {
  final FlutterAudioCapture _audioCapture = FlutterAudioCapture();
  final PitchDetector _pitchDetector;

  final StreamController<PitchResult> _pitchController =
      StreamController<PitchResult>.broadcast();

  /// Accumulate samples for a larger analysis window.
  final List<double> _sampleBuffer = [];

  /// Minimum samples needed for reliable pitch detection at 44100 Hz.
  /// ~93 ms window ≈ 4096 samples — good for guitar fundamental range.
  static const int _minSamples = 4096;

  bool _isListening = false;
  bool _isInitialized = false;
  int _callbackCount = 0;

  AudioCaptureService({int sampleRate = 44100})
      : _pitchDetector = PitchDetector(sampleRate: sampleRate);

  /// Stream of pitch detection results.
  Stream<PitchResult> get pitchStream => _pitchController.stream;

  bool get isListening => _isListening;

  /// Initialize the audio capture plugin. Must be called before start().
  Future<bool> init() async {
    if (_isInitialized) return true;
    try {
      print('[AudioCapture] Initializing...');
      final result = await _audioCapture.init();
      _isInitialized = result == true;
      print('[AudioCapture] Initialized: $_isInitialized');
      return _isInitialized;
    } catch (e) {
      print('[AudioCapture] ERROR initializing: $e');
      return false;
    }
  }

  /// Start capturing audio and detecting pitch in real time.
  Future<void> start() async {
    if (_isListening) return;

    // Ensure initialized
    if (!_isInitialized) {
      final ok = await init();
      if (!ok) {
        print('[AudioCapture] Cannot start — initialization failed');
        return;
      }
    }

    _isListening = true;
    _sampleBuffer.clear();
    _callbackCount = 0;

    try {
      print('[AudioCapture] Starting audio capture...');
      // flutter_audio_capture listener expects Float32List callback
      await _audioCapture.start(
        _onAudioData,
        _onError,
        sampleRate: 44100,
        bufferSize: 4096,
      );
      print('[AudioCapture] Audio capture started successfully');
    } catch (e) {
      print('[AudioCapture] ERROR starting audio capture: $e');
      _isListening = false;
    }
  }

  /// Stop capturing audio.
  Future<void> stop() async {
    if (!_isListening) return;
    _isListening = false;
    try {
      await _audioCapture.stop();
    } catch (e) {
      print('[AudioCapture] ERROR stopping: $e');
    }
    _sampleBuffer.clear();
  }

  /// Callback from flutter_audio_capture — receives Float32List of audio samples.
  void _onAudioData(Float32List data) {
    if (!_isListening) return;

    _callbackCount++;

    // Debug first few callbacks
    if (_callbackCount <= 3) {
      print('[AudioCapture] Callback #$_callbackCount: '
          'length=${data.length}');
      if (data.isNotEmpty) {
        final minV = data.reduce((a, b) => a < b ? a : b);
        final maxV = data.reduce((a, b) => a > b ? a : b);
        print('[AudioCapture]   sample range: [$minV .. $maxV]');
      }
    }

    // Convert Float32List to List<double> for our buffer
    for (int i = 0; i < data.length; i++) {
      _sampleBuffer.add(data[i].toDouble());
    }

    // Process once we have enough samples
    if (_sampleBuffer.length >= _minSamples) {
      final buffer = Float64List(_minSamples);
      final start = _sampleBuffer.length - _minSamples;
      for (int i = 0; i < _minSamples; i++) {
        buffer[i] = _sampleBuffer[start + i];
      }
      _sampleBuffer.clear();

      final result = _pitchDetector.detect(buffer);

      // Debug output for detections
      if (_callbackCount <= 30 && result.isValid) {
        print('[AudioCapture] Pitch: ${result.frequency.toStringAsFixed(1)} Hz, '
            'clarity: ${result.clarity.toStringAsFixed(3)}');
      }

      _pitchController.add(result);
    }
  }

  void _onError(Object error) {
    print('[AudioCapture] Stream error: $error');
  }

  /// Release resources.
  void dispose() {
    stop();
    _pitchController.close();
  }
}
