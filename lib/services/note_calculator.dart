import 'dart:math';
import '../models/tuning_standard.dart';
import '../models/tuner_state.dart';

/// All 12 chromatic note names.
const List<String> _noteNames = [
  'C', 'C#', 'D', 'D#', 'E', 'F',
  'F#', 'G', 'G#', 'A', 'A#', 'B',
];

/// Result of converting a frequency to the nearest musical note.
class NoteInfo {
  final String note;
  final int octave;
  final double cents;

  const NoteInfo({
    required this.note,
    required this.octave,
    required this.cents,
  });

  String get displayName => '$note$octave';
}

/// Finds the closest note info from a raw frequency using 12-TET.
NoteInfo frequencyToNote(double frequency) {
  // A4 = 440 Hz, MIDI number 69
  final semitonesFromA4 = 12 * log(frequency / 440.0) / ln2;
  final roundedSemitones = semitonesFromA4.round();
  final cents = (semitonesFromA4 - roundedSemitones) * 100;

  final midiNumber = 69 + roundedSemitones;
  final noteIndex = midiNumber % 12;
  final octave = (midiNumber ~/ 12) - 1;
  final noteName = _noteNames[noteIndex.clamp(0, 11)];

  return NoteInfo(note: noteName, octave: octave, cents: cents);
}

/// Calculate cent deviation between a detected frequency and a target frequency.
double centsFromTarget(double detectedFreq, double targetFreq) {
  return 1200 * log(detectedFreq / targetFreq) / ln2;
}

/// Find the closest string in a tuning to a detected frequency.
/// Returns the index and cent deviation.
({int stringIndex, double cents}) findClosestString(
  double frequency,
  List<StringNote> strings,
) {
  int bestIndex = 0;
  double bestCents = double.infinity;

  for (int i = 0; i < strings.length; i++) {
    final cents = centsFromTarget(frequency, strings[i].frequency).abs();
    if (cents < bestCents) {
      bestCents = cents;
      bestIndex = i;
    }
  }

  final actualCents = centsFromTarget(frequency, strings[bestIndex].frequency);
  return (stringIndex: bestIndex, cents: actualCents);
}

/// Determine the TuneStatus from a cent deviation value.
TuneStatus getTuneStatus(double cents) {
  if (cents.abs() <= 5) return TuneStatus.inTune;
  if (cents < 0) return TuneStatus.flat;
  return TuneStatus.sharp;
}

/// Clamp cents to a reasonable range for the gauge.
double clampCents(double cents) => cents.clamp(-50.0, 50.0);
