import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../utils/app_failure.dart';
import 'appear.dart';

/// Общий вид для пустого списка и ошибки: значок, текст и действие.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// Готовый вариант для ошибки с кнопкой «Повторить».
  factory StateView.failure(
    AppFailure? failure, {
    required AppLocalizations l10n,
    required VoidCallback onRetry,
  }) {
    return StateView(
      icon: failure == AppFailure.network
          ? Icons.wifi_off_rounded
          : Icons.error_outline_rounded,
      title: (failure ?? AppFailure.unknown).message(l10n),
      actionLabel: l10n.retry,
      onAction: onRetry,
    );
  }

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = this.message;
    final actionLabel = this.actionLabel;

    return Appear(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ],
        ),
      ),
    );
  }
}
