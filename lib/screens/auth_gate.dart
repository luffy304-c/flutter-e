import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_cubit.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/holidays/holidays_cubit.dart';
import '../bloc/notifications/notifications_cubit.dart';
import '../bloc/profile/profile_cubit.dart';
import '../bloc/tasks/tasks_cubit.dart';
import '../repositories/auth_repository.dart';
import '../repositories/holidays_repository.dart';
import '../repositories/profile_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/tasks_repository.dart';
import '../services/notification_service.dart';
import 'auth_screen.dart';
import 'home_shell.dart';

/// Решает, что показать: заставку, вход или само приложение.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.user != current.user,
      listener: (context, state) {
        final user = state.user;
        if (user != null) {
          context.read<NotificationsCubit>().registerDevice(user.id);
        }
      },
      buildWhen: (previous, current) =>
          previous.status != current.status || previous.user != current.user,
      builder: (context, state) {
        final user = state.user;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: switch (state.status) {
            AuthStatus.unknown => const _Splash(),
            AuthStatus.signedOut => const AuthScreen(),
            AuthStatus.signedIn => _UserScope(
              key: ValueKey(user!.id),
              user: user,
            ),
          },
        );
      },
    );
  }
}

/// Кубиты с данными пользователя. При выходе из аккаунта они закрываются
/// вместе с подписками, и следующий пользователь не увидит чужих задач.
class _UserScope extends StatelessWidget {
  const _UserScope({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => TasksCubit(
            tasks: context.read<TasksRepository>(),
            settings: context.read<SettingsRepository>(),
            notifications: context.read<NotificationService>(),
            userId: user.id,
          ),
        ),
        BlocProvider(
          create: (context) => ProfileCubit(
            context.read<ProfileRepository>(),
            userId: user.id,
          ),
        ),
        BlocProvider(
          create: (context) => HolidaysCubit(
            context.read<HolidaysRepository>(),
            year: DateTime.now().year,
          ),
        ),
      ],
      child: const HomeShell(),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset('assets/icon/app_icon.png', width: 96),
        ),
      ),
    );
  }
}
