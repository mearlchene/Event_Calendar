import 'package:flutter_test/flutter_test.dart';
import 'package:event_calendar/core/philippine_holidays.dart';

void main() {
  test('includes Philippine fixed and Easter-related holidays', () {
    final holidays = philippineHolidays(2026);

    expect(holidays[DateTime(2026, 1, 1)], "New Year's Day");
    expect(holidays[DateTime(2026, 4, 2)], 'Maundy Thursday');
    expect(holidays[DateTime(2026, 4, 3)], 'Good Friday');
    expect(holidays[DateTime(2026, 8, 31)], 'National Heroes Day');
  });
}
