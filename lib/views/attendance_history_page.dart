import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/backup_controller.dart';
import '../controllers/attendance_controller.dart';
import '../controllers/event_controller.dart';
import '../core/app_colors.dart';
import '../widgets/event_card.dart';
import 'attendance_page.dart';

/// Every event that has started, with how many people attended.
class AttendanceHistoryPage extends StatelessWidget {
  const AttendanceHistoryPage({super.key});

  Widget _stat(String number, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.green50, borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(number,
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green900)),
              Text(label, style: TextStyle(color: AppColors.green700)),
            ],
          ),
        ),
      );

  Future<void> _export(BuildContext context) async {
    final has = BackupController.hasAttendance;
    if (has) {
      await Clipboard.setData(ClipboardData(text: BackupController.attendanceCsv()));
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(has
            ? 'Report copied. Paste it into Excel, Sheets or a message.'
            : 'No attendance to export yet.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance history'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Export report (copies CSV)',
            onPressed: () => _export(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge(
            [EventController.instance, AttendanceController.instance]),
        builder: (context, _) {
          final held = EventController.instance.myHeld;
          final ac = AttendanceController.instance;
          final total = held.fold<int>(0, (sum, e) => sum + ac.countFor(e.id));
          final avg = held.isEmpty ? 0 : (total / held.length).round();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  _stat('${held.length}', 'Events held'),
                  const SizedBox(width: 10),
                  _stat('$avg', 'Average attendance'),
                ],
              ),
              const SizedBox(height: 16),
              if (held.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                      child: Text('No events held yet.',
                          style: TextStyle(color: AppColors.green700))),
                ),
              for (final e in held)
                EventCard(
                  event: e,
                  attended: ac.countFor(e.id),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AttendancePage(eventId: e.id))),
                ),
            ],
          );
        },
      ),
    );
  }
}
