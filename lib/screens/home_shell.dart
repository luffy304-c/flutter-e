import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/notifications/notifications_cubit.dart';
import '../bloc/notifications/notifications_state.dart';
import '../bloc/settings/settings_cubit.dart';
import '../bloc/settings/settings_state.dart';
import '../bloc/tasks/tasks_cubit.dart';
import '../bloc/tasks/tasks_state.dart';
import '../l10n/app_localizations.dart';
import '../utils/messages.dart';
import 'calendar_screen.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';
import 'task_details_screen.dart';
import 'task_form_screen.dart';
import 'tasks_screen.dart';

/// Каркас приложения: нижняя навигация и четыре вкладки.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _tasksTab = 1;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Приложение могли открыть нажатием на уведомление.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromPush());
  }

  void _openTab(int index) => setState(() => _currentIndex = index);

  /// Переходит к задаче из уведомления, когда список уже загрузился.
  void _openFromPush() {
    if (!mounted) return;
    final notifications = context.read<NotificationsCubit>();
    final taskId = notifications.state.openedTaskId;
    final tasks = context.read<TasksCubit>().state;
    if (taskId == null || tasks.status != TasksStatus.success) return;

    notifications.consumeOpenedTask();
    _openTab(_tasksTab);
    if (tasks.findById(taskId) != null) {
      TaskDetailsScreen.open(context, taskId);
    }
  }

  void _syncReminders() {
    final settings = context.read<SettingsCubit>().state;
    context.read<TasksCubit>().syncReminders(
      enabled: settings.remindersEnabled,
      l10n: lookupAppLocalizations(settings.locale),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<TasksCubit, TasksState>(
          listenWhen: (previous, current) =>
              current.status == TasksStatus.success &&
              (previous.tasks != current.tasks ||
                  previous.status != current.status),
          listener: (context, state) {
            _syncReminders();
            _openFromPush();
          },
        ),
        // Ошибка отдельного действия: список остаётся, внизу сообщение.
        BlocListener<TasksCubit, TasksState>(
          listenWhen: (previous, current) =>
              current.status == TasksStatus.success &&
              current.failure != null &&
              previous != current,
          listener: (context, state) =>
              showMessage(context, state.failure!.message(l10n)),
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (previous, current) =>
              previous.locale != current.locale ||
              previous.remindersEnabled != current.remindersEnabled,
          listener: (context, state) => _syncReminders(),
        ),
        BlocListener<NotificationsCubit, NotificationsState>(
          listenWhen: (previous, current) => current.openedTaskId != null,
          listener: (context, state) => _openFromPush(),
        ),
      ],
      child: Scaffold(
        // IndexedStack держит в памяти все вкладки и показывает одну,
        // поэтому прокрутка, поиск и выбранная дата не сбрасываются.
        body: IndexedStack(
          index: _currentIndex,
          children: [
            DashboardScreen(onOpenTasks: () => _openTab(_tasksTab)),
            const TasksScreen(),
            const CalendarScreen(),
            const ProfileScreen(),
          ],
        ),
        // Кнопка живёт здесь, а не в TasksScreen: так сообщения внизу экрана
        // показываются над ней и не закрывают её.
        floatingActionButton: _currentIndex == _tasksTab
            ? FloatingActionButton.extended(
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addTask),
                onPressed: () => TaskFormScreen.open(context),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _openTab,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l10n.tabHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.checklist_rounded),
              label: l10n.tabTasks,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month_rounded),
              label: l10n.tabCalendar,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: l10n.tabProfile,
            ),
          ],
        ),
      ),
    );
  }
}
