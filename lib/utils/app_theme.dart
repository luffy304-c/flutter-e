import 'package:flutter/material.dart';

import 'deadline.dart';

/// Цвета срочности. Их нет в стандартной теме, поэтому добавляем расширением.
@immutable
class UrgencyColors extends ThemeExtension<UrgencyColors> {
  const UrgencyColors({
    required this.overdue,
    required this.today,
    required this.week,
    required this.later,
    required this.done,
    required this.accent,
  });

  final Color overdue;
  final Color today;
  final Color week;
  final Color later;
  final Color done;

  /// Для фигур, а не для текста: перегруженный день на главной.
  final Color accent;

  static const light = UrgencyColors(
    overdue: Color(0xFFB3352B),
    today: Color(0xFF9A5B00),
    week: Color(0xFF0B6E84),
    later: Color(0xFF52667A),
    done: Color(0xFF2B7A4B),
    accent: Color(0xFFD68312),
  );

  static const dark = UrgencyColors(
    overdue: Color(0xFFFF9C8F),
    today: Color(0xFFF5BC62),
    week: Color(0xFF6CCBE0),
    later: Color(0xFFA9B9C9),
    done: Color(0xFF82D3A2),
    accent: Color(0xFFF5BC62),
  );

  Color of(Urgency urgency) {
    return switch (urgency) {
      Urgency.overdue => overdue,
      Urgency.today => today,
      Urgency.week => week,
      Urgency.later => later,
      Urgency.done => done,
    };
  }

  @override
  UrgencyColors copyWith() => this;

  @override
  UrgencyColors lerp(UrgencyColors? other, double t) {
    if (other == null) return this;
    return UrgencyColors(
      overdue: Color.lerp(overdue, other.overdue, t)!,
      today: Color.lerp(today, other.today, t)!,
      week: Color.lerp(week, other.week, t)!,
      later: Color.lerp(later, other.later, t)!,
      done: Color.lerp(done, other.done, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
    );
  }
}

/// Все цвета, шрифты и формы приложения в одном месте.
abstract final class AppTheme {
  static const numberFont = 'Unbounded';
  static const radius = 16.0;

  static final ThemeData light = _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E84)).copyWith(
      primary: const Color(0xFF0B6E84),
      onPrimary: Colors.white,
      surface: const Color(0xFFF2F5F7),
      surfaceContainerLowest: Colors.white,
      onSurface: const Color(0xFF14222E),
      onSurfaceVariant: const Color(0xFF52667A),
      outlineVariant: const Color(0xFFD8E0E7),
      error: const Color(0xFFB3352B),
    ),
    UrgencyColors.light,
  );

  static final ThemeData dark = _build(
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF0B6E84),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF6CCBE0),
      onPrimary: const Color(0xFF05303B),
      surface: const Color(0xFF0F1822),
      surfaceContainerLowest: const Color(0xFF192531),
      onSurface: const Color(0xFFE8EEF3),
      onSurfaceVariant: const Color(0xFFA9B9C9),
      outlineVariant: const Color(0xFF2C3B49),
      error: const Color(0xFFFF9C8F),
    ),
    UrgencyColors.dark,
  );

  static ThemeData _build(ColorScheme colors, UrgencyColors urgency) {
    final base = ThemeData(colorScheme: colors, fontFamily: 'Onest');
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'Onest',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      extensions: [urgency],
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        // У Onest буквы и так стоят свободно, лишний интервал не нужен.
        bodyLarge: base.textTheme.bodyLarge?.copyWith(letterSpacing: 0),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(letterSpacing: 0),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Onest',
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: colors.surfaceContainerLowest,
        shape: shape.copyWith(side: BorderSide(color: colors.outlineVariant)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainerLowest,
        indicatorColor: colors.primary,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.onSurfaceVariant,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border(colors.outlineVariant),
        enabledBorder: border(colors.outlineVariant),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
        errorMaxLines: 2,
      ),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonStyle.copyWith(
          side: WidgetStatePropertyAll(
            BorderSide(color: colors.outlineVariant),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: WidgetStatePropertyAll(
            BorderSide(color: colors.outlineVariant),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.primary
                : colors.surfaceContainerLowest,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.onSurface,
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: shape,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    );
  }
}

extension UrgencyTheme on BuildContext {
  UrgencyColors get urgencyColors => Theme.of(this).extension<UrgencyColors>()!;
}
