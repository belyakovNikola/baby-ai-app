import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/children/presentation/children_screen.dart';
import '../../features/diary/presentation/diary_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';

/// Глобальный роутер с защитой маршрутов.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Слушаем состояние авторизации для редиректов
  final authState = ref.watch(authProvider);

  return GoRouter(
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshListener(ref),
    redirect: (context, state) {
      final path = state.matchedLocation;
      final isLoading = authState.status == AuthStatus.loading;
      final isGuest = authState.status == AuthStatus.guest;

      // Пока грузимся — показываем splash, никуда не редиректим
      if (isLoading) {
        return path == '/splash' ? null : '/splash';
      }

      // Публичные маршруты (доступны гостю)
      const publicRoutes = ['/onboarding', '/login', '/register', '/splash'];
      final isPublic = publicRoutes.contains(path);

      // Гость пытается зайти на защищённый экран → онбординг
      if (isGuest && !isPublic) return '/onboarding';

      // Авторизованный на публичном экране (кроме splash) → домой
      if (!isGuest && isPublic && path != '/splash') return '/';

      return null; // остаёмся где есть
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) =>
            const AuthScreen(initialMode: AuthMode.login),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) =>
            const AuthScreen(initialMode: AuthMode.register),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: '/diary',
        name: 'diary',
        builder: (context, state) => const DiaryScreen(),
      ),
      GoRoute(
        path: '/children',
        name: 'children',
        builder: (context, state) => const ChildrenScreen(),
      ),
    ],
  );
});

/// Splash-экран на время проверки сохранённого токена.
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.child_care, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

/// Превращает Riverpod-поток в Listenable для go_router.
/// Без этого роутер не узнает об изменении статуса авторизации.
class GoRouterRefreshListener extends ChangeNotifier {
  GoRouterRefreshListener(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }
}
