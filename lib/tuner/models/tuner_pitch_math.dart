import 'dart:math' as math;

/// Utilitários puros: frequência ↔ MIDI, nota mais próxima, desvio em cents.
/// Referência: Lá₄ = MIDI 69 = 440 Hz (temperamento igual).
abstract final class TunerPitchMath {
  static const double referenceA4Hz = 440;
  static const int midiA4 = 69;

  /// Frequência da nota MIDI em Hz.
  static double midiToHz(int midiNote) {
    return referenceA4Hz * math.pow(2, (midiNote - midiA4) / 12);
  }

  /// MIDI contínuo a partir da frequência (pode ser fracionário).
  static double hzToMidi(double hz) {
    if (hz <= 0) return double.nan;
    return midiA4 + 12 * (math.log(hz / referenceA4Hz) / math.ln2);
  }

  /// Nota MIDI cromática mais próxima de [hz].
  static int nearestMidiNote(double hz) {
    if (hz <= 0 || hz.isNaN) return midiA4;
    return hzToMidi(hz).round().clamp(0, 127);
  }

  /// Desvio em cents entre [hz] e a nota temperada [midiNote].
  /// Positivo = mais alto que a nota de referência.
  static double centsFromNearestTemperedNote(double hz, int midiNote) {
    if (hz <= 0 || hz.isNaN) return 0;
    final ref = midiToHz(midiNote);
    return 1200 * (math.log(hz / ref) / math.ln2);
  }

  /// Nome cromático em português (classe de altura).
  static String pitchClassNamePt(int midiNote) {
    const names = <String>[
      'Dó',
      'Dó♯',
      'Ré',
      'Ré♯',
      'Mi',
      'Fá',
      'Fá♯',
      'Sol',
      'Sol♯',
      'Lá',
      'Lá♯',
      'Si',
    ];
    return names[midiNote % 12];
  }

  /// Oitava tipo “C4” (Dó central = MIDI 60 → 4).
  static int octaveFromMidi(int midiNote) => (midiNote ~/ 12) - 1;
}
