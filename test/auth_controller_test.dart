import 'package:flutter_test/flutter_test.dart';
import 'package:event_calendar/controllers/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('recognizes Supabase existing-account signup errors by code', () {
    const error = AuthApiException(
      'User already registered',
      code: 'user_already_exists',
    );

    expect(AuthController.isAlreadyRegistered(error), isTrue);
  });

  test('does not classify other auth errors as existing-account errors', () {
    expect(
      AuthController.isAlreadyRegistered(
        const AuthApiException(
          'Invalid credentials',
          code: 'invalid_credentials',
        ),
      ),
      isFalse,
    );
  });

  test('maps registration validation errors to their form fields', () {
    final errors = AuthController.validateCreateAccountFields(
      firstName: '',
      lastName: 'Doe',
      email: 'not-an-email',
      password: '123',
      confirmPassword: '456',
      birthdate: '',
      gender: '',
    );

    expect(errors['firstName'], isNotNull);
    expect(errors['email'], contains('valid email'));
    expect(errors['password'], contains('6 characters'));
    expect(errors['confirmPassword'], contains('match'));
    expect(errors['birthdate'], isNotNull);
    expect(errors['gender'], isNotNull);
  });
}
