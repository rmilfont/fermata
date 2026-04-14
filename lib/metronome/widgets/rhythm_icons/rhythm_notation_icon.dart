import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../models/subdivision.dart';

/// Ícone de notação musical (SVG) para cada [Subdivision].
///
/// Usa [ColorFilter] para respeitar [color] do tema; estado “selecionado” é só
/// uma cor diferente passada pelo pai.
class RhythmNotationIcon extends StatelessWidget {
  const RhythmNotationIcon({
    required this.subdivision,
    required this.size,
    required this.color,
    this.selected = false,
    super.key,
  });

  final Subdivision subdivision;
  final double size;
  final Color color;

  /// Reservado para semântica / contraste futuro; hoje a cor vem já ajustada do pai.
  final bool selected;

  static const List<String> assetPaths = <String>[
    'assets/icons/rhythm_quarter.svg',
    'assets/icons/rhythm_eighth.svg',
    'assets/icons/rhythm_triplet.svg',
    'assets/icons/rhythm_sixteenth.svg',
  ];

  static String assetPathFor(Subdivision s) {
    switch (s) {
      case Subdivision.quarter:
        return 'assets/icons/rhythm_quarter.svg';
      case Subdivision.eighths:
        return 'assets/icons/rhythm_eighth.svg';
      case Subdivision.triplets:
        return 'assets/icons/rhythm_triplet.svg';
      case Subdivision.sixteenths:
        return 'assets/icons/rhythm_sixteenth.svg';
    }
  }

  /// Pré-decodifica os SVG no cache interno do flutter_svg (decode em isolate).
  static Future<void> precacheAll(BuildContext context) async {
    for (final path in assetPaths) {
      if (!context.mounted) return;
      await SvgAssetLoader(path).loadBytes(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = assetPathFor(subdivision);
    return Semantics(
      label: subdivision.label,
      child: SizedBox(
        width: size,
        height: size,
        child: SvgPicture.asset(
          path,
          width: size,
          height: size,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          allowDrawingOutsideViewBox: true,
        ),
      ),
    );
  }
}
