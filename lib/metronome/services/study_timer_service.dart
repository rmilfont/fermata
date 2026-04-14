import 'dart:async';

/// Contagem regressiva de estudo em segundos — desacoplada do [ChangeNotifier].
class StudyTimerService {
  Timer? _timer;

  void start({
    required int totalSeconds,
    required bool Function() shouldTick,
    required void Function(int remaining) onTick,
    required void Function() onComplete,
  }) {
    cancel();
    var remaining = totalSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!shouldTick()) return;
      remaining -= 1;
      if (remaining <= 0) {
        cancel();
        onComplete();
      } else {
        onTick(remaining);
      }
    });
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() => cancel();
}
