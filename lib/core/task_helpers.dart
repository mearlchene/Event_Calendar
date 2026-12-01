import 'package:flutter/material.dart';

/// Priority: 0 = Low, 1 = Medium, 2 = High
Color priorityColor(int p) {
  switch (p) {
    case 2:
      return const Color(0xFFE53935); // red
    case 1:
      return const Color(0xFFFFB300); // amber
    default:
      return const Color(0xFF8BC34A); // light green
  }
}

String priorityLabel(int p) => const ['Low', 'Medium', 'High'][p.clamp(0, 2)];

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December'
];

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]}, ${d.year}';

String formatTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '${h.toString().padLeft(2, '0')}:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}
