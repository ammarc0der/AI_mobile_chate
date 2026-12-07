class ChatReply {
  final String reply;
  final String? fullReply;
  final String? note;
  final String? matchedQuestion;
  final bool understood;
  final String? intent;
  final double confidence;
  final List<String> suggestions;
  final bool truncated;
  final String language;
  final String disclaimer;

  const ChatReply({
    required this.reply,
    required this.understood,
    required this.language,
    required this.disclaimer,
    this.fullReply,
    this.note,
    this.matchedQuestion,
    this.intent,
    this.confidence = 0,
    this.suggestions = const [],
    this.truncated = false,
  });

  factory ChatReply.fromJson(Map<String, dynamic> json) {
    final answer = (json['answer'] ?? json['reply'] ?? '').toString();
    final fallback = answer.startsWith('مش لاقي إجابة معتمدة مناسبة');

    return ChatReply(
      reply: answer,
      fullReply: (json['full_reply'] ?? answer).toString(),
      note: (json['source'] ?? json['note'])?.toString(),
      matchedQuestion: json['matched_question']?.toString(),
      understood: json['understood'] as bool? ?? !fallback,
      intent: (json['intent'] ?? json['topic'])?.toString(),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      suggestions: ((json['suggestions'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      truncated: json['truncated'] as bool? ?? false,
      language: json['language']?.toString() ?? 'ar',
      disclaimer:
          json['disclaimer']?.toString() ??
          'معلومات عامة لا تغني عن استشارة مختص.',
    );
  }
}
