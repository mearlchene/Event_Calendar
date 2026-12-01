import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../controllers/auth_controller.dart';
import '../widgets/auth_widgets.dart';
import 'login_page.dart';
import 'welcome_splash_page.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _auth = AuthController.instance;
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _birthdate = TextEditingController();
  String _gender = '';
  bool _obscure = true;
  bool _obscure2 = true;
  bool _busy = false;
  Map<String, String> _errors = {};
  String? _formError;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _password, _confirm, _birthdate]) {
      c.dispose();
    }
    super.dispose();
  }

  void _say(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  void _clearError(String field) {
    if (!_errors.containsKey(field) && _formError == null) return;
    setState(() {
      _errors.remove(field);
      _formError = null;
    });
  }

  Future<void> _register() async {
    if (_busy) return;
    final errors = AuthController.validateCreateAccountFields(
      firstName: _first.text,
      lastName: _last.text,
      email: _email.text,
      password: _password.text,
      confirmPassword: _confirm.text,
      birthdate: _birthdate.text,
      gender: _gender,
    );
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _formError = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _formError = null;
    });
    try {
      await _auth.createAccount(
        firstName: _first.text,
        lastName: _last.text,
        email: _email.text,
        password: _password.text,
        birthdate: _birthdate.text,
        gender: _gender,
      );
      if (!mounted) return;
      if (Supabase.instance.client.auth.currentSession == null) {
        _say('Account created. Confirm your email, then sign in.');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => LoginPage(initialEmail: _email.text.trim()),
          ),
          (route) => false,
        );
        return;
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeSplashPage()),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      if (AuthController.isAlreadyRegistered(e)) {
        setState(() {
          _errors['email'] =
              'This email is already registered. Sign in or use another email.';
        });
      } else if (e.code == 'weak_password') {
        setState(() => _errors['password'] = e.message);
      } else {
        setState(() => _formError = e.message);
      }
    } on PostgrestException catch (e) {
      if (mounted) setState(() => _formError = e.message);
    } on Exception catch (e) {
      if (mounted) {
        setState(
          () => _formError =
              'Could not create account. Check your connection and try again.',
        );
      }
      debugPrint('Account registration failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_birthdate.text) ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (d != null) {
      setState(() {
        _birthdate.text = dateText(d);
        _errors.remove('birthdate');
        _formError = null;
      });
    }
  }

  Widget _eye(bool hidden, VoidCallback toggle) => IconButton(
    tooltip: hidden ? 'Show password' : 'Hide password',
    icon: Icon(
      hidden ? Icons.visibility_off : Icons.visibility,
      color: Colors.white54,
      size: 20,
    ),
    onPressed: toggle,
  );

  void _goLogin() {
    if (Navigator.of(context).canPop()) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 12);
    return AuthScaffold(
      showBack: Navigator.of(context).canPop(),
      child: AuthPanel(
        title: 'Create account',
        children: [
          Row(
            children: [
              Expanded(
                child: AuthField(
                  controller: _first,
                  hint: 'First name',
                  capitalization: TextCapitalization.words,
                  action: TextInputAction.next,
                  errorText: _errors['firstName'],
                  onChanged: (_) => _clearError('firstName'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AuthField(
                  controller: _last,
                  hint: 'Last name',
                  capitalization: TextCapitalization.words,
                  action: TextInputAction.next,
                  errorText: _errors['lastName'],
                  onChanged: (_) => _clearError('lastName'),
                ),
              ),
            ],
          ),
          gap,
          AuthField(
            controller: _email,
            hint: 'Email address',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            action: TextInputAction.next,
            errorText: _errors['email'],
            onChanged: (_) => _clearError('email'),
          ),
          gap,
          AuthField(
            controller: _password,
            hint: 'Password (at least 6 characters)',
            icon: Icons.lock_outline,
            obscure: _obscure,
            action: TextInputAction.next,
            suffix: _eye(_obscure, () => setState(() => _obscure = !_obscure)),
            errorText: _errors['password'],
            onChanged: (_) => _clearError('password'),
          ),
          gap,
          AuthField(
            controller: _confirm,
            hint: 'Confirm password',
            icon: Icons.lock_outline,
            obscure: _obscure2,
            action: TextInputAction.done,
            suffix: _eye(
              _obscure2,
              () => setState(() => _obscure2 = !_obscure2),
            ),
            errorText: _errors['confirmPassword'],
            onChanged: (_) => _clearError('confirmPassword'),
          ),
          gap,
          AuthField(
            controller: _birthdate,
            hint: 'Birthday',
            icon: Icons.cake_outlined,
            readOnly: true,
            onTap: _pickDate,
            errorText: _errors['birthdate'],
          ),
          const SizedBox(height: 14),
          GenderPicker(
            value: _gender,
            dark: true,
            errorText: _errors['gender'],
            onChanged: (g) {
              setState(() {
                _gender = g;
                _errors.remove('gender');
                _formError = null;
              });
            },
          ),
          if (_formError != null) ...[
            const SizedBox(height: 12),
            AuthErrorMessage(message: _formError!),
          ],
          const SizedBox(height: 22),
          GradientButton(
            label: 'Register',
            onPressed: _busy ? null : _register,
          ),
          const SizedBox(height: 12),
          GhostButton(label: 'Back to login', onPressed: _goLogin),
        ],
      ),
    );
  }
}
