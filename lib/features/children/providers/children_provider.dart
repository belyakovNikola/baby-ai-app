import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/child_model.dart';
import '../data/children_repository.dart';

/// Список детей текущего пользователя.
class ChildrenNotifier extends Notifier<AsyncValue<List<ChildModel>>> {
  @override
  AsyncValue<List<ChildModel>> build() {
    load();
    return const AsyncValue.loading();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(childrenRepositoryProvider).getAll(),
    );
  }

  Future<ChildModel> add({
    required String name,
    required DateTime birthDate,
    String gender = 'other',
    String? notes,
  }) async {
    final child = await ref.read(childrenRepositoryProvider).create(
          name: name,
          birthDate: birthDate,
          gender: gender,
          notes: notes,
        );
    await load();
    // Новый ребёнок сразу становится выбранным
    ref.read(selectedChildIdProvider.notifier).state = child.id;
    return child;
  }

  Future<void> remove(int id) async {
    await ref.read(childrenRepositoryProvider).delete(id);
    if (ref.read(selectedChildIdProvider) == id) {
      ref.read(selectedChildIdProvider.notifier).state = null;
    }
    await load();
  }
}

final childrenProvider =
    NotifierProvider<ChildrenNotifier, AsyncValue<List<ChildModel>>>(
  ChildrenNotifier.new,
);

/// ID выбранного ребёнка (для персонализации заданий и дневника).
final selectedChildIdProvider = StateProvider<int?>((ref) => null);

/// Выбранный ребёнок как объект. Если ничего не выбрано — первый из списка.
final selectedChildProvider = Provider<ChildModel?>((ref) {
  final children = ref.watch(childrenProvider).valueOrNull ?? const [];
  if (children.isEmpty) return null;

  final id = ref.watch(selectedChildIdProvider);
  for (final child in children) {
    if (child.id == id) return child;
  }
  return children.first;
});
