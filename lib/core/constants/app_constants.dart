/// Глобальные константы приложения.
class AppConstants {
  AppConstants._();

  /// Адрес бэкенда.
  ///
  /// ВАЖНО для веб-сборки: используем LAN-IP ноутбука, а не localhost,
  /// потому что приложение открывается и на iPhone (там localhost = сам телефон).
  /// Замени на свой IP из команды `hostname -I`.
  static const String apiHost = '192.168.0.150';

  /// Порт бэкенда.
  static const String apiPort = '8000';

  /// Префикс всех API-роутов (совпадает с бэкендом).
  static const String apiPrefix = '/api/v1';

  /// Полный базовый URL для запросов.
  static String get baseUrl => 'http://$apiHost:$apiPort$apiPrefix';

  /// Ключи хранения.
  static const String authTokenKey = 'auth_token';
}
