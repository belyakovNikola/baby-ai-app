import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Хранилище токенов.
/// - Web: SharedPreferences (localStorage) — flutter_secure_storage ломается в Safari
/// - Mobile: FlutterSecureStorage (Keychain/Keystore) — безопасно
class TokenStorage {
  TokenStorage._();

  static const _key = AppConstants.authTokenKey;

  Future<void> saveToken(String token) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, token);
    } else {
      const storage = FlutterSecureStorage();
      await storage.write(key: _key, value: token);
    }
  }

  Future<String?> getToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_key);
    } else {
      const storage = FlutterSecureStorage();
      return storage.read(key: _key);
    }
  }

  Future<void> clear() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } else {
      const storage = FlutterSecureStorage();
      await storage.delete(key: _key);
    }
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage._();
});
