import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_cubit.dart';
import '../bloc/notifications/notifications_cubit.dart';
import '../bloc/profile/profile_cubit.dart';
import '../bloc/profile/profile_state.dart';
import '../bloc/settings/settings_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../utils/messages.dart';
import '../widgets/language_picker.dart';
import '../widgets/profile_form.dart';
import '../widgets/state_view.dart';

/// Профиль студента, настройки приложения и выход.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthCubit>();

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutTitle),
        content: Text(l10n.signOutText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (isConfirmed == true) await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBusy = context.select((AuthCubit cubit) => cubit.state.isBusy);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              final profile = state.profile;
              if (profile != null) return _ProfileCard(profile: profile);
              if (state.failure != null) {
                return Card(
                  child: StateView.failure(
                    state.failure,
                    l10n: l10n,
                    onRetry: context.read<ProfileCubit>().load,
                  ),
                );
              }
              return const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              );
            },
          ),
          const SizedBox(height: 28),
          _SectionTitle(l10n.settings),
          const _SettingsCard(),
          const SizedBox(height: 28),
          _SectionTitle(l10n.notifications),
          const _NotificationsCard(),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout_rounded),
            label: Text(l10n.signOut),
            onPressed: isBusy ? null : () => _confirmSignOut(context),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final email = context.select(
      (AuthCubit cubit) => cubit.state.user?.email ?? '',
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  child: profile.initials.isEmpty
                      ? const Icon(Icons.person_rounded, size: 32)
                      : Text(
                          profile.initials,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name.isEmpty ? l10n.noName : profile.name,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.group.isEmpty
                            ? l10n.noGroup
                            : '${l10n.group} ${profile.group}',
                        style: muted,
                      ),
                      Text(email, style: muted),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.editProfile),
              onPressed: () => ProfileForm.open(context, profile),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    // watch подписывает карточку на изменения: выбрали тему — перерисовались.
    final settings = context.watch<SettingsCubit>().state;

    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.language, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                const LanguagePicker(),
                const SizedBox(height: 20),
                Text(l10n.theme, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (selection) => context
                      .read<SettingsCubit>()
                      .changeThemeMode(selection.first),
                ),
              ],
            ),
          ),
          SwitchListTile(
            title: Text(l10n.reminders),
            value: settings.remindersEnabled,
            onChanged: context.read<SettingsCubit>().setRemindersEnabled,
          ),
        ],
      ),
    );
  }
}

/// Состояние push-уведомлений и токен телефона. Токен нужен, чтобы отправить
/// тестовое уведомление из консоли Firebase.
class _NotificationsCard extends StatelessWidget {
  const _NotificationsCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<NotificationsCubit>().state;
    final token = state.token;

    final (icon, text) = switch (state.isAllowed) {
      false => (Icons.notifications_off_outlined, l10n.notificationsOff),
      true when token != null => (
        Icons.notifications_active_outlined,
        l10n.notificationsOn,
      ),
      _ => (Icons.notifications_none_rounded, l10n.notificationsWaiting),
    };

    return Card(
      child: Column(
        children: [
          ListTile(leading: Icon(icon), title: Text(text)),
          if (token != null) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: Text(l10n.copyToken),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: token));
                if (context.mounted) showMessage(context, l10n.tokenCopied);
              },
            ),
          ],
        ],
      ),
    );
  }
}
