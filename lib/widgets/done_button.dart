import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';

/// Круглая отметка «сделано». Галочка появляется с лёгкой пружиной.
class DoneButton extends StatelessWidget {
  const DoneButton({super.key, required this.isDone, required this.onPressed});

  final bool isDone;
  final VoidCallback onPressed;

  static const _duration = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final doneColor = context.urgencyColors.done;

    return IconButton(
      onPressed: onPressed,
      tooltip: isDone ? l10n.markActive : l10n.markDone,
      icon: AnimatedContainer(
        duration: _duration,
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDone ? doneColor : Colors.transparent,
          border: Border.all(
            color: isDone ? doneColor : colors.onSurfaceVariant,
            width: 2,
          ),
        ),
        child: AnimatedScale(
          duration: _duration,
          curve: Curves.easeOutBack,
          scale: isDone ? 1 : 0,
          child: Icon(
            Icons.check_rounded,
            size: 18,
            color: colors.surfaceContainerLowest,
          ),
        ),
      ),
    );
  }
}
