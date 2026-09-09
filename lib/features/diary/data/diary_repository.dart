import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'diary_model.dart';

/// Работа с дневником через бэкенд.
class DiaryRepository {
  DiaryRepository(this._api);

  final ApiClient _api;

  Future<List<DiaryEntryModel>> getByChild(int childId) async {
    final response = await _api.get<List<dynamic>>(
      '/diary/',
      query: {'child_id': childId},
    );
    return (response.data ?? [])
        .map((e) => DiaryEntryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DiaryEntryModel> create({
    required int childId,
    required String title,
    String category = 'note',
    String? content,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/diary/',
      data: {
        'child_id': childId,
        'title': title,
        'category': category,
        'content': content,
      },
    );
    return DiaryEntryModel.fromJson(response.data!);
  }
}

final diaryRepositoryProvider = Provider<DiaryRepository>((ref) {
  return DiaryRepository(ref.watch(apiClientProvider));
});
