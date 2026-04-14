import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart';

import 'i_metronome_audio_service.dart';
import 'metronome_click_kind.dart';
import 'metronome_sound_profile.dart';

/// SoLoud: um [AudioSource] em RAM por preset. Cada disparo = nova *voice*.
///
/// Acento: até existirem samples dedicados por [MetronomeClickKind], usa-se o
/// mesmo WAV com [MetronomeSoundProfile] (volume + speed) por kind.
class FlutterSoloudAudioService implements IMetronomeAudioService {
  FlutterSoloudAudioService();

  final SoLoud _soloud = SoLoud.instance;

  static const List<String> _presetAssetPaths = <String>[
    'assets/sounds/click_classic.wav',
    'assets/sounds/click_wood.wav',
    'assets/sounds/click_electronic.wav',
    'assets/sounds/click_vocal.wav',
  ];

  final List<AudioSource?> _sources = List<AudioSource?>.filled(_presetAssetPaths.length, null);

  bool _initialized = false;
  bool _disposed = false;
  Future<void>? _initFuture;
  int _presetIndex = 0;
  double _clickVolumeGain = 1;

  @override
  Future<void> init() {
    if (_disposed) return Future<void>.value();
    _initFuture ??= _bootstrap();
    return _initFuture!;
  }

  Future<void> _bootstrap() async {
    if (_disposed || _initialized) return;
    await _soloud.init(
      sampleRate: 44100,
      bufferSize: 1024,
    );
    _soloud.setMaxActiveVoiceCount(64);

    for (var i = 0; i < _presetAssetPaths.length; i++) {
      if (_disposed) return;
      _sources[i] = await _soloud.loadAsset(
        _presetAssetPaths[i],
        mode: LoadMode.memory,
      );
    }
    if (_disposed) return;
    _initialized = true;
  }

  @override
  void setPresetIndex(int index) {
    if (index < 0 || index >= _sources.length) return;
    _presetIndex = index;
  }

  @override
  void setClickVolumeGain(double gain) {
    _clickVolumeGain = gain.clamp(0.0, 1.0);
  }

  @override
  void playMetronomeClick(MetronomeClickKind kind) {
    if (_disposed) return;
    if (!_initialized) {
      unawaited(init().then((_) {
        if (!_disposed) playMetronomeClick(kind);
      }));
      return;
    }
    final source = _sources[_presetIndex];
    if (source == null) return;

    final profile = MetronomeSoundProfile.forPresetIndex(_presetIndex);
    final (baseVolume, speed) = switch (kind) {
      MetronomeClickKind.beat => (profile.beatVolume, 1.0),
      MetronomeClickKind.beatAccent => (profile.accentVolume, profile.accentSpeed),
      MetronomeClickKind.subdivision => (profile.subdivisionVolume, 1.0),
    };
    final volume = (baseVolume * _clickVolumeGain).clamp(0.0, 1.0);
    unawaited(_play(source, volume, speed));
  }

  Future<void> _play(AudioSource source, double volume, double speed) async {
    if (_disposed) return;
    try {
      final handle = await _soloud.play(source, volume: volume);
      if (_disposed) return;
      if (!handle.isError && speed != 1.0) {
        _soloud.setRelativePlaySpeed(handle, speed);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    if (_initialized) {
      _soloud.deinit();
    }
    _initialized = false;
    _initFuture = null;
    for (var i = 0; i < _sources.length; i++) {
      _sources[i] = null;
    }
  }
}
