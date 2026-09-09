import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/diary_model.dart';
import '../data/diary_repository.dart';

/// Записи дневника конкретного ребёнка (family по childId).
final diaryEntriesProvider =
    FutureProvider.family<List<DiaryEntryModel>, int>((ref, childId) async {
  return ref.watch(diaryRepositoryProvider).getByChild(childId);
});
