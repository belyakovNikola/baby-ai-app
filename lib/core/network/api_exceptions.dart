import 'package:dio/dio.dart';

/// Единая ошибка API для всего приложения.
/// UI показывает [message] пользователю.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  /// Превращает DioException в понятную ApiException.
  factory ApiException.fromDio(DioException e) {
    // Сервер ответил ошибкой с телом
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final detail = data['detail'];
      if (detail is String) {
        return ApiException(
          message: detail,
          statusCode: e.response?.statusCode,
        );
      }
      // FastAPI-валидация возвращает список ошибок
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map<String, dynamic> && first['msg'] is String) {
          return ApiException(
            message: first['msg'] as String,
            statusCode: e.response?.statusCode,
          );
        }
      }
    }

    // Ошибки сети / таймауты
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Сервер не отвечает. Проверьте соединение.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Не удалось подключиться к серверу.',
        );
      default:
        return ApiException(
          message: 'Ошибка сети: ${e.type.name}',
          statusCode: e.response?.statusCode,
        );
    }
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
