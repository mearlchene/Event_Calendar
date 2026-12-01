const _months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String monthShort(DateTime d) => _months[d.month - 1];
String weekdayShort(DateTime d) => _weekdays[d.weekday - 1];
String two(int n) => n.toString().padLeft(2, '0');

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "Ana Reyes" -> "AR"
String initials(String name) {
  final parts =
      name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

/// "in 3h", "2d ago", "now"
String relativeLabel(DateTime t) {
  final d = t.difference(DateTime.now());
  final a = d.abs();
  if (a.inMinutes < 1) return 'now';
  final s = a.inMinutes < 60
      ? '${a.inMinutes}m'
      : a.inHours < 24
          ? '${a.inHours}h'
          : '${a.inDays}d';
  return d.isNegative ? '$s ago' : 'in $s';
}

/// 0 -> "Free", 150 -> "₱150", 99.5 -> "₱99.50"
String formatFee(double f) =>
    f <= 0 ? 'Free' : '₱${f % 1 == 0 ? f.toInt().toString() : f.toStringAsFixed(2)}';
