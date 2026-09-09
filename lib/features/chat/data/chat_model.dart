/// Сообщение чата (из истории бэкенда или локальное).
class ChatMessageModel {
  const ChatMessageModel({
    this.id,
    required this.role,
    required this.content,
    this.childId,
    this.createdAt,
    this.sources = const [],
    this.isRedFlag = false,
  });

  final int? id;
  final String role; // 'user' | 'assistant'
  final String content;
  final int? childId;
  final DateTime? createdAt;
  final List<String> sources;
  final bool isRedFlag;

  bool get isUser => role == 'user';

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as int?,
      role: json['role'] as String,
      content: json['content'] as String,
      childId: json['child_id'] as int?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );
  }
}

/// Ответ бэкенда на вопрос (AIChatResponse).
class AIAnswer {
  const AIAnswer({
    required this.answer,
    this.sources = const [],
    this.isRedFlag = false,
  });

  final String answer;
  final List<String> sources;
  final bool isRedFlag;

  factory AIAnswer.fromJson(Map<String, dynamic> json) {
    return AIAnswer(
      answer: json['answer'] as String,
      sources: (json['sources'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      isRedFlag: json['is_red_flag'] as bool? ?? false,
    );
  }
}
