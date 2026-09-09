import 'package:flutter/material.dart';

/// Единая кнопка приложения.
/// [loading] показывает индикатор вместо текста (для запросов к бэкенду).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.variant = ButtonVariant.filled,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final ButtonVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                  Text(label),
                ],
              )
            : Text(label);

    switch (variant) {
      case ButtonVariant.filled:
        return FilledButton(
          onPressed: loading ? null : onPressed,
          child: child,
        );
      case ButtonVariant.outlined:
        return OutlinedButton(
          onPressed: loading ? null : onPressed,
          child: child,
        );
      case ButtonVariant.text:
        return TextButton(
          onPressed: loading ? null : onPressed,
          child: child,
        );
    }
  }
}

enum ButtonVariant { filled, outlined, text }
