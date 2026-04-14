import 'package:flutter/material.dart';

/// Configuração da splash de marca (Flutter + alinhamento com recursos nativos).
///
/// **Sincronizar** [backgroundColor] com `splash_background` em
/// `android/app/src/main/res/values/colors.xml` e a cor de fundo do
/// `LaunchScreen.storyboard` (iOS) para transição sem flash.
///
/// **Android 12+:** o splash *do sistema* só suporta fundo sólido + ícone
/// mascarado em círculo; o PNG retangular proporcional é mostrado aqui
/// no primeiro frame Flutter ([BrandedSplashGate]).
abstract final class FermataSplash {
  static const Color backgroundColor = Color(0xFFFFFFFF);

  static const String assetPath = 'assets/logo-fermata-png.png';

  /// Largura máxima do logo em relação à largura útil da tela.
  static const double maxWidthFraction = 0.78;

  /// Tempo mínimo com o logo visível após o asset estar pronto (evita “piscar”).
  static const Duration minDisplay = Duration(milliseconds: 220);

  static const Duration crossFadeDuration = Duration(milliseconds: 200);
}
