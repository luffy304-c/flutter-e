import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/profile/profile_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../utils/messages.dart';
import '../utils/validators.dart';
import 'busy_button.dart';

/// Редактирование имени и группы в шторке снизу.
class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key, required this.profile});

  final UserProfile profile;

  static void open(BuildContext context, UserProfile profile) {
    final cubit = context.read<ProfileCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: ProfileForm(profile: profile),
      ),
    );
  }

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _group = TextEditingController(text: widget.profile.group);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _group.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ProfileCubit>();

    final isSaved = await cubit.save(
      UserProfile(name: _name.text.trim(), group: _group.text.trim()),
    );
    if (!mounted) return;

    if (isSaved) {
      showMessage(context, l10n.profileSaved);
      Navigator.of(context).pop();
    } else {
      // Сообщение внизу закрыла бы шторка, поэтому ошибку пишем в форме.
      setState(() => _error = cubit.state.failure?.message(l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _error;
    final isSaving = context.select(
      (ProfileCubit cubit) => cubit.state.isSaving,
    );

    return SingleChildScrollView(
      // Поднимаем форму над клавиатурой.
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.editProfile, style: theme.textTheme.titleLarge),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              maxLength: 80,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.name,
                counterText: '',
              ),
              validator: (value) => Validators.required(value, l10n),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _group,
              maxLength: 30,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: l10n.group,
                counterText: '',
              ),
              validator: (value) => Validators.required(value, l10n),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 20),
            BusyButton(label: l10n.save, isBusy: isSaving, onPressed: _save),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
