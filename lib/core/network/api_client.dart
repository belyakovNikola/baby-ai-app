import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../storage/token_storage.dart';
import 'api_exceptions.dart';

/// HTTP-клиент приложения.
///
/// Отвечает за:
/// - базовый URL и таймауты
/// - автоподстановку JWT-токена в заголовок Authorization
/// - логирование запросов в debug-режиме
/// - превращение ошибок dio в [ApiException]
class ApiClient {
  ApiClient({required TokenStorage tokenStorage})
      : _tokenStorage = tokenStorage {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {'Content-Type': 'application/json'},
      ),
    );

    // Queued — чтобы запросы не гонялись параллельно при чтении токена
    dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );

    // Логи только в debug, чтобы не светить данные в релизе
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
  }

  final TokenStorage _tokenStorage;
  late final Dio dio;

  /// Обёртка: ловит DioException и превращает в ApiException.
  Future<Response<T>> _wrap<T>(Future<Response<T>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? query}) {
    return _wrap(() => dio.get<T>(path, queryParameters: query));
  }

  Future<Response<T>> post<T>(String path, {Object? data}) {
    return _wrap(() => dio.post<T>(path, data: data));
  }

  Future<Response<T>> patch<T>(String path, {Object? data}) {
    return _wrap(() => dio.patch<T>(path, data: data));
  }

  Future<Response<T>> delete<T>(String path) {
    return _wrap(() => dio.delete<T>(path));
  }
}

/// Провайдер клиента (синглтон).
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(tokenStorage: ref.watch(tokenStorageProvider));
});
