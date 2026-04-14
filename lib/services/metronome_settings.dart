import 'package:flutter/foundation.dart';

/// Estado compartilhado (som, flash, háptico, estudo) com a UI do metrônomo.
class MetronomeSettings extends ChangeNotifier {
  int _soundPresetIndex = 0;
  /// Multiplicador global (0–1) sobre os ganhos do perfil de som no áudio.
  double _clickVolume = 1;
  bool _flashOnBeat = false;
  bool _hapticPulse = false;
  /// Minutos de estudo antes de parar o metrônomo; 0 = desligado.
  int _studyDurationMinutes = 0;

  int get soundPresetIndex => _soundPresetIndex;
  /// 0 = silêncio nos cliques; 1 = níveis base do perfil.
  double get clickVolume => _clickVolume;
  bool get flashOnBeat => _flashOnBeat;
  bool get hapticPulse => _hapticPulse;
  int get studyDurationMinutes => _studyDurationMinutes;

  set soundPresetIndex(int v) {
    final n = v.clamp(0, 3);
    if (n == _soundPresetIndex) return;
    _soundPresetIndex = n;
    notifyListeners();
  }

  set clickVolume(double v) {
    final n = v.clamp(0.0, 1.0);
    if (n == _clickVolume) return;
    _clickVolume = n;
    notifyListeners();
  }

  set flashOnBeat(bool v) {
    if (v == _flashOnBeat) return;
    _flashOnBeat = v;
    notifyListeners();
  }

  set hapticPulse(bool v) {
    if (v == _hapticPulse) return;
    _hapticPulse = v;
    notifyListeners();
  }

  set studyDurationMinutes(int v) {
    final n = v.clamp(0, 120);
    if (n == _studyDurationMinutes) return;
    _studyDurationMinutes = n;
    notifyListeners();
  }
}
