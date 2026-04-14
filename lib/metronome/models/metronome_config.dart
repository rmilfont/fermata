import 'package:flutter/foundation.dart';

import 'subdivision.dart';

/// Configuração musical e operacional (persistível / espelhada de [MetronomeSettings]).
///
/// Trade-off: preset/flash/háptico/estudo espelham settings; o controller sincroniza
/// via listener para um único agregado usado na orquestração (testes mais simples).
///
/// Evolução: [stressFirst] é v1 de padrão de acento; futuro [accentPattern] por tempo.
@immutable
class MetronomeConfig {
  const MetronomeConfig({
    required this.bpm,
    required this.beatsPerBar,
    required this.subdivision,
    required this.stressFirst,
    required this.presetIndex,
    required this.flashEnabled,
    required this.hapticEnabled,
    required this.studyDurationMinutes,
  });

  final int bpm;
  final int beatsPerBar;
  final Subdivision subdivision;
  /// V1: só realça o primeiro tempo; substituível por padrão genérico.
  final bool stressFirst;
  final int presetIndex;
  final bool flashEnabled;
  final bool hapticEnabled;
  final int studyDurationMinutes;

  static MetronomeConfig initialFromSettings({
    required int soundPresetIndex,
    required bool flashOnBeat,
    required bool hapticPulse,
    required int studyDurationMinutes,
  }) {
    return MetronomeConfig(
      bpm: 60,
      beatsPerBar: 4,
      subdivision: Subdivision.quarter,
      stressFirst: false,
      presetIndex: soundPresetIndex,
      flashEnabled: flashOnBeat,
      hapticEnabled: hapticPulse,
      studyDurationMinutes: studyDurationMinutes,
    );
  }

  MetronomeConfig copyWith({
    int? bpm,
    int? beatsPerBar,
    Subdivision? subdivision,
    bool? stressFirst,
    int? presetIndex,
    bool? flashEnabled,
    bool? hapticEnabled,
    int? studyDurationMinutes,
  }) {
    return MetronomeConfig(
      bpm: bpm ?? this.bpm,
      beatsPerBar: beatsPerBar ?? this.beatsPerBar,
      subdivision: subdivision ?? this.subdivision,
      stressFirst: stressFirst ?? this.stressFirst,
      presetIndex: presetIndex ?? this.presetIndex,
      flashEnabled: flashEnabled ?? this.flashEnabled,
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
      studyDurationMinutes: studyDurationMinutes ?? this.studyDurationMinutes,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MetronomeConfig &&
        other.bpm == bpm &&
        other.beatsPerBar == beatsPerBar &&
        other.subdivision == subdivision &&
        other.stressFirst == stressFirst &&
        other.presetIndex == presetIndex &&
        other.flashEnabled == flashEnabled &&
        other.hapticEnabled == hapticEnabled &&
        other.studyDurationMinutes == studyDurationMinutes;
  }

  @override
  int get hashCode => Object.hash(
        bpm,
        beatsPerBar,
        subdivision,
        stressFirst,
        presetIndex,
        flashEnabled,
        hapticEnabled,
        studyDurationMinutes,
      );
}
