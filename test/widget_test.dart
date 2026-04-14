import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fermata/metronome/audio/i_metronome_audio_service.dart';
import 'package:fermata/metronome/audio/metronome_click_kind.dart';
import 'package:fermata/metronome/controller/metronome_controller.dart';
import 'package:fermata/services/metronome_settings.dart';
import 'package:fermata/shell/fermata_shell.dart';
import 'package:fermata/theme/fermata_theme.dart';
import 'package:fermata/tuner/controller/tuner_controller.dart';
import 'package:fermata/tuner/services/tuner_audio_input_service.dart';
import 'package:fermata/tuner/services/tuner_pitch_detection_service.dart';

class _TestAudio implements IMetronomeAudioService {
  @override
  Future<void> init() async {}

  @override
  void playMetronomeClick(MetronomeClickKind kind) {}

  @override
  void setPresetIndex(int index) {}

  @override
  void setClickVolumeGain(double gain) {}

  @override
  void dispose() {}
}

class _FakeTunerAudio implements TunerAudioInputService {
  @override
  Future<bool> hasPermission({bool request = true}) async => false;

  @override
  Future<Stream<Uint8List>?> startPcmStream({int sampleRate = 44100}) async => null;

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  testWidgets('Fermata shell shows tempo label (áudio fake — VM test)', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MetronomeSettings()),
          Provider<IMetronomeAudioService>(
            create: (_) => _TestAudio(),
            dispose: (_, s) => s.dispose(),
          ),
          ChangeNotifierProvider(
            create: (c) => MetronomeController(
              audio: c.read<IMetronomeAudioService>(),
              settings: c.read<MetronomeSettings>(),
            ),
            lazy: false,
          ),
          Provider<TunerPitchDetectionService>(
            create: (_) => TunerPitchDetectionService(),
          ),
          Provider<TunerAudioInputService>(
            create: (_) => _FakeTunerAudio(),
            dispose: (_, s) => s.dispose(),
          ),
          ChangeNotifierProvider(
            create: (c) => TunerController(
              audioInput: c.read<TunerAudioInputService>(),
              pitchDetection: c.read<TunerPitchDetectionService>(),
            ),
          ),
        ],
        child: MaterialApp(
          theme: buildFermataTheme(),
          home: const FermataShell(),
        ),
      ),
    );
    await tester.pump();
    // BrandedSplashGate: precache + minDisplay + cross-fade para o shell.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('TEMPO ATUAL'), findsOneWidget);
  });
}
