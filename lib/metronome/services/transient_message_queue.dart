import 'dart:collection';

/// Fila de mensagens para SnackBar / toast — sem acoplamento à UI.
class TransientMessageQueue {
  final ListQueue<String> _messages = ListQueue<String>();

  bool get isNotEmpty => _messages.isNotEmpty;

  void push(String message) => _messages.addLast(message);

  void drain(void Function(String message) emit) {
    while (_messages.isNotEmpty) {
      emit(_messages.removeFirst());
    }
  }
}
