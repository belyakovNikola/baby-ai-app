import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'chat_model.dart';

/// Общение с AI-консультантом через бэкенд.
class ChatRepository {
  ChatRepository(this._api);

  final ApiClient _api;

  Future<AIAnswer> ask({required String question, int? childId}) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/ai/ask',
      data: {'question': question, 'child_id': childId},
    );
    return AIAnswer.fromJson(response.data!);
  }

  Future<List<ChatMessageModel>> history({int limit = 50}) async {
    final response = await _api.get<List<dynamic>>(
      '/ai/history',
      query: {'limit': limit},
    );
    return (response.data ?? [])
        .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(apiClientProvider));
});
