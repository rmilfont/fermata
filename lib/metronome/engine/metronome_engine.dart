import 'package:flutter/foundation.dart';

import '../models/subdivision.dart';

/// Motor puro: grade rítmica, intervalos e [MetronomePulse] — sem tempo real nem I/O.
@immutable
class MetronomePulse {
  const MetronomePulse._({
    required this.globalPulseIndex,
    required this.beatIndex,
    required this.subIndex,
  });

  final int globalPulseIndex;
  final int beatIndex;
  final int subIndex;

  bool get isBeatStart => subIndex == 0;
  bool get isBarDownbeat => beatIndex == 0 && subIndex == 0;

  bool accentRequested({required bool stressFirst}) =>
      stressFirst && isBarDownbeat;

  factory MetronomePulse.fromGlobalIndex({
    required int globalPulseIndex,
    required int ticksPerBeat,
    required int beatsPerBar,
  }) {
    assert(beatsPerBar > 0 && ticksPerBeat > 0);
    return MetronomePulse._(
      globalPulseIndex: globalPulseIndex,
      beatIndex: (globalPulseIndex ~/ ticksPerBeat) % beatsPerBar,
      subIndex: globalPulseIndex % ticksPerBeat,
    );
  }
}

abstract final class MetronomeEngine {
  static const int bpmMin = 20;
  static const int bpmMax = 240;

  /// Duração de um evento da grade (subdivisão), em microssegundos.
  static int subdivisionPeriodMicros({
    required int bpm,
    required int ticksPerBeat,
  }) {
    final beatMicros = 60000000.0 / bpm;
    final subMicros = (beatMicros / ticksPerBeat).round();
    return subMicros.clamp(20000, 60000000);
  }

  static int subdivisionPeriodMicrosFor(Subdivision subdivision, {required int bpm}) {
    return subdivisionPeriodMicros(
      bpm: bpm,
      ticksPerBeat: subdivision.ticksPerBeat,
    );
  }

  static MetronomePulse pulseAt({
    required int globalPulseIndex,
    required Subdivision subdivision,
    required int beatsPerBar,
  }) {
    return MetronomePulse.fromGlobalIndex(
      globalPulseIndex: globalPulseIndex,
      ticksPerBeat: subdivision.ticksPerBeat,
      beatsPerBar: beatsPerBar,
    );
  }

  /// BPM a partir do intervalo entre dois toques (ms). Usado por tap tempo.
  static int bpmFromTapIntervalMs(int deltaMs) {
    if (deltaMs <= 0) return bpmMin;
    final raw = (60000 / deltaMs).round();
    return raw.clamp(bpmMin, bpmMax);
  }
}
