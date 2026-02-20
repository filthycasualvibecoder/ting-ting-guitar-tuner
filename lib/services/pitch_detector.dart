import 'dart:math';
import 'dart:typed_data';

/// Result of a single pitch detection pass.
class PitchResult {
  final double frequency;
  final double clarity; // 0.0–1.0

  const PitchResult(this.frequency, this.clarity);

  static const PitchResult none = PitchResult(0, 0);

  bool get isValid => frequency > 0 && clarity > 0;
}

/// YIN pitch detection algorithm implemented in pure Dart.
///
/// References: "YIN, a fundamental frequency estimator for speech and music"
/// – Alain de Cheveigné & Hideki Kawahara (2002)
class PitchDetector {
  final int sampleRate;
  final double _threshold;

  PitchDetector({
    this.sampleRate = 44100,
    double threshold = 0.15,
  }) : _threshold = threshold;

  /// Detect pitch from a buffer of audio samples (normalized -1.0 to 1.0).
  PitchResult detect(Float64List buffer) {
    final halfLen = buffer.length ~/ 2;
    if (halfLen < 2) return PitchResult.none;

    // Step 1 & 2: Difference function
    final diff = Float64List(halfLen);
    for (int tau = 0; tau < halfLen; tau++) {
      double sum = 0.0;
      for (int i = 0; i < halfLen; i++) {
        final d = buffer[i] - buffer[i + tau];
        sum += d * d;
      }
      diff[tau] = sum;
    }

    // Step 3: Cumulative mean normalized difference
    final cmndf = Float64List(halfLen);
    cmndf[0] = 1.0;
    double runningSum = 0.0;
    for (int tau = 1; tau < halfLen; tau++) {
      runningSum += diff[tau];
      cmndf[tau] = diff[tau] * tau / runningSum;
    }

    // Step 4: Absolute threshold
    int tauEstimate = -1;
    for (int tau = 2; tau < halfLen; tau++) {
      if (cmndf[tau] < _threshold) {
        // Find the local minimum after dropping below threshold
        while (tau + 1 < halfLen && cmndf[tau + 1] < cmndf[tau]) {
          tau++;
        }
        tauEstimate = tau;
        break;
      }
    }

    if (tauEstimate == -1) {
      // No pitch found; find the global minimum instead
      double minVal = cmndf[1];
      tauEstimate = 1;
      for (int tau = 2; tau < halfLen; tau++) {
        if (cmndf[tau] < minVal) {
          minVal = cmndf[tau];
          tauEstimate = tau;
        }
      }
      if (minVal >= _threshold) {
        return PitchResult.none;
      }
    }

    // Step 5: Parabolic interpolation for sub-sample accuracy
    final double betterTau;
    if (tauEstimate > 0 && tauEstimate < halfLen - 1) {
      final s0 = cmndf[tauEstimate - 1];
      final s1 = cmndf[tauEstimate];
      final s2 = cmndf[tauEstimate + 1];
      final shift = (s0 - s2) / (2.0 * (s0 - 2.0 * s1 + s2));
      betterTau = tauEstimate + (shift.isFinite ? shift : 0);
    } else {
      betterTau = tauEstimate.toDouble();
    }

    if (betterTau <= 0) return PitchResult.none;

    final frequency = sampleRate / betterTau;
    final clarity = 1.0 - cmndf[tauEstimate];

    // Sanity check: guitar range is roughly 60–1200 Hz
    if (frequency < 50 || frequency > 1500) return PitchResult.none;

    return PitchResult(frequency, clarity.clamp(0.0, 1.0));
  }

  /// Convert raw PCM bytes (16-bit signed LE) to normalized Float64List.
  static Float64List pcmBytesToFloat64(List<int> bytes) {
    final length = bytes.length ~/ 2;
    final result = Float64List(length);
    for (int i = 0; i < length; i++) {
      final low = bytes[i * 2];
      final high = bytes[i * 2 + 1];
      int sample = (high << 8) | low;
      if (sample >= 32768) sample -= 65536;
      result[i] = sample / 32768.0;
    }
    return result;
  }

  /// Convert a list of doubles (from flutter_audio_capture) to Float64List.
  static Float64List doublesToFloat64(List<double> samples) {
    final result = Float64List(samples.length);
    for (int i = 0; i < samples.length; i++) {
      result[i] = samples[i];
    }
    return result;
  }
}
