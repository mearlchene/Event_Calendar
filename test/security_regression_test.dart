import 'package:flutter_test/flutter_test.dart';
import 'package:event_calendar/controllers/registration_controller.dart';

void main() {
  group('Registration QR payload', () {
    test('accepts only a complete YFCRH payload', () {
      expect(
        RegistrationController.parsePayload(
          '{"app":"YFCRH","event":"event-1","reg":"reg-1"}',
        ),
        {'event': 'event-1', 'reg': 'reg-1'},
      );
    });

    test('rejects malformed and foreign payloads', () {
      expect(RegistrationController.parsePayload('not json'), isNull);
      expect(
        RegistrationController.parsePayload(
          '{"app":"OTHER","event":"event-1","reg":"reg-1"}',
        ),
        isNull,
      );
      expect(
        RegistrationController.parsePayload(
          '{"app":"YFCRH","event":12,"reg":"reg-1"}',
        ),
        isNull,
      );
    });
  });
}
