import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import 'task_controller.dart';
import 'category_controller.dart';
import 'event_controller.dart';
import 'registration_controller.dart';
import 'attendance_controller.dart';
import 'notification_controller.dart';

/// CONTROLLER: all the rules (login, validation, profile, saved session).
/// Views call this; they never touch storage directly.
class AuthController extends ChangeNotifier {
  AuthController._();
  static final AuthController instance = AuthController._();

  static const _seenKey = 'seenOnboarding';
  static const _rememberKey = 'rememberedLogin'; // email shown on Login
  static const _hasAccountKey = 'hasAccount';

  late SharedPreferences _prefs;
  UserModel? _currentUser;
  bool _initializing = true;
  String? _error;
  bool _passwordRecoveryPending = false;

  /// Call once in main() before runApp.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      await _loadProfile(session.user.id);
    }
    _initializing = false;
    Supabase.instance.client.auth.onAuthStateChange.listen((event) {
      switch (event.event) {
        case AuthChangeEvent.passwordRecovery:
          _passwordRecoveryPending = true;
          notifyListeners();
          break;
        case AuthChangeEvent.signedOut:
          _currentUser = null;
          _passwordRecoveryPending = false;
          notifyListeners();
          break;
        default:
          break;
      }
    });
  }

  // ---- state the splash screen asks about ----
  bool get seenOnboarding => _prefs.getBool(_seenKey) ?? false;
  bool get hasAnyAccount =>
      _prefs.getBool(_hasAccountKey) ?? rememberedLogin.isNotEmpty;
  bool get isLoggedIn =>
      Supabase.instance.client.auth.currentSession != null &&
      _currentUser != null;
  UserModel? get currentUser => _currentUser;
  bool get initializing => _initializing;
  String? get error => _error;
  bool get passwordRecoveryPending => _passwordRecoveryPending;

  Future<void> markOnboardingSeen() => _prefs.setBool(_seenKey, true);

  // ---- helpers ----
  static final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static bool isValidEmail(String v) => _emailRe.hasMatch(v.trim());
  static bool isAlreadyRegistered(AuthException error) =>
      error.code == 'user_already_exists';

  static final _usernameRandom = Random.secure();

  static String _usernameFromEmail(String email) {
    final prefix = email
        .trim()
        .split('@')
        .first
        .replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final suffix = List.generate(
      6,
      (_) => _usernameRandom.nextInt(36).toRadixString(36),
    ).join();
    final base = prefix.isEmpty ? 'member' : prefix;
    final safePrefix = base.substring(0, min(base.length, 23));
    return '${safePrefix}_$suffix';
  }

  String nameOf(String userId) {
    if (_currentUser?.id == userId) {
      return _currentUser!.fullName.isEmpty
          ? _currentUser!.username
          : _currentUser!.fullName;
    }
    return 'a member';
  }

  /// Name of any member (used to show who made an event).
  Future<void> _loadProfile(String userId) async {
    try {
      final row = await Supabase.instance.client
          .from('profiles')
          .select(
            'id, username, full_name, gender, civil_status, birthdate, avatar_key',
          )
          .eq('id', userId)
          .maybeSingle();
      if (row == null) {
        _currentUser = null;
        _error = 'Your profile could not be loaded';
        return;
      }
      final fullName = (row['full_name'] as String?) ?? '';
      final parts = fullName.trim().split(RegExp(r'\s+'));
      final authUser = Supabase.instance.client.auth.currentUser;
      _currentUser = UserModel(
        id: userId,
        username: (row['username'] as String?) ?? '',
        passwordHash: '',
        passwordSalt: '',
        fullName: fullName,
        firstName: parts.isEmpty ? '' : parts.first,
        lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
        email: authUser?.email ?? '',
        gender: (row['gender'] as String?) ?? '',
        civilStatus: (row['civil_status'] as String?) ?? '',
        birthdate: (row['birthdate'] as String?) ?? '',
        avatar: (row['avatar_key'] as String?) ?? 'avatar1',
      );
      _error = null;
    } on PostgrestException catch (e) {
      _currentUser = null;
      _error = e.message;
    } on AuthException catch (e) {
      _currentUser = null;
      _error = e.message;
    } on Exception catch (e) {
      _currentUser = null;
      _error =
          'Could not load your profile. Check your connection and try again.';
      debugPrint('Profile load failed: $e');
    }
  }

  Future<void> refreshProfile() =>
      _loadProfile(Supabase.instance.client.auth.currentUser?.id ?? '');

  // ---- remember me ----
  /// The email saved by "Remember me" (empty if none).
  String get rememberedLogin => _prefs.getString(_rememberKey) ?? '';

  // ---- actions ----
  /// [login] is the email (old accounts can still use their username).
  /// With [remember] off, the session lasts until the app is closed.
  Future<UserModel?> login(
    String login,
    String password, {
    bool remember = true,
  }) async {
    _error = null;
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: login.trim().toLowerCase(),
        password: password,
      );
      await _prefs.setBool(_hasAccountKey, true);
      await _loadProfile(response.user?.id ?? '');
      await TaskController.instance.refresh();
      await CategoryController.instance.refresh();
      await EventController.instance.refresh();
      await RegistrationController.instance.refresh();
      await AttendanceController.instance.refresh();
      await NotificationController.instance.reload();
      if (!remember) {
        await _prefs.remove(_rememberKey);
      } else {
        await _prefs.setString(_rememberKey, login.trim());
      }
      notifyListeners();
      return _currentUser;
    } on AuthException catch (e) {
      _error = e.code == 'invalid_credentials'
          ? 'Email or password is incorrect.'
          : e.code == 'email_not_confirmed'
          ? 'Please confirm your email before signing in.'
          : e.message;
      notifyListeners();
      return null;
    } on PostgrestException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    } on Exception catch (e) {
      _error = 'Could not reach Supabase. Check your connection and try again.';
      debugPrint('Login failed: $e');
      notifyListeners();
      return null;
    }
  }

  /// Returns an error message, or null if the input is valid.
  String? validateCreateAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
    required String birthdate,
    required String gender,
  }) {
    final errors = validateCreateAccountFields(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      birthdate: birthdate,
      gender: gender,
    );
    return errors.isEmpty ? null : errors.values.first;
  }

  static Map<String, String> validateCreateAccountFields({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
    required String birthdate,
    required String gender,
  }) {
    final errors = <String, String>{};
    if (firstName.trim().isEmpty) {
      errors['firstName'] = 'Enter your first name';
    }
    if (lastName.trim().isEmpty) {
      errors['lastName'] = 'Enter your last name';
    }
    if (email.trim().isEmpty) {
      errors['email'] = 'Enter your email address';
    } else if (!isValidEmail(email)) {
      errors['email'] = 'Enter a valid email address';
    }
    if (password.isEmpty) {
      errors['password'] = 'Enter a password';
    } else if (password.length < 6) {
      errors['password'] = 'Use at least 6 characters';
    }
    if (confirmPassword.isEmpty) {
      errors['confirmPassword'] = 'Confirm your password';
    } else if (password != confirmPassword) {
      errors['confirmPassword'] = 'Passwords do not match';
    }
    if (birthdate.trim().isEmpty) {
      errors['birthdate'] = 'Choose your birthday';
    }
    if (gender.trim().isEmpty) {
      errors['gender'] = 'Choose a gender option';
    } else if (gender.trim().length > 40) {
      errors['gender'] = 'Choose a valid gender option';
    }
    if ('${firstName.trim()} ${lastName.trim()}'.length > 120) {
      errors['lastName'] =
          'First and last name must total 120 characters or less';
    }
    return errors;
  }

  /// Creates the account and logs the user in right away.
  Future<UserModel> createAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String birthdate,
    required String gender,
  }) async {
    final mail = email.trim().toLowerCase();
    final response = await Supabase.instance.client.auth.signUp(
      email: mail,
      password: password,
      data: {
        'username': _usernameFromEmail(mail),
        'full_name': '${firstName.trim()} ${lastName.trim()}',
        'gender': gender.trim(),
        'civil_status': 'Not specified',
        'birthdate': birthdate,
      },
    );
    final userId = response.user?.id;
    if (userId == null) {
      throw AuthException('Account could not be created');
    }
    await _prefs.setBool(_hasAccountKey, true);
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      await _loadProfile(userId);
    } else {
      _currentUser = null;
    }
    await _prefs.setString(_rememberKey, mail);
    notifyListeners();
    if (_currentUser == null) {
      return UserModel(
        id: userId,
        username: mail,
        passwordHash: '',
        passwordSalt: '',
        fullName: '${firstName.trim()} ${lastName.trim()}',
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: mail,
        gender: gender.trim(),
        birthdate: birthdate,
      );
    }
    return _currentUser!;
  }

  /// Sends the secure Supabase recovery link. Password changes happen only
  /// after the recipient follows the verified link back into the app.
  Future<String?> resetPassword({required String email}) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!isValidEmail(normalizedEmail)) return 'Enter a valid email address';
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        normalizedEmail,
        redirectTo: kIsWeb
            ? Uri.base.origin
            : 'io.supabase.yfcrisehub://reset-callback/',
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } on Exception catch (e) {
      debugPrint('Password reset failed: $e');
      return 'Could not reach Supabase. Check your connection and try again.';
    }
  }

  /// Changes the password after Supabase has verified a recovery link.
  Future<String?> completePasswordRecovery(String password) async {
    if (!_passwordRecoveryPending) {
      return 'Open the password reset link from your email first';
    }
    if (password.length < 6) return 'Password must be at least 6 characters';
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: password),
      );
      await logout();
      _passwordRecoveryPending = false;
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } on Exception catch (e) {
      debugPrint('Password update failed: $e');
      return 'Could not update your password. Check your connection and try again.';
    }
  }

  /// For the Account screen. Returns an error message, or null if saved.
  Future<String?> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? fullName,
    String? username,
    String? civilStatus,
    required String gender,
    required String birthdate,
    required String avatar,
  }) async {
    final me = _currentUser;
    if (me == null) return 'You are not logged in';
    var resolvedFirst = firstName;
    var resolvedLast = lastName;
    if (fullName != null) {
      final parts = fullName.trim().split(RegExp(r'\s+'));
      resolvedFirst = parts.isEmpty ? '' : parts.first;
      resolvedLast = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    }
    resolvedFirst ??= me.firstName;
    resolvedLast ??= me.lastName;
    final resolvedEmail = email ?? me.email;
    final resolvedUsername = username?.trim() ?? me.username;
    final resolvedCivilStatus = civilStatus ?? me.civilStatus;
    if ([
      resolvedFirst,
      resolvedLast,
      resolvedEmail,
      gender,
      birthdate,
    ].any((s) => s.trim().isEmpty)) {
      return 'Please fill out all the fields';
    }
    if (!isValidEmail(resolvedEmail)) {
      return 'Please enter a valid email address';
    }
    final mail = resolvedEmail.trim().toLowerCase();
    try {
      await Supabase.instance.client
          .from('profiles')
          .update({
            'username': resolvedUsername,
            'full_name': '${resolvedFirst.trim()} ${resolvedLast.trim()}',
            'gender': gender.trim(),
            'civil_status': resolvedCivilStatus,
            'birthdate': birthdate,
            'avatar_key': avatar,
          })
          .eq('id', me.id);
      if (mail != me.email) {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(email: mail),
        );
      }
      await _loadProfile(me.id);
      notifyListeners();
      return _error;
    } on PostgrestException catch (e) {
      return e.message;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  /// Clears only the session. Accounts stay saved.
  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
    _currentUser = null;
    await TaskController.instance.refresh();
    await CategoryController.instance.refresh();
    await EventController.instance.refresh();
    await RegistrationController.instance.refresh();
    await AttendanceController.instance.refresh();
    notifyListeners();
  }
}
