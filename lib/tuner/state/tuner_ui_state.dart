import 'package:flutter/foundation.dart';

import '../models/tuning_status.dart';

/// Onde está o fluxo de deteção em relação à UI (nota / Hz / cents).
enum TunerSignalPhase {
  /// Sem escuta ou medição inativa.
  inactive,

  /// Escuta ativa; ainda sem leitura estável (ou entre leituras válidas neste frame).
  noReliablePitch,

  /// Leitura estável: usar em conjunto [detectedFrequencyHz], [targetMidiNote], [centsOffset].
  pitchValid,
}

/// Estado imutável exposto à UI do afinador.
@immutable
class TunerUiState {
  const TunerUiState({
    required this.listening,
    required this.platformSupported,
    required this.permissionGranted,
    required this.signalPhase,
    required this.detectedFrequencyHz,
    required this.targetMidiNote,
    required this.noteNamePt,
    required this.octave,
    required this.centsOffset,
    required this.status,
    required this.inputLevel,
    this.errorMessage,
  });

  factory TunerUiState.initial({required bool platformSupported}) {
    return TunerUiState(
      listening: false,
      platformSupported: platformSupported,
      permissionGranted: false,
      signalPhase: TunerSignalPhase.inactive,
      detectedFrequencyHz: null,
      targetMidiNote: null,
      noteNamePt: '—',
      octave: null,
      centsOffset: null,
      status: platformSupported ? TuningStatus.noSignal : TuningStatus.unsupported,
      inputLevel: 0,
    );
  }

  final bool listening;
  final bool platformSupported;
  final bool permissionGranted;

  /// Fase do sinal; deve estar alinhada com nulidade de nota/Hz/cents.
  final TunerSignalPhase signalPhase;

  /// Última frequência fundamental estimada (Hz), ou null.
  final double? detectedFrequencyHz;

  /// Nota temperada usada como referência para cents.
  final int? targetMidiNote;

  final String noteNamePt;
  final int? octave;

  /// Desvio em cents em relação a [targetMidiNote].
  final double? centsOffset;

  /// Chip de estado: [TuningStatus.noStablePitch] enquanto [signalPhase] é [TunerSignalPhase.noReliablePitch]
  /// com escuta ativa; afinação em cents quando [signalPhase] é [TunerSignalPhase.pitchValid].
  final TuningStatus status;

  /// 0–1, energia RMS normalizada (último chunk ou janela de pitch, conforme [TunerController]).
  final double inputLevel;

  final String? errorMessage;

  /// Indicador único para ativar medidor / leituras que exigem pitch coerente.
  bool get hasCoherentPitch => signalPhase == TunerSignalPhase.pitchValid;
}
