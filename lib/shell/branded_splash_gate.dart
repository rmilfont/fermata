import 'package:flutter/material.dart';

import '../theme/fermata_splash.dart';

/// Primeira experiência Flutter após a splash nativa: **mesmo fundo** + PNG
/// centralizado com [BoxFit.contain] (sem distorção, sem crop forçado).
///
/// Depois faz *cross-fade* para [child] (app principal).
class BrandedSplashGate extends StatefulWidget {
  const BrandedSplashGate({required this.child, super.key});

  final Widget child;

  @override
  State<BrandedSplashGate> createState() => _BrandedSplashGateState();
}

class _BrandedSplashGateState extends State<BrandedSplashGate> {
  var _readyToLeave = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareAndScheduleExit());
  }

  Future<void> _prepareAndScheduleExit() async {
    if (!mounted) return;
    final sw = Stopwatch()..start();
    try {
      await precacheImage(AssetImage(FermataSplash.assetPath), context);
    } catch (_) {
      // Asset em falta: segue para o app.
    }
    if (!mounted) return;
    final elapsed = sw.elapsed;
    final wait = FermataSplash.minDisplay - elapsed;
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    if (!mounted) return;
    setState(() => _readyToLeave = true);
  }

  @override
  Widget build(BuildContext context) {
    final splash = ColoredBox(
      color: FermataSplash.backgroundColor,
      child: Center(
        child: FractionallySizedBox(
          widthFactor: FermataSplash.maxWidthFraction,
          child: Image.asset(
            FermataSplash.assetPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );

    return AnimatedSwitcher(
      duration: FermataSplash.crossFadeDuration,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: _readyToLeave
          ? KeyedSubtree(
              key: const ValueKey<String>('app'),
              child: widget.child,
            )
          : KeyedSubtree(
              key: const ValueKey<String>('splash'),
              child: splash,
            ),
    );
  }
}
