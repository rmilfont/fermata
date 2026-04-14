import 'dart:async';

import 'package:flutter/foundation.dart';

import '../config/tuner_engine_config.dart';
import '../config/tuner_stability_parameters.dart';
import '../models/tuner_pitch_math.dart';
import '../models/tuning_status.dart';
import '../processing/tuner_stability_processor.dart';
import '../services/tuner_audio_input_service.dart';
import '../services/tuner_pitch_detection_service.dart';
import '../state/tuner_ui_state.dart';

/// Orquestra captura + detecção; seguro após [dispose].
class TunerController extends ChangeNotifier {
  TunerController({
    required TunerAudioInputService audioInput,
    required TunerPitchDetectionService pitchDetection,
    TunerEngineConfig engineConfig = const TunerEngineConfig(),
    TunerStabilityPreset stabilityPreset = TunerStabilityPreset.balanced,
    TunerStabilityParameters? stabilityParameters,
  })  : _audio = audioInput,
        _pitch = pitchDetection,
        _engineConfig = engineConfig,
        _stability = TunerStabilityProcessor(
          parameters:
              stabilityParameters ?? TunerStabilityParameters.fromPreset(stabilityPreset),
        ),
        _ui = TunerUiState.initial(platformSupported: _computePlatformSupported()) {
    _sampleRate = TunerPitchDetectionService.sampleRate;
  }

  final TunerAudioInputService _audio;
  final TunerPitchDetectionService _pitch;
  final TunerEngineConfig _engineConfig;
  final TunerStabilityProcessor _stability;

  TunerUiState _ui;
  TunerUiState get uiState => _ui;

  StreamSubscription<Uint8List>? _pcmSub;
  final List<double> _buffer = <double>[];
  int _samplesSinceProcess = 0;
  late final int _sampleRate;

  bool _disposed = false;

  static bool _computePlatformSupported() {
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return true;
      default:
        return false;
    }
  }

  /// Chamado pela shell ao sair da aba Afinador: para microfone e cancela subscrição.
  void onTabDeactivated() {
    unawaited(stopListening());
  }

  Future<void> startListening() async {
    if (_disposed) return;
    if (!_ui.platformSupported) {
      _ui = TunerUiState.initial(platformSupported: false);
      _safeNotify();
      return;
    }

    await stopListening();
    if (_disposed) return;

    final granted = await _audio.hasPermission(request: true);
    if (_disposed) return;

    if (!granted) {
      _ui = TunerUiState(
        listening: false,
        platformSupported: true,
        permissionGranted: false,
        signalPhase: TunerSignalPhase.inactive,
        detectedFrequencyHz: null,
        targetMidiNote: null,
        noteNamePt: '—',
        octave: null,
        centsOffset: null,
        status: TuningStatus.permissionDenied,
        inputLevel: 0,
        errorMessage: 'Ative o microfone nas definições do sistema para usar o afinador.',
      );
      _safeNotify();
      return;
    }

    Stream<Uint8List>? stream;
    try {
      stream = await _audio.startPcmStream(sampleRate: _sampleRate);
    } catch (e) {
      _ui = TunerUiState(
        listening: false,
        platformSupported: true,
        permissionGranted: true,
        signalPhase: TunerSignalPhase.inactive,
        detectedFrequencyHz: null,
        targetMidiNote: null,
        noteNamePt: '—',
        octave: null,
        centsOffset: null,
        status: TuningStatus.noSignal,
        inputLevel: 0,
        errorMessage: 'Não foi possível abrir o microfone.',
      );
      _safeNotify();
      return;
    }

    if (_disposed) return;

    if (stream == null) {
      _ui = TunerUiState(
        listening: false,
        platformSupported: true,
        permissionGranted: false,
        signalPhase: TunerSignalPhase.inactive,
        detectedFrequencyHz: null,
        targetMidiNote: null,
        noteNamePt: '—',
        octave: null,
        centsOffset: null,
        status: TuningStatus.permissionDenied,
        inputLevel: 0,
        errorMessage: 'Microfone indisponível ou permissão negada.',
      );
      _safeNotify();
      return;
    }

    _buffer.clear();
    _samplesSinceProcess = 0;
    _stability.reset();

    _ui = TunerUiState(
      listening: true,
      platformSupported: true,
      permissionGranted: true,
      signalPhase: TunerSignalPhase.noReliablePitch,
      detectedFrequencyHz: null,
      targetMidiNote: null,
      noteNamePt: '—',
      octave: null,
      centsOffset: null,
      status: TuningStatus.noStablePitch,
      inputLevel: 0,
      errorMessage: null,
    );
    _safeNotify();

    _pcmSub = stream.listen(
      _onPcmChunk,
      onError: (_) {
        if (_disposed) return;
        _ui = TunerUiState(
          listening: false,
          platformSupported: _ui.platformSupported,
          permissionGranted: _ui.permissionGranted,
          signalPhase: TunerSignalPhase.inactive,
          detectedFrequencyHz: null,
          targetMidiNote: null,
          noteNamePt: '—',
          octave: null,
          centsOffset: null,
          status: TuningStatus.noSignal,
          inputLevel: 0,
          errorMessage: 'Erro no fluxo de áudio.',
        );
        unawaited(stopListening());
      },
    );
  }

  void _onPcmChunk(Uint8List bytes) {
    if (_disposed) return;
    final bd = ByteData.sublistView(bytes);
    final chunk = <double>[];
    for (var i = 0; i + 1 < bytes.length; i += 2) {
      final s = bd.getInt16(i, Endian.little);
      final f = s / 32768.0;
      _buffer.add(f);
      chunk.add(f);
    }

    final maxBuf = _engineConfig.maxBufferSamples;
    while (_buffer.length > maxBuf) {
      _buffer.removeRange(0, _buffer.length - maxBuf);
    }

    final chunkRms = _pitch.normalizedRms(chunk.isEmpty ? _buffer : chunk);

    _samplesSinceProcess += chunk.length;

    final w = _engineConfig.pitchWindowSamples;
    final hop = _engineConfig.processHopSamples;

    var ranPitch = false;
    while (_buffer.length >= w && _samplesSinceProcess >= hop) {
      ranPitch = true;
      _samplesSinceProcess -= hop;

      final window = _buffer.sublist(_buffer.length - w);
      final rmsForGate = _pitch.normalizedRms(window);
      final hzRaw = _pitch.estimatePitchHz(window);
      final hz = (hzRaw != null && !hzRaw.isNaN) ? hzRaw : null;

      final stable = _stability.process(rawHz: hz, rmsLevel: rmsForGate);

      if (stable == null) {
        _ui = TunerUiState(
          listening: true,
          platformSupported: true,
          permissionGranted: true,
          signalPhase: TunerSignalPhase.noReliablePitch,
          detectedFrequencyHz: null,
          targetMidiNote: null,
          noteNamePt: '—',
          octave: null,
          centsOffset: null,
          status: TuningStatus.noStablePitch,
          inputLevel: rmsForGate,
          errorMessage: null,
        );
      } else {
        final midi = stable.midiNote;
        final name = TunerPitchMath.pitchClassNamePt(midi);
        final oct = TunerPitchMath.octaveFromMidi(midi);

        _ui = TunerUiState(
          listening: true,
          platformSupported: true,
          permissionGranted: true,
          signalPhase: TunerSignalPhase.pitchValid,
          detectedFrequencyHz: stable.frequencyHz,
          targetMidiNote: midi,
          noteNamePt: name,
          octave: oct,
          centsOffset: stable.centsOffset,
          status: stable.tuningStatus,
          inputLevel: rmsForGate,
          errorMessage: null,
        );
      }
      _safeNotify();
    }

    if (ranPitch) return;

    if (_samplesSinceProcess < hop) {
      _ui = TunerUiState(
        listening: _ui.listening,
        platformSupported: _ui.platformSupported,
        permissionGranted: _ui.permissionGranted,
        signalPhase: _ui.signalPhase,
        detectedFrequencyHz: _ui.detectedFrequencyHz,
        targetMidiNote: _ui.targetMidiNote,
        noteNamePt: _ui.noteNamePt,
        octave: _ui.octave,
        centsOffset: _ui.centsOffset,
        status: _ui.status,
        inputLevel: chunkRms,
        errorMessage: _ui.errorMessage,
      );
      _safeNotify();
      return;
    }

    final partialRms =
        _buffer.isEmpty ? 0.0 : _pitch.normalizedRms(_buffer);
    _ui = TunerUiState(
      listening: _ui.listening,
      platformSupported: _ui.platformSupported,
      permissionGranted: _ui.permissionGranted,
      signalPhase: _ui.signalPhase,
      detectedFrequencyHz: _ui.detectedFrequencyHz,
      targetMidiNote: _ui.targetMidiNote,
      noteNamePt: _ui.noteNamePt,
      octave: _ui.octave,
      centsOffset: _ui.centsOffset,
      status: _ui.status,
      inputLevel: partialRms,
      errorMessage: _ui.errorMessage,
    );
    _safeNotify();
  }

  Future<void> stopListening() async {
    await _pcmSub?.cancel();
    _pcmSub = null;
    _buffer.clear();
    _samplesSinceProcess = 0;
    _stability.reset();
    await _audio.stop();

    if (_disposed) return;

    final platform = _ui.platformSupported;
    final perm = _ui.permissionGranted;
    final denied = _ui.status == TuningStatus.permissionDenied;

    _ui = TunerUiState(
      listening: false,
      platformSupported: platform,
      permissionGranted: perm,
      signalPhase: TunerSignalPhase.inactive,
      detectedFrequencyHz: null,
      targetMidiNote: null,
      noteNamePt: '—',
      octave: null,
      centsOffset: null,
      status: !platform
          ? TuningStatus.unsupported
          : denied
              ? TuningStatus.permissionDenied
              : TuningStatus.noSignal,
      inputLevel: 0,
      errorMessage: denied ? _ui.errorMessage : null,
    );
    _safeNotify();
  }

  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_pcmSub?.cancel());
    _pcmSub = null;
    unawaited(_audio.stop());
    super.dispose();
  }
}
