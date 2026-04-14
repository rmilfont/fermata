/// Estado de afinação relativo à nota alvo (cents).
enum TuningStatus {
  /// Sem escuta ativa ou sem entrada útil (silêncio / fora do afinador).
  noSignal,

  /// Escuta ativa, mas ainda sem pitch estável (gate, detector ou lock).
  noStablePitch,

  /// Plataforma não suportada (ex.: web).
  unsupported,

  /// Permissão de microfone negada.
  permissionDenied,

  /// Muito abaixo (< −25 cents).
  veryFlat,

  /// Abaixo (−25 a −8).
  flat,

  /// Levemente baixo (−8 a −3).
  slightFlat,

  /// Dentro da zona “afinado”.
  inTune,

  /// Levemente alto (3 a 8).
  slightSharp,

  /// Acima (8 a 25).
  sharp,

  /// Muito acima (> 25).
  verySharp,
}

extension TuningStatusLabels on TuningStatus {
  String get labelPt {
    switch (this) {
      case TuningStatus.noSignal:
        return 'Sem sinal';
      case TuningStatus.noStablePitch:
        return 'Sem nota detetada';
      case TuningStatus.unsupported:
        return 'Indisponível neste dispositivo';
      case TuningStatus.permissionDenied:
        return 'Microfone negado';
      case TuningStatus.veryFlat:
        return 'Muito baixa';
      case TuningStatus.flat:
        return 'Baixa';
      case TuningStatus.slightFlat:
        return 'Levemente baixa';
      case TuningStatus.inTune:
        return 'Afinada';
      case TuningStatus.slightSharp:
        return 'Levemente alta';
      case TuningStatus.sharp:
        return 'Alta';
      case TuningStatus.verySharp:
        return 'Muito alta';
    }
  }
}

/// Converte desvio em cents (nota já arredondada) para [TuningStatus].
TuningStatus tuningStatusForCents(double cents) {
  if (cents.isNaN) return TuningStatus.noSignal;
  if (cents < -25) return TuningStatus.veryFlat;
  if (cents < -8) return TuningStatus.flat;
  if (cents < -3) return TuningStatus.slightFlat;
  if (cents <= 3) return TuningStatus.inTune;
  if (cents <= 8) return TuningStatus.slightSharp;
  if (cents <= 25) return TuningStatus.sharp;
  return TuningStatus.verySharp;
}
