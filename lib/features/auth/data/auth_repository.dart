import 'dart:convert';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_models.dart';

/// Работа с бэкендом по части авторизации.
class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _api = apiClient,
        _storage = tokenStorage;

  final ApiClient _api;
  final TokenStorage _storage;

  /// Регистрация нового родителя.
  Future<UserModel> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'email': email,
        'password': password,
        'full_name': fullName,
      },
    );
    return UserModel.fromJson(response.data!);
  }

  /// Вход: получает токен и сохраняет его в защищённое хранилище.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    final token = TokenResponse.fromJson(response.data!);
    await _storage.saveToken(token.accessToken);
  }

  /// Выход: удаляем токен.
  Future<void> logout() async {
    await _storage.clear();
  }

  /// Есть ли сохранённый токен (для восстановления сессии при старте).
  Future<String?> currentToken() => _storage.getToken();

  /// Достаёт ID пользователя прямо из JWT (без запроса к бэкенду).
  /// JWT = header.payload.signature, в payload лежит "sub" = id.
  int? userIdFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      // base64url -> base64 с паддингом
      var payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      while (payload.length % 4 != 0) {
        payload += '=';
      }

      final decoded = jsonDecode(utf8.decode(base64Decode(payload)))
          as Map<String, dynamic>;
      final sub = decoded['sub'];
      return sub == null ? null : int.parse(sub.toString());
    } catch (_) {
      return null;
    }
  }
}
