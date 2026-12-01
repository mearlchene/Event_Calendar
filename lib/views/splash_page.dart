import 'package:flutter/material.dart';
import 'package:splashscreen/splashscreen.dart';
import '../controllers/auth_controller.dart';
import '../core/app_colors.dart';
import 'createaccount_page.dart';
import 'get_started_page.dart';
import 'login_page.dart';
import 'main_shell.dart';

/// Animated splash. When it finishes it goes to the right screen:
/// first launch -> Get Started, logged in -> Home, logged out -> Login,
/// no account yet -> Create Account.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  // Created once, so a rebuild never restarts the splash.
  late final Future<SplashDestination> _boot = _bootstrap();

  Future<SplashDestination> _bootstrap() async {
    final auth = AuthController.instance;
    if (!auth.seenOnboarding) {
      return const SplashDestination.page(GetStartedPage());
    }
    if (auth.isLoggedIn) {
      return const SplashDestination.page(MainShell());
    }
    if (auth.hasAnyAccount) {
      return const SplashDestination.page(LoginPage());
    }
    return const SplashDestination.page(CreateAccountPage());
  }

  @override
  Widget build(BuildContext context) {
    return SplashScreen.future(
      future: _boot,
      minDuration: const Duration(seconds: 2),
      onError: (error, stackTrace) =>
          const SplashDestination.page(LoginPage()),
      logo: Image.asset(
        'assets/logo.png',
        errorBuilder: (_, _, _) =>
            const Icon(Icons.event, size: 120, color: AppColors.green600),
      ),
      logoSize: 160,
      title: const Text('YFC RiseHub'),
      message: const Text('Plan events. Stay connected.'),
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Theme.of(context).scaffoldBackgroundColor, AppColors.green50],
      ),
      foregroundColor: AppColors.green800,
      loaderColor: AppColors.green600,
      animation: SplashAnimation.fadeScale,
    );
  }
}
