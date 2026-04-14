import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../services/metronome_settings.dart';
import '../audio/i_metronome_audio_service.dart';
import '../audio/metronome_click_kind.dart';
import '../engine/metronome_engine.dart';
import '../models/metronome_config.dart';
import '../models/metronome_runtime_state.dart';
import '../models/subdivision.dart';
import '../scheduler/metronome_scheduler.dart';
import '../services/study_timer_service.dart';
import '../services/transient_message_queue.dart';
import '../state/metronome_ui_state.dart';

/// Orquestra engine, scheduler, áudio e serviços auxiliares.
/// Comandos públicos estáveis para a UI; estado derivado em [uiState].
class MetronomeController extends ChangeNotifier {
  MetronomeController({
    required IMetronomeAudioService audio,
    required MetronomeSettings settings,
  })  : _audio = audio,
        _settings = settings,
        _config = MetronomeConfig.initialFromSettings(
          soundPresetIndex: settings.soundPresetIndex,
          flashOnBeat: settings.flashOnBeat,
          hapticPulse: settings.hapticPulse,
          studyDurationMinutes: settings.studyDurationMinutes,
        ) {
    _settings.addListener(_syncConfigFromSettings);
    _audio.setClickVolumeGain(_settings.clickVolume);
  }

  final IMetronomeAudioService _audio;
  final MetronomeSettings _settings;

  final MetronomeScheduler _scheduler = MetronomeScheduler();
  final StudyTimerService _study = StudyTimerService();
  final TransientMessageQueue _messages = TransientMessageQueue();

  MetronomeConfig _config;
  MetronomeRuntimeState _runtime = MetronomeRuntimeState.idle;

  Timer? _flashOffTimer;
  bool _disposed = false;

  MetronomeUiState get uiState => MetronomeUiState.fromParts(_config, _runtime);

  Future<void> ensureAudioReady() async {
    await _audio.init();
    if (_disposed) return;
    _runtime = _runtime.copyWith(audioReady: true);
    _safeNotify();
  }

  void drainTransientMessages(void Function(String message) emit) {
    _messages.drain(emit);
  }

  void _pushMessage(String message) => _messages.push(message);

  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  void _commitRuntime(MetronomeRuntimeState next) {
    if (_disposed) return;
    _runtime = next;
    notifyListeners();
  }

  void _commitConfig(MetronomeConfig next) {
    if (_disposed) return;
    _config = next;
    notifyListeners();
  }

  void _syncConfigFromSettings() {
    if (_disposed) return;
    _audio.setClickVolumeGain(_settings.clickVolume);
    _config = _config.copyWith(
      presetIndex: _settings.soundPresetIndex,
      flashEnabled: _settings.flashOnBeat,
      hapticEnabled: _settings.hapticPulse,
      studyDurationMinutes: _settings.studyDurationMinutes,
    );
    _safeNotify();
  }

  void togglePlaying() {
    if (_runtime.isPlaying) {
      _stopPlayback(clearStudyRemaining: true, studyCompleteSnack: false);
    } else {
      _startPlayback();
    }
  }

  void _startPlayback() {
    _scheduler.cancel();
    _study.cancel();
    _flashOffTimer?.cancel();
    _flashOffTimer = null;
    _commitRuntime(
      _runtime.copyWith(
        isPlaying: true,
        activeBeat: 0,
        activeSubdivision: 0,
        flashOn: false,
        clearStudyRemaining: true,
        currentEventIndex: 0,
      ),
    );
    _applyPulseAt(0);
    final periodMicros =
        MetronomeEngine.subdivisionPeriodMicrosFor(_config.subdivision, bpm: _config.bpm);
    _scheduler.arm(
      periodMicros: periodMicros,
      firstScheduledIndex: 1,
      onTick: _onScheduledTick,
    );
    _startStudyIfNeeded();
  }

  void _onScheduledTick(SchedulerTick tick) {
    if (_disposed || !_runtime.isPlaying) return;
    _applyPulseAt(tick.eventIndex);
  }

  void _stopPlayback({
    required bool clearStudyRemaining,
    required bool studyCompleteSnack,
  }) {
    _scheduler.cancel();
    _flashOffTimer?.cancel();
    _flashOffTimer = null;
    _study.cancel();
    _commitRuntime(
      _runtime.copyWith(
        isPlaying: false,
        activeBeat: 0,
        activeSubdivision: 0,
        flashOn: false,
        clearStudyRemaining: clearStudyRemaining,
        currentEventIndex: 0,
      ),
    );
    if (studyCompleteSnack) {
      _pushMessage('Tempo de estudo concluído');
      _safeNotify();
    }
  }

  void _restartFromDownbeat() {
    if (!_runtime.isPlaying) return;
    _scheduler.cancel();
    _commitRuntime(_runtime.copyWith(activeBeat: 0, activeSubdivision: 0, currentEventIndex: 0));
    _applyPulseAt(0);
    final periodMicros =
        MetronomeEngine.subdivisionPeriodMicrosFor(_config.subdivision, bpm: _config.bpm);
    _scheduler.arm(
      periodMicros: periodMicros,
      firstScheduledIndex: 1,
      onTick: _onScheduledTick,
    );
  }

  void _applyPulseAt(int globalPulseIndex) {
    if (!_runtime.isPlaying && globalPulseIndex > 0) return;
    final pulse = MetronomeEngine.pulseAt(
      globalPulseIndex: globalPulseIndex,
      subdivision: _config.subdivision,
      beatsPerBar: _config.beatsPerBar,
    );
    final nextRuntime = _runtime.copyWith(
      activeBeat: pulse.beatIndex,
      activeSubdivision: pulse.subIndex,
      currentEventIndex: globalPulseIndex,
    );
    if (nextRuntime != _runtime) {
      _commitRuntime(nextRuntime);
    }
    _emitPulseEffects(pulse);
  }

  void _emitPulseEffects(MetronomePulse pulse) {
    final accent = pulse.accentRequested(stressFirst: _config.stressFirst);
    final kind = pulse.isBeatStart
        ? (accent ? MetronomeClickKind.beatAccent : MetronomeClickKind.beat)
        : MetronomeClickKind.subdivision;

    scheduleMicrotask(() {
      if (_disposed || !_runtime.isPlaying) return;
      _audio.setPresetIndex(_config.presetIndex);
      _audio.playMetronomeClick(kind);
      if (_config.hapticEnabled) {
        if (accent) {
          unawaited(HapticFeedback.heavyImpact());
        } else {
          unawaited(HapticFeedback.lightImpact());
        }
      }
    });

    if (!_config.flashEnabled || !pulse.isBeatStart) return;
    _flashOffTimer?.cancel();
    _commitRuntime(_runtime.copyWith(flashOn: true));
    _flashOffTimer = Timer(const Duration(milliseconds: 85), () {
      _flashOffTimer = null;
      if (_disposed) return;
      _commitRuntime(_runtime.copyWith(flashOn: false));
    });
  }

  void _startStudyIfNeeded() {
    _study.cancel();
    final mins = _config.studyDurationMinutes;
    if (mins <= 0) {
      _commitRuntime(_runtime.copyWith(clearStudyRemaining: true));
      return;
    }
    final total = mins * 60;
    _commitRuntime(_runtime.copyWith(studyRemainingSeconds: total));
    _study.start(
      totalSeconds: total,
      shouldTick: () => !_disposed && _runtime.isPlaying,
      onTick: (remaining) {
        if (_disposed) return;
        _commitRuntime(_runtime.copyWith(studyRemainingSeconds: remaining));
      },
      onComplete: () {
        if (_disposed) return;
        _stopPlayback(clearStudyRemaining: true, studyCompleteSnack: true);
      },
    );
  }

  void setBpm(int value) {
    final b = value.clamp(MetronomeEngine.bpmMin, MetronomeEngine.bpmMax);
    if (value != b) {
      _pushMessage(
        value < MetronomeEngine.bpmMin
            ? 'Limite mínimo: ${MetronomeEngine.bpmMin} BPM'
            : 'Limite máximo: ${MetronomeEngine.bpmMax} BPM',
      );
    }
    if (b == _config.bpm) {
      if (_messages.isNotEmpty) _safeNotify();
      return;
    }
    _commitConfig(_config.copyWith(bpm: b));
    if (_runtime.isPlaying) _restartFromDownbeat();
  }

  void adjustBeats(int delta) {
    final next = (_config.beatsPerBar + delta).clamp(1, 12);
    if (next == _config.beatsPerBar) return;
    _config = _config.copyWith(beatsPerBar: next);
    _runtime = _runtime.copyWith(activeBeat: _runtime.activeBeat % next);
    if (_disposed) return;
    notifyListeners();
    if (_runtime.isPlaying) _restartFromDownbeat();
  }

  void setSubdivision(Subdivision s) {
    if (s == _config.subdivision) return;
    _commitConfig(_config.copyWith(subdivision: s));
    if (_runtime.isPlaying) _restartFromDownbeat();
  }

  void setStressFirst(bool v) {
    if (v == _config.stressFirst) return;
    _commitConfig(_config.copyWith(stressFirst: v));
  }

  void onTapTempo() {
    final now = DateTime.now();
    final last = _runtime.lastTapTimestamp;
    if (last != null) {
      final delta = now.difference(last).inMilliseconds;
      if (delta > 120 && delta < 2800) {
        final raw = (60000 / delta).round();
        final b = raw.clamp(MetronomeEngine.bpmMin, MetronomeEngine.bpmMax);
        if (raw != b) {
          _pushMessage(
            raw < MetronomeEngine.bpmMin
                ? 'Limite mínimo: ${MetronomeEngine.bpmMin} BPM'
                : 'Limite máximo: ${MetronomeEngine.bpmMax} BPM',
          );
        }
        if (b == _config.bpm) {
          if (_messages.isNotEmpty) _safeNotify();
          _commitRuntime(_runtime.copyWith(lastTapTimestamp: now));
          return;
        }
        _commitConfig(_config.copyWith(bpm: b));
        if (_runtime.isPlaying) _restartFromDownbeat();
      }
    }
    _commitRuntime(_runtime.copyWith(lastTapTimestamp: now));
  }

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_syncConfigFromSettings);
    _flashOffTimer?.cancel();
    _flashOffTimer = null;
    _scheduler.dispose();
    _study.dispose();
    super.dispose();
  }
}
