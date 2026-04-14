import 'package:flutter_test/flutter_test.dart';

import 'package:fermata/metronome/engine/metronome_engine.dart';
import 'package:fermata/metronome/models/subdivision.dart';

void main() {
  group('MetronomeEngine', () {
    test('subdivisionPeriodMicros quarter 60 bpm = 1 beat / s', () {
      final us = MetronomeEngine.subdivisionPeriodMicrosFor(Subdivision.quarter, bpm: 60);
      expect(us, 1000000);
    });

    test('subdivisionPeriodMicros eighths halves beat duration', () {
      final q = MetronomeEngine.subdivisionPeriodMicrosFor(Subdivision.quarter, bpm: 120);
      final e = MetronomeEngine.subdivisionPeriodMicrosFor(Subdivision.eighths, bpm: 120);
      expect(e * 2, closeTo(q, 2));
    });

    test('pulseAt maps global index to beat and subdivision', () {
      final p0 = MetronomeEngine.pulseAt(
        globalPulseIndex: 0,
        subdivision: Subdivision.eighths,
        beatsPerBar: 4,
      );
      expect(p0.beatIndex, 0);
      expect(p0.subIndex, 0);
      expect(p0.isBeatStart, true);

      final p3 = MetronomeEngine.pulseAt(
        globalPulseIndex: 3,
        subdivision: Subdivision.eighths,
        beatsPerBar: 4,
      );
      expect(p3.beatIndex, 1);
      expect(p3.subIndex, 1);
      expect(p3.isBeatStart, false);
    });

    test('accentRequested only on bar downbeat when stressFirst', () {
      final down = MetronomeEngine.pulseAt(
        globalPulseIndex: 0,
        subdivision: Subdivision.quarter,
        beatsPerBar: 4,
      );
      expect(down.accentRequested(stressFirst: true), true);

      final beat2 = MetronomeEngine.pulseAt(
        globalPulseIndex: 1,
        subdivision: Subdivision.quarter,
        beatsPerBar: 4,
      );
      expect(beat2.accentRequested(stressFirst: true), false);
    });

    test('bpmFromTapIntervalMs clamps', () {
      expect(MetronomeEngine.bpmFromTapIntervalMs(30000), 20); // 2 BPM → mínimo
      expect(MetronomeEngine.bpmFromTapIntervalMs(1), MetronomeEngine.bpmMax);
    });
  });
}
