import '../config/tuner_stability_parameters.dart';
import '../models/tuner_pitch_math.dart';
import '../models/tuning_status.dart';

/// Resultado estável para a UI (frequência suavizada, nota bloqueada, cents coerentes).
class TunerStabilityResult {
  const TunerStabilityResult({
    required this.frequencyHz,
    required this.midiNote,
    required this.centsOffset,
    required this.tuningStatus,
  });

  final double frequencyHz;
  final int midiNote;
  final double centsOffset;
  final TuningStatus tuningStatus;
}

/// Suavização EMA, gate com histerese RMS, lock de nota e correção simples de oitava.
///
/// Instância mutável; chamar [reset] ao iniciar/parar escuta.
class TunerStabilityProcessor {
  TunerStabilityProcessor({
    TunerStabilityParameters parameters = TunerStabilityParameters.balanced,
  }) : _p = parameters;

  final TunerStabilityParameters _p;

  bool _gateLatched = false;
  int _silenceOrWeakFrames = 0;
  int _validPitchFrames = 0;

  double? _smoothedHz;
  int? _lockedMidi;
  int? _pendingMidi;
  int _pendingSameCount = 0;

  TunerStabilityResult? _lastGood;

  void reset() {
    _gateLatched = false;
    _silenceOrWeakFrames = 0;
    _validPitchFrames = 0;
    _smoothedHz = null;
    _lockedMidi = null;
    _pendingMidi = null;
    _pendingSameCount = 0;
    _lastGood = null;
  }

  /// [rawHz]: null se o detector não encontrou pitch. [rmsLevel]: 0–1 normalizado como hoje.
  TunerStabilityResult? process({
    required double? rawHz,
    required double rmsLevel,
  }) {
    _updateGate(rmsLevel);

    final gateOk = _gateLatched;
    final pitchOk = gateOk && rawHz != null && rawHz > 0 && !rawHz.isNaN;

    if (!pitchOk) {
      _validPitchFrames = 0;
      _silenceOrWeakFrames++;
      if (_lastGood != null &&
          _silenceOrWeakFrames <= _p.holdLastReadingFrames) {
        return _lastGood;
      }
      if (_silenceOrWeakFrames > _p.clearStateAfterSilenceFrames) {
        reset();
      }
      return null;
    }

    _silenceOrWeakFrames = 0;
    _validPitchFrames++;

    if (_validPitchFrames < _p.minStableFrames) {
      if (_lastGood != null) return _lastGood;
      return null;
    }

    var hz = rawHz;

    // Correção de oitava: comparar com suavizado anterior (só se ref for credível).
    // Razão ~2× não distingue harmónico errado de salto real de oitava sem segundo sinal.
    final ref = _smoothedHz;
    if (ref != null && ref >= _p.octaveRefMinHz) {
      final ratio = hz / ref;
      if (ratio >= _p.octaveDoubleLow && ratio <= _p.octaveDoubleHigh) {
        hz = hz / 2;
      } else if (ratio >= _p.octaveHalfLow && ratio <= _p.octaveHalfHigh) {
        hz = hz * 2;
      }
    }

    final a = _p.smoothingAlpha;
    _smoothedHz = _smoothedHz == null ? hz : a * hz + (1 - a) * _smoothedHz!;

    final afterEma = _smoothedHz!;
    final prevLocked = _lockedMidi;
    final candidateMidi = TunerPitchMath.nearestMidiNote(afterEma);
    _updateNoteLock(candidateMidi);

    if (prevLocked != null &&
        _lockedMidi != null &&
        _lockedMidi != prevLocked) {
      final b = _p.lockChangeHzBlend;
      _smoothedHz = b * hz + (1 - b) * afterEma;
    }

    final smoothed = _smoothedHz!;
    final displayMidi = _lockedMidi;
    if (displayMidi == null) {
      return null;
    }

    final cents = TunerPitchMath.centsFromNearestTemperedNote(smoothed, displayMidi);
    final status = tuningStatusForCents(cents);

    final out = TunerStabilityResult(
      frequencyHz: smoothed,
      midiNote: displayMidi,
      centsOffset: cents,
      tuningStatus: status,
    );
    _lastGood = out;
    return out;
  }

  void _updateGate(double rmsLevel) {
    if (_gateLatched) {
      if (rmsLevel < _p.rmsCloseThreshold) {
        _gateLatched = false;
      }
    } else {
      if (rmsLevel >= _p.rmsOpenThreshold) {
        _gateLatched = true;
      }
    }
  }

  void _updateNoteLock(int candidateMidi) {
    final need = _p.noteLockConsecutiveFrames;

    if (_lockedMidi == null) {
      if (_pendingMidi == null || _pendingMidi != candidateMidi) {
        _pendingMidi = candidateMidi;
        _pendingSameCount = 1;
      } else {
        _pendingSameCount++;
      }
      if (_pendingSameCount >= need) {
        _lockedMidi = candidateMidi;
      }
      return;
    }

    if (candidateMidi == _lockedMidi) {
      _pendingMidi = candidateMidi;
      _pendingSameCount = need;
      return;
    }

    if (_pendingMidi != candidateMidi) {
      _pendingMidi = candidateMidi;
      _pendingSameCount = 1;
    } else {
      _pendingSameCount++;
    }

    if (_pendingSameCount >= need) {
      _lockedMidi = candidateMidi;
    }
  }
}

/// Formato legível tipo "+07 cents" / "−12 cents" (oitava Unicode U+2212 opcional; usamos ASCII '-').
String formatCentsForDisplay(double cents) {
  final r = cents.round().clamp(-99, 99);
  final mag = r.abs();
  final magStr = mag < 10 ? '0$mag' : '$mag';
  return r < 0 ? '-$magStr cents' : '+$magStr cents';
}
