import 'package:flutter_test/flutter_test.dart';

import 'package:fermata/tuner/models/tuning_status.dart';
import 'package:fermata/tuner/state/tuner_ui_state.dart';

void main() {
  group('TunerUiState', () {
    test('hasCoherentPitch is true only in pitchValid phase', () {
      const searching = TunerUiState(
        listening: true,
        platformSupported: true,
        permissionGranted: true,
        signalPhase: TunerSignalPhase.noReliablePitch,
        detectedFrequencyHz: null,
        targetMidiNote: null,
        noteNamePt: '—',
        octave: null,
        centsOffset: null,
        status: TuningStatus.noStablePitch,
        inputLevel: 0.05,
      );
      expect(searching.hasCoherentPitch, isFalse);

      const locked = TunerUiState(
        listening: true,
        platformSupported: true,
        permissionGranted: true,
        signalPhase: TunerSignalPhase.pitchValid,
        detectedFrequencyHz: 440,
        targetMidiNote: 69,
        noteNamePt: 'Lá',
        octave: 4,
        centsOffset: 2.0,
        status: TuningStatus.inTune,
        inputLevel: 0.08,
      );
      expect(locked.hasCoherentPitch, isTrue);
    });
  });
}
