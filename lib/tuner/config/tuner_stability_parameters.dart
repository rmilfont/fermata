import 'package:flutter/foundation.dart';

/// Preset utilizável em código (ex.: injetar no [TunerStabilityProcessor] / [TunerController]).
enum TunerStabilityPreset {
  stable,
  balanced,
  responsive,
}

/// Parâmetros mutáveis da pipeline de estabilidade (gate, EMA, lock, oitava).
@immutable
class TunerStabilityParameters {
  const TunerStabilityParameters({
    required this.smoothingAlpha,
    required this.minStableFrames,
    required this.noteLockConsecutiveFrames,
    required this.rmsOpenThreshold,
    required this.rmsCloseThreshold,
    required this.lockChangeHzBlend,
    required this.holdLastReadingFrames,
    required this.clearStateAfterSilenceFrames,
    required this.octaveHalfLow,
    required this.octaveHalfHigh,
    required this.octaveDoubleLow,
    required this.octaveDoubleHigh,
    required this.octaveRefMinHz,
  });

  factory TunerStabilityParameters.fromPreset(TunerStabilityPreset preset) {
    switch (preset) {
      case TunerStabilityPreset.stable:
        return stable;
      case TunerStabilityPreset.balanced:
        return balanced;
      case TunerStabilityPreset.responsive:
        return responsive;
    }
  }

  /// Igual a `fromPreset(TunerStabilityPreset.balanced)` — default da app.
  static const TunerStabilityParameters balanced = TunerStabilityParameters(
    smoothingAlpha: 0.40,
    minStableFrames: 2,
    noteLockConsecutiveFrames: 3,
    rmsOpenThreshold: 0.030,
    rmsCloseThreshold: 0.020,
    lockChangeHzBlend: 0.55,
    holdLastReadingFrames: 3,
    clearStateAfterSilenceFrames: 8,
    octaveHalfLow: 0.46,
    octaveHalfHigh: 0.56,
    octaveDoubleLow: 1.88,
    octaveDoubleHigh: 2.12,
    octaveRefMinHz: 75,
  );

  static const TunerStabilityParameters stable = TunerStabilityParameters(
    smoothingAlpha: 0.28,
    minStableFrames: 3,
    noteLockConsecutiveFrames: 5,
    rmsOpenThreshold: 0.036,
    rmsCloseThreshold: 0.024,
    lockChangeHzBlend: 0.45,
    holdLastReadingFrames: 5,
    clearStateAfterSilenceFrames: 12,
    octaveHalfLow: 0.46,
    octaveHalfHigh: 0.56,
    octaveDoubleLow: 1.88,
    octaveDoubleHigh: 2.12,
    octaveRefMinHz: 75,
  );

  static const TunerStabilityParameters responsive = TunerStabilityParameters(
    smoothingAlpha: 0.52,
    minStableFrames: 1,
    noteLockConsecutiveFrames: 2,
    rmsOpenThreshold: 0.026,
    rmsCloseThreshold: 0.017,
    lockChangeHzBlend: 0.72,
    holdLastReadingFrames: 2,
    clearStateAfterSilenceFrames: 6,
    octaveHalfLow: 0.46,
    octaveHalfHigh: 0.56,
    octaveDoubleLow: 1.88,
    octaveDoubleHigh: 2.12,
    octaveRefMinHz: 75,
  );

  final double smoothingAlpha;
  final int minStableFrames;
  final int noteLockConsecutiveFrames;
  final double rmsOpenThreshold;
  final double rmsCloseThreshold;
  final double lockChangeHzBlend;
  final int holdLastReadingFrames;
  final int clearStateAfterSilenceFrames;
  final double octaveHalfLow;
  final double octaveHalfHigh;
  final double octaveDoubleLow;
  final double octaveDoubleHigh;
  final double octaveRefMinHz;
}
