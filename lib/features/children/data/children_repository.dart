import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'child_model.dart';

/// CRUD детей через бэкенд.
class ChildrenRepository {
  ChildrenRepository(this._api);

  final ApiClient _api;

  Future<List<ChildModel>> getAll() async {
    final response = await _api.get<List<dynamic>>('/children/');
    return (response.data ?? [])
        .map((e) => ChildModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ChildModel> create({
    required String name,
    required DateTime birthDate,
    String gender = 'other',
    String? notes,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/children/',
      data: {
        'name': name,
        // Бэкенд ждёт дату в формате YYYY-MM-DD
        'birth_date': birthDate.toIso8601String().substring(0, 10),
        'gender': gender,
        'notes': notes,
      },
    );
    return ChildModel.fromJson(response.data!);
  }

  Future<void> delete(int id) async {
    await _api.delete('/children/$id');
  }
}

final childrenRepositoryProvider = Provider<ChildrenRepository>((ref) {
  return ChildrenRepository(ref.watch(apiClientProvider));
});
