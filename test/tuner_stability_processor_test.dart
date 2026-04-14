import 'package:flutter_test/flutter_test.dart';

import 'package:fermata/tuner/config/tuner_stability_parameters.dart';
import 'package:fermata/tuner/processing/tuner_stability_processor.dart';

void main() {
  group('formatCentsForDisplay', () {
    test('pads magnitude to two digits', () {
      expect(formatCentsForDisplay(7), '+07 cents');
      expect(formatCentsForDisplay(-5), '-05 cents');
      expect(formatCentsForDisplay(12), '+12 cents');
      expect(formatCentsForDisplay(-12), '-12 cents');
    });
  });

  group('TunerStabilityProcessor', () {
    test('RMS gate blocks weak signal', () {
      final p = TunerStabilityProcessor();
      for (var i = 0; i < 20; i++) {
        expect(p.process(rawHz: 440, rmsLevel: 0.01), isNull);
      }
    });

    test('after strong RMS and stable frames, returns locked reading', () {
      final p = TunerStabilityProcessor();
      TunerStabilityResult? last;
      for (var i = 0; i < 30; i++) {
        last = p.process(rawHz: 440, rmsLevel: 0.08);
      }
      expect(last, isNotNull);
      expect(last!.midiNote, 69);
      expect(last.frequencyHz, closeTo(440, 15));
    });

    test('octave doubling raw collapses toward prior smooth', () {
      final p = TunerStabilityProcessor();
      for (var i = 0; i < 25; i++) {
        p.process(rawHz: 110, rmsLevel: 0.08);
      }
      // Pico agudo errado (2×) deve ser puxado para metade com heurística.
      TunerStabilityResult? r;
      for (var i = 0; i < 15; i++) {
        r = p.process(rawHz: 220, rmsLevel: 0.08);
      }
      expect(r, isNotNull);
      expect(r!.frequencyHz, lessThan(180));
    });

    test('reset clears state', () {
      final p = TunerStabilityProcessor();
      for (var i = 0; i < 20; i++) {
        p.process(rawHz: 330, rmsLevel: 0.08);
      }
      p.reset();
      expect(p.process(rawHz: 330, rmsLevel: 0.08), isNull);
    });

    test('sustained different pitch updates locked note', () {
      final p = TunerStabilityProcessor();
      for (var i = 0; i < 25; i++) {
        p.process(rawHz: 440, rmsLevel: 0.08);
      }
      TunerStabilityResult? r;
      for (var i = 0; i < 40; i++) {
        r = p.process(rawHz: 493.88, rmsLevel: 0.08);
      }
      expect(r, isNotNull);
      expect(r!.midiNote, 71);
    });

    test('high RMS but no pitch: hold then null', () {
      final p = TunerStabilityProcessor();
      for (var i = 0; i < 25; i++) {
        p.process(rawHz: 440, rmsLevel: 0.08);
      }
      for (var i = 0; i < 3; i++) {
        expect(p.process(rawHz: null, rmsLevel: 0.08), isNotNull);
      }
      TunerStabilityResult? r;
      for (var i = 0; i < 10; i++) {
        r = p.process(rawHz: null, rmsLevel: 0.08);
      }
      expect(r, isNull);
    });

    test('brief null pitch keeps hold then restores same note', () {
      final p = TunerStabilityProcessor();
      for (var i = 0; i < 25; i++) {
        p.process(rawHz: 440, rmsLevel: 0.08);
      }
      for (var i = 0; i < 2; i++) {
        expect(p.process(rawHz: null, rmsLevel: 0.08), isNotNull);
      }
      TunerStabilityResult? r;
      for (var i = 0; i < 25; i++) {
        r = p.process(rawHz: 440, rmsLevel: 0.08);
      }
      expect(r, isNotNull);
      expect(r!.midiNote, 69);
    });

    test('preset stable is stricter than responsive', () {
      const s = TunerStabilityParameters.stable;
      const r = TunerStabilityParameters.responsive;
      expect(s.noteLockConsecutiveFrames, greaterThan(r.noteLockConsecutiveFrames));
      expect(s.smoothingAlpha, lessThan(r.smoothingAlpha));
      expect(
        TunerStabilityParameters.fromPreset(TunerStabilityPreset.balanced),
        same(TunerStabilityParameters.balanced),
      );
    });

    test('stable preset needs more frames to lock than responsive', () {
      final slow = TunerStabilityProcessor(parameters: TunerStabilityParameters.stable);
      final fast = TunerStabilityProcessor(parameters: TunerStabilityParameters.responsive);
      TunerStabilityResult? sr;
      TunerStabilityResult? fr;
      for (var i = 0; i < 3; i++) {
        sr = slow.process(rawHz: 440, rmsLevel: 0.08);
        fr = fast.process(rawHz: 440, rmsLevel: 0.08);
      }
      expect(fr, isNotNull);
      expect(sr, isNull);
    });

    test('octave ratio heuristic can treat doubling like harmonic error', () {
      final p = TunerStabilityProcessor();
      for (var i = 0; i < 30; i++) {
        p.process(rawHz: 110, rmsLevel: 0.08);
      }
      TunerStabilityResult? r;
      for (var i = 0; i < 20; i++) {
        r = p.process(rawHz: 220, rmsLevel: 0.08);
      }
      expect(r, isNotNull);
      // Com ref ~110 e raw 220, f/2 tende a manter a mesma oitava percebida (ambiguidade documentada).
      expect(r!.midiNote, lessThan(64));
    });
  });
}
