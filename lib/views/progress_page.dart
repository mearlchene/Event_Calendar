import 'package:flutter/material.dart';
import '../controllers/attendance_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/task_controller.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';

String _cap(String s) => s[0] + s.substring(1).toLowerCase();

/// Weekly completed tasks, totals, and attendance by event.
class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  int _weekOffset = 0; // 0 = this week, -1 = last week, ...

  DateTime get _weekStart {
    final t = DateTime.now();
    return DateTime(t.year, t.month, t.day - (t.weekday % 7) + _weekOffset * 7);
  }

  String _label(DateTime s) {
    final e = DateTime(s.year, s.month, s.day + 6);
    return s.month == e.month
        ? '${s.day}–${e.day} ${_cap(monthShort(s))}'
        : '${s.day} ${_cap(monthShort(s))} – ${e.day} ${_cap(monthShort(e))}';
  }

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
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green900)),
              Text(label, style: TextStyle(color: AppColors.green700)),
            ],
          ),
        ),
      );

  Widget _chart(List<int> counts) {
    const letters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    const names = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    final maxC = counts.fold<int>(1, (m, v) => v > m ? v : m);
    final todayIdx = _weekOffset == 0 ? DateTime.now().weekday % 7 : -1;
    final summary = [for (var i = 0; i < 7; i++) '${names[i]} ${counts[i]}'].join(', ');
    return Semantics(
      label: 'Tasks completed per day: $summary',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 190,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${counts[i]}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Container(
                        width: 26,
                        height: counts[i] == 0 ? 4 : 120 * counts[i] / maxC,
                        decoration: BoxDecoration(
                          color: i == todayIdx ? AppColors.green800 : AppColors.green500,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(letters[i],
                          style: TextStyle(fontSize: 12, color: AppColors.green700)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          TaskController.instance,
          EventController.instance,
          AttendanceController.instance,
        ]),
        builder: (context, _) {
          final tc = TaskController.instance;
          final start = _weekStart;
          final counts = tc.completedPerDay(start);
          final weekTotal = counts.fold<int>(0, (a, b) => a + b);
          final all = tc.tasks;
          final done = all.where((t) => t.done).length;
          final held = EventController.instance.myHeld.take(5).toList();
          final ac = AttendanceController.instance;
          final maxA = held.fold<int>(1, (m, e) => ac.countFor(e.id) > m ? ac.countFor(e.id) : m);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                      icon: const Icon(Icons.chevron_left),
                      tooltip: 'Previous week',
                      onPressed: () => setState(() => _weekOffset--)),
                  Text(_weekOffset == 0 ? 'This week · ${_label(start)}' : _label(start),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  IconButton(
                      icon: const Icon(Icons.chevron_right),
                      tooltip: 'Next week',
                      onPressed: _weekOffset >= 0 ? null : () => setState(() => _weekOffset++)),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.green100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Completed tasks · $weekTotal',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green900)),
                    const SizedBox(height: 12),
                    _chart(counts),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _stat('$done', 'Completed tasks'),
                  const SizedBox(width: 10),
                  _stat('${all.length - done}', 'Pending tasks'),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.green50, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Attendance by event',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green900)),
                    if (held.isEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('No events held yet.',
                            style: TextStyle(color: AppColors.green700)),
                      ),
                    for (final e in held) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(e.name, overflow: TextOverflow.ellipsis)),
                          Text('${ac.countFor(e.id)}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: ac.countFor(e.id) / maxA,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor: AppColors.green100,
                        color: AppColors.green600,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
