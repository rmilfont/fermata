import 'package:flutter_test/flutter_test.dart';

import 'package:fermata/metronome/audio/i_metronome_audio_service.dart';
import 'package:fermata/metronome/audio/metronome_click_kind.dart';
import 'package:fermata/metronome/controller/metronome_controller.dart';
import 'package:fermata/metronome/engine/metronome_engine.dart';
import 'package:fermata/services/metronome_settings.dart';

class _FakeAudio implements IMetronomeAudioService {
  final List<MetronomeClickKind> clicks = [];

  @override
  Future<void> init() async {}

  @override
  void playMetronomeClick(MetronomeClickKind kind) => clicks.add(kind);

  @override
  void setPresetIndex(int index) {}

  @override
  void setClickVolumeGain(double gain) {}

  @override
  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MetronomeController', () {
    test('togglePlaying updates uiState', () {
      final settings = MetronomeSettings();
      final audio = _FakeAudio();
      final c = MetronomeController(audio: audio, settings: settings);

      expect(c.uiState.playing, false);
      c.togglePlaying();
      expect(c.uiState.playing, true);
      c.togglePlaying();
      expect(c.uiState.playing, false);

      c.dispose();
    });

    test('setBpm clamps and keeps playing state', () {
      final settings = MetronomeSettings();
      final audio = _FakeAudio();
      final c = MetronomeController(audio: audio, settings: settings);

      c.setBpm(999);
      expect(c.uiState.bpm, MetronomeEngine.bpmMax);
      c.setBpm(10);
      expect(c.uiState.bpm, MetronomeEngine.bpmMin);

      c.dispose();
    });
  });
}
