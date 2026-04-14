import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'metronome/audio/flutter_soloud_audio_service.dart';
import 'metronome/audio/i_metronome_audio_service.dart';
import 'metronome/controller/metronome_controller.dart';
import 'services/metronome_settings.dart';
import 'tuner/config/tuner_config.dart';
import 'tuner/controller/tuner_controller.dart';
import 'tuner/services/tuner_audio_input_service.dart';
import 'tuner/services/tuner_pitch_detection_service.dart';
import 'shell/branded_splash_gate.dart';
import 'shell/fermata_shell.dart';
import 'theme/fermata_theme.dart';

class FermataApp extends StatelessWidget {
  const FermataApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Ordem estável: o MultiProvider dispõe em ordem inversa — o controller
    // some primeiro (para o scheduler e notify pararem), depois o áudio.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MetronomeSettings()),
        Provider<IMetronomeAudioService>(
          create: (_) => FlutterSoloudAudioService(),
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
          create: (_) => RecordTunerAudioInputService(),
          dispose: (_, s) => s.dispose(),
        ),
        ChangeNotifierProvider(
          create: (c) => TunerController(
            audioInput: c.read<TunerAudioInputService>(),
            pitchDetection: c.read<TunerPitchDetectionService>(),
            engineConfig: const TunerEngineConfig(),
            stabilityPreset: TunerStabilityPreset.balanced,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Fermata',
        debugShowCheckedModeBanner: false,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: buildFermataTheme(),
        builder: (context, child) {
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarIconBrightness: Brightness.dark,
              systemNavigationBarContrastEnforced: false,
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const BrandedSplashGate(child: FermataShell()),
      ),
    );
  }
}
