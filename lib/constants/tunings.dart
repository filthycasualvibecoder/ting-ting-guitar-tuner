import '../models/tuning_standard.dart';

/// All available tuning presets.
final List<TuningStandard> allTuningStandards = [
  standardTuning,
  dropD,
  openG,
  openD,
  openE,
  dadgad,
  halfStepDown,
  fullStepDown,
  dropC,
];

final TuningStandard standardTuning = TuningStandard(
  id: 'standard',
  name: 'Standard',
  description: 'E A D G B E',
  strings: const [
    StringNote(note: 'E', octave: 2, frequency: 82.41, label: '6th'),
    StringNote(note: 'A', octave: 2, frequency: 110.00, label: '5th'),
    StringNote(note: 'D', octave: 3, frequency: 146.83, label: '4th'),
    StringNote(note: 'G', octave: 3, frequency: 196.00, label: '3rd'),
    StringNote(note: 'B', octave: 3, frequency: 246.94, label: '2nd'),
    StringNote(note: 'E', octave: 4, frequency: 329.63, label: '1st'),
  ],
);

final TuningStandard dropD = TuningStandard(
  id: 'drop_d',
  name: 'Drop D',
  description: 'D A D G B E',
  strings: const [
    StringNote(note: 'D', octave: 2, frequency: 73.42, label: '6th'),
    StringNote(note: 'A', octave: 2, frequency: 110.00, label: '5th'),
    StringNote(note: 'D', octave: 3, frequency: 146.83, label: '4th'),
    StringNote(note: 'G', octave: 3, frequency: 196.00, label: '3rd'),
    StringNote(note: 'B', octave: 3, frequency: 246.94, label: '2nd'),
    StringNote(note: 'E', octave: 4, frequency: 329.63, label: '1st'),
  ],
);

final TuningStandard openG = TuningStandard(
  id: 'open_g',
  name: 'Open G',
  description: 'D G D G B D',
  strings: const [
    StringNote(note: 'D', octave: 2, frequency: 73.42, label: '6th'),
    StringNote(note: 'G', octave: 2, frequency: 98.00, label: '5th'),
    StringNote(note: 'D', octave: 3, frequency: 146.83, label: '4th'),
    StringNote(note: 'G', octave: 3, frequency: 196.00, label: '3rd'),
    StringNote(note: 'B', octave: 3, frequency: 246.94, label: '2nd'),
    StringNote(note: 'D', octave: 4, frequency: 293.66, label: '1st'),
  ],
);

final TuningStandard openD = TuningStandard(
  id: 'open_d',
  name: 'Open D',
  description: 'D A D F# A D',
  strings: const [
    StringNote(note: 'D', octave: 2, frequency: 73.42, label: '6th'),
    StringNote(note: 'A', octave: 2, frequency: 110.00, label: '5th'),
    StringNote(note: 'D', octave: 3, frequency: 146.83, label: '4th'),
    StringNote(note: 'F#', octave: 3, frequency: 185.00, label: '3rd'),
    StringNote(note: 'A', octave: 3, frequency: 220.00, label: '2nd'),
    StringNote(note: 'D', octave: 4, frequency: 293.66, label: '1st'),
  ],
);

final TuningStandard openE = TuningStandard(
  id: 'open_e',
  name: 'Open E',
  description: 'E B E G# B E',
  strings: const [
    StringNote(note: 'E', octave: 2, frequency: 82.41, label: '6th'),
    StringNote(note: 'B', octave: 2, frequency: 123.47, label: '5th'),
    StringNote(note: 'E', octave: 3, frequency: 164.81, label: '4th'),
    StringNote(note: 'G#', octave: 3, frequency: 207.65, label: '3rd'),
    StringNote(note: 'B', octave: 3, frequency: 246.94, label: '2nd'),
    StringNote(note: 'E', octave: 4, frequency: 329.63, label: '1st'),
  ],
);

final TuningStandard dadgad = TuningStandard(
  id: 'dadgad',
  name: 'DADGAD',
  description: 'D A D G A D',
  strings: const [
    StringNote(note: 'D', octave: 2, frequency: 73.42, label: '6th'),
    StringNote(note: 'A', octave: 2, frequency: 110.00, label: '5th'),
    StringNote(note: 'D', octave: 3, frequency: 146.83, label: '4th'),
    StringNote(note: 'G', octave: 3, frequency: 196.00, label: '3rd'),
    StringNote(note: 'A', octave: 3, frequency: 220.00, label: '2nd'),
    StringNote(note: 'D', octave: 4, frequency: 293.66, label: '1st'),
  ],
);

final TuningStandard halfStepDown = TuningStandard(
  id: 'half_step_down',
  name: 'Half Step Down',
  description: 'Eb Ab Db Gb Bb Eb',
  strings: const [
    StringNote(note: 'Eb', octave: 2, frequency: 77.78, label: '6th'),
    StringNote(note: 'Ab', octave: 2, frequency: 103.83, label: '5th'),
    StringNote(note: 'Db', octave: 3, frequency: 138.59, label: '4th'),
    StringNote(note: 'Gb', octave: 3, frequency: 185.00, label: '3rd'),
    StringNote(note: 'Bb', octave: 3, frequency: 233.08, label: '2nd'),
    StringNote(note: 'Eb', octave: 4, frequency: 311.13, label: '1st'),
  ],
);

final TuningStandard fullStepDown = TuningStandard(
  id: 'full_step_down',
  name: 'Full Step Down',
  description: 'D G C F A D',
  strings: const [
    StringNote(note: 'D', octave: 2, frequency: 73.42, label: '6th'),
    StringNote(note: 'G', octave: 2, frequency: 98.00, label: '5th'),
    StringNote(note: 'C', octave: 3, frequency: 130.81, label: '4th'),
    StringNote(note: 'F', octave: 3, frequency: 174.61, label: '3rd'),
    StringNote(note: 'A', octave: 3, frequency: 220.00, label: '2nd'),
    StringNote(note: 'D', octave: 4, frequency: 293.66, label: '1st'),
  ],
);

final TuningStandard dropC = TuningStandard(
  id: 'drop_c',
  name: 'Drop C',
  description: 'C G C F A D',
  strings: const [
    StringNote(note: 'C', octave: 2, frequency: 65.41, label: '6th'),
    StringNote(note: 'G', octave: 2, frequency: 98.00, label: '5th'),
    StringNote(note: 'C', octave: 3, frequency: 130.81, label: '4th'),
    StringNote(note: 'F', octave: 3, frequency: 174.61, label: '3rd'),
    StringNote(note: 'A', octave: 3, frequency: 220.00, label: '2nd'),
    StringNote(note: 'D', octave: 4, frequency: 293.66, label: '1st'),
  ],
);
