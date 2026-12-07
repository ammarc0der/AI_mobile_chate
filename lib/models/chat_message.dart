import 'chat_reply.dart';

enum MessageKind { user, bot, error }

class ChatMessage {
  final MessageKind kind;
  final String text;
  final String? fullText;
  final String? note;
  final List<String> suggestions;
  final String suggestionsLabel;
  final bool warning;
  final DateTime time = DateTime.now();
  bool expanded = false;

  ChatMessage({
    required this.kind,
    required this.text,
    this.fullText,
    this.note,
    this.suggestions = const [],
    this.suggestionsLabel = 'Did you mean:',
    this.warning = false,
  });

  factory ChatMessage.user(String text) =>
      ChatMessage(kind: MessageKind.user, text: text);

  factory ChatMessage.bot(
    String text, {
    List<String> suggestions = const [],
    String suggestionsLabel = 'Try asking:',
  }) => ChatMessage(
    kind: MessageKind.bot,
    text: text,
    suggestions: suggestions,
    suggestionsLabel: suggestionsLabel,
  );

  factory ChatMessage.error(String text) =>
      ChatMessage(kind: MessageKind.error, text: text);

  factory ChatMessage.fromReply(ChatReply reply) {
    return ChatMessage(
      kind: MessageKind.bot,
      text: reply.reply,
      fullText: reply.truncated ? reply.fullReply : null,
      note: reply.note,
      suggestions: reply.suggestions,
      // ردود الطوارئ والجرعات بتظهر بلون تحذيري
      warning: reply.intent == 'emergency' || reply.intent == 'medical_advice',
    );
  }
}
