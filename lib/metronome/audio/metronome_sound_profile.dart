import 'package:flutter/foundation.dart';

/// Ganhos (e *speed* fallback) por tipo de clique num preset.
///
/// Quando houver WAV dedicado para acento, [accentVolume]/[accentSpeed] podem
/// convergir para o mesmo valor que [beatVolume] / 1.0.
@immutable
class MetronomeSoundProfile {
  const MetronomeSoundProfile({
    required this.beatVolume,
    required this.accentVolume,
    required this.accentSpeed,
    required this.subdivisionVolume,
  });

  final double beatVolume;
  final double accentVolume;
  /// >1.0 enfatiza acento no mesmo sample até haver asset dedicado.
  final double accentSpeed;
  final double subdivisionVolume;

  /// Perfis por preset de som (alinhados à ordem em [FlutterSoloudAudioService]).
  static const List<MetronomeSoundProfile> presets = [
    MetronomeSoundProfile(
      beatVolume: 0.30,
      accentVolume: 0.58,
      accentSpeed: 1.12,
      subdivisionVolume: 0.18,
    ),
    MetronomeSoundProfile(
      beatVolume: 0.32,
      accentVolume: 0.60,
      accentSpeed: 1.10,
      subdivisionVolume: 0.19,
    ),
    MetronomeSoundProfile(
      beatVolume: 0.28,
      accentVolume: 0.55,
      accentSpeed: 1.15,
      subdivisionVolume: 0.17,
    ),
    MetronomeSoundProfile(
      beatVolume: 0.34,
      accentVolume: 0.56,
      accentSpeed: 1.08,
      subdivisionVolume: 0.20,
    ),
  ];

  static MetronomeSoundProfile forPresetIndex(int index) {
    if (index < 0 || index >= presets.length) return presets[0];
    return presets[index];
  }
}
