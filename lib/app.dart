import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth/auth_cubit.dart';
import 'bloc/notifications/notifications_cubit.dart';
import 'bloc/settings/settings_cubit.dart';
import 'bloc/settings/settings_state.dart';
import 'l10n/app_localizations.dart';
import 'repositories/auth_repository.dart';
import 'repositories/holidays_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/tasks_repository.dart';
import 'screens/auth_gate.dart';
import 'services/notification_service.dart';
import 'utils/app_theme.dart';

/// Корень приложения. Репозитории приходят снаружи: в main.dart настоящие,
/// в тестах подставные.
class UniPlanApp extends StatelessWidget {
  const UniPlanApp({
    super.key,
    required this.settings,
    required this.auth,
    required this.profiles,
    required this.tasks,
    required this.holidays,
    required this.notifications,
  });

  final SettingsRepository settings;
  final AuthRepository auth;
  final ProfileRepository profiles;
  final TasksRepository tasks;
  final HolidaysRepository holidays;
  final NotificationService notifications;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: settings),
        RepositoryProvider.value(value: profiles),
        RepositoryProvider.value(value: tasks),
        RepositoryProvider.value(value: holidays),
        RepositoryProvider.value(value: notifications),
      ],
      // Эти кубиты живут всё время работы приложения. Кубиты с данными
      // пользователя создаются после входа, в AuthGate.
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(settings)),
          BlocProvider(create: (_) => AuthCubit(auth, profiles, notifications)),
          BlocProvider(
            lazy: false,
            create: (_) => NotificationsCubit(notifications, profiles),
          ),
        ],
        // SettingsCubit стоит выше MaterialApp: когда меняется язык или тема,
        // MaterialApp перестраивается и перезапуск приложения не нужен.
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settings) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context).appTitle,
              locale: settings.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
              home: const AuthGate(),
            );
          },
        ),
      ),
    );
  }
}
