import 'package:flutter/foundation.dart';

import '../models/metronome_config.dart';
import '../models/metronome_runtime_state.dart';
import '../models/subdivision.dart';

/// Snapshot derivado para a UI — sem regras musicais; só projeção de config + runtime.
@immutable
class MetronomeUiState {
  const MetronomeUiState({
    required this.bpm,
    required this.beats,
    required this.subdivision,
    required this.stressFirst,
    required this.studyConfiguredMinutes,
    required this.playing,
    required this.activeBeat,
    required this.activeSubdivision,
    required this.flashOn,
    required this.studyRemainingSeconds,
    required this.audioReady,
  });

  factory MetronomeUiState.fromParts(
    MetronomeConfig config,
    MetronomeRuntimeState runtime,
  ) {
    return MetronomeUiState(
      bpm: config.bpm,
      beats: config.beatsPerBar,
      subdivision: config.subdivision,
      stressFirst: config.stressFirst,
      studyConfiguredMinutes: config.studyDurationMinutes,
      playing: runtime.isPlaying,
      activeBeat: runtime.activeBeat,
      activeSubdivision: runtime.activeSubdivision,
      flashOn: runtime.flashOn,
      studyRemainingSeconds: runtime.studyRemainingSeconds,
      audioReady: runtime.audioReady,
    );
  }

  static final MetronomeUiState initial = MetronomeUiState.fromParts(
    MetronomeConfig.initialFromSettings(
      soundPresetIndex: 0,
      flashOnBeat: false,
      hapticPulse: false,
      studyDurationMinutes: 0,
    ),
    MetronomeRuntimeState.idle,
  );

  final int bpm;
  final int beats;
  final Subdivision subdivision;
  final bool stressFirst;
  /// Espelho de [MetronomeConfig.studyDurationMinutes] para a UI reagir sem depender só de Settings.
  final int studyConfiguredMinutes;
  final bool playing;
  final int activeBeat;
  final int activeSubdivision;
  final bool flashOn;
  final int? studyRemainingSeconds;
  final bool audioReady;

  @override
  bool operator ==(Object other) {
    return other is MetronomeUiState &&
        other.bpm == bpm &&
        other.beats == beats &&
        other.subdivision == subdivision &&
        other.stressFirst == stressFirst &&
        other.studyConfiguredMinutes == studyConfiguredMinutes &&
        other.playing == playing &&
        other.activeBeat == activeBeat &&
        other.activeSubdivision == activeSubdivision &&
        other.flashOn == flashOn &&
        other.studyRemainingSeconds == studyRemainingSeconds &&
        other.audioReady == audioReady;
  }

  @override
  int get hashCode => Object.hash(
        bpm,
        beats,
        subdivision,
        stressFirst,
        studyConfiguredMinutes,
        playing,
        activeBeat,
        activeSubdivision,
        flashOn,
        studyRemainingSeconds,
        audioReady,
      );
}
