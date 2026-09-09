import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exceptions.dart';
import '../data/chat_model.dart';
import '../data/chat_repository.dart';

/// Состояние чата: сообщения + флаг отправки.
class ChatState {
  const ChatState({this.messages = const [], this.sending = false});

  final List<ChatMessageModel> messages;
  final bool sending;

  ChatState copyWith({List<ChatMessageModel>? messages, bool? sending}) {
    return ChatState(
      messages: messages ?? this.messages,
      sending: sending ?? this.sending,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  bool _historyLoaded = false;

  @override
  ChatState build() => const ChatState();

  /// Загружает историю один раз при открытии экрана.
  Future<void> loadHistory() async {
    if (_historyLoaded) return;
    _historyLoaded = true;
    try {
      final messages = await ref.read(chatRepositoryProvider).history();
      state = state.copyWith(messages: messages);
    } catch (_) {
      // История не критична — начинаем пустой диалог
      _historyLoaded = false;
    }
  }

  /// Отправляет вопрос и добавляет ответ ИИ.
  Future<void> send(String question, {int? childId}) async {
    if (state.sending || question.trim().isEmpty) return;

    final userMessage =
        ChatMessageModel(role: 'user', content: question.trim());
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      sending: true,
    );

    try {
      final answer = await ref
          .read(chatRepositoryProvider)
          .ask(question: question.trim(), childId: childId);

      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessageModel(
            role: 'assistant',
            content: answer.answer,
            sources: answer.sources,
            isRedFlag: answer.isRedFlag,
          ),
        ],
        sending: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessageModel(role: 'assistant', content: '⚠️ ${e.message}'),
        ],
        sending: false,
      );
    } catch (_) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          const ChatMessageModel(
            role: 'assistant',
            content: '⚠️ Не удалось получить ответ. Попробуйте ещё раз.',
          ),
        ],
        sending: false,
      );
    }
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, ChatState>(ChatNotifier.new);
