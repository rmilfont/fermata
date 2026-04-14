import 'package:flutter_test/flutter_test.dart';

import 'package:fermata/tuner/models/tuner_pitch_math.dart';
import 'package:fermata/tuner/models/tuning_status.dart';

void main() {
  group('TunerPitchMath', () {
    test('A4 reference', () {
      expect(TunerPitchMath.midiToHz(69), closeTo(440, 0.01));
      expect(TunerPitchMath.nearestMidiNote(440), 69);
    });

    test('hzToMidi and cents', () {
      final midi = TunerPitchMath.hzToMidi(440);
      expect(midi, closeTo(69, 0.01));
      final cents = TunerPitchMath.centsFromNearestTemperedNote(440, 69);
      expect(cents, closeTo(0, 0.01));
      final sharp = TunerPitchMath.centsFromNearestTemperedNote(450, 69);
      expect(sharp > 0, true);
    });

    test('nearestMidiNote rounds', () {
      expect(TunerPitchMath.nearestMidiNote(261.63), 60);
    });

    test('Portuguese pitch class names', () {
      expect(TunerPitchMath.pitchClassNamePt(60), 'Dó');
      expect(TunerPitchMath.pitchClassNamePt(67), 'Sol');
    });

    test('octaveFromMidi', () {
      expect(TunerPitchMath.octaveFromMidi(60), 4);
    });
  });

  group('tuningStatusForCents', () {
    test('zones', () {
      expect(tuningStatusForCents(-30), TuningStatus.veryFlat);
      expect(tuningStatusForCents(-10), TuningStatus.flat);
      expect(tuningStatusForCents(-5), TuningStatus.slightFlat);
      expect(tuningStatusForCents(0), TuningStatus.inTune);
      expect(tuningStatusForCents(2), TuningStatus.inTune);
      expect(tuningStatusForCents(6), TuningStatus.slightSharp);
      expect(tuningStatusForCents(15), TuningStatus.sharp);
      expect(tuningStatusForCents(40), TuningStatus.verySharp);
    });
  });
}
