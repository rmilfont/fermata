import 'metronome_click_kind.dart';

/// Contrato de áudio: sem UI, sem lógica de compasso.
///
/// [playMetronomeClick] não usa `await` no caminho do caller — implementações
/// enfileiram playback de forma assíncrona.
abstract class IMetronomeAudioService {
  Future<void> init();

  void setPresetIndex(int index);

  /// Fator 0–1 aplicado a todos os ganhos do perfil (batida, acento, subdivisão).
  void setClickVolumeGain(double gain);

  void playMetronomeClick(MetronomeClickKind kind);

  void dispose();
}
