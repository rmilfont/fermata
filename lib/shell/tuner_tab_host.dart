import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../tuner/controller/tuner_controller.dart';
import '../tuner/screens/tuner_screen.dart';

/// Garante que o microfone é libertado ao sair da aba Afinador.
///
/// A shell define [active] conforme o índice do [NavigationBar].
class TunerTabHost extends StatefulWidget {
  const TunerTabHost({super.key, required this.active});

  final bool active;

  @override
  State<TunerTabHost> createState() => _TunerTabHostState();
}

class _TunerTabHostState extends State<TunerTabHost> {
  @override
  void didUpdateWidget(covariant TunerTabHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<TunerController>().onTabDeactivated();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return const TunerScreen();
  }
}
