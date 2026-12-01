import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../core/app_colors.dart';
import 'createaccount_page.dart';
import 'login_page.dart';

/// Shown only once, the very first time the app is opened.
class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  Future<void> _start(BuildContext context) async {
    final auth = AuthController.instance;
    await auth.markOnboardingSeen();
    if (!context.mounted) return;
    final Widget next = auth.hasAnyAccount
        ? const LoginPage()
        : const CreateAccountPage();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/logo.png',
                  height: 160,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.event,
                    size: 120,
                    color: AppColors.green600,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Plan Events. Stay Connected.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Manage your tasks, events and schedule for YFC in one place.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.green700),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => _start(context),
                child: const Text('Get Started'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
