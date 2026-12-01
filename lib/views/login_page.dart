import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../core/app_colors.dart';
import '../widgets/auth_widgets.dart';
import 'createaccount_page.dart';
import 'welcome_splash_page.dart';

class LoginPage extends StatefulWidget {
  final String initialEmail;
  final String? notice;

  const LoginPage({super.key, this.initialEmail = '', this.notice});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _auth = AuthController.instance;
  late final _email = TextEditingController(
    text: widget.initialEmail.isNotEmpty
        ? widget.initialEmail
        : _auth.rememberedLogin,
  );
  final _password = TextEditingController();
  bool _obscure = true;
  bool _remember = true;
  bool _busy = false;
  String? _emailError;
  String? _passwordError;
  String? _formError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _say(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  void _clearErrors() {
    if (_emailError == null && _passwordError == null && _formError == null) {
      return;
    }
    setState(() {
      _emailError = null;
      _passwordError = null;
      _formError = null;
    });
  }

  Future<void> _login() async {
    if (_busy) return;
    final email = _email.text.trim();
    final emailError = email.isEmpty
        ? 'Enter your email address'
        : !AuthController.isValidEmail(email)
        ? 'Enter a valid email address'
        : null;
    final passwordError = _password.text.isEmpty ? 'Enter your password' : null;
    if (emailError != null || passwordError != null) {
      setState(() {
        _emailError = emailError;
        _passwordError = passwordError;
        _formError = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _emailError = null;
      _passwordError = null;
      _formError = null;
    });
    final user = await _auth.login(
      _email.text,
      _password.text,
      remember: _remember,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (user == null) {
      final error = _auth.error ?? 'Could not sign in. Please try again.';
      setState(() {
        if (error == 'Email or password is incorrect.') {
          _passwordError = error;
        } else if (error == 'Please confirm your email before signing in.') {
          _emailError = error;
        } else {
          _formError = error;
        }
      });
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeSplashPage()),
      (route) => false,
    );
  }

  Future<void> _forgot() async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => ForgotPasswordDialog(email: _email.text),
    );
    if (done == true && mounted) {
      _say(
        'Password reset email sent. Follow its link to choose a new password.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: AuthPanel(
        title: 'Please login',
        children: [
          if (widget.notice != null) ...[
            Text(widget.notice!, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
          ],
          AuthField(
            controller: _email,
            hint: 'Email address',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            action: TextInputAction.next,
            errorText: _emailError,
            onChanged: (_) => _clearErrors(),
          ),
          const SizedBox(height: 12),
          AuthField(
            controller: _password,
            hint: 'Password',
            icon: Icons.lock_outline,
            obscure: _obscure,
            action: TextInputAction.done,
            onSubmitted: (_) => _login(),
            errorText: _passwordError,
            onChanged: (_) => _clearErrors(),
            suffix: IconButton(
              tooltip: _obscure ? 'Show password' : 'Hide password',
              icon: Icon(
                _obscure ? Icons.visibility_off : Icons.visibility,
                color: Colors.white54,
                size: 20,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          if (_formError != null) ...[
            const SizedBox(height: 12),
            AuthErrorMessage(message: _formError!),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => setState(() => _remember = !_remember),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _remember,
                        onChanged: (v) =>
                            setState(() => _remember = v ?? false),
                        activeColor: AppColors.green500,
                        checkColor: Colors.white,
                        side: const BorderSide(
                          color: Colors.white54,
                          width: 1.5,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Remember me',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _forgot,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white70,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Forgotten password?',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GradientButton(label: 'Login', onPressed: _busy ? null : _login),
          const SizedBox(height: 12),
          GhostButton(
            label: 'Register',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateAccountPage()),
            ),
          ),
        ],
      ),
    );
  }
}

/// Requests the secure password reset link for the account email.
class ForgotPasswordDialog extends StatefulWidget {
  final String email;
  const ForgotPasswordDialog({super.key, this.email = ''});

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  late final _email = TextEditingController(text: widget.email);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    setState(() => _busy = true);
    final err = await AuthController.instance.resetPassword(email: _email.text);
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _error = err;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset password'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your email. We will send a secure link where you can choose a new password.',
              style: TextStyle(color: AppColors.green700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email address'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: Color(0xFFC62828),
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _busy ? null : _go,
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Reset'),
        ),
      ],
    );
  }
}
