import 'dart:async';
import 'dart:math' as math;

/// Um disparo agendado: índice absoluto na grade e tempos planejado vs real.
///
/// Extensível para *swing*: no futuro [targetTimeMicros] pode incorporar
/// deslocamento ímpar/par sem mudar o significado de [eventIndex].
class SchedulerTick {
  const SchedulerTick({
    required this.eventIndex,
    required this.targetTimeMicros,
    required this.firedAtMicros,
  });

  /// Índice global do evento na grade (0 = primeiro downbeat manual fora do loop).
  final int eventIndex;
  /// Instante planejado desde o epoch do [Stopwatch] (µs).
  final int targetTimeMicros;
  final int firedAtMicros;
}

/// Agenda eventos em instantes absolutos `eventIndex * periodMicros` num [Stopwatch].
///
/// Política de atraso (trade-off latência vs fidelidade rítmica):
/// - Atraso pequeno (≤ um quarto de período): dispara o callback — “tocar atrasado”.
/// - Atraso grande (> 2 períodos): **não** dispara; realinha o índice para o próximo
///   evento coerente com o relógio (evita fila de microtasks atrasadas).
/// - Entre os dois: ainda dispara (uma tolerância única).
///
/// Sem Flutter/UI/áudio — apenas tempo.
class MetronomeScheduler {
  MetronomeScheduler();

  Timer? _timer;
  final Stopwatch _clock = Stopwatch();
  int _periodMicros = 500000;
  int _nextEventIndex = 1;
  bool _running = false;

  int get nextScheduledIndex => _nextEventIndex;

  /// Epoch: relógio reposto em [arm]; evento [k] deve ocorrer em [k * periodMicros] µs.
  void arm({
    required int periodMicros,
    int firstScheduledIndex = 1,
    required void Function(SchedulerTick tick) onTick,
  }) {
    cancel();
    _periodMicros = math.max(1, periodMicros);
    _nextEventIndex = firstScheduledIndex;
    _running = true;
    _clock
      ..reset()
      ..start();
    _scheduleNextEvent(onTick);
  }

  int _targetMicrosFor(int eventIndex) => eventIndex * _periodMicros;

  /// Limite “grande” atraso: pula / realinha sem callback (pequeno atraso: ainda dispara em [_fire]).
  int get _largeLateThreshold => _periodMicros * 2;

  void _scheduleNextEvent(void Function(SchedulerTick tick) onTick) {
    if (!_running) return;

    final now = _clock.elapsedMicroseconds;
    var index = _nextEventIndex;
    var target = _targetMicrosFor(index);
    var delay = target - now;

    // Muito atrasados: saltar índices até um target futuro coerente.
    if (delay < -_largeLateThreshold) {
      index = math.max(index, (now + _periodMicros - 1) ~/ _periodMicros);
      target = _targetMicrosFor(index);
      delay = target - now;
    }

    // Atraso moderado ou realinhamento ainda no passado: dispara no próximo tick.
    if (delay < 0) delay = 0;

    _timer?.cancel();
    _timer = Timer(Duration(microseconds: delay), () => _fire(index, onTick));
  }

  void _fire(int eventIndex, void Function(SchedulerTick tick) onTick) {
    if (!_running) return;

    final now = _clock.elapsedMicroseconds;
    final target = _targetMicrosFor(eventIndex);
    final late = now - target;

    if (late > _largeLateThreshold && eventIndex > 0) {
      // Perdemos a janela: não gera áudio/UI para este índice; realinha.
      _nextEventIndex = math.max(eventIndex + 1, (now + _periodMicros - 1) ~/ _periodMicros);
      _scheduleNextEvent(onTick);
      return;
    }

    // Atraso aceitável (incl. pequeno) ou no prazo: entrega o tick.
    onTick(SchedulerTick(
      eventIndex: eventIndex,
      targetTimeMicros: target,
      firedAtMicros: now,
    ));

    _nextEventIndex = eventIndex + 1;
    _scheduleNextEvent(onTick);
  }

  void cancel() {
    _running = false;
    _timer?.cancel();
    _timer = null;
    _clock.stop();
  }

  void dispose() => cancel();
}
