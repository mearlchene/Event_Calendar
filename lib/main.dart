import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:event_calendar/controllers/attendance_controller.dart';
import 'package:event_calendar/controllers/auth_controller.dart';
import 'package:event_calendar/controllers/category_controller.dart';
import 'package:event_calendar/controllers/event_controller.dart';
import 'package:event_calendar/controllers/notification_controller.dart';
import 'package:event_calendar/controllers/registration_controller.dart';
import 'package:event_calendar/controllers/settings_controller.dart';
import 'package:event_calendar/controllers/task_controller.dart';
import 'package:event_calendar/core/app_theme.dart';
import 'package:event_calendar/views/password_recovery_page.dart';
import 'package:event_calendar/views/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://iuhxhntufhkilpdpstqc.supabase.co',
  );
  const supabaseKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_pUi-pbEtJ5qa-AB63dmLEQ_XnrfhPoK',
  );
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  await AuthController.instance.init(); // accounts + session
  await TaskController.instance.init(); // tasks
  await EventController.instance.init(); // events
  await RegistrationController.instance.init(); // event registrations / QR
  await AttendanceController.instance.init(); // attendance
  await CategoryController.instance.init(); // categories
  await SettingsController.instance.init(); // preferences
  await NotificationController.instance.init(); // read marks
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  bool _recoveryRouteShown = false;

  @override
  void initState() {
    super.initState();
    _recoveryRouteShown = AuthController.instance.passwordRecoveryPending;
    AuthController.instance.addListener(_handleAuthChange);
  }

  @override
  void dispose() {
    AuthController.instance.removeListener(_handleAuthChange);
    super.dispose();
  }

  void _handleAuthChange() {
    final recovering = AuthController.instance.passwordRecoveryPending;
    if (!recovering) {
      _recoveryRouteShown = false;
      return;
    }
    if (_recoveryRouteShown) return;
    _recoveryRouteShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = _navigatorKey.currentState;
      if (navigator == null) return;
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PasswordRecoveryPage()),
        (_) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        SettingsController.instance,
        AuthController.instance,
      ]),
      builder: (context, _) => MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'YFC RiseHub',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: SettingsController.instance.darkMode
            ? ThemeMode.dark
            : ThemeMode.light,
        home: AuthController.instance.passwordRecoveryPending
            ? const PasswordRecoveryPage()
            : const SplashPage(),
      ),
    );
  }
}
