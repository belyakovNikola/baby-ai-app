import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/app_button.dart';

/// Онбординг из 3 экранов. В конце — переход на регистрацию.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardingPageData(
      icon: Icons.psychology,
      title: 'Умный помощник',
      description:
          'Задайте любой вопрос о развитии ребёнка — получите ответ на основе нейронауки и проверенных методик.',
    ),
    _OnboardingPageData(
      icon: Icons.fitness_center,
      title: 'Задания каждый день',
      description:
          'Короткие игры на 10–15 минут, подобранные под возраст и особенности именно вашего малыша.',
    ),
    _OnboardingPageData(
      icon: Icons.auto_stories,
      title: 'Дневник роста',
      description:
          'Отмечайте достижения и наблюдайте, как растёт и развивается ваш ребёнок день за днём.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Индикатор страниц
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: i == _page ? 24 : 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              // Страницы
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (v) => setState(() => _page = v),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final p = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            p.icon,
                            size: 56,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          p.title,
                          style: theme.textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          p.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Кнопки
              AppButton(
                label: isLast ? 'Начать' : 'Далее',
                icon: isLast ? Icons.check : Icons.arrow_forward,
                onPressed: () {
                  if (isLast) {
                    context.go('/register');
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'У меня уже есть аккаунт',
                variant: ButtonVariant.text,
                onPressed: () => context.go('/login'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
