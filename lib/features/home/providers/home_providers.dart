import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Приветствие в зависимости от времени суток.
final greetingProvider = Provider<String>((ref) {
  final hour = DateTime.now().hour;
  if (hour < 6) return 'Доброй ночи 🌙';
  if (hour < 12) return 'Доброе утро ☀️';
  if (hour < 18) return 'Добрый день 🌤️';
  return 'Добрый вечер 🌆';
});
