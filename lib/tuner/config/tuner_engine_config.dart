import 'package:flutter/foundation.dart';

/// Parâmetros de janela e cadência do motor de análise (independentes da pipeline de estabilidade).
@immutable
class TunerEngineConfig {
  const TunerEngineConfig({
    this.pitchWindowSamples = 4096,
    this.processHopSamples = 2048,
  })  : assert(pitchWindowSamples > 0),
        assert(processHopSamples > 0);

  /// Amostras por estimativa de pitch (deve coincidir com o mínimo do detector).
  final int pitchWindowSamples;

  /// Amostras novas entre duas análises (overlap ≈ `1 - hop/window`).
  final int processHopSamples;

  /// Tamanho máximo do buffer circular em memória.
  int get maxBufferSamples => pitchWindowSamples + processHopSamples * 2;
}
