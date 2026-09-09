import 'package:flutter/material.dart';

import '../core/network/api_exceptions.dart';

void showErrorSnackBar(BuildContext context, Object error) {
  String message;

  if (error is ApiException) {
    message = error.message;
  } else {
    // ВРЕМЕННО: показываем полную ошибку для отладки
    message = '$error';
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Theme.of(context).colorScheme.error,
    ),
  );
}
