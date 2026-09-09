import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';

/// Провайдер репозитория авторизации.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiClient: ref.watch(apiClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

/// Статус авторизации.
enum AuthStatus { loading, guest, authenticated }

/// Состояние авторизации.
class AuthState {
  const AuthState({this.status = AuthStatus.loading, this.userId});

  final AuthStatus status;
  final int? userId;

  AuthState copyWith({AuthStatus? status, int? userId}) {
    return AuthState(
      status: status ?? this.status,
      userId: userId ?? this.userId,
    );
  }
}

/// Управляет сессией пользователя: вход, выход, восстановление.
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Асинхронно проверяем сохранённый токен при старте приложения.
    Future.microtask(_restoreSession);
    return const AuthState();
  }

  Future<void> _restoreSession() async {
    final repo = ref.read(authRepositoryProvider);
    final token = await repo.currentToken();

    if (token == null) {
      state = const AuthState(status: AuthStatus.guest);
      return;
    }

    final userId = repo.userIdFromToken(token);
    state = AuthState(status: AuthStatus.authenticated, userId: userId);
  }

  /// Регистрация + автоматический вход.
  Future<void> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    await repo.register(email: email, password: password, fullName: fullName);
    await login(email: email, password: password);
  }

  /// Вход и переход в состояние authenticated.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    await repo.login(email: email, password: password);

    final token = await repo.currentToken();
    state = AuthState(
      status: AuthStatus.authenticated,
      userId: token == null ? null : repo.userIdFromToken(token),
    );
  }

  /// Выход.
  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = const AuthState(status: AuthStatus.guest);
  }
}

/// Главный провайдер авторизации.
final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
