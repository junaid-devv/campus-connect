import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/campus_widgets.dart';
import '../../profile/models/student_profile.dart';
import '../services/campus_session.dart';

enum AuthMode { signIn, signUp, forgot, recovery }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initialMode = AuthMode.signIn});
  final AuthMode initialMode;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _registration = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late AuthMode _mode = widget.initialMode;
  bool _busy = false;
  bool _hidePassword = true;
  String? _notice;

  bool get _create => _mode == AuthMode.signUp;
  bool get _recovery => _mode == AuthMode.recovery;
  bool get _forgot => _mode == AuthMode.forgot;
  String get _redirect => kIsWeb
      ? '${Uri.base.origin}${Uri.base.path}'
      : AppConfig.androidAuthRedirect;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _registration,
      _email,
      _password,
      _confirm,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _show(AuthMode mode) {
    _password.clear();
    _confirm.clear();
    setState(() {
      _mode = mode;
      _notice = null;
      _hidePassword = true;
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final session = context.read<CampusSession>();
    final auth = session.client.auth;
    final email = _email.text.trim();
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      switch (_mode) {
        case AuthMode.signIn:
          await auth.signInWithPassword(email: email, password: _password.text);
        case AuthMode.signUp:
          final result = await auth.signUp(
            email: email,
            password: _password.text,
            emailRedirectTo: _redirect,
            data: {
              'full_name': _name.text.trim(),
              'registration_number': normalizeRegistration(_registration.text),
            },
          );
          if (result.session == null && mounted) {
            _show(AuthMode.signIn);
            setState(
              () => _notice =
                  'Check your email for the confirmation link, then sign in.',
            );
          }
        case AuthMode.forgot:
          await auth.resetPasswordForEmail(email, redirectTo: _redirect);
          if (mounted) {
            setState(
              () => _notice =
                  'If this address has an account, you’ll receive a reset link.',
            );
          }
        case AuthMode.recovery:
          await auth.updateUser(UserAttributes(password: _password.text));
          await session.finishRecovery();
      }
    } catch (error) {
      if (mounted) showMessage(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final heading = switch (_mode) {
      AuthMode.signIn => 'Welcome back',
      AuthMode.signUp => 'Create an account',
      AuthMode.forgot => 'Forgot password',
      AuthMode.recovery => 'Set a new password',
    };
    final submitText = switch (_mode) {
      AuthMode.signIn => 'Log in',
      AuthMode.signUp => 'Create account',
      AuthMode.forgot => 'Send reset link',
      AuthMode.recovery => 'Update password',
    };
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: CampusBody(
            children: [
              SizedBox(height: _create ? 37 : 79),
              const Align(
                alignment: Alignment.center,
                child: CampusLogo(size: 65),
              ),
              const SizedBox(height: 5),
              Text(
                'Campus Connect',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: _create ? 23 : 37),
              SectionTitle(heading, large: true),
              const SizedBox(height: 12),
              if (_notice != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(_notice!),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (_create) ...[
                CampusField(
                  'Full name',
                  child: TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      counterText: '',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) => requiredText(value, min: 2),
                  ),
                ),
                const SizedBox(height: 12),
                CampusField(
                  'University registration number',
                  child: TextFormField(
                    controller: _registration,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: validateRegistration,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (!_recovery) ...[
                CampusField(
                  'Email address',
                  child: TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: (value) =>
                        RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                        ).hasMatch(value?.trim() ?? '')
                        ? null
                        : 'Enter a valid email address.',
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (!_forgot)
                CampusField(
                  'Password',
                  child: TextFormField(
                    controller: _password,
                    obscureText: _hidePassword,
                    autofillHints: [
                      _create || _recovery
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                        tooltip: _hidePassword
                            ? 'Show password'
                            : 'Hide password',
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) =>
                        (value?.length ?? 0) < (_create || _recovery ? 8 : 1)
                        ? (_create || _recovery
                              ? 'Use at least eight characters.'
                              : 'Enter your password.')
                        : null,
                  ),
                ),
              if (_create || _recovery) ...[
                const SizedBox(height: 12),
                CampusField(
                  'Confirm password',
                  child: TextFormField(
                    controller: _confirm,
                    obscureText: _hidePassword,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) => value == _password.text
                        ? null
                        : 'Passwords must match.',
                  ),
                ),
              ],
              if (_mode == AuthMode.signIn)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy ? null : () => _show(AuthMode.forgot),
                    child: const Text('Forgot password?'),
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(_busy ? 'Please wait…' : submitText),
              ),
              if (_mode == AuthMode.signIn) ...[
                const Divider(height: 26),
                TextButton(
                  onPressed: _busy ? null : () => _show(AuthMode.signUp),
                  child: const Text('Create account'),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : context.read<CampusSession>().enterGuest,
                  child: const Text('Skip for now'),
                ),
              ] else if (!_recovery)
                TextButton(
                  onPressed: _busy ? null : () => _show(AuthMode.signIn),
                  child: Text(
                    _create
                        ? 'Already have an account? Log in'
                        : 'Back to log in',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
