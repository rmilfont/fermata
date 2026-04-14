import 'package:flutter/material.dart';

import '../theme/fermata_colors.dart';

/// Cabeçalho com logo. [leading]/[trailing] ocupam 48 px só quando informados
/// (principal: logo à esquerda; ajustes: voltar desloca a logo).
class FermataTopBar extends StatelessWidget {
  const FermataTopBar({
    super.key,
    this.leading,
    this.trailing,
  });

  final Widget? leading;
  final Widget? trailing;

  static const String _logoAsset = 'assets/logo-fermata-png.png';

  @override
  Widget build(BuildContext context) {
    final hasLeading = leading != null;
    final hasTrailing = trailing != null;

    return Material(
      color: FermataColors.surface,
      child: SafeArea(
        bottom: false,
        minimum: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            hasLeading ? 8 : 16,
            10,
            hasTrailing ? 8 : 16,
            14,
          ),
          child: SizedBox(
            height: 44,
            width: double.infinity,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (hasLeading)
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(child: leading!),
                  ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Image.asset(
                      _logoAsset,
                      height: 40,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      filterQuality: FilterQuality.high,
                      semanticLabel: 'Fermata',
                      errorBuilder: (_, __, ___) => const SizedBox(height: 40),
                    ),
                  ),
                ),
                if (hasTrailing)
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(child: trailing!),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
