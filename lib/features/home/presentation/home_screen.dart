import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/show_error_snackbar.dart';
import '../../auth/providers/auth_provider.dart';
import '../../children/providers/children_provider.dart';
import '../../diary/data/diary_repository.dart';
import '../../diary/providers/diary_provider.dart';
import '../providers/daily_task_provider.dart';
import '../providers/home_providers.dart';

/// Главный экран: приветствие, задание дня, быстрые действия.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final greeting = ref.watch(greetingProvider);
    final child = ref.watch(selectedChildProvider);
    final task = ref.watch(dailyTaskProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Baby AI'),
        actions: [
          IconButton(
            tooltip: 'AI-консультант',
            onPressed: () => context.push('/chat'),
            icon: const Icon(Icons.smart_toy_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(greeting, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              child == null
                  ? 'Добавьте малыша, чтобы персонализировать советы'
                  : 'Как дела у ${child.name} (${child.ageLabel})?',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            _SectionTitle('Задание дня', icon: Icons.wb_sunny_outlined),
            const SizedBox(height: 12),
            _DailyTaskCard(task: task),
            const SizedBox(height: 24),
            _SectionTitle('Быстрый доступ', icon: Icons.bolt_outlined),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _QuickAction(
                  icon: Icons.smart_toy,
                  label: 'Спросить ИИ',
                  onTap: () => context.push('/chat'),
                ),
                _QuickAction(
                  icon: Icons.menu_book_outlined,
                  label: 'Дневник',
                  onTap: () => context.push('/diary'),
                ),
                _QuickAction(
                  icon: Icons.face_6_outlined,
                  label: 'Мой малыш',
                  onTap: () => context.push('/children'),
                ),
                _QuickAction(
                  icon: Icons.logout_outlined,
                  label: 'Выйти',
                  onTap: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) context.go('/onboarding');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyTaskCard extends ConsumerWidget {
  const _DailyTaskCard({required this.task});

  final DailyTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    task.icon,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.title, style: theme.textTheme.titleMedium),
                      Text(
                        '${task.minutes} мин',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(task.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: () => _markDone(context, ref),
                icon: const Icon(Icons.check),
                label: const Text('Выполнено'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Отмечает выполнение: сохраняет достижение в дневник.
  Future<void> _markDone(BuildContext context, WidgetRef ref) async {
    final child = ref.watch(selectedChildProvider);
    if (child == null) {
      showErrorSnackBar(context, 'Сначала добавьте малыша');
      return;
    }

    try {
      await ref.read(diaryRepositoryProvider).create(
            childId: child.id,
            title: task.title,
            category: 'достижение',
            content: 'Задание дня выполнено (${task.minutes} мин)',
          );
      ref.invalidate(diaryEntriesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Отлично! Записали в дневник 🎉')),
        );
      }
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, e);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(title, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(label, style: theme.textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}
