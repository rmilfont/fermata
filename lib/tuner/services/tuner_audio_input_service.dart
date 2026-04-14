import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

/// Contrato: microfone + stream PCM16 para o [TunerController].
abstract class TunerAudioInputService {
  Future<bool> hasPermission({bool request});

  /// Inicia stream mono PCM16 little-endian ao [sampleRate] Hz.
  /// Retorna null se permissão negada ou encoder não suportado.
  Future<Stream<Uint8List>?> startPcmStream({int sampleRate = 44100});

  /// Para captura e liberta recursos de gravação.
  Future<void> stop();

  Future<void> dispose();
}

/// Implementação com pacote `record`.
class RecordTunerAudioInputService implements TunerAudioInputService {
  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _subscription;

  @override
  Future<bool> hasPermission({bool request = true}) async {
    if (!_platformOk) return false;
    _recorder ??= AudioRecorder();
    return _recorder!.hasPermission(request: request);
  }

  @override
  Future<Stream<Uint8List>?> startPcmStream({int sampleRate = 44100}) async {
    if (!_platformOk) return null;
    await stop();
    _recorder = AudioRecorder();
    final ok = await _recorder!.hasPermission(request: true);
    if (!ok) return null;

    final encOk = await _recorder!.isEncoderSupported(AudioEncoder.pcm16bits);
    if (!encOk) return null;

    final stream = await _recorder!.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
        autoGain: false,
        echoCancel: false,
        noiseSuppress: false,
      ),
    );
    return stream;
  }

  @override
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    final r = _recorder;
    if (r != null) {
      try {
        if (await r.isRecording()) {
          await r.stop();
        }
      } catch (_) {}
      try {
        await r.dispose();
      } catch (_) {}
      _recorder = null;
    }
  }

  @override
  Future<void> dispose() => stop();

  bool get _platformOk {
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
}
