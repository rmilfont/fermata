import 'package:flutter/foundation.dart';

/// Estado volátil de execução do metrônomo (não confundir com [MetronomeUiState]).
///
/// [currentEventIndex]: índice global na grade de subdivisão (0 = downbeat inicial).
/// [audioReady]: espelho opcional após [IMetronomeAudioService.init] (UI / modos silenciosos).
@immutable
class MetronomeRuntimeState {
  const MetronomeRuntimeState({
    required this.isPlaying,
    required this.activeBeat,
    required this.activeSubdivision,
    required this.flashOn,
    required this.studyRemainingSeconds,
    required this.currentEventIndex,
    required this.audioReady,
    required this.lastTapTimestamp,
  });

  static const MetronomeRuntimeState idle = MetronomeRuntimeState(
    isPlaying: false,
    activeBeat: 0,
    activeSubdivision: 0,
    flashOn: false,
    studyRemainingSeconds: null,
    currentEventIndex: 0,
    audioReady: false,
    lastTapTimestamp: null,
  );

  final bool isPlaying;
  final int activeBeat;
  /// Índice da subdivisão dentro do tempo atual (0 = ataque do tempo).
  final int activeSubdivision;
  final bool flashOn;
  final int? studyRemainingSeconds;
  final int currentEventIndex;
  final bool audioReady;
  final DateTime? lastTapTimestamp;

  MetronomeRuntimeState copyWith({
    bool? isPlaying,
    int? activeBeat,
    int? activeSubdivision,
    bool? flashOn,
    int? studyRemainingSeconds,
    bool clearStudyRemaining = false,
    int? currentEventIndex,
    bool? audioReady,
    DateTime? lastTapTimestamp,
    bool clearLastTap = false,
  }) {
    return MetronomeRuntimeState(
      isPlaying: isPlaying ?? this.isPlaying,
      activeBeat: activeBeat ?? this.activeBeat,
      activeSubdivision: activeSubdivision ?? this.activeSubdivision,
      flashOn: flashOn ?? this.flashOn,
      studyRemainingSeconds:
          clearStudyRemaining ? null : (studyRemainingSeconds ?? this.studyRemainingSeconds),
      currentEventIndex: currentEventIndex ?? this.currentEventIndex,
      audioReady: audioReady ?? this.audioReady,
      lastTapTimestamp: clearLastTap ? null : (lastTapTimestamp ?? this.lastTapTimestamp),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MetronomeRuntimeState &&
        other.isPlaying == isPlaying &&
        other.activeBeat == activeBeat &&
        other.activeSubdivision == activeSubdivision &&
        other.flashOn == flashOn &&
        other.studyRemainingSeconds == studyRemainingSeconds &&
        other.currentEventIndex == currentEventIndex &&
        other.audioReady == audioReady &&
        other.lastTapTimestamp == lastTapTimestamp;
  }

  @override
  int get hashCode => Object.hash(
        isPlaying,
        activeBeat,
        activeSubdivision,
        flashOn,
        studyRemainingSeconds,
        currentEventIndex,
        audioReady,
        lastTapTimestamp,
      );
}
