/// Figura de subdivisão dentro de cada **tempo** do compasso.
///
/// O BPM do app é sempre o pulso do **tempo**; [ticksPerBeat] define quantos
/// eventos de grade cabem em cada tempo (ex.: 2 = colcheias em 4/4).
/// Extensível para polirritmia futura via ticks por voz separados.
enum Subdivision {
  quarter('Semínima'),
  eighths('Colcheia'),
  triplets('Tercina'),
  sixteenths('Semicolcheia');

  const Subdivision(this.label);
  final String label;

  /// Eventos por tempo (subdivisões + o ataque do próprio tempo).
  int get ticksPerBeat {
    switch (this) {
      case Subdivision.quarter:
        return 1;
      case Subdivision.eighths:
        return 2;
      case Subdivision.triplets:
        return 3;
      case Subdivision.sixteenths:
        return 4;
    }
  }
}

/// Faixas de BPM conforme tabela do projeto (nomes tradicionais de andamento).
String tempoMarkingForBpm(int bpm) {
  if (bpm <= 20) return 'Larghissimo';
  if (bpm <= 40) return 'Grave';
  if (bpm <= 45) return 'Lento';
  if (bpm <= 50) return 'Largo';
  if (bpm <= 60) return 'Adagio';
  if (bpm <= 70) return 'Adagietto';
  if (bpm <= 85) return 'Andante';
  if (bpm <= 97) return 'Moderato';
  if (bpm <= 109) return 'Allegretto';
  if (bpm <= 132) return 'Allegro';
  if (bpm <= 140) return 'Vivace';
  if (bpm <= 177) return 'Presto';
  if (bpm <= 240) return 'Prestissimo';
  return 'Prestissimo';
}
