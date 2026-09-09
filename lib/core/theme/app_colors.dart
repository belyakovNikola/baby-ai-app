import 'package:flutter/material.dart';

/// Палитра приложения.
/// Мягкие, спокойные тона: родитель часто смотрит в экран ночью и в стрессе.
class AppColors {
  AppColors._();

  /// Базовый цвет для ColorScheme.fromSeed — мягкий лавандовый.
  static const seed = Color(0xFF7C6FF0);

  /// Тёплый кремовый фон светлой темы (не режет глаз).
  static const backgroundLight = Color(0xFFFDFBF7);

  /// Мятный акцент для «успехов» и достижений в дневнике.
  static const mint = Color(0xFFB8E0D2);

  /// Предупреждения («красные флаги» в ответах ИИ).
  static const warning = Color(0xFFE9C46A);

  /// Опасность (ошибки, критичные симптомы).
  static const danger = Color(0xFFE76F51);
}
