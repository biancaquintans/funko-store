/// Modelo de mensagem do chat (POO + Null Safety).
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  /// Mensagem de erro só para exibição (não vai para o histórico nem para a IA).
  final bool isError;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.isError = false,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: map['text']?.toString() ?? '',
      isUser: map['isUser'] == true,
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? ''),
    );
  }
}
