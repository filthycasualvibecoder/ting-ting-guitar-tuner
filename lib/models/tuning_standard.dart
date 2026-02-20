/// Represents a single guitar string with its note, octave, and target frequency.
class StringNote {
  final String note;
  final int octave;
  final double frequency;
  final String label; // e.g. "6th" or "E2"

  const StringNote({
    required this.note,
    required this.octave,
    required this.frequency,
    required this.label,
  });

  String get displayName => '$note$octave';
}

/// A named tuning preset containing 6 string definitions.
class TuningStandard {
  final String id;
  final String name;
  final String description;
  final List<StringNote> strings;

  const TuningStandard({
    required this.id,
    required this.name,
    required this.description,
    required this.strings,
  });
}
