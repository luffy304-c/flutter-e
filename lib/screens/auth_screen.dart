import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_cubit.dart';
import '../bloc/auth/auth_state.dart';
import '../l10n/app_localizations.dart';
import '../models/user_profile.dart';
import '../utils/messages.dart';
import '../utils/validators.dart';
import '../widgets/busy_button.dart';
import '../widgets/language_picker.dart';

/// Вход и регистрация на одном экране: форма плавно меняет высоту.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _group = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();

  bool _isRegister = false;
  bool _isPasswordHidden = true;

  @override
  void dispose() {
    for (final controller in [_name, _group, _email, _password, _repeat]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthCubit>();
    final email = _email.text.trim();
    if (_isRegister) {
      auth.register(
        email: email,
        password: _password.text,
        profile: UserProfile(
          name: _name.text.trim(),
          group: _group.text.trim(),
        ),
      );
    } else {
      auth.signIn(email, _password.text);
    }
  }

  Future<void> _resetPassword() async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthCubit>();
    final email = _email.text.trim();

    if (Validators.email(email, l10n) != null) {
      showMessage(context, l10n.enterEmailFirst);
      return;
    }
    await auth.sendPasswordReset(email);
    if (mounted && auth.state.failure == null) {
      showMessage(context, l10n.resetSent(email));
    }
  }

  void _toggleMode() {
    // Сбрасываем старые ошибки, но сохраняем уже введённые email и пароль.
    final email = _email.text;
    final password = _password.text;
    _formKey.currentState?.reset();
    _email.text = email;
    _password.text = password;
    setState(() => _isRegister = !_isRegister);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: BlocConsumer<AuthCubit, AuthState>(
              listenWhen: (previous, current) =>
                  current.failure != null && previous != current,
              listener: (context, state) =>
                  showMessage(context, state.failure!.message(l10n)),
              builder: (context, state) {
                return Form(
                  key: _formKey,
                  child: AutofillGroup(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  'assets/icon/app_icon.png',
                                  width: 52,
                                  semanticLabel: l10n.appTitle,
                                ),
                              ),
                              const Spacer(),
                              const LanguagePicker(isShort: true),
                            ],
                          ),
                          const SizedBox(height: 40),
                          Text(
                            _isRegister ? l10n.registerTitle : l10n.loginTitle,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isRegister
                                ? l10n.registerSubtitle
                                : l10n.loginSubtitle,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 28),
                          ..._buildFields(l10n),
                          const SizedBox(height: 24),
                          BusyButton(
                            label: _isRegister
                                ? l10n.createAccount
                                : l10n.signIn,
                            isBusy: state.isBusy,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: state.isBusy ? null : _toggleMode,
                            child: Text(
                              _isRegister ? l10n.haveAccount : l10n.noAccount,
                            ),
                          ),
                          if (!_isRegister)
                            TextButton(
                              onPressed: state.isBusy ? null : _resetPassword,
                              child: Text(l10n.forgotPassword),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields(AppLocalizations l10n) {
    return [
      _Expandable(
        isOpen: _isRegister,
        child: Column(
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(labelText: l10n.name),
              validator: (value) => Validators.required(value, l10n),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _group,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.group),
              validator: (value) => Validators.required(value, l10n),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      TextFormField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autocorrect: false,
        autofillHints: const [AutofillHints.email],
        decoration: InputDecoration(labelText: l10n.email),
        validator: (value) => Validators.email(value, l10n),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _password,
        obscureText: _isPasswordHidden,
        textInputAction: _isRegister
            ? TextInputAction.next
            : TextInputAction.done,
        autofillHints: [
          _isRegister ? AutofillHints.newPassword : AutofillHints.password,
        ],
        onFieldSubmitted: _isRegister ? null : (_) => _submit(),
        decoration: InputDecoration(
          labelText: l10n.password,
          suffixIcon: IconButton(
            tooltip: _isPasswordHidden ? l10n.showPassword : l10n.hidePassword,
            icon: Icon(
              _isPasswordHidden
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () =>
                setState(() => _isPasswordHidden = !_isPasswordHidden),
          ),
        ),
        validator: (value) => Validators.password(value, l10n),
      ),
      _Expandable(
        isOpen: _isRegister,
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: TextFormField(
            controller: _repeat,
            obscureText: _isPasswordHidden,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(labelText: l10n.repeatPassword),
            validator: (value) =>
                Validators.repeatPassword(value, _password.text, l10n),
          ),
        ),
      ),
    ];
  }
}

/// Плавно раскрывает поля, которые нужны только при регистрации.
class _Expandable extends StatelessWidget {
  const _Expandable({required this.isOpen, required this.child});

  final bool isOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: isOpen ? child : const SizedBox(width: double.infinity),
    );
  }
}
