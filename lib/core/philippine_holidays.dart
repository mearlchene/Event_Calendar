/// Common Philippine national holidays for a calendar year.
///
/// Eid holidays are not included because their dates are announced yearly by
/// proclamation and cannot be calculated reliably in advance.
Map<DateTime, String> philippineHolidays(int year) {
  final holidays = <DateTime, String>{
    DateTime(year, 1, 1): "New Year's Day",
    DateTime(year, 2, 25): 'EDSA People Power Anniversary',
    DateTime(year, 4, 9): 'Araw ng Kagitingan',
    DateTime(year, 5, 1): 'Labor Day',
    DateTime(year, 6, 12): 'Independence Day',
    DateTime(year, 8, 21): 'Ninoy Aquino Day',
    DateTime(year, 11, 1): "All Saints' Day",
    DateTime(year, 11, 2): "All Souls' Day",
    DateTime(year, 11, 30): 'Bonifacio Day',
    DateTime(year, 12, 8): 'Feast of the Immaculate Conception',
    DateTime(year, 12, 24): 'Christmas Eve',
    DateTime(year, 12, 25): 'Christmas Day',
    DateTime(year, 12, 30): 'Rizal Day',
    DateTime(year, 12, 31): "New Year's Eve",
  };

  final lastAugustDay = DateTime(year, 9, 0);
  final nationalHeroesDay = lastAugustDay.subtract(
    Duration(days: (lastAugustDay.weekday - DateTime.monday) % 7),
  );
  holidays[nationalHeroesDay] = 'National Heroes Day';

  final easterSunday = _easterSunday(year);
  holidays[easterSunday.subtract(const Duration(days: 3))] = 'Maundy Thursday';
  holidays[easterSunday.subtract(const Duration(days: 2))] = 'Good Friday';
  holidays[easterSunday.subtract(const Duration(days: 1))] = 'Black Saturday';
  return holidays;
}

DateTime _easterSunday(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final day = ((h + l - 7 * m + 114) % 31) + 1;
  return DateTime(year, month, day);
}
