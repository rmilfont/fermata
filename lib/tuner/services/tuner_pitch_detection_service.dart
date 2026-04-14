import 'dart:math' as math;

/// Detecção de pitch monofónico por autocorrelação normalizada (AMDF variant simplificada).
///
/// Adequada para violão/guitarra em primeira versão; pode confundir oitavas em sinais ruidosos.
class TunerPitchDetectionService {
  static const int sampleRate = 44100;

  /// Faixa útil ~70–500 Hz (cordas graves/agudas de guitarra).
  static const double minHz = 70;
  static const double maxHz = 500;

  /// Confiança mínima (0–1) para aceitar um pitch.
  static const double minConfidence = 0.28;

  /// Estima frequência dominante (Hz) ou null se não houver sinal claro.
  double? estimatePitchHz(List<double> samples) {
    if (samples.length < 4096) return null;

    final n = samples.length;
    final x = List<double>.filled(n, 0);
    var mean = 0.0;
    for (var i = 0; i < n; i++) {
      mean += samples[i];
    }
    mean /= n;
    for (var i = 0; i < n; i++) {
      x[i] = samples[i] - mean;
    }

    // Janela Hann para reduzir vazamento espectral.
    for (var i = 0; i < n; i++) {
      final w = 0.5 * (1 - math.cos(2 * math.pi * i / (n - 1)));
      x[i] *= w;
    }

    final minLag = math.max(2, (sampleRate / maxHz).floor());
    final maxLag = math.min(n ~/ 2 - 1, (sampleRate / minHz).ceil());

    if (maxLag <= minLag + 4) return null;

    var bestLag = minLag;
    var bestCorr = -1.0;

    for (var lag = minLag; lag <= maxLag; lag++) {
      double num = 0;
      double denA = 0;
      double denB = 0;
      final m = n - lag;
      for (var i = 0; i < m; i++) {
        final a = x[i];
        final b = x[i + lag];
        num += a * b;
        denA += a * a;
        denB += b * b;
      }
      final denom = math.sqrt(denA * denB) + 1e-12;
      final corr = num / denom;
      if (corr > bestCorr) {
        bestCorr = corr;
        bestLag = lag;
      }
    }

    if (bestCorr < minConfidence) return null;

    return sampleRate / bestLag;
  }

  /// RMS normalizado ~0–1 para medidor de nível.
  double normalizedRms(List<double> samples) {
    if (samples.isEmpty) return 0;
    double sum = 0;
    for (final v in samples) {
      sum += v * v;
    }
    final rms = math.sqrt(sum / samples.length);
    // PCM float típico após scale [-1,1]; comprimir visualmente.
    return (rms * 8).clamp(0.0, 1.0);
  }
}
