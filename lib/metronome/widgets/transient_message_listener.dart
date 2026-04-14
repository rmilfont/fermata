import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controller/metronome_controller.dart';

/// Escuta [MetronomeController] e drena mensagens transitórias **após** o frame
/// (evita SnackBar durante rebuild / rotas).
class TransientMessageListener extends StatefulWidget {
  const TransientMessageListener({required this.child, super.key});

  final Widget child;

  @override
  State<TransientMessageListener> createState() => _TransientMessageListenerState();
}

class _TransientMessageListenerState extends State<TransientMessageListener> {
  MetronomeController? _controller;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = context.read<MetronomeController>();
    if (!identical(_controller, c)) {
      _controller?.removeListener(_onController);
      _controller = c;
      _controller!.addListener(_onController);
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onController);
    super.dispose();
  }

  void _onController() {
    if (!mounted || _scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      final c = context.read<MetronomeController>();
      if (messenger == null) return;
      c.drainTransientMessages((message) {
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text(message),
            duration: Duration(
              milliseconds: message.contains('estudo') ? 3000 : 1500,
            ),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          ),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
